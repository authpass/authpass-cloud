import 'dart:async';
import 'dart:typed_data';

import 'package:authpass_cloud_backend/src/env/config.dart';
import 'package:authpass_cloud_shared/authpass_cloud_shared.dart';
import 'package:test/test.dart';

import '../server_utils.dart';

const _address = 'alex@example.com';
const _newAddress = 'alex@example.org';
const _android = 'AuthPass/2.0.0+1 (android) [app.example]';
const _mac = 'AuthPass/2.0.0+1 (macos) [app.example]';
const _threeDays = Duration(days: 3);
const _sevenDays = Duration(days: 7);

/// Tests which are not about the limits must not run into them.
final _noLimits = EmailLimitConfig(
  perAddress: 1000,
  perSenderAndAddress: 1000,
  addressesPerSender: 1000,
  addressesPerSenderAndHour: 1000,
);

void _deletionTest(
  String description,
  Future<void> Function(TestServer server) callback,
) => serverTest(
  description,
  callback,
  limits: _noLimits,
  mailHost: 'localhost.example',
);

typedef _Code = ({String secret, String code});

extension on TestServer {
  Future<TestResponse> trySignIn({
    String address = _address,
    String userAgent = _android,
    bool? asksAboutDeleted = true,
  }) async {
    final started = await postJson(
      '/user/signin',
      {'email': address},
      headers: {'user-agent': userAgent},
    );
    final done = await postJson(
      '/user/signin/code',
      {
        'secret': started.jsonBody['secret'],
        'code': emails.sent.last.code,
        'asksAboutDeleted': ?asksAboutDeleted,
      },
      headers: {'user-agent': userAgent},
    );
    await background();
    return done;
  }

  Future<SignInDone> signInDone({
    String address = _address,
    bool? asksAboutDeleted = true,
  }) async {
    final response = await trySignIn(
      address: address,
      asksAboutDeleted: asksAboutDeleted,
    );
    expect(response.status, 200);
    return SignInDone.fromJson(response.jsonBody);
  }

  Future<String> signIn({
    String address = _address,
    String userAgent = _android,
  }) async {
    final response = await trySignIn(address: address, userAgent: userAgent);
    expect(response.status, 200);
    final done = SignInDone.fromJson(response.jsonBody);
    expect(done.deletedAccount, isNull);
    return done.authToken;
  }

  /// Asks for a link, like apps without codes. Returns the key.
  Future<String> register({String address = _address}) async {
    final response = await postJson(
      '/user/register',
      {'email': address},
      headers: {'user-agent': _mac},
    );
    return response.jsonBody['authToken']! as String;
  }

  Future<String> signInWithLink() async {
    final key = await register();
    final token = emails.sent.last.token;
    expect((await postForm('/email/confirm', {'token': token})).status, 200);
    await background();
    return key;
  }

  /// The code which confirms the deletion.
  Future<_Code> code(String key) async {
    final response = await postJson('/user/code', {
      'purpose': 'deleteAccount',
    }, authToken: key);
    expect(response.status, 200);
    return (
      secret: AccountCodeSent.fromJson(response.jsonBody).secret,
      code: emails.sent.last.code,
    );
  }

  Future<TestResponse> tryDelete(String key, [_Code? code]) => postJson(
    '/user/account/delete',
    {'secret': ?code?.secret, 'code': ?code?.code},
    authToken: key,
  );

  Future<AccountDeletionStarted> delete(String key, [_Code? code]) async {
    final response = await tryDelete(key, code);
    expect(response.status, 200);
    return AccountDeletionStarted.fromJson(response.jsonBody);
  }

  Future<AccountDeletionRefused> refused(String key, [_Code? code]) async {
    final response = await tryDelete(key, code);
    expect(response.status, 403);
    return AccountDeletionRefused.fromJson(response.jsonBody);
  }

  Future<void> close(String key) async =>
      expect((await delete(key, await code(key))).isClosed, isTrue);

