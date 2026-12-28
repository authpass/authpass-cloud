import 'dart:async';

import 'package:authpass_cloud_backend/src/env/config.dart';
import 'package:authpass_cloud_shared/authpass_cloud_shared.dart';
import 'package:logging/logging.dart';
import 'package:test/test.dart';

import '../server_utils.dart';

const _address = 'somebody@example.com';
const _otherAddress = 'other@example.com';
const _ownAddress = 'bakery@localhost.example';
const _android = 'AuthPass/2.0.0+1 (android) [app.example]';

/// Tests which are not about the limits must not run into them.
final _noLimits = EmailLimitConfig(
  perAddress: 1000,
  perSenderAndAddress: 1000,
  addressesPerSender: 1000,
  addressesPerSenderAndHour: 1000,
);

void _signInTest(
  String description,
  Future<void> Function(TestServer server) callback,
) => serverTest(
  description,
  callback,
  limits: _noLimits,
  mailHost: 'localhost.example',
);

extension on TestServer {
  Future<SignInStarted> start({
    String address = _address,
    String? secret,
  }) async {
    final response = await postJson(
      '/user/signin',
      {'email': address, 'secret': ?secret},
      headers: {'user-agent': _android},
    );
    expect(response.status, 200);
    return SignInStarted.fromJson(response.jsonBody);
  }

  Future<TestResponse> tryCode(SignInStarted request, String code) => postJson(
    '/user/signin/code',
    {'secret': request.secret, 'code': code},
    headers: {'user-agent': _android},
  );

  Future<SignInDone> finish(SignInStarted request, String code) async {
    final response = await tryCode(request, code);
    expect(response.status, 200);
    await background();
    return SignInDone.fromJson(response.jsonBody);
  }

  /// Whether the code is refused, and why.
  Future<(SignInRefusedReason, int)> refused(
    SignInStarted request,
    String code,
  ) async {
    final response = await tryCode(request, code);
    expect(response.status, 403);
    final refused = SignInRefused.fromJson(response.jsonBody);
    return (refused.reason, refused.triesLeft);
  }

  /// Signs in the way apps without codes do it. Returns the key.
  Future<String> signInWithLink() async {
    final response = await postJson('/user/register', {'email': _address});
    final token = emails.sent.last.token;
    expect((await postForm('/email/confirm', {'token': token})).status, 200);
    await background();
    return response.jsonBody['authToken']! as String;
  }

  Future<void> letTimePass(Duration duration) => db.run((db) async {
    final interval = "INTERVAL '${duration.inSeconds} seconds'";
    await db.execute(
      'UPDATE sign_in SET created_at = created_at - $interval, '
      'expires_at = expires_at - $interval',
    );
    await db.execute(
      'UPDATE sign_in_wrong_tries SET last_at = last_at - $interval',
    );
  });

  Future<int> count(String what) => db.run(
    (db) async =>
        (await db.query('SELECT COUNT(*) FROM $what')).single[0] as int,
  );

  Future<SystemStatusSignIn> status() async {
    final response = await post(
      '/check/status',
      headers: {'x-secret': 'secret'},
    );
    return SystemStatus.fromJson(response.jsonBody).signIn;
  }
}

/// A code of the same length which is not [code].
String _notThe(String code, [int by = 1]) =>
    ((int.parse(code) + by) % BigInt.from(10).pow(code.length).toInt())
        .toString()
        .padLeft(code.length, '0');

