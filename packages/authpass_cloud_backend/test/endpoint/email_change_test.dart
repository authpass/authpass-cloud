import 'dart:async';

import 'package:authpass_cloud_backend/src/env/config.dart';
import 'package:authpass_cloud_shared/authpass_cloud_shared.dart';
import 'package:test/test.dart';

import '../server_utils.dart';

const _address = 'alex@example.com';
const _newAddress = 'alex@example.org';
const _android = 'AuthPass/2.0.0+1 (android) [app.example]';
const _mac = 'AuthPass/2.0.0+1 (macos) [app.example]';
const _threeDays = Duration(days: 3);

/// Tests which are not about the limits must not run into them.
final _noLimits = EmailLimitConfig(
  perAddress: 1000,
  perSenderAndAddress: 1000,
  addressesPerSender: 1000,
  addressesPerSenderAndHour: 1000,
);

void _changeTest(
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
  Future<String> signIn({
    String address = _address,
    String userAgent = _android,
  }) async {
    final started = await postJson(
      '/user/signin',
      {'email': address},
      headers: {'user-agent': userAgent},
    );
    final done = await postJson(
      '/user/signin/code',
      {'secret': started.jsonBody['secret'], 'code': emails.sent.last.code},
      headers: {'user-agent': userAgent},
    );
    expect(done.status, 200);
    await background();
    return SignInDone.fromJson(done.jsonBody).authToken;
  }

  /// Signs in the way apps without codes do it. Returns the key.
  Future<String> signInWithLink({String address = _address}) async {
    final response = await postJson(
      '/user/register',
      {'email': address},
      headers: {'user-agent': _mac},
    );
    final token = emails.sent.last.token;
    expect((await postForm('/email/confirm', {'token': token})).status, 200);
    await background();
    return response.jsonBody['authToken']! as String;
  }

  Future<_Code> _codeOf(TestResponse response, String recipient) async {
    expect(response.status, 200);
    expect(emails.sent.last.recipient, recipient);
    return (
      secret: AccountCodeSent.fromJson(response.jsonBody).secret,
      code: emails.sent.last.code,
    );
  }

  Future<TestResponse> askNew(
    String key, {
    String address = _newAddress,
    String? secret,
  }) => postJson('/user/email/change', {
    'email': address,
    'secret': ?secret,
  }, authToken: key);

  /// The code which the new address got.
  Future<_Code> newCode(String key, {String address = _newAddress}) async =>
      _codeOf(await askNew(key, address: address), address);

  /// The code which the current address got.
  Future<_Code> currentCode(String key, {String address = _address}) async =>
      _codeOf(
        await postJson('/user/code', {
          'purpose': 'changeEmail',
        }, authToken: key),
        address,
      );

  Future<TestResponse> confirm(String key, _Code code, [_Code? current]) =>
      postJson('/user/email/change/confirm', {
        'secret': code.secret,
        'code': code.code,
        'currentSecret': ?current?.secret,
        'currentCode': ?current?.code,
      }, authToken: key);

  Future<EmailChangeRefused> refused(
    String key,
    _Code code, [
    _Code? current,
  ]) async {
    final response = await confirm(key, code, current);
    expect(response.status, 403);
    return EmailChangeRefused.fromJson(response.jsonBody);
  }

  /// Starts to wait for the new address. Returns the link to stop it.
  Future<String> startToWait(String key, {String address = _newAddress}) async {
    final response = await confirm(key, await newCode(key, address: address));
    expect(response.status, 200);
    return emails.sent.last.token;
  }

  Future<UserInfo> user(String key) async {
    final response = await get('/user', authToken: key);
    expect(response.status, 200);
    return UserInfo.fromJson(response.jsonBody);
  }

  Future<String> address(String key) async =>
      (await user(key)).emails.single.address;

  Future<void> letTimePass(Duration duration) => db.run((db) async {
    final interval = "INTERVAL '${duration.inSeconds} seconds'";
    await db.execute('''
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
}

/// The same request with another code.
_Code _wrong(_Code right) =>
    (secret: right.secret, code: right.code == '123456' ? '654321' : '123456');

void main() {
  group('with the codes from both addresses', () {
    _changeTest('it changes right away', (server) async {
      final phone = await server.signIn();
      final mac = await server.signIn(userAgent: _mac);
      final id = (await server.user(phone)).id;
      final newCode = await server.newCode(phone);
      expect(
        server.emails.sent.last.email.text,
        allOf(contains('An Android device'), isNot(contains('http'))),
      );
      final currentCode = await server.currentCode(phone);
      expect(
        server.emails.sent.last.email.text,
        allOf(contains('to change the address'), isNot(contains('http'))),
      );

      final response = await server.confirm(phone, newCode, currentCode);
      expect(response.status, 200);
      final user = UserInfo.fromJson(response.jsonBody);
      expect(user.id, id);
      expect(user.emails.single.address, _newAddress);
      expect(user.emailChange, isNull);
      // Every device stays signed in.
      expect(await server.address(mac), _newAddress);
      // From now on, only the new one leads there.
      final again = await server.signIn(address: _newAddress);
      expect((await server.user(again)).id, id);
      final other = await server.signIn();
      expect((await server.user(other)).id, isNot(id));
    });

    _changeTest('it is enough that a device signed in with a link', (
      server,
    ) async {
      final mac = await server.signInWithLink();
      final response = await server.confirm(
        mac,
        await server.newCode(mac),
        await server.currentCode(mac),
      );
      expect(response.status, 200);
      expect(await server.address(mac), _newAddress);
    });

    _changeTest('what the old address got before stops to work', (
      server,
    ) async {
      final phone = await server.signIn();
      await server.postJson('/user/register', {'email': _address});
      final signIn = server.emails.sent.last.token;
      await server.postForm('/user/delete', {'email': _address});
      await server.background();
      final delete = server.emails.sent.last.token;
      await server.confirm(
        phone,
        await server.newCode(phone),
        await server.currentCode(phone),
      );
      for (final (path, token) in [
        ('/email/confirm', signIn),
        ('/user/delete/confirm', delete),
      ]) {
        expect((await server.postForm(path, {'token': token})).status, 400);
      }
      expect(await server.address(phone), _newAddress);
    });

    _changeTest('each code counts for its own address only', (server) async {
      final phone = await server.signIn();
      final newCode = await server.newCode(phone);
      final currentCode = await server.currentCode(phone);
      final swapped = await server.refused(phone, currentCode, newCode);
      expect(swapped.reason, EmailChangeRefusedReason.ended);
      // They are not for signing in either.
      for (final code in [newCode, currentCode]) {
        final response = await server.postJson('/user/signin/code', {
          'secret': code.secret,
          'code': code.code,
        });
        expect(response.status, 403);
      }
      // And nobody else can use them.
      final other = await server.signIn(address: 'other@example.com');
      final stolen = await server.refused(other, newCode, currentCode);
      expect(stolen.reason, EmailChangeRefusedReason.ended);
      expect((await server.confirm(phone, newCode, currentCode)).status, 200);
    });

    _changeTest('five wrong codes, and the right one is refused', (
      server,
    ) async {
      final phone = await server.signIn();
      final newCode = await server.newCode(phone);
      final currentCode = await server.currentCode(phone);
      for (final (isCurrent, code) in [(false, newCode), (true, currentCode)]) {
        final (first, second) = isCurrent
            ? (await server.newCode(phone), code)
            : (code, currentCode);
        Future<EmailChangeRefused> tryIt({required bool isRight}) =>
            server.refused(
              phone,
              isRight || isCurrent ? first : _wrong(first),
              isRight || !isCurrent ? second : _wrong(second),
            );
        for (final left in [4, 3, 2, 1]) {
          final refused = await tryIt(isRight: false);
          expect(refused.reason, EmailChangeRefusedReason.wrongCode);
          expect(refused.triesLeft, left);
          expect(refused.isCurrentAddress, isCurrent);
        }
        for (final isRight in [false, true]) {
          final refused = await tryIt(isRight: isRight);
          expect(refused.reason, EmailChangeRefusedReason.ended);
          expect(refused.isCurrentAddress, isCurrent);
        }
      }
      expect(await server.address(phone), _address);
    });

    _changeTest('a code has its time', (server) async {
      final phone = await server.signIn();
      final code = await server.newCode(phone);
      await server.letTimePass(const Duration(minutes: 11));
      final refused = await server.refused(phone, code);
      expect(refused.reason, EmailChangeRefusedReason.expired);
    });

    _changeTest('of two devices, only one can use a code', (server) async {
      final phone = await server.signIn();
      final newCode = await server.newCode(phone);
      final currentCode = await server.currentCode(phone);
      final responses = await Future.wait([
        for (var i = 0; i < 4; i++) ...[
          server.confirm(phone, newCode, currentCode),
        ],
      ]);
      expect(responses.map((response) => response.status).toList()..sort(), [
        200,
        403,
        403,
        403,
      ]);
    });
  });

  group('without the current address', () {
    _changeTest('it changes after three days', (server) async {
      final phone = await server.signIn();
      final mac = await server.signIn(userAgent: _mac);
      final code = await server.newCode(phone);
      final response = await server.confirm(phone, code);
      expect(response.status, 200);
      final change = UserInfo.fromJson(response.jsonBody).emailChange!;
      expect(change.address, _newAddress);
      expect(change.isCurrentDevice, isTrue);
      expect(change.changesAt.difference(change.requestedAt), _threeDays);

      final warning = server.emails.sent.last;
      expect(warning.recipient, _address);
      expect(warning.email.text, contains('a…@example.org'));
      expect(warning.email.text, isNot(contains(_newAddress)));
      final day = change.changesAt.toUtc().day;
      expect(warning.email.text, matches(RegExp('on $day [A-Z][a-z]+\\.')));

      // Old apps only look at the addresses.
      final onMac = await server.user(mac);
      expect(onMac.emails.single.address, _address);
      expect(onMac.emailChange!.address, 'a…@example.org');
      expect(onMac.emailChange!.system, EmailChangeSystem.android);
      expect(onMac.emailChange!.isCurrentDevice, isFalse);

      await server.letTimePass(_threeDays - const Duration(minutes: 5));
      await server.cleanup();
      expect(await server.address(mac), _address);
      await server.letTimePass(const Duration(minutes: 10));
      await server.cleanup();
      expect(await server.address(mac), _newAddress);
      expect((await server.user(mac)).emailChange, isNull);
    });

    _changeTest('only a device which signed in with a code can ask', (
      server,
    ) async {
      final mac = await server.signInWithLink();
      final code = await server.newCode(mac);
      final refused = await server.refused(mac, code);
      expect(refused.reason, EmailChangeRefusedReason.deviceWithoutCode);
      expect(await server.count('user_email_change'), 0);
    });

    _changeTest('it only waits if the email went out', (server) async {
      final phone = await server.signIn();
      final code = await server.newCode(phone);
      server.emails.failure = StateError('No connection');
      expect((await server.confirm(phone, code)).status, 500);
      expect((await server.user(phone)).emailChange, isNull);
      server.emails.failure = null;
      expect((await server.confirm(phone, code)).status, 200);
      expect((await server.user(phone)).emailChange, isNotNull);
    });

    _changeTest('the email can stop it for three days', (server) async {
      final phone = await server.signIn();
      final link = await server.startToWait(phone);
      await server.letTimePass(_threeDays - const Duration(minutes: 5));
      final page = await server.get('/user/email/change/stop?token=$link');
      expect(page.status, 200);
      // Opening it alone does nothing.
      expect((await server.user(phone)).emailChange, isNotNull);
      Future<int> stop() async => (await server.postForm(
        '/user/email/change/stop',
        {'token': link},
      )).status;
      expect(await stop(), 200);
      expect((await server.user(phone)).emailChange, isNull);
      expect(await stop(), 400);
      await server.letTimePass(_threeDays);
      await server.cleanup();
      expect(await server.address(phone), _address);
    });

    _changeTest('every device can stop it', (server) async {
      final phone = await server.signIn();
      final mac = await server.signInWithLink();
      final link = await server.startToWait(phone);
      for (var i = 0; i < 2; i++) {
        final response = await server.postJson(
          '/user/email/change/cancel',
          {},
          authToken: mac,
        );
        expect(response.status, 200);
      }
      expect((await server.user(phone)).emailChange, isNull);
      final page = await server.get('/user/email/change/stop?token=$link');
      expect(page.status, 400);
      expect(page.body, contains('nothing to stop'));
    });

    _changeTest('the link says when it is too late', (server) async {
      final phone = await server.signIn();
      final link = await server.startToWait(phone);
      await server.letTimePass(_threeDays);
      await server.cleanup();
      final page = await server.get(
        '/user/email/change/stop?token=$link',
        headers: {'accept-language': 'de'},
      );
      expect(page.status, 400);
      expect(page.body, contains('nichts mehr zu stoppen'));
      expect(await server.address(phone), _newAddress);
    });

    for (final isLost in [false, true]) {
      _changeTest('it stops if another device signs out the one which asked'
          '${isLost ? ' as lost' : ''}', (server) async {
        final phone = await server.signIn();
        final mac = await server.signIn(userAgent: _mac);
        await server.startToWait(phone);
        final devices = UserDeviceList.fromJson(
          (await server.get('/user/device', authToken: mac)).jsonBody,
        ).devices;
        final response = await server.postJson('/user/device/signout', {
          'deviceIds': [
            devices
                .singleWhere((device) => !device.isCurrent)
                .id
                .encodeToString(),
          ],
          'isLost': isLost,
        }, authToken: mac);
        expect(response.status, 200);
        expect((await server.user(mac)).emailChange, isNull);
      });
    }

    _changeTest('it goes on if the device signs out by itself', (server) async {
      final phone = await server.signIn();
      final mac = await server.signIn(userAgent: _mac);
      await server.startToWait(phone);
      await server.postJson('/user/device/signout', {}, authToken: phone);
      expect((await server.user(mac)).emailChange, isNotNull);
      await server.letTimePass(_threeDays);
      await server.cleanup();
      expect(await server.address(mac), _newAddress);
    });

    _changeTest('one which fails does not hold up the others', (server) async {
      final phone = await server.signIn();
      await server.startToWait(phone);
      final other = await server.signIn(address: 'other@example.com');
      await server.startToWait(other, address: 'other@example.org');
      await server.letTimePass(_threeDays);
      await server.db.run(
        (db) => db.execute('''
          CREATE FUNCTION fail() RETURNS trigger AS
            'BEGIN RAISE EXCEPTION ''synthetic''; END' LANGUAGE plpgsql;
          CREATE TRIGGER fail BEFORE UPDATE ON user_email FOR EACH ROW
            WHEN (OLD.email_address = '$_address') EXECUTE FUNCTION fail();
          '''),
      );
      await server.cleanup();
      expect(await server.address(phone), _address);
      expect(await server.address(other), 'other@example.org');
    });

    _changeTest('it stops with the link about the new device', (server) async {
      final mac = await server.signIn(userAgent: _mac);
      final phone = await server.signIn();
      final link = server.emails.sent.last.token;
      await server.startToWait(phone);
      final response = await server.postForm('/user/device/end', {
        'token': link,
      });
      expect(response.status, 200);
      expect((await server.user(mac)).emailChange, isNull);
    });

    _changeTest('both codes are faster', (server) async {
      final phone = await server.signIn();
      await server.startToWait(phone);
      final response = await server.confirm(
        phone,
        await server.newCode(phone, address: 'other@example.org'),
        await server.currentCode(phone),
      );
      expect(response.status, 200);
      expect((await server.user(phone)).emailChange, isNull);
      await server.letTimePass(_threeDays);
      await server.cleanup();
      expect(await server.address(phone), 'other@example.org');
    });

    _changeTest('another address starts anew', (server) async {
      final phone = await server.signIn();
      await server.startToWait(phone);
      await server.letTimePass(_threeDays - const Duration(minutes: 5));
      await server.startToWait(phone, address: 'other@example.org');
      await server.letTimePass(const Duration(hours: 1));
      await server.cleanup();
      expect(await server.address(phone), _address);
      expect(
        (await server.user(phone)).emailChange!.address,
        'other@example.org',
      );
    });

    _changeTest('whoever signs in after that gets to the account', (
      server,
    ) async {
      final phone = await server.signIn();
      final id = (await server.user(phone)).id;
      await server.startToWait(phone);
      await server.letTimePass(_threeDays);
      // The server didn't get to it yet.
      final mac = await server.signIn(address: _newAddress, userAgent: _mac);
      expect((await server.user(mac)).id, id);
      expect(await server.address(phone), _newAddress);
    });
  });

  group('an address which has an account', () {
    _changeTest('is told only after its code', (server) async {
      final other = await server.signIn(address: _newAddress);
      await server.createMailbox(other);
      final phone = await server.signIn();
      final code = await server.newCode(phone);
      final text = server.emails.sent.last.email.text;
      final wrong = await server.refused(phone, _wrong(code));
      expect(wrong.reason, EmailChangeRefusedReason.wrongCode);
      final refused = await server.refused(phone, code);
      expect(refused.reason, EmailChangeRefusedReason.addressInUse);
      expect(await server.address(other), _newAddress);
      expect(await server.address(phone), _address);

      // The email is the same as for an address without one.
      await server.newCode(phone, address: 'nobody@example.org');
      String withoutCode(String text) =>
          text.replaceAll(RegExp(r'\d{3} \d{3}'), '');
      expect(
        withoutCode(server.emails.sent.last.email.text),
        withoutCode(text),
      );
    });

    _changeTest('is free if there is nothing in it', (server) async {
      final tried = await server.signIn(address: _newAddress);
      final phone = await server.signIn();
      final mailbox = await server.createMailbox(phone);
      final response = await server.confirm(
        phone,
        await server.newCode(phone),
        await server.currentCode(phone),
      );
      expect(response.status, 200);
      expect((await server.get('/user', authToken: tried)).status, 401);
      expect(await server.address(phone), _newAddress);
      final mailboxes = await server.get('/mailbox', authToken: phone);
      expect(mailboxes.body, contains(mailbox));
    });

    _changeTest('keeps it if that happened while the other one waited', (
      server,
    ) async {
      final phone = await server.signIn();
      await server.startToWait(phone);
      final other = await server.signIn(address: _newAddress);
      await server.createMailbox(other);
      await server.letTimePass(_threeDays);
      await server.cleanup();
      expect(await server.address(phone), _address);
      expect(await server.address(other), _newAddress);
      expect(await server.count('user_email_change'), 0);
    });

    _changeTest('does not count if nobody confirmed it', (server) async {
      await server.postJson('/user/register', {'email': _newAddress});
      final link = server.emails.sent.last.token;
      final phone = await server.signIn();
      final response = await server.confirm(
        phone,
        await server.newCode(phone),
        await server.currentCode(phone),
      );
      expect(response.status, 200);
      expect(
        (await server.postForm('/email/confirm', {'token': link})).status,
        400,
      );
    });
  });

  group('asking for a code', () {
    _changeTest('says which address cannot be the new one', (server) async {
      final phone = await server.signIn();
      for (final (address, reason) in [
        ('bakery@localhost.example', EmailAddressRefusedReason.ownAddress),
        (' Alex@Example.com ', EmailAddressRefusedReason.currentAddress),
      ]) {
        final response = await server.askNew(phone, address: address);
        expect(response.status, 403);
        expect(EmailAddressRefused.fromJson(response.jsonBody).reason, reason);
      }
      expect((await server.askNew(phone, address: 'alex')).status, 400);
    });

    _changeTest('again sends the same one', (server) async {
      final phone = await server.signIn();
      final code = await server.newCode(phone);
      await server.askNew(phone, secret: code.secret);
      expect(server.emails.sent.last.code, code.code);
      // For another address, the first one is over.
      await server.askNew(
        phone,
        address: 'other@example.org',
        secret: code.secret,
      );
      final refused = await server.refused(phone, code);
      expect(refused.reason, EmailChangeRefusedReason.ended);
    });

    _changeTest('works for five new addresses a day', (server) async {
      final phone = await server.signIn();
      for (var i = 0; i < 5; i++) {
        await server.newCode(phone, address: 'alex$i@example.org');
      }
      final response = await server.askNew(phone);
      expect(response.status, 429);
      final nextAt = EmailLimitReached.fromJson(response.jsonBody).nextAt;
      expect(
        nextAt.difference(DateTime.now()).inHours,
        inInclusiveRange(23, 25),
      );
      expect(server.emails.sent.last.recipient, 'alex4@example.org');
      await server.letTimePass(const Duration(days: 1));
      await server.newCode(phone);
    });

    serverTest('counts like any other email', (server) async {
      final phone = await server.signIn();
      expect((await server.askNew(phone)).status, 200);
      final second = await server.askNew(phone);
      expect(second.status, 429);
      expect(second.jsonBody, contains('nextAt'));
    }, limits: EmailLimitConfig(perAddress: 1));

    _changeTest('needs somebody who is signed in', (server) async {
      for (final (path, body) in [
        ('/user/code', {'purpose': 'changeEmail'}),
        ('/user/email/change', {'email': _newAddress}),
        ('/user/email/change/confirm', {'secret': 'a', 'code': 'b'}),
        ('/user/email/change/cancel', <String, Object?>{}),
      ]) {
        final response = await server.postJson(path, body);
        expect(response.status, 401, reason: path);
      }
      expect(server.emails.sent, isEmpty);
    });

    _changeTest('goes by the language of the app', (server) async {
      final phone = await server.signIn();
      final response = await server.postJson(
        '/user/email/change',
        {'email': _newAddress},
        headers: {'accept-language': 'de-AT,de;q=0.9'},
        authToken: phone,
      );
      final code = await server._codeOf(response, _newAddress);
      expect(server.emails.sent.last.email.text, contains('Ein Android-Gerät'));
      await server.postJson(
        '/user/email/change/confirm',
        {'secret': code.secret, 'code': code.code},
        headers: {'accept-language': 'de'},
        authToken: phone,
      );
      expect(server.emails.sent.last.email.subject, contains('geändert'));
    });
  });

  _changeTest('deleting the account forgets the new address, too', (
    server,
  ) async {
    final phone = await server.signIn();
    await server.startToWait(phone);
    await server.newCode(phone);
    await server.postForm('/user/delete', {'email': _address});
    await server.background();
    final token = server.emails.sent.last.token;
    final response = await server.postForm('/user/delete/confirm', {
      'token': token,
    });
    expect(response.status, 200);
    expect(await server.count('user_email_change'), 0);
    expect(await server.count('sign_in WHERE user_id IS NOT NULL'), 0);
  });
}