  /// Starts to wait. Returns the link to stop it.
  Future<String> startToWait(String key) async {
    expect((await delete(key)).isClosed, isFalse);
    return emails.sent.last.token;
  }

  Future<UserInfo> user(String key) async {
    final response = await get('/user', authToken: key);
    expect(response.status, 200);
    return UserInfo.fromJson(response.jsonBody);
  }

  Future<int> statusOf(String key) async =>
      (await get('/user', authToken: key)).status;

  Future<int> restore(String key) async =>
      (await postJson('/user/account/restore', {}, authToken: key)).status;

  Future<int> erase(String key) async =>
      (await postJson('/user/account/erase', {}, authToken: key)).status;

  Future<void> letTimePass(Duration duration) => db.run((db) async {
    final interval = "INTERVAL '${duration.inSeconds} seconds'";
    await db.execute('''
      UPDATE user_account_deletion SET created_at = created_at - $interval,
        closes_at = closes_at - $interval, closed_at = closed_at - $interval;
      UPDATE user_email_change SET created_at = created_at - $interval,
        changes_at = changes_at - $interval;
      UPDATE user_email_confirm SET created_at = created_at - $interval;
      UPDATE sign_in SET created_at = created_at - $interval,
        expires_at = expires_at - $interval;
      ''');
  });

  Future<int> count(String what) => db.run(
    (db) async =>
        (await db.query('SELECT COUNT(*) FROM $what')).single[0] as int,
  );

  Future<String> createMailbox(String key) async {
    final response = await postJson('/mailbox/create', {
      'label': 'Bakery',
      'entryUuid': '',
    }, authToken: key);
    expect(response.status, 200);
    return response.jsonBody['address']! as String;
  }

  /// Returns the token of the new vault.
  Future<String> createVault(String key) => db.run((db) async {
    final user = await db.tables.user.findAuthToken(db, authToken: key);
    final file = await db.tables.fileCloud.insertFile(
      db,
      userEntity: user!.user,
      name: 'Personal',
      bytes: Uint8List.fromList([1, 2, 3]),
    );
    return file.fileToken;
  });

  Future<String> share(String key, String fileToken) async {
    final response = await postJson('/filecloud/file/token/create', {
      'fileToken': fileToken,
      'label': 'Sam',
      'readOnly': true,
    }, authToken: key);
    expect(response.status, 200);
    return response.jsonBody['fileToken']! as String;
  }

  /// The same answer for its content and for what is known about it.
  Future<int> readVault(String fileToken, {String? key}) async {
    final [content, metadata] = [
      for (final path in ['retrieve', 'metadata']) ...[
        (await postJson('/filecloud/file/$path', {
          'fileToken': fileToken,
        }, authToken: key)).status,
      ],
    ];
    expect(content, metadata);
    return content;
  }
}

/// The same request with another code.
_Code _wrong(_Code right) =>
    (secret: right.secret, code: right.code == '123456' ? '654321' : '123456');

