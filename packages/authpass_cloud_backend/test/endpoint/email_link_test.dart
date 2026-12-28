import 'dart:async';

import 'package:test/test.dart';

import '../server_utils.dart';

const _address = 'somebody@example.com';

extension on TestServer {
  /// The requests of an app until the email is there. Returns its key.
  Future<String> register([
    String address = _address,
    String system = 'android',
  ]) async {
    final response = await postJson(
      '/user/register',
      {'email': address},
      headers: {'user-agent': 'AuthPass/1.10.0+1 ($system) [app.example]'},
    );
    expect(response.status, 200);
    expect(response.jsonBody['status'], 'created');
    return response.jsonBody['authToken'] as String;
  }

  Future<TestResponse> confirm(String token) =>
      postForm('/email/confirm', {'token': token});

  Future<Object?> emailStatus(String authToken) async =>
      (await get('/email/status', authToken: authToken)).jsonBody['status'];

  Future<String> signIn([String address = _address]) async {
    final authToken = await register(address);
    expect((await confirm(emails.sent.last.token)).status, 200);
    return authToken;
  }

  Future<TestResponse> askToDelete([String address = _address]) async {
    final response = await postForm('/user/delete', {'email': address});
    await background();
    return response;
  }

  Future<TestResponse> confirmDelete(String token) =>
      postForm('/user/delete/confirm', {'token': token});

  Future<void> letTimePass(Duration duration) => db.run(
    (db) => db.execute(
      'UPDATE user_email_confirm SET created_at = '
      "created_at - INTERVAL '${duration.inSeconds} seconds'",
    ),
  );

  /// How many keys there are which work, or could later.
  Future<int> countKeys() => db.run(
    (db) async =>
        (await db.query(
              "SELECT COUNT(*) FROM auth_token WHERE status <> 'disabled'",
            )).single[0]
            as int,
  );
}

