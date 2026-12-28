import 'dart:convert';

import 'package:authpass_cloud_backend/src/dao/tables/sent_email_tables.dart';
import 'package:authpass_cloud_backend/src/env/config.dart';
import 'package:authpass_cloud_backend/src/util/email_address.dart';
import 'package:authpass_cloud_backend/src/util/sender_address.dart';
import 'package:test/test.dart';

import '../server_utils.dart';

const _address = 'somebody@example.com';
const _sender = '192.0.2.1';
const _otherSender = '192.0.2.2';

extension on TestServer {
  Future<TestResponse> register([String address = _address, String? sender]) =>
      postJson(
        '/user/register',
        {'email': address},
        headers: {'x-sender': ?sender},
      );

  Future<TestResponse> askToDelete([
    String address = _address,
    String? sender,
  ]) async {
    final response = await postForm(
      '/user/delete',
      {'email': address},
      headers: {'x-sender': ?sender},
    );
    await background();
    return response;
  }

  Future<void> letTimePass(Duration duration) => db.run(
    (db) => db.execute(
      'UPDATE sent_email SET created_at = '
      "created_at - INTERVAL '${duration.inSeconds} seconds'",
    ),
  );

  Future<Map<String, Object?>> status() async {
    final response = await post(
      '/check/status',
      headers: {'x-secret': 'secret'},
    );
    return response.jsonBody['sentEmail']! as Map<String, Object?>;
  }

  Future<int> count(String table) => db.run(
    (db) async =>
        (await db.query('SELECT COUNT(*) FROM $table')).single[0]! as int,
  );
}

