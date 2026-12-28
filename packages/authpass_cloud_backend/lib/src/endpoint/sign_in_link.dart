import 'dart:convert';

import 'package:authpass_cloud_backend/src/endpoint/email_confirmation.dart';
import 'package:authpass_cloud_backend/src/util/language.dart';
import 'package:crypto/crypto.dart';
import 'package:shelf/shelf.dart';

/// What the link in an email for signing in leads to. AuthPass opens it by
/// itself where it can. Everywhere else it shows the code, to type it on the
/// device which waits for it.
///
/// The code is behind the `#`, which browsers never send. So the page only depends
/// on the language, and opening it does nothing.
abstract final class SignInLink {
  static const path = '/signin';

  /// The [id] tells AuthPass which email the link is from.
  static Uri resolve(Uri linkUri, {required String id, required String code}) {
    final fragment = '$id.$code';
    if (!RegExp('^$_format\$').hasMatch(fragment)) {
      throw ArgumentError('The page would not take this id or code.');
    }
    return linkUri.replace(path: path, fragment: fragment);
  }

  /// The id, and six or ten digits. For Dart and for the script.
  static const _format = r'[\w-]{8,64}\.(\d{3})(\d{3}|\d{7})';

  /// The button is only for systems on which AuthPass can open links.
  static const _script =
      'const format = /^#$_format\$/;'
      r'''

function show() {
  const link = format.exec(location.hash);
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
    'Vary': 'Accept-Language',
  };

  static String _page(Language language) {
    final text = language.pick(
      en: (
        title: 'Carry on in AuthPass',
        noScript:
            'Your browser doesn’t show the code here, as JavaScript is off. '
            'It is also in the email.',
        typeIt: 'Type this code on the device where you asked to sign in:',
        open: 'Open AuthPass on this device',
        warning:
            'You didn’t ask for it? Then close this page. Never pass the code '
            'on, also not to somebody who says they are from AuthPass.',
        incomplete:
            'This link isn’t complete. Please open it again from the email, or '
            'type the code from there in AuthPass.',
      ),
      de: (
        title: 'Weiter in AuthPass',
        noScript:
            'Dein Browser zeigt den Code hier nicht an, weil JavaScript '
            'ausgeschaltet ist. Er steht auch in der E-Mail.',
        typeIt:
            'Gib diesen Code auf dem Gerät ein, auf dem du dich anmelden '
            'möchtest:',
        open: 'AuthPass auf diesem Gerät öffnen',
        warning:
            'Du möchtest dich gar nicht anmelden? Dann schließe diese Seite. '
            'Gib den Code nie weiter, auch nicht an jemanden, der angeblich '
            'von AuthPass ist.',
        incomplete:
            'Dieser Link ist nicht vollständig. Bitte öffne ihn noch einmal '
            'aus der E-Mail, oder gib den Code von dort in AuthPass ein.',
      ),
    );
    return page(
      language: language,
      title: text.title,
      body:
          '''
<noscript><p>${text.noScript}</p></noscript>
<div id="good" hidden>
<p>${text.typeIt}</p>
<p class="code" id="code"></p>
<a class="button" id="open" hidden>${text.open}</a>
<p class="quiet">${text.warning}</p>
</div>
<div id="bad" hidden>
<p>${text.incomplete}</p>
</div>
<script>$_script</script>''',
    );
  }

  /// Which apps Android may open links to [path] in, and the keys they are
  /// signed with. Not in here are the ones for Samsung, Huawei and Amazon, and
  /// the one to download. There the button of the page opens AuthPass.
  static const _androidKeys = {
    // Google Play.
    'design.codeux.authpass':
        '9F:BE:68:74:84:50:DA:BA:9E:5E:F2:24:BA:1F:56:19:'
        '0B:06:12:3A:59:E4:55:6C:23:32:CE:2A:5A:28:72:E2',
    // F-Droid signs with a key of its own.
    'design.codeux.authpass.fdroid':
        'B8:C2:89:A7:FB:80:A5:42:BA:4B:0E:3E:4E:01:A9:7D:'
        '38:71:21:55:2A:7E:D9:65:75:63:A9:EF:73:D2:CC:AB',
  };

  static final _android = [
    for (final MapEntry(key: name, value: fingerprint)
        in _androidKeys.entries) ...[
      {
        'relation': ['delegate_permission/common.handle_all_urls'],
        'target': {
          'namespace': 'android_app',
          'package_name': name,
          'sha256_cert_fingerprints': [fingerprint],
        },
      },
    ],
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
          path => Response.ok(
            _page(Language.of(request.headers['accept-language'])),
            headers: _headers,
          ),
          '/.well-known/assetlinks.json' => _json(_android),
          '/.well-known/apple-app-site-association' => _json(_apple),
          _ => handler(request),
        };
      };
}
