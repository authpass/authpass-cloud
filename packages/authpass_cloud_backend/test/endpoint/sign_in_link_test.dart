import 'dart:convert';

import 'package:authpass_cloud_backend/src/endpoint/sign_in_link.dart';
import 'package:authpass_cloud_backend/src/service/crypto_service.dart';
import 'package:crypto/crypto.dart';
import 'package:test/test.dart';

import '../server_utils.dart';

void main() {
  test('the code is only behind the #', () {
    final link = SignInLink.resolve(
      Uri.parse('https://in.example.com'),
      id: 'abc-DEF_123',
      code: '123456',
    );
    expect(link.toString(), 'https://in.example.com/signin#abc-DEF_123.123456');
    expect(link.removeFragment().toString(), isNot(contains('123456')));
  });

  test('a link always has what the page takes', () {
    final uri = Uri.parse('https://in.example.com');
    final id = CryptoService().createSecureToken(
      length: 16,
      type: TokenType.emailConfirm,
    );
    SignInLink.resolve(uri, id: id, code: '123456');
    SignInLink.resolve(uri, id: id, code: '1234567890');
    for (final (id, code) in [
      (id, '12345'),
      (id, '12345678'),
      ('short', '123456'),
      ('abcdefg=', '123456'),
    ]) {
      expect(
        () => SignInLink.resolve(uri, id: id, code: code),
        throwsArgumentError,
      );
    }
  });

  serverTest('the page loads nothing and only runs its own script', (
    server,
  ) async {
    final page = await server.get('/signin');
    expect(page.status, 200);
    expect(page.headers['content-type'], 'text/html; charset=utf-8');
    expect(page.headers['referrer-policy'], 'no-referrer');
    expect(page.headers['cache-control'], 'no-store');
    final script = RegExp(r'<script>([^]*)</script>')
        .firstMatch(page.body)![1]!;
    final hash = base64.encode(sha256.convert(utf8.encode(script)).bytes);
    expect(
      page.headers['content-security-policy'],
      allOf(
        contains("default-src 'none'"),
        contains("script-src 'sha256-$hash'"),
        contains("frame-ancestors 'none'"),
      ),
    );
    expect(page.body, isNot(contains('http')));
  });

  serverTest('the page goes by the language of the browser', (server) async {
    final page = await server.get(
      '/signin',
      headers: {'accept-language': 'de-AT,de;q=0.9,en;q=0.8'},
    );
    expect(page.headers['vary'], 'Accept-Language');
    expect(page.body, contains('<html lang="de">'));
    expect(page.body, contains('Gib diesen Code auf dem Gerät ein'));
  });

  serverTest('the files for Android and iPhone name AuthPass', (server) async {
    final android = await server.get('/.well-known/assetlinks.json');
    expect(android.headers['content-type'], 'application/json');
    final apps = [
      for (final app in json.decode(android.body) as List<Object?>) ...[
        (app! as Map<String, Object?>)['target']! as Map<String, Object?>,
      ],
    ];
    expect(apps.map((app) => app['package_name']), [
      'design.codeux.authpass',
      'design.codeux.authpass.fdroid',
    ]);
    for (final app in apps) {
      expect(app['sha256_cert_fingerprints'], [
        matches(RegExp(r'^[0-9A-F]{2}(:[0-9A-F]{2}){31}$')),
      ]);
    }
    final apple = await server.get('/.well-known/apple-app-site-association');
    expect(apple.headers['content-type'], 'application/json');
    expect(apple.jsonBody['applinks'], {
      'details': [
        {
          'appIDs': [
            '64ZPC769JY.design.codeux.authpass.ios',
            '64ZPC769JY.design.codeux.authpass.ios.debug',
          ],
          'components': [
            {'/': '/signin'},
          ],
        },
      ],
    });
  });

  serverTest('other pages keep their rules', (server) async {
    final page = await server.get('/user/delete');
    expect(
      page.headers['content-security-policy'],
      isNot(contains('script-src')),
    );
    expect((await server.post('/signin')).status, 404);
  });
}