void main() {
  group('for one address', () {
    serverTest('ends at the limit', limits: EmailLimitConfig(perAddress: 3), (
      server,
    ) async {
      for (var i = 0; i < 3; i++) {
        expect((await server.register()).status, 200);
      }
      final response = await server.register();
      expect(response.status, 429);
      expect(server.emails.sent, hasLength(3));
      // Nothing is left of a request which was refused.
      expect(await server.count('user_email_confirm'), 3);
      expect(await server.count('auth_token'), 3);
      expect((await server.register('other@example.com')).status, 200);
    });

    serverTest(
      'says when it goes on',
      limits: EmailLimitConfig(perAddress: 2),
      (server) async {
        await server.register();
        await server.letTimePass(const Duration(hours: 5));
        await server.register();
        final nextAt = DateTime.parse(
          (await server.register()).jsonBody['nextAt']! as String,
        );
        expect(nextAt.isUtc, isTrue);
        // The full hour after it.
        expect((nextAt.minute, nextAt.second, nextAt.millisecond), (0, 0, 0));
        expect(
          nextAt.difference(DateTime.now()).inSeconds,
          inInclusiveRange(
            const Duration(hours: 19).inSeconds - 60,
            const Duration(hours: 20).inSeconds,
          ),
        );

        await server.letTimePass(const Duration(hours: 19));
        expect((await server.register()).status, 200);
        expect((await server.register()).status, 429);
      },
    );

    serverTest(
      'takes other ways to write it as the same',
      limits: EmailLimitConfig(perAddress: 1),
      (server) async {
        expect((await server.register()).status, 200);
        for (final address in [
          'somebody+1@example.com',
          'Somebody@Example.com',
          ' somebody@example.com ',
        ]) {
          expect((await server.register(address)).status, 429);
        }
      },
    );

    serverTest(
      'holds if requests arrive together',
      limits: EmailLimitConfig(perAddress: 2),
      (server) async {
        // Otherwise all of them would create the same account.
        await server.register();
        final responses = await Future.wait([
          for (var i = 0; i < 4; i++) ...[server.register()],
        ]);
        expect(
          responses.map((response) => response.status),
          unorderedEquals([200, 429, 429, 429]),
        );
      },
    );

    serverTest(
      'counts emails which could not be sent',
      limits: EmailLimitConfig(perAddress: 2),
      (server) async {
        server.emails.failure = StateError('no connection');
        expect((await server.register()).status, 500);
        expect((await server.register()).status, 500);
        expect((await server.register()).status, 429);
        expect(await server.count('"user"'), 0);
      },
    );

    serverTest(
      'includes emails for deleting the account',
      limits: EmailLimitConfig(perAddress: 2),
      (server) async {
        await server.register();
        final sent = await server.askToDelete();
        expect(server.emails.sent, hasLength(2));

        final refused = await server.askToDelete();
        expect(server.emails.sent, hasLength(2));
        expect(refused.status, sent.status);
        expect(refused.body, sent.body);
        expect((await server.register()).status, 429);
      },
    );
  });

  group('in total', () {
    serverTest('ends at the limit', limits: EmailLimitConfig(inTotal: 2), (
      server,
    ) async {
      expect((await server.register('a@example.com')).status, 200);
      expect((await server.register('b@example.com')).status, 200);
      final response = await server.register('c@example.com');
      expect(response.status, 429);
      expect(response.jsonBody['nextAt'], isA<String>());

      await server.letTimePass(const Duration(hours: 24));
      expect((await server.register('c@example.com')).status, 200);
    });

    serverTest(
      'tells in the status when half is used',
      limits: EmailLimitConfig(inTotal: 4),
      (server) async {
        await server.register('a@example.com');
        expect(await server.status(), {
          'count': 1,
          'limit': 4,
          'isLimitNear': false,
          'withoutSender': 1,
        });
        await server.register('b@example.com', _sender);
        expect(await server.status(), {
          'count': 2,
          'limit': 4,
          'isLimitNear': true,
          'withoutSender': 1,
        });
        await server.letTimePass(const Duration(hours: 24));
        expect((await server.status())['count'], 0);
      },
    );

    serverTest(
      'holds if requests arrive together',
      limits: EmailLimitConfig(inTotal: 2),
      (server) async {
        final responses = await Future.wait([
          for (var i = 0; i < 5; i++) ...[server.register('$i@example.com')],
        ]);
        expect(
          responses.map((response) => response.status),
          unorderedEquals([200, 200, 429, 429, 429]),
        );
      },
    );
  });

  group('for one sender', () {
    final limits = EmailLimitConfig(
      perSenderAndAddress: 2,
      addressesPerSender: 3,
      addressesPerSenderAndHour: 2,
    );

    serverTest('ends for the same address', limits: limits, (server) async {
      expect((await server.register(_address, _sender)).status, 200);
      expect((await server.register(_address, _sender)).status, 200);
      final response = await server.register(_address, _sender);
      expect(response.status, 429);
      expect(response.jsonBody['nextAt'], isA<String>());
      expect(server.emails.sent, hasLength(2));

      // The owner of the address still gets one from elsewhere.
      expect((await server.register(_address, _otherSender)).status, 200);
      expect((await server.register('a@example.com', _sender)).status, 200);
      await server.letTimePass(const Duration(hours: 24));
      expect((await server.register(_address, _sender)).status, 200);
    });

    serverTest('ends for different addresses', limits: limits, (server) async {
      expect((await server.register('a@example.com', _sender)).status, 200);
      await server.letTimePass(const Duration(minutes: 30));
      expect((await server.register('b@example.com', _sender)).status, 200);
      final refused = await server.register('c@example.com', _sender);
      expect(refused.status, 429);
      // In half an hour, or the full hour after that.
      expect(
        DateTime.parse(refused.jsonBody['nextAt']! as String)
            .difference(DateTime.now())
            .inMinutes,
        inInclusiveRange(28, 90),
      );
      // This isn't one more address.
      expect((await server.register('b@example.com', _sender)).status, 200);
      expect(
        (await server.register('c@example.com', _otherSender)).status,
        200,
      );

      await server.letTimePass(const Duration(minutes: 31));
      expect((await server.register('c@example.com', _sender)).status, 200);
      // Now the limit for a day counts.
      await server.letTimePass(const Duration(hours: 2));
      expect((await server.register('d@example.com', _sender)).status, 429);
      expect((await server.register('c@example.com', _sender)).status, 200);
      await server.letTimePass(const Duration(hours: 22));
      expect((await server.register('d@example.com', _sender)).status, 200);
    });

    for (final (name, limits, window) in [
      (
        'an hour',
        EmailLimitConfig(addressesPerSenderAndHour: 2),
        const Duration(hours: 1),
      ),
      (
        'a day',
        EmailLimitConfig(addressesPerSender: 2),
        const Duration(days: 1),
      ),
    ]) {
      serverTest('goes on $name after the last email to an address', (
        server,
      ) async {
        Future<DateTime?> add(String address) => server.db.run(
          (db) => db.tables.sentEmail.add(
            db,
            address,
            senderHash: 'sender',
            limits: limits,
          ),
        );
        expect(await add('a@example.com'), isNull);
        await server.letTimePass(const Duration(minutes: 30));
        expect(await add('b@example.com'), isNull);
        await server.letTimePass(const Duration(minutes: 10));
        // Now b is the one which is over first.
        expect(await add('a@example.com'), isNull);
        await server.letTimePass(const Duration(minutes: 10));
        final nextAt = await add('c@example.com');
        expect(
          nextAt!.difference(DateTime.now()).inSeconds,
          closeTo((window - const Duration(minutes: 20)).inSeconds, 30),
        );
      });
    }

    serverTest('goes on a day after the last ones to the same address', (
      server,
    ) async {
      Future<DateTime?> add() => server.db.run(
        (db) => db.tables.sentEmail.add(
          db,
          _address,
          senderHash: 'sender',
          limits: EmailLimitConfig(perSenderAndAddress: 2),
        ),
      );
      for (var i = 0; i < 2; i++) {
        expect(await add(), isNull);
        await server.letTimePass(const Duration(hours: 1));
      }
      expect(
        (await add())!.difference(DateTime.now()).inSeconds,
        closeTo(const Duration(hours: 22).inSeconds, 30),
      );
    });

    serverTest('includes emails for deleting the account', limits: limits, (
      server,
    ) async {
      await server.register(_address, _otherSender);
      for (var i = 0; i < 3; i++) {
        expect((await server.askToDelete(_address, _sender)).status, 200);
      }
      expect(server.emails.sent, hasLength(3));
      expect((await server.register(_address, _sender)).status, 429);
    });

    serverTest('holds if requests arrive together', limits: limits, (
      server,
    ) async {
      final responses = await Future.wait([
        for (var i = 0; i < 5; i++) ...[
          server.register('$i@example.com', _sender),
        ],
      ]);
      expect(
        responses.map((response) => response.status),
        unorderedEquals([200, 200, 429, 429, 429]),
      );
    });

    serverTest('doesn’t apply if it isn’t known', limits: limits, (
      server,
    ) async {
      for (final sender in [null, '', 'unknown', '$_sender, $_otherSender']) {
        for (var i = 0; i < 2; i++) {
          expect((await server.register(_address, sender)).status, 200);
        }
      }
      expect((await server.status())['withoutSender'], 8);
    });

    serverTest('is only stored as a hash', (server) async {
      await server.register(_address, _sender);
      final stored = await server.db.run(
        (db) async =>
            (await db.query('SELECT sender_hash FROM sent_email')).single[0]!
                as String,
      );
      expect(stored, matches(RegExp(r'^[0-9a-f]{64}$')));
    });

    test('is the network of an address', () {
      String? hash(String value, {String secret = 'secret'}) =>
          hashOfSender([value], secret: secret);
      final network = hash('2001:db8:1:2::1');
      expect(network, isNotNull);
      expect(hash('2001:db8:1:2:ffff::9'), network);
      expect(hash('2001:DB8:1:2::1'), network);
      expect(hash('2001:db8:1:3::1'), isNot(network));
      expect(hash(' $_sender '), hash(_sender));
      expect(hash('::ffff:$_sender'), hash(_sender));
      expect(hash(_otherSender), isNot(hash(_sender)));
      expect(hash(_sender, secret: 'other'), isNot(hash(_sender)));
      for (final internal in [
        '127.0.0.1',
        '10.0.0.1',
        '172.18.0.1',
        '192.168.1.1',
        '169.254.1.1',
        '0.0.0.0',
        '::ffff:172.18.0.1',
        '::1',
        '::',
        'fe80::1',
        'fd00::1',
      ]) {
        expect(hash(internal), isNull, reason: internal);
      }
      expect(hashOfSender([], secret: 'secret'), isNull);
      expect(hashOfSender([_sender, _otherSender], secret: 'secret'), isNull);
    });
  });

  serverTest(
    'counts every address in the same way',
    limits: EmailLimitConfig(perAddress: 2),
    (server) async {
      const nobody = 'nobody@example.com';
      await server.register();
      await server.letTimePass(const Duration(hours: 24));
      for (var i = 0; i < 2; i++) {
        await server.askToDelete();
        await server.askToDelete(nobody);
      }
      // One for signing in, and two for deleting.
      expect(server.emails.sent, hasLength(3));
      expect((await server.register()).status, 429);
      expect((await server.register(nobody)).status, 429);
    },
  );

  serverTest('forgets addresses after a day', (server) async {
    await server.register('a@example.com');
    await server.letTimePass(const Duration(hours: 24));
    await server.register('b@example.com');
    expect(await server.count('sent_email'), 1);
    await server.db.run((db) => db.tables.sentEmail.cleanup(db));
    expect(await server.count('sent_email'), 1);
    final rows = await server.db.run(
      (db) async => json.encode([
        for (final row in await db.query(
          'SELECT recipient_hash FROM sent_email',
        )) ...[row[0]],
      ]),
    );
    expect(rows, isNot(contains('example')));

    await server.letTimePass(const Duration(hours: 24));
    await server.db.run((db) => db.tables.sentEmail.cleanup(db));
    expect(await server.count('sent_email'), 0);
  });

  serverTest('only takes email addresses', (server) async {
    for (final address in ['', 'somebody', 'a@example.com\nBcc: b@c.de']) {
      expect((await server.register(address)).status, 400);
      final page = await server.askToDelete(address);
      expect(page.status, 400);
      expect(page.body, contains('This is not an email address'));
    }
    expect(server.emails.sent, isEmpty);
    expect(await server.count('sent_email'), 0);
  });

  test('email addresses', () {
    for (final address in [
      'a@b.de',
      'first.last+tag@mail.example.com',
      "o'neil_1-2@example.museum",
      'jörg@müller.example',
    ]) {
      expect(isEmailAddress(address), isTrue, reason: address);
    }
    for (final address in [
      '@example.com',
      'a@',
      'a@example',
      'a@example.',
      'a b@example.com',
      'a@b@example.com',
      'a@example.com,b@example.com',
      'A <a@example.com>',
      'a@example.com\r\nSubject: x',
      'a\x00@example.com',
      '${'a' * 250}@example.com',
    ]) {
      expect(isEmailAddress(address), isFalse, reason: address);
    }
  });

  test('mailbox of an address', () {
    for (final (address, mailbox) in [
      ('A@Example.com', 'a@example.com'),
      ('a+1@example.com', 'a@example.com'),
      ('a+1+2@example.com', 'a@example.com'),
      ('+1@example.com', '+1@example.com'),
      ('a.b@example.com', 'a.b@example.com'),
      ('a.b+1.2@googlemail.com', 'ab@gmail.com'),
    ]) {
      expect(SentEmailTable.mailboxOf(address), mailbox);
    }
  });
}
