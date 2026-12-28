import 'dart:convert';

import 'package:authpass_cloud_backend/src/endpoint/sign_in_link.dart';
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

  serverTest('the files for Android and iPhone name AuthPass', (server) async {
    final android = await server.get('/.well-known/assetlinks.json');
    expect(android.headers['content-type'], 'application/json');
    expect(android.body, contains('"design.codeux.authpass"'));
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