void main() {
  group('signing in', () {
    serverTest('works the way apps ask for it', (server) async {
      final authToken = await server.register();
      final email = server.emails.sent.single;
      expect(email.recipient, _address);
      expect(await server.emailStatus(authToken), 'created');

      final page = await server.get('${email.link.path}?${email.link.query}');
      expect(page.status, 200);
      expect(page.body, contains(email.token));
      expect(await server.emailStatus(authToken), 'created');

      expect((await server.confirm(email.token)).status, 200);
      expect(await server.emailStatus(authToken), 'confirmed');
      expect((await server.get('/user', authToken: authToken)).status, 200);
    });

    serverTest('works once for each link', (server) async {
      await server.signIn();
      final token = server.emails.sent.single.token;
      for (final response in [
        await server.get('/email/confirm?token=$token'),
        await server.confirm(token),
      ]) {
        expect(response.status, 400);
        expect(response.body, contains('This link was used already'));
      }
    });

    serverTest('counts once if requests arrive together', (server) async {
      await server.register();
      final token = server.emails.sent.single.token;
      final responses = await Future.wait([
        for (var i = 0; i < 4; i++) ...[server.confirm(token)],
      ]);
      expect(
        responses.map((response) => response.status),
        unorderedEquals([200, 400, 400, 400]),
      );
    });

    serverTest('works for one hour', (server) async {
      final authToken = await server.register();
      final token = server.emails.sent.single.token;
      await server.letTimePass(const Duration(minutes: 59));
      expect((await server.get('/email/confirm?token=$token')).status, 200);

      await server.letTimePass(const Duration(minutes: 2));
      for (final response in [
        await server.get('/email/confirm?token=$token'),
        await server.confirm(token),
      ]) {
        expect(response.status, 400);
        expect(response.body, contains('This link has expired'));
        expect(response.body, contains('go back to AuthPass'));
      }
      expect(await server.emailStatus(authToken), 'created');
    });

    serverTest('a new link works after the old one ran out', (server) async {
      final first = await server.register();
      await server.letTimePass(const Duration(hours: 2));
      final second = await server.signIn();
      expect(await server.emailStatus(first), 'created');
      expect(await server.emailStatus(second), 'confirmed');
    });

    serverTest('works with links of the previous version', (server) async {
      final authToken = await server.register();
      final token = server.emails.sent.single.token;
      await server.db.run(
        (db) => db.execute(
          'INSERT INTO user_email_confirm (email_id, token, auth_token_id) '
          "SELECT email_id, 'previous', auth_token_id FROM user_email_confirm "
          'WHERE token = @token',
          values: {'token': token},
        ),
      );
      expect((await server.confirm('previous')).status, 200);
      expect(await server.emailStatus(authToken), 'confirmed');
    });

    serverTest('needs a link which exists', (server) async {
      for (final response in [
        await server.get('/email/confirm?token=unknown'),
        await server.confirm('unknown'),
      ]) {
        expect(response.status, 400);
        expect(response.body, contains('This link does not work'));
      }
    });

    serverTest('works with a page which the previous version showed', (
      server,
    ) async {
      await server.register();
      final response = await server.postForm('/email/confirm', {
        'token': server.emails.sent.single.token,
        'g-recaptcha-response': 'x',
      });
      expect(response.status, 200);
    });

    serverTest('names the device in the email and on the page', (server) async {
      await server.register(_address, 'macos');
      final email = server.emails.sent.single;
      expect(email.email.subject, 'Sign in to AuthPass Cloud');
      expect(email.email.text, contains('A Mac asked to create an'));
      final page = await server.get('/email/confirm?token=${email.token}');
      expect(page.body, contains('A Mac wants to sign in.'));

      expect((await server.confirm(email.token)).status, 200);
      await server.register(_address, 'android');
      expect(
        server.emails.sent.last.email.text,
        contains('An Android device asked to sign in to your'),
      );
    });

    serverTest('shows nothing of what a device sends', (server) async {
      await server.register(_address, 'Visit <b>example.com</b>');
      final email = server.emails.sent.single;
      final page = await server.get('/email/confirm?token=${email.token}');
      for (final text in [email.email.text, email.email.html, page.body]) {
        expect(text, contains(RegExp('A device (asked|wants)')));
        expect(text, isNot(contains('Visit')));
        expect(text, isNot(contains('1.10.0')));
      }
    });
  });

  serverTest('pages load nothing and keep their address', (server) async {
    await server.signIn();
    final used = server.emails.sent.last.token;
    await server.register();
    final signInToken = server.emails.sent.last.token;
    await server.askToDelete();
    final deleteToken = server.emails.sent.last.token;
    await server.register();
    await server.confirm(server.emails.sent.last.token);
    await server.background();
    final endToken = server.emails.sent.last.token;

    for (final response in [
      await server.get('/user/device/end?token=$endToken'),
      await server.postForm('/user/device/end', {'token': endToken}),
      await server.get('/user/device/end?token=$endToken'),
      await server.get('/email/confirm?token=$used'),
      await server.get('/email/confirm?token=$signInToken'),
      await server.confirm(signInToken),
      await server.get('/user/delete'),
      await server.askToDelete(),
      await server.askToDelete('nothing'),
      await server.get('/user/delete/confirm?token=$deleteToken'),
      await server.confirmDelete(deleteToken),
      // Without the token.
      await server.get('/email/confirm'),
    ]) {
      expect(response.headers['content-type'], startsWith('text/html'));
      expect(response.headers, containsPair('referrer-policy', 'no-referrer'));
      expect(response.headers, containsPair('cache-control', 'no-store'));
      expect(
        response.headers['content-security-policy'],
        startsWith("default-src 'none';"),
      );
      expect(
        response.body,
        isNot(contains(RegExp('<script|<link|<img|src=|url\\(|@import'))),
      );
    }

    final answer = await server.get('/check');
    expect(answer.headers, isNot(contains('content-security-policy')));
  });

  group('deleting the account', () {
    serverTest('works with the link from the email', (server) async {
      final authToken = await server.signIn();
      await server.signIn('other@example.com');
      server.emails.sent.clear();

      expect((await server.askToDelete()).status, 200);
      final email = server.emails.sent.single;
      expect(email.recipient, _address);
      expect(email.link.path, '/user/delete/confirm');
      final page = await server.get('${email.link.path}?${email.link.query}');
      expect(page.status, 200);
      expect(await server.emailStatus(authToken), 'confirmed');

      expect((await server.confirmDelete(email.token)).status, 200);
      expect((await server.get('/user', authToken: authToken)).status, 401);
      expect(await server.countKeys(), 1);
      final again = await server.confirmDelete(email.token);
      expect(again.status, 400);
      expect(again.body, contains('everything is done'));
    });

    serverTest('works if two links are used together', (server) async {
      await server.signIn();
      await server.askToDelete();
      await server.askToDelete();
      final responses = await Future.wait([
        for (final email in server.emails.sent.skip(1)) ...[
          server.confirmDelete(email.token),
        ],
      ]);
      expect(
        responses.map((response) => response.status),
        unorderedEquals([200, 400]),
      );
      expect(await server.countKeys(), 0);
    });

    serverTest('answers before the email is sent', (server) async {
      await server.signIn();
      server.emails.sent.clear();
      final sending = Completer<void>();
      server.emails.delay = sending.future;
      final response = await server.postForm('/user/delete', {
        'email': _address,
      });
      expect(response.status, 200);
      expect(server.emails.sent, isEmpty);

      sending.complete();
      await server.background();
      expect(server.emails.sent, hasLength(1));
    });

    serverTest('works for one hour', (server) async {
      final authToken = await server.signIn();
      await server.askToDelete();
      final token = server.emails.sent.last.token;
      await server.letTimePass(const Duration(minutes: 61));
      for (final response in [
        await server.get('/user/delete/confirm?token=$token'),
        await server.confirmDelete(token),
      ]) {
        expect(response.status, 400);
        expect(response.body, contains('This link has expired'));
      }
      expect(await server.emailStatus(authToken), 'confirmed');
    });

    serverTest('makes no key', (server) async {
      await server.signIn();
      expect(await server.countKeys(), 1);
      await server.askToDelete();
      expect(await server.countKeys(), 1);
    });

    serverTest('answers the same for every address', (server) async {
      await server.signIn();
      server.emails.sent.clear();
      final known = await server.askToDelete();
      final unknown = await server.askToDelete('nobody@example.com');
      expect(unknown.status, known.status);
      expect(unknown.body, known.body);
      expect(server.emails.sent.single.recipient, _address);
    });

    serverTest('answers the same if no email can be sent', (server) async {
      await server.signIn();
      final known = await server.askToDelete();
      server.emails.failure = StateError('no connection');
      final failed = await server.askToDelete();
      expect(failed.status, known.status);
      expect(failed.body, known.body);
    });
  });

  serverTest('a link works only for its purpose', (server) async {
    final authToken = await server.signIn();
    final second = await server.register();
    final signInToken = server.emails.sent.last.token;
    await server.askToDelete();
    final deleteToken = server.emails.sent.last.token;

    for (final response in [
      await server.get('/user/delete/confirm?token=$signInToken'),
      await server.confirmDelete(signInToken),
      await server.get('/email/confirm?token=$deleteToken'),
      await server.confirm(deleteToken),
    ]) {
      expect(response.status, 400);
      expect(response.body, contains('This link does not work'));
    }
    expect(await server.emailStatus(authToken), 'confirmed');
    expect(await server.emailStatus(second), 'created');

    expect((await server.confirm(signInToken)).status, 200);
    expect((await server.confirmDelete(deleteToken)).status, 200);
  });
}