void main() {
  _signInTest('the code creates an account and signs in', (server) async {
    final request = await server.start();
    final email = server.emails.sent.single;
    expect(email.recipient, _address);
    expect(email.email.subject, isNot(contains(email.code)));
    expect(email.email.text, contains('asked to create an AuthPass Cloud'));
    expect(email.code, hasLength(6));
    expect(request.codeLength, 6);
    expect(request.expiresInSeconds, 600);
    expect(
      email.link.toString(),
      'https://in.example.com/signin#${request.linkId}.${email.code}',
    );
    expect(email.email.html, contains(email.link.toString()));
    expect(email.email.text, isNot(contains(request.secret)));
    expect(await server.count('"user"'), 0);

    final done = await server.finish(request, email.code);
    expect(done.isNewAccount, isTrue);
    expect(server.emails.sent, hasLength(1));
    final user = await server.get('/user', authToken: done.authToken);
    expect(user.status, 200);
    expect(UserInfo.fromJson(user.jsonBody).emails.single.address, _address);
  });

  _signInTest('an account gets an email about the new device', (server) async {
    await server.signInWithLink();
    server.emails.sent.clear();
    final request = await server.start(address: 'Somebody@Example.com');
    final email = server.emails.sent.single;
    expect(email.email.text, contains('asked to sign in to your AuthPass'));
    final done = await server.finish(request, email.code);
    expect(done.isNewAccount, isFalse);
    expect(server.emails.sent.last.email.subject, startsWith('New device'));
    expect(await server.count('"user"'), 1);
    final token = server.emails.sent.last.token;
    await server.postForm('/user/device/end', {'token': token});
    expect((await server.get('/user', authToken: done.authToken)).status, 401);
  });

  _signInTest('emails are in the language of AuthPass', (server) async {
    const headers = {'user-agent': _android, 'accept-language': 'de-AT'};
    Future<void> signIn(String intro) async {
      final request = await server.postJson('/user/signin', {
        'email': _address,
      }, headers: headers);
      final email = server.emails.sent.last;
      expect(email.email.subject, 'Bei AuthPass Cloud anmelden');
      expect(email.email.text, contains('Ein Android-Gerät möchte $intro'));
      expect(email.email.html, contains('<html lang="de">'));
      final done = await server.postJson('/user/signin/code', {
        'secret': request.jsonBody['secret'],
        'code': email.code,
      }, headers: headers);
      expect(done.status, 200);
      await server.background();
    }

    await signIn('für diese Adresse ein Konto');
    await signIn('sich bei deinem AuthPass-Cloud-Konto');
    final newDevice = server.emails.sent.last;
    expect(newDevice.email.subject, startsWith('Neues Gerät'));

    // The page goes by the browser.
    final path = '/user/device/end?token=${newDevice.token}';
    final english = await server.get(path);
    expect(english.body, contains('Sign out the new device?'));
    final german = await server.get(path, headers: headers);
    expect(german.body, contains('Neues Gerät abmelden?'));
    expect(german.body, contains('Ein Android-Gerät ist bei deinem Konto'));
    for (final title in [
      'Das Gerät ist abgemeldet',
      'Dieses Gerät ist schon abgemeldet',
    ]) {
      final page = await server.postForm('/user/device/end', {
        'token': newDevice.token,
      }, headers: headers);
      expect(page.body, contains(title));
    }
  });

  _signInTest('emails of older apps are all in English', (server) async {
    await server.signInWithLink();
    await server.postJson('/user/register', {'email': _address});
    await server.postForm(
      '/email/confirm',
      {'token': server.emails.sent.last.token},
      headers: {'accept-language': 'de-AT'},
    );
    await server.background();
    expect(server.emails.sent, hasLength(3));
    for (final sent in server.emails.sent) {
      expect(sent.email.html, contains('<html lang="en">'));
    }
    expect(server.emails.sent.last.email.subject, startsWith('New device'));
  });

  _signInTest('only devices which used a code are noted as such', (
    server,
  ) async {
    await server.signInWithLink();
    expect(await server.count('auth_token WHERE with_code'), 0);
    await server.finish(await server.start(), server.emails.sent.last.code);
    expect(await server.count('auth_token WHERE with_code'), 1);
  });

  _signInTest('a device which used a code can report another one as lost', (
    server,
  ) async {
    Future<int> signOut(String key, List<UserDevice> devices, {bool? isLost}) =>
        server
            .postJson('/user/device/signout', {
              'deviceIds': [
                for (final device in devices) ...[device.id.encodeToString()],
              ],
              'isLost': ?isLost,
            }, authToken: key)
            .then((response) => response.status);
    Future<(int, bool?)> ended(String key) async {
      final response = await server.get('/user/device/ended', authToken: key);
      return (
        response.status,
        response.status == 200
            ? DeviceEnded.fromJson(response.jsonBody).isLost
            : null,
      );
    }

    final oldKey = await server.signInWithLink();
    final phone = await server.finish(
      await server.start(),
      server.emails.sent.last.code,
    );
    final mac = await server.finish(
      await server.start(),
      server.emails.sent.last.code,
    );
    final keys = [oldKey, phone.authToken, mac.authToken];
    Future<UserDevice> device(String key) async => UserDeviceList.fromJson(
      (await server.get('/user/device', authToken: key)).jsonBody,
    ).devices.singleWhere((device) => device.isCurrent);
    final devices = [
      for (final key in keys) ...[await device(key)],
    ];
    expect(devices.map((device) => device.withCode), [false, true, true]);

    expect(await signOut(oldKey, [devices[1]], isLost: true), 403);
    for (final key in keys) {
      expect(await ended(key), (401, null));
    }
    expect(await signOut(phone.authToken, [devices[0]]), 200);
    expect(await ended(oldKey), (200, false));
    // Somebody finds out later that it is gone.
    expect(await signOut(phone.authToken, [devices[0]], isLost: true), 200);
    expect(await ended(oldKey), (200, true));
    final stranger = await server.finish(
      await server.start(address: 'other@example.com'),
      server.emails.sent.last.code,
    );
    expect(await signOut(stranger.authToken, devices, isLost: true), 200);
    expect(await ended(mac.authToken), (401, null));
    expect(await signOut(phone.authToken, [devices[2]], isLost: true), 200);
    expect(await ended(mac.authToken), (200, true));
    expect(await ended('something'), (401, null));
    expect((await server.get('/user/device/ended')).status, 401);
    expect((await server.get('/user', authToken: mac.authToken)).status, 401);
    // Signing it out once more doesn't bring it back.
    expect(await signOut(phone.authToken, [devices[2]]), 200);
    expect(await ended(mac.authToken), (200, true));
    expect(await signOut(phone.authToken, [devices[1]], isLost: true), 200);
    expect(await ended(phone.authToken), (200, true));
    await server.background();
  });

  _signInTest('spaces in the code do not matter', (server) async {
    final request = await server.start();
    final code = server.emails.sent.single.code;
    await server.finish(
      request,
      ' ${code.substring(0, 3)} ${code.substring(3)}\n',
    );
  });

  _signInTest('after five wrong codes the right one is refused', (
    server,
  ) async {
    final request = await server.start();
    final code = server.emails.sent.single.code;
    for (var left = 4; left > 0; left--) {
      expect(await server.refused(request, _notThe(code)), (
        SignInRefusedReason.wrongCode,
        left,
      ));
    }
    const ended = (SignInRefusedReason.ended, 0);
    expect(await server.refused(request, _notThe(code)), ended);
    expect(await server.refused(request, code), ended);
    expect(await server.count('auth_token'), 0);
  });

  _signInTest('codes which arrive together count one by one', (server) async {
    final request = await server.start();
    final code = server.emails.sent.single.code;
    await Future.wait([
      for (var i = 1; i <= 10; i++) ...[
        server.tryCode(request, _notThe(code, i)),
      ],
    ]);
    expect((await server.status()).wrongTries, 5);
    expect(await server.refused(request, code), (SignInRefusedReason.ended, 0));
  });

  _signInTest('the code works once', (server) async {
    final request = await server.start();
    final code = server.emails.sent.single.code;
    final responses = await Future.wait([
      for (var i = 0; i < 4; i++) ...[server.tryCode(request, code)],
    ]);
    expect(
      responses.map((response) => response.status),
      unorderedEquals([200, 403, 403, 403]),
    );
    expect(await server.refused(request, code), (SignInRefusedReason.ended, 0));
    expect(await server.count('auth_token'), 1);
  });

  _signInTest('two devices can create the account at the same time', (
    server,
  ) async {
    final first = await server.start();
    final second = await server.start();
    final [firstEmail, secondEmail] = server.emails.sent.toList();
    await Future.wait([
      server.finish(first, firstEmail.code),
      server.finish(second, secondEmail.code),
    ]);
    expect(await server.count('"user"'), 1);
    expect(await server.count('auth_token'), 2);
  });

  _signInTest('the code only works with the secret of its request', (
    server,
  ) async {
    final mine = await server.start();
    final myCode = server.emails.sent.last.code;
    final other = await server.start();
    final otherCode = server.emails.sent.last.code;
    expect(other.linkId, isNot(mine.linkId));
    for (var i = 0; i < 5; i++) {
      await server.tryCode(other, _notThe(otherCode));
    }
    expect(await server.refused(other, myCode), (SignInRefusedReason.ended, 0));
    await server.finish(mine, myCode);
  });

  _signInTest('a code which ran out is not a wrong try', (server) async {
    final request = await server.start();
    final code = server.emails.sent.single.code;
    await server.letTimePass(const Duration(minutes: 11));
    for (final tried in [code, _notThe(code)]) {
      expect(await server.refused(request, tried), (
        SignInRefusedReason.expired,
        0,
      ));
    }
    expect((await server.status()).wrongTries, 0);
  });

  _signInTest('sending it again keeps the code for ten more minutes', (
    server,
  ) async {
    final request = await server.start();
    await server.letTimePass(const Duration(minutes: 9));
    final again = await server.start(secret: request.secret);
    expect(again.secret, request.secret);
    expect(again.linkId, request.linkId);
    final [first, second] = server.emails.sent.toList();
    expect(second.link, first.link);
    await server.letTimePass(const Duration(minutes: 9));
    await server.finish(request, first.code);
  });

  _signInTest('sending it again does not give more tries', (server) async {
    final request = await server.start();
    final code = server.emails.sent.single.code;
    for (var i = 0; i < 4; i++) {
      await server.refused(request, _notThe(code));
    }
    await server.start(secret: request.secret);
    expect(await server.refused(request, _notThe(code)), (
      SignInRefusedReason.ended,
      0,
    ));
  });

  _signInTest('after ten minutes there is a new code', (server) async {
    final request = await server.start();
    await server.letTimePass(const Duration(minutes: 11));
    final again = await server.start(secret: request.secret);
    expect(again.secret, isNot(request.secret));
    expect(again.linkId, isNot(request.linkId));
    expect(await server.refused(request, server.emails.sent.first.code), (
      SignInRefusedReason.ended,
      0,
    ));
    await server.finish(again, server.emails.sent.last.code);
  });

  _signInTest('another address ends the first request', (server) async {
    final request = await server.start();
    final code = server.emails.sent.single.code;
    final other = await server.start(
      address: _otherAddress,
      secret: request.secret,
    );
    expect(await server.refused(request, code), (SignInRefusedReason.ended, 0));
    await server.finish(other, server.emails.sent.last.code);
  });

  _signInTest('after 20 wrong codes in a row they are longer', (server) async {
    Future<void> tryOut() async {
      final request = await server.start();
      for (var i = 0; i < 5; i++) {
        await server.tryCode(request, _notThe(server.emails.sent.last.code));
      }
    }

    for (var i = 0; i < 4; i++) {
      expect((await server.start()).codeLength, 6);
      await tryOut();
    }
    expect((await server.start(address: _otherAddress)).codeLength, 6);
    final request = await server.start();
    final code = server.emails.sent.last.code;
    expect(request.codeLength, 10);
    expect(code, hasLength(10));
    await server.finish(request, code);
    expect((await server.start()).codeLength, 6);

    for (var i = 0; i < 4; i++) {
      await tryOut();
    }
    expect((await server.start()).codeLength, 10);
    await server.signInWithLink();
    expect((await server.start()).codeLength, 6);
  });

  _signInTest('an address of AuthPass itself always gets the same answer', (
    server,
  ) async {
    final request = await server.start(address: _ownAddress);
    await server.background();
    expect(server.emails.sent, isEmpty);
    expect(request.codeLength, 6);

    // There are some from before.
    await server.db.run(
      (db) async => db.tables.user.confirmEmail(
        db,
        await db.tables.user.findOrInsertUser(db, _ownAddress),
        DateTime.now().toUtc(),
      ),
    );
    server.emails.failure = StateError('no connection');
    await server.start(address: _ownAddress);
    await server.background();
    server.emails.failure = null;
    final again = await server.start(address: _ownAddress);
    await server.background();
    await server.finish(again, server.emails.sent.single.code);

    // Not even with a code from before the account was deleted.
    final last = await server.start(address: _ownAddress);
    await server.background();
    final code = server.emails.sent.last.code;
    await server.db.run((db) async {
      final email = await db.tables.user.findUserByEmail(db, _ownAddress);
      await db.tables.user.deleteUserAndAllReferences(db, email!);
    });
    expect(await server.refused(last, code), (SignInRefusedReason.ended, 0));
    expect(await server.count('user_email'), 0);
  });

  _signInTest('the code goes to the address whose account it opens', (
    server,
  ) async {
    await server.signInWithLink();
    for (final typed in [
      'SomeBody@Example.com',
      // In lowercase, these are a plain k and i.
      'mi\u212Ae@example.com',
      'm\u0130ke@example.com',
    ]) {
      final request = await server.start(address: typed);
      final email = server.emails.sent.last;
      expect(email.recipient, typed.toLowerCase());
      final done = await server.finish(request, email.code);
      final user = await server.get('/user', authToken: done.authToken);
      expect(
        UserInfo.fromJson(user.jsonBody).emails.single.address,
        email.recipient,
      );
    }
  });

  _signInTest('an older app can create the same account meanwhile', (
    server,
  ) async {
    final request = await server.start();
    final code = server.emails.sent.last.code;
    final gate = Completer<void>();
    server.emails.delay = gate.future;
    final registered = server.postJson('/user/register', {'email': _address});
    // Until it is the turn of the email.
    await Future<void>.delayed(const Duration(milliseconds: 500));
    final tried = server.tryCode(request, code);
    await Future<void>.delayed(const Duration(milliseconds: 500));
    gate.complete();
    final key = (await registered).jsonBody['authToken']! as String;
    final done = await tried;
    expect(done.status, 200);
    expect(SignInDone.fromJson(done.jsonBody).isNewAccount, isTrue);
    expect(await server.count('"user"'), 1);
    // Its own link still has to be opened.
    expect((await server.get('/user', authToken: key)).status, 401);
  });

  _signInTest('nothing secret ends up in the log', (server) async {
    final log = <String>[];
    final level = Logger.root.level;
    Logger.root.level = Level.ALL;
    // Only these are printed, see `configureBackendLogging`.
    final listening = Logger.root.onRecord
        .where((record) => record.loggerName.startsWith('authpass'))
        .listen((record) => log.add('${record.message} ${record.error}'));
    addTearDown(() async {
      Logger.root.level = level;
      await listening.cancel();
    });
    final request = await server.start();
    final code = server.emails.sent.last.code;
    await server.refused(request, _notThe(code));
    final done = await server.finish(request, code);
    await server.refused(request, code);
    expect(log, isNotEmpty);
    for (final secret in [
      _address,
      code,
      _notThe(code),
      request.secret,
      request.linkId,
      done.authToken,
    ]) {
      expect(log.join('\n'), isNot(contains(secret)));
    }
  });

  serverTest('a limit does not end the request which waits', (server) async {
    final request = await server.start();
    final response = await server.postJson('/user/signin', {
      'email': _address,
      'secret': request.secret,
    });
    expect(response.status, 429);
    await server.finish(request, server.emails.sent.single.code);
  }, limits: EmailLimitConfig(perAddress: 1));

  _signInTest('what is no address gets no email', (server) async {
    final response = await server.postJson('/user/signin', {'email': 'nobody'});
    expect(response.status, 400);
    expect(server.emails.sent, isEmpty);
  });

  _signInTest('a request is gone if its email could not be sent', (
    server,
  ) async {
    server.emails.failure = StateError('no connection');
    final response = await server.postJson('/user/signin', {'email': _address});
    expect(response.status, 500);
    expect(await server.count('sign_in'), 0);
  });

  _signInTest('the table forgets addresses and codes', (server) async {
    Future<void> cleanup() =>
        server.db.run((db) => db.tables.signIn.cleanup(db));
    const known = 'sign_in WHERE email_address IS NOT NULL OR code IS NOT NULL';

    final used = await server.start();
    await server.finish(used, server.emails.sent.first.code);
    expect(await server.count(known), 0);

    final request = await server.start();
    await server.refused(request, _notThe(server.emails.sent.last.code));
    await cleanup();
    expect(await server.count(known), 1);
    await server.letTimePass(const Duration(minutes: 11));
    await cleanup();
    expect(await server.count(known), 0);
    expect(await server.count('sign_in'), 2);
    expect(await server.refused(request, '000000'), (
      SignInRefusedReason.expired,
      0,
    ));

    await server.letTimePass(const Duration(days: 1));
    await cleanup();
    expect(await server.count('sign_in'), 0);
    expect(await server.count('sign_in_wrong_tries'), 1);
    await server.letTimePass(const Duration(days: 30));
    await cleanup();
    expect(await server.count('sign_in_wrong_tries'), 0);
  });

  _signInTest('the status shows if codes of many addresses are tried', (
    server,
  ) async {
    for (var i = 0; i < 10; i++) {
      expect((await server.status()).isUnusual, isFalse);
      final request = await server.start(address: 'somebody$i@example.com');
      final code = server.emails.sent.last.code;
      for (var i = 0; i < 3; i++) {
        await server.tryCode(request, _notThe(code));
      }
    }
    final status = await server.status();
    expect(status.wrongTries, 30);
    expect(status.addressesWithWrongTries, 10);
    expect(status.isUnusual, isTrue);
  });
}