void main() {
  group('with the code from the email', () {
    _deletionTest('it closes right away', (server) async {
      final phone = await server.signIn();
      final mac = await server.signIn(userAgent: _mac);
      final code = await server.code(phone);
      expect(
        server.emails.sent.last.email.text,
        allOf(
          contains('An Android device asked to delete'),
          isNot(contains('http')),
        ),
      );
      final started = await server.delete(phone, code);
      expect(started.isClosed, isTrue);
      expect(started.erasedAt.difference(started.closesAt), _sevenDays);
      expect(await server.statusOf(phone), 401);
      expect(await server.statusOf(mac), 401);
      // They are signed out, but nobody reported them as lost.
      final ended = await server.get('/user/device/ended', authToken: mac);
      expect(ended.jsonBody, {'isLost': false});
      expect(await server.count('user_email'), 1);
    });

    _deletionTest('it is enough that a device signed in with a link', (
      server,
    ) async {
      final mac = await server.signInWithLink();
      await server.close(mac);
      expect(await server.statusOf(mac), 401);
    });

    _deletionTest('the right code counts after four wrong ones', (
      server,
    ) async {
      final phone = await server.signIn();
      final code = await server.code(phone);
      for (final triesLeft in [4, 3, 2, 1]) {
        final refused = await server.refused(phone, _wrong(code));
        expect(refused.reason, AccountDeletionRefusedReason.wrongCode);
        expect(refused.triesLeft, triesLeft);
      }
      expect((await server.delete(phone, code)).isClosed, isTrue);
    });

    _deletionTest('five wrong codes end it', (server) async {
      final phone = await server.signIn();
      final code = await server.code(phone);
      for (var i = 0; i < 5; i++) {
        await server.refused(phone, _wrong(code));
      }
      final refused = await server.refused(phone, code);
      expect(refused.reason, AccountDeletionRefusedReason.ended);
      expect(await server.statusOf(phone), 200);
    });

    _deletionTest('it has ten minutes', (server) async {
      final phone = await server.signIn();
      final code = await server.code(phone);
      await server.letTimePass(const Duration(minutes: 11));
      final refused = await server.refused(phone, code);
      expect(refused.reason, AccountDeletionRefusedReason.expired);
      expect(await server.statusOf(phone), 200);
    });

    _deletionTest('a code counts only for its purpose and account', (
      server,
    ) async {
      final phone = await server.signIn();
      final response = await server.postJson('/user/code', {
        'purpose': 'changeEmail',
      }, authToken: phone);
      final change = (
        secret: AccountCodeSent.fromJson(response.jsonBody).secret,
        code: server.emails.sent.last.code,
      );
      final other = await server.signIn(address: 'other@example.com');
      final otherCode = await server.code(other);
      for (final code in [change, otherCode]) {
        final refused = await server.refused(phone, code);
        expect(refused.reason, AccountDeletionRefusedReason.ended);
      }
      // Half of it isn't a wish to wait.
      final half = await server.postJson('/user/account/delete', {
        'code': otherCode.code,
      }, authToken: phone);
      expect(half.status, 403);
      expect((await server.user(phone)).deletion, isNull);
      expect(await server.statusOf(other), 200);
    });

    _deletionTest('it closes only once', (server) async {
      final phone = await server.signIn();
      final code = await server.code(phone);
      final responses = await Future.wait([
        for (var i = 0; i < 4; i++) ...[server.tryDelete(phone, code)],
      ]);
      expect(responses.where((response) => response.status == 200).length, 1);
      expect(
        responses.map((response) => response.status),
        everyElement(anyOf(200, 401, 403)),
      );
      expect(await server.count('user_account_deletion'), 1);
    });

    _deletionTest('nothing else goes on', (server) async {
      final phone = await server.signIn();
      final changing = await server.postJson('/user/email/change', {
        'email': _newAddress,
      }, authToken: phone);
      await server.postJson('/user/email/change/confirm', {
        'secret': changing.jsonBody['secret'],
        'code': server.emails.sent.last.code,
      }, authToken: phone);
      expect((await server.user(phone)).emailChange, isNotNull);
      await server.register();
      final signIn = server.emails.sent.last.token;
      await server.close(phone);

      final response = await server.postForm('/email/confirm', {
        'token': signIn,
      });
      expect(response.status, 400);
      await server.letTimePass(_threeDays);
      await server.cleanup();
      expect(await server.count('user_email_change'), 0);
      expect((await server.signInDone()).deletedAccount, isNotNull);
    });
  });

  group('without the code', () {
    _deletionTest('it closes after three days', (server) async {
      final phone = await server.signIn();
      final mac = await server.signIn(userAgent: _mac);
      final started = await server.delete(phone);
      expect(started.isClosed, isFalse);
      final email = server.emails.sent.last;
      expect(email.recipient, _address);
      expect(email.link.path, '/user/account/delete/stop');
      expect(email.email.text, contains('An Android device asked to delete'));

      final deletion = (await server.user(mac)).deletion!;
      expect(deletion.system, AccountDeletionSystem.android);
      expect(deletion.closesAt, started.closesAt);
      expect(deletion.isCurrentDevice, isFalse);
      expect((await server.user(phone)).deletion!.isCurrentDevice, isTrue);

      await server.letTimePass(_threeDays - const Duration(minutes: 5));
      await server.cleanup();
      expect(await server.statusOf(phone), 200);
      await server.letTimePass(const Duration(minutes: 10));
      final emails = server.emails.sent.length;
      await server.cleanup();
      expect(await server.statusOf(phone), 401);
      expect(await server.statusOf(mac), 401);
      expect(server.emails.sent, hasLength(emails + 1));
      final closed = server.emails.sent.last;
      expect(closed.recipient, _address);
      expect(closed.email.subject, 'Your AuthPass Cloud account is deleted');
      // The seven days only start then.
      final deleted = (await server.signInDone()).deletedAccount!;
      expect(deleted.erasedAt.difference(deleted.deletedAt), _sevenDays);
      expect(
        deleted.erasedAt.difference(DateTime.now()).inHours,
        inInclusiveRange(167, 168),
      );
    });

    _deletionTest('a device which signed in with a link can not', (
      server,
    ) async {
      final mac = await server.signInWithLink();
      final refused = await server.refused(mac);
      expect(refused.reason, AccountDeletionRefusedReason.deviceWithoutCode);
      expect((await server.user(mac)).deletion, isNull);
    });

    _deletionTest('asking again changes nothing', (server) async {
      final phone = await server.signIn();
      final first = await server.delete(phone);
      final emails = server.emails.sent.length;
      await server.letTimePass(const Duration(days: 1));
      final second = await server.delete(phone);
      expect(
        first.closesAt.difference(second.closesAt),
        const Duration(days: 1),
      );
      expect(server.emails.sent, hasLength(emails));
      // The code still closes it at once.
      await server.close(phone);
    });

    _deletionTest('nothing waits if the email can not go out', (server) async {
      final phone = await server.signIn();
      server.emails.failure = StateError('synthetic');
      expect((await server.tryDelete(phone)).status, 500);
      server.emails.failure = null;
      expect((await server.user(phone)).deletion, isNull);
    });

    _deletionTest('it does not close if nobody can be told', (server) async {
      final phone = await server.signIn();
      await server.postJson(
        '/user/account/delete',
        {},
        authToken: phone,
        headers: {'accept-language': 'de'},
      );
      await server.letTimePass(_threeDays);
      server.emails.failure = StateError('synthetic');
      await server.cleanup();
      expect(await server.statusOf(phone), 200);
      server.emails.failure = null;
      await server.cleanup();
      expect(await server.statusOf(phone), 401);
      // In the language of the device which asked.
      expect(server.emails.sent.last.email.subject, contains('ist gelöscht'));
    });

    _deletionTest('stopping waits for whoever closes the account', (
      server,
    ) async {
      final phone = await server.signIn();
      await server.startToWait(phone);
      await server.letTimePass(_threeDays);
      final responses = await Future.wait([
        server.postJson('/user/account/delete/cancel', {}, authToken: phone),
        server.cleanup().then((_) => null),
      ]);
      // Whoever hears that it stays keeps it.
      expect(
        await server.statusOf(phone),
        responses.whereType<TestResponse>().single.status,
      );
    });

    serverTest(
      'counts the email about it',
      limits: EmailLimitConfig(perAddress: 2),
      (server) async {
        final phone = await server.signIn();
        await server.startToWait(phone);
        // Without another email.
        expect((await server.tryDelete(phone)).status, 200);
        await server.postJson(
          '/user/account/delete/cancel',
          {},
          authToken: phone,
        );
        expect((await server.tryDelete(phone)).status, 429);
        expect((await server.user(phone)).deletion, isNull);
      },
    );

    _deletionTest('every device can stop it', (server) async {
      final phone = await server.signIn();
      final mac = await server.signInWithLink();
      await server.startToWait(phone);
      final response = await server.postJson(
        '/user/account/delete/cancel',
        {},
        authToken: mac,
      );
      expect(response.status, 200);
      expect((await server.user(phone)).deletion, isNull);
      await server.letTimePass(_threeDays);
      await server.cleanup();
      expect(await server.statusOf(phone), 200);
    });

    for (final (language, title, button) in [
      ('en', 'Keep your account?', 'Keep the account'),
      ('de', 'Dein Konto behalten?', 'Konto behalten'),
    ]) {
      _deletionTest('the link stops it, in the language $language', (
        server,
      ) async {
        final headers = {'accept-language': language};
        final phone = await server.signIn();
        await server.postJson(
          '/user/account/delete',
          {},
          authToken: phone,
          headers: headers,
        );
        final email = server.emails.sent.last;
        expect(email.email.html, contains(button));
        final path = '/user/account/delete/stop?token=${email.token}';
        final page = await server.get(path, headers: headers);
        expect(page.status, 200);
        expect(page.body, allOf(contains(title), contains(button)));
        // Mail programs open links by themselves.
        expect((await server.user(phone)).deletion, isNotNull);

        Future<int> stop() async => (await server.postForm(
          '/user/account/delete/stop',
          {'token': email.token},
        )).status;
        expect(await stop(), 200);
        expect((await server.user(phone)).deletion, isNull);
        expect(await stop(), 400);
        expect((await server.get(path)).status, 400);
      });
    }

    _deletionTest('the link says that it is too late', (server) async {
      final phone = await server.signIn();
      final link = await server.startToWait(phone);
      await server.letTimePass(_threeDays);
      await server.cleanup();
      for (final response in [
        await server.get('/user/account/delete/stop?token=$link'),
        await server.postForm('/user/account/delete/stop', {'token': link}),
      ]) {
        expect(response.status, 400);
        expect(response.body, contains('take it back'));
      }
      expect((await server.signInDone()).deletedAccount, isNotNull);
    });

    _deletionTest('it stops if another device signs out the one which asked', (
      server,
    ) async {
      final phone = await server.signIn();
      final mac = await server.signIn(userAgent: _mac);
      await server.startToWait(phone);
      final devices = UserDeviceList.fromJson(
        (await server.get('/user/device', authToken: mac)).jsonBody,
      ).devices;
      await server.postJson('/user/device/signout', {
        'deviceIds': [
          devices
              .singleWhere((device) => !device.isCurrent)
              .id
              .encodeToString(),
        ],
      }, authToken: mac);
      expect((await server.user(mac)).deletion, isNull);
    });

    _deletionTest('one which fails does not hold up the others', (
      server,
    ) async {
      final phone = await server.signIn();
      await server.startToWait(phone);
      final other = await server.signIn(address: 'other@example.com');
      await server.startToWait(other);
      await server.letTimePass(_threeDays);
      final id = (await server.user(phone)).id!.encodeToString();
      await server.db.run(
        (db) => db.execute('''
          CREATE FUNCTION fail() RETURNS trigger AS
            'BEGIN RAISE EXCEPTION ''synthetic''; END' LANGUAGE plpgsql;
          CREATE TRIGGER fail BEFORE UPDATE ON auth_token FOR EACH ROW
            WHEN (OLD.user_id = '$id'::uuid)
            EXECUTE FUNCTION fail();
          '''),
      );
      await server.cleanup();
      expect(await server.statusOf(phone), 200);
      expect(await server.statusOf(other), 401);
    });
  });

  group('a closed account', () {
    _deletionTest('asks whoever signs in', (server) async {
      final phone = await server.signIn();
      await server.createVault(phone);
      for (var i = 0; i < 3; i++) {
        await server.createMailbox(phone);
      }
      final id = (await server.user(phone)).id;
      await server.close(phone);

      final emails = server.emails.sent.length;
      final done = await server.signInDone();
      expect(done.isNewAccount, isFalse);
      expect(done.deletedAccount!.vaultCount, 1);
      expect(done.deletedAccount!.mailboxCount, 3);
      // Nobody is in yet, so there is only the one with the code.
      expect(server.emails.sent, hasLength(emails + 1));
      final key = done.authToken;
      expect(await server.statusOf(key), 401);
      expect((await server.get('/user/device', authToken: key)).status, 401);
      expect((await server.tryDelete(key)).status, 401);

      expect(await server.restore(key), 200);
      await server.background();
      expect(server.emails.sent.last.link.path, '/user/device/end');
      final user = await server.user(key);
      expect(user.id, id);
      expect(user.deletion, isNull);
      expect(user.emails.single.address, _address);
      // Devices from before have to sign in again.
      expect(await server.statusOf(phone), 401);
      final mailboxes = await server.get('/mailbox', authToken: key);
      expect(mailboxes.jsonBody['data'], hasLength(3));
      await server.letTimePass(_sevenDays);
      await server.cleanup();
      expect(await server.statusOf(key), 200);
    });

    _deletionTest('can be erased right away', (server) async {
      final phone = await server.signIn();
      await server.createVault(phone);
      await server.createMailbox(phone);
      await server.close(phone);
      final done = await server.signInDone();
      expect(await server.erase(done.authToken), 200);
      for (final table in [
        'user_email',
        'auth_token',
        'filecloud_file',
        'email_mailbox',
        'user_account_deletion',
      ]) {
        expect(await server.count(table), 0, reason: table);
      }
      expect(await server.restore(done.authToken), 401);
      expect(await server.erase(done.authToken), 401);
      final anew = await server.signInDone();
      expect(anew.isNewAccount, isTrue);
      expect(anew.deletedAccount, isNull);
    });

    _deletionTest('is erased after seven days', (server) async {
      final phone = await server.signIn();
      final other = await server.signIn(address: 'other@example.com');
      await server.createVault(phone);
      await server.close(phone);
      await server.letTimePass(_sevenDays - const Duration(minutes: 5));
      await server.cleanup();
      expect(await server.count('filecloud_file'), 1);
      await server.letTimePass(const Duration(minutes: 10));
      await server.cleanup();
      expect(await server.count('filecloud_file'), 0);
      expect(await server.count('user_account_deletion'), 0);
      expect((await server.signInDone()).isNewAccount, isTrue);
      expect(await server.statusOf(other), 200);
    });

    _deletionTest('comes back for an app which does not ask', (server) async {
      final phone = await server.signIn();
      final id = (await server.user(phone)).id;
      await server.close(phone);
      final done = await server.signInDone(asksAboutDeleted: null);
      expect(done.deletedAccount, isNull);
      expect(done.isNewAccount, isFalse);
      expect((await server.user(done.authToken)).id, id);
    });

    _deletionTest('asks on the page of a link', (server) async {
      final phone = await server.signIn();
      await server.createVault(phone);
      await server.close(phone);
      final mac = await server.register();
      final token = server.emails.sent.last.token;
      final page = await server.get('/email/confirm?token=$token');
      expect(page.status, 200);
      expect(
        page.body,
        allOf(
          contains('This account is deleted'),
          contains('with 1 vault.'),
          contains('Take it back'),
        ),
      );
      expect(await server.statusOf(mac), 401);
      // What the link gave can't do it without the page.
      expect(await server.restore(mac), 401);
      expect(await server.erase(mac), 401);

      await server.postForm('/email/confirm', {'token': token});
      expect(await server.statusOf(mac), 200);
      expect(await server.count('user_account_deletion'), 0);
    });

    _deletionTest('only lets the last one decide who got a code for it', (
      server,
    ) async {
      final phone = await server.signIn();
      await server.close(phone);
      final first = (await server.signInDone()).authToken;
      final second = (await server.signInDone()).authToken;
      expect(await server.restore(first), 200);
      expect(await server.erase(second), 401);
      expect(await server.restore(second), 401);
      // Closing it again doesn't bring back the older key.
      await server.close(first);
      expect(await server.restore(second), 401);
      expect(await server.erase(second), 401);
    });

    _deletionTest('stops keys which are not for it', (server) async {
      final phone = await server.signIn();
      expect(await server.restore(phone), 401);
      expect(await server.erase(phone), 401);
      await server.close(phone);
      expect(await server.restore(phone), 401);
      expect(await server.erase(phone), 401);
      expect((await server.postJson('/user/account/erase', {})).status, 401);
    });

    _deletionTest('taken back and erased together', (server) async {
      final phone = await server.signIn();
      await server.close(phone);
      final key = (await server.signInDone()).authToken;
      final results = await Future.wait([
        server.restore(key),
        server.erase(key),
      ]);
      expect(results, unorderedEquals([200, 401]));
      expect(await server.statusOf(key), results.first == 200 ? 200 : 401);
    });

    _deletionTest('nobody else can open its shared vault', (server) async {
      final phone = await server.signIn();
      final vault = await server.createVault(phone);
      final shared = await server.share(phone, vault);
      final sam = await server.signIn(address: 'sam@example.com');
      expect(await server.readVault(shared, key: sam), 200);
      await server.close(phone);
      expect(await server.readVault(shared, key: sam), 404);
      expect(await server.readVault(shared), 404);

      final key = (await server.signInDone()).authToken;
      await server.restore(key);
      expect(await server.readVault(shared, key: sam), 200);
      expect(await server.readVault(vault, key: key), 200);
    });

    _deletionTest('stays if somebody uses it', (server) async {
      // An older version of the server doesn't know closed accounts.
      final phone = await server.signIn();
      await server.close(phone);
      await server.db.run(
        (db) => db.execute("UPDATE auth_token SET status = 'active'"),
      );
      await server.letTimePass(_sevenDays);
      await server.cleanup();
      expect(await server.statusOf(phone), 200);
      expect(await server.count('user_account_deletion'), 0);
    });
  });

  group('on the web page', () {
    _deletionTest('it closes the account, too', (server) async {
      final phone = await server.signIn();
      await server.postForm('/user/delete', {'email': _address});
      await server.background();
      final token = server.emails.sent.last.token;
      final page = await server.get('/user/delete/confirm?token=$token');
      expect(page.body, contains('For 7 days'));
      final deleted = await server.postForm('/user/delete/confirm', {
        'token': token,
      });
      expect(deleted.status, 200);
      expect(deleted.body, contains('take it back'));
      expect(await server.statusOf(phone), 401);
      final done = await server.signInDone();
      expect(done.deletedAccount, isNotNull);
    });

    _deletionTest('nothing stays of an account which nobody confirmed', (
      server,
    ) async {
      await server.register();
      await server.postForm('/user/delete', {'email': _address});
      await server.background();
      final deleted = await server.postForm('/user/delete/confirm', {
        'token': server.emails.sent.last.token,
      });
      expect(deleted.status, 200);
      expect(deleted.body, contains('Nothing is left'));
      expect(await server.count('user_email'), 0);
    });

    _deletionTest('asking again gives no more time', (server) async {
      final phone = await server.signIn();
      await server.close(phone);
      await server.letTimePass(const Duration(days: 5));
      await server.postForm('/user/delete', {'email': _address});
      await server.background();
      await server.postForm('/user/delete/confirm', {
        'token': server.emails.sent.last.token,
      });
      await server.letTimePass(const Duration(days: 2, minutes: 5));
      await server.cleanup();
      expect(await server.count('user_email'), 0);
    });
  });

  _deletionTest('changing the address stops it', (server) async {
    final phone = await server.signIn();
    await server.startToWait(phone);
    Future<_Code> ask(String path, Map<String, Object?> body) async {
      final response = await server.postJson(path, body, authToken: phone);
      return (
        secret: response.jsonBody['secret']! as String,
        code: server.emails.sent.last.code,
      );
    }

    final newCode = await ask('/user/email/change', {'email': _newAddress});
    final current = await ask('/user/code', {'purpose': 'changeEmail'});
    final response = await server.postJson('/user/email/change/confirm', {
      'secret': newCode.secret,
      'code': newCode.code,
      'currentSecret': current.secret,
      'currentCode': current.code,
    }, authToken: phone);
    expect(response.status, 200);
    expect((await server.user(phone)).deletion, isNull);
  });
}
