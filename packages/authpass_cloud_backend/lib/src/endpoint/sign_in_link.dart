import 'dart:convert';

import 'package:authpass_cloud_backend/src/endpoint/email_confirmation.dart';
import 'package:crypto/crypto.dart';
import 'package:shelf/shelf.dart';

/// What the link in an email for signing in leads to. AuthPass opens it by
/// itself where it can. Everywhere else it shows the code, to type it on the
/// device which waits for it.
///
/// The code is behind the `#`, which browsers never send. So the page is the same
/// for everybody, and opening it does nothing.
abstract final class SignInLink {
  static const path = '/signin';

  /// The [id] tells AuthPass which email the link is from.
  static Uri resolve(Uri linkUri, {required String id, required String code}) =>
      linkUri.replace(path: path, fragment: '$id.$code');

  /// AuthPass can only open links on these.
  // language=javascript
  static const _script = r'''
function show() {
  const link = /^#[\w-]{8,64}\.(\d{3})(\d{3}|\d{7})$/.exec(location.hash);
  const byId = (id) => document.getElementById(id);
  byId('good').hidden = !link;
  byId('bad').hidden = !!link;
  if (!link) {
    return;
  }
  byId('code').textContent = link[1] + ' ' +
      link[2].replace(/(\d{3})(\d{4})/, '$1 $2');
  const open = byId('open');
  open.href = 'authpass://signin' + location.hash;
  open.hidden = !/Android|iPhone|iPad|Macintosh/.test(navigator.userAgent);
}
addEventListener('hashchange', show);
show();
''';

  static final _headers = {
    ...pageHeaders,
    'Content-Security-Policy':
        "default-src 'none'; style-src 'unsafe-inline'; "
        "script-src 'sha256-${base64.encode(sha256.convert(utf8.encode(_script)).bytes)}'; "
        "form-action 'none'; frame-ancestors 'none'; base-uri 'none'",
    'Content-Type': 'text/html; charset=utf-8',
  };

  static final _page = page(
    title: 'Carry on in AuthPass',
    body: '''
<noscript><p>Your browser doesn’t show the code here, as JavaScript is off. It is also in the email.</p></noscript>
<div id="good" hidden>
<p>Type this code on the device where you asked to sign in:</p>
<p class="code" id="code"></p>
<a class="button" id="open" hidden>Open AuthPass on this device</a>
<p class="quiet">You didn’t ask for it? Then close this page. Never pass the code on, also not to somebody who says they are from AuthPass.</p>
</div>
<div id="bad" hidden>
<p>This link isn’t complete. Please open it again from the email, or type the code from there in AuthPass.</p>
</div>
<script>$_script</script>''',
  );

  /// Lets Android open links to [path] in AuthPass. Each way to get AuthPass has
  /// a name of its own, and can have another key.
  static const _android = [
    {
      'relation': ['delegate_permission/common.handle_all_urls'],
      'target': {
        'namespace': 'android_app',
        'package_name': 'design.codeux.authpass',
        'sha256_cert_fingerprints': [
          '9F:BE:68:74:84:50:DA:BA:9E:5E:F2:24:BA:1F:56:19:'
              '0B:06:12:3A:59:E4:55:6C:23:32:CE:2A:5A:28:72:E2',
        ],
      },
    },
  ];

  /// The same for iPhone and iPad.
  static const _apple = {
    'applinks': {
      'details': [
        {
          'appIDs': [
            '64ZPC769JY.design.codeux.authpass.ios',
            '64ZPC769JY.design.codeux.authpass.ios.debug',
          ],
          'components': [
            {'/': path},
          ],
        },
      ],
    },
  };

  static Response _json(Object content) => Response.ok(
    json.encode(content),
    headers: {
      'Content-Type': 'application/json',
      'Cache-Control': 'public, max-age=3600',
    },
  );

  /// Answers what is always the same, before anything needs the database.
  static Middleware get middleware =>
      (handler) => (request) {
        if (request.method != 'GET' && request.method != 'HEAD') {
          return handler(request);
        }
        return switch (request.requestedUri.path) {
          path => Response.ok(_page, headers: _headers),
          '/.well-known/assetlinks.json' => _json(_android),
          '/.well-known/apple-app-site-association' => _json(_apple),
          _ => handler(request),
        };
      };
}
