import 'dart:convert';

import 'package:authpass_cloud_backend/src/dao/tables/user_tables.dart';
import 'package:authpass_cloud_backend/src/env/env.dart';
import 'package:authpass_cloud_backend/src/util/language.dart';
import 'package:authpass_cloud_shared/authpass_cloud_shared.dart';

const _escape = HtmlEscape();

// The colors of AuthPass.
// language=css
const _style = '''
:root {
  color-scheme: light dark;
  --page: #f4f5fb;
  --box: #ffffff;
  --text: #1b1c25;
  --quiet: #5a5c6e;
  --line: #75778a;
  --button: #4b52ae;
  --on-button: #ffffff;
  --danger: #ba1a1a;
  --on-danger: #ffffff;
}
@media (prefers-color-scheme: dark) {
  :root {
    --page: #12131a;
    --box: #1e1f29;
    --text: #e4e5f1;
    --quiet: #b4b6c8;
    --line: #8f91a5;
    --button: #bec2ff;
    --on-button: #1b2178;
    --danger: #ffb4ab;
    --on-danger: #690005;
  }
}
* { box-sizing: border-box; }
body {
  margin: 0;
  padding: 24px;
  background: var(--page);
  color: var(--text);
  font: 16px/1.5 system-ui, sans-serif;
}
main {
  max-width: 440px;
  margin: 8vh auto 0;
  padding: 28px;
  border-radius: 20px;
  background: var(--box);
}
.name { margin: 0 0 12px; color: var(--quiet); font-size: 14px; }
h1 { margin: 0 0 12px; font-size: 24px; line-height: 1.25; }
p { margin: 0 0 16px; }
.quiet { margin: 16px 0 0; color: var(--quiet); font-size: 14px; }
a { color: var(--button); }
label { display: block; margin-bottom: 6px; font-weight: 600; }
input {
  width: 100%;
  min-height: 48px;
  margin-bottom: 16px;
  padding: 10px 14px;
  border: 1px solid var(--line);
  border-radius: 12px;
  background: transparent;
  color: inherit;
  font: inherit;
}
button {
  width: 100%;
  min-height: 48px;
  padding: 10px 20px;
  border: 0;
  border-radius: 12px;
  background: var(--button);
  color: var(--on-button);
  font: inherit;
  font-weight: 600;
  cursor: pointer;
}
.button {
  display: block;
  padding: 12px 20px;
  border-radius: 12px;
  background: var(--button);
  color: var(--on-button);
  font-weight: 600;
  text-align: center;
  text-decoration: none;
}
.code {
  font: 600 28px/1.3 ui-monospace, monospace;
  text-align: center;
}
[hidden] { display: none !important; }
button.danger { background: var(--danger); color: var(--on-danger); }
:focus-visible { outline: 3px solid var(--line); outline-offset: 2px; }
''';

/// The pages have secrets in their address and in their forms. So they load
/// nothing, tell no other page their address and don't work in a frame.
const pageHeaders = {
  'Content-Security-Policy':
      "default-src 'none'; style-src 'unsafe-inline'; form-action 'self'; "
      "frame-ancestors 'none'; base-uri 'none'",
  'Referrer-Policy': 'no-referrer',
  'Cache-Control': 'no-store',
  'X-Content-Type-Options': 'nosniff',
};

/// The [body] is HTML.
String page({
  required String title,
  required String body,
  Language language = Language.en,
}) =>
    // language=html
    '''
<!DOCTYPE html>
<html lang="${language.name}">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>${_escape.convert(title)}</title>
<style>
$_style</style>
</head>
<body>
<main>
<p class="name">AuthPass Cloud</p>
<h1>${_escape.convert(title)}</h1>
$body
</main>
</body>
</html>
''';

/// Asks before anything happens, as mail programs open links by themselves.
/// The [device] comes from `deviceName`.
String emailConfirmationPage(String token, {required String device}) => page(
  title: 'Sign in to AuthPass Cloud?',
  body:
      '''
<p>${_escape.convert(device)} wants to sign in. Then it can open your vaults and your AuthPass mail.</p>
<form action="?" method="POST">
<input type="hidden" name="token" value="${_escape.convert(token)}">
<button>Yes, sign in</button>
</form>
<p class="quiet">Not you? Close this page, and nobody gets in.</p>''',
);

/// Like [emailConfirmationPage], if signing in takes back a closed account.
String takeBackPage(
  String token, {
  required String device,
  required DeletedAccount account,
}) {
  String count(int number, String one, String several) =>
      number == 1 ? '1 $one' : '$number $several';
  final day = Language.en.day(account.erasedAt.toUtc());
  final what = [
    if (account.vaultCount > 0) ...[
      count(account.vaultCount, 'vault', 'vaults'),
    ],
    if (account.mailboxCount > 0) ...[
      count(account.mailboxCount, 'mail address', 'mail addresses'),
    ],
  ].join(' and ');
  return page(
    title: 'This account is deleted',
    body:
        '''
<p>On $day it is erased. Before that day you can have it back${what.isEmpty ? '' : ', with $what'}.</p>
<p>${_escape.convert(device)} wants to sign in. If you take the account back, it can open your vaults and your AuthPass mail.</p>
<form action="?" method="POST">
<input type="hidden" name="token" value="${_escape.convert(token)}">
<button>Take it back and sign in</button>
</form>
<p class="quiet">You want to leave it deleted, or it was not you? Close this page, and nothing happens.</p>''',
  );
}

String emailConfirmationSuccess() => page(
  title: 'You are signed in',
  body: '''
<p>Go back to AuthPass, on the device where you asked. It goes on by itself.</p>
<p class="quiet">You can close this page.</p>''',
);

/// The [device] comes from `deviceName`.
String endDevicePage(
  String token, {
  required String device,
  required Language language,
}) {
  final name = _escape.convert(device);
  return page(
    language: language,
    title: language.pick(
      en: 'Sign out the new device?',
      de: 'Neues Gerät abmelden?',
    ),
    body:
        '''
${language.pick(en: '''
<p>$name is signed in to your account. If you sign it out, it needs a new sign-in to get there again.</p>
<p>What it already has stays on it. The vaults there are encrypted.</p>''', de: '''
<p>$name ist bei deinem Konto angemeldet. Wenn du das Gerät abmeldest, muss es sich neu anmelden, um wieder hineinzukommen.</p>
<p>Was das Gerät schon hat, bleibt dort. Die Tresore darauf sind verschlüsselt.</p>''')}
<form action="?" method="POST">
<input type="hidden" name="token" value="${_escape.convert(token)}">
<button class="danger">${language.pick(en: 'Sign it out', de: 'Abmelden')}</button>
</form>
<p class="quiet">${language.pick(en: 'It is yours? Close this page, and nothing happens.', de: 'Das Gerät gehört dir? Dann schließe diese Seite, und nichts passiert.')}</p>''',
  );
}

String endDeviceSuccessPage(Language language) => page(
  language: language,
  title: language.pick(
    en: 'The device is signed out',
    de: 'Das Gerät ist abgemeldet',
  ),
  body: language.pick(
    en: '''
<p>It needs a new sign-in to get to your account again. You can close this page.</p>''',
    de: '''
<p>Um wieder in dein Konto zu kommen, muss es sich neu anmelden. Du kannst diese Seite schließen.</p>''',
  ),
);

/// Explains why the link for signing out a device doesn't work.
String endDeviceError(EmailTokenState state, Language language) {
  assert(state != EmailTokenState.valid);
  final (title, text) = switch (state) {
    EmailTokenState.used => language.pick(
      en: (
        'That device is signed out already',
        'It needs a new sign-in to get to your account again.',
      ),
      de: (
        'Dieses Gerät ist schon abgemeldet',
        'Um wieder in dein Konto zu kommen, muss es sich neu anmelden.',
      ),
    ),
    EmailTokenState.expired => language.pick(
      en: (
        'This link has expired',
        'It works for three days. If the device isn’t yours, please sign it '
            'out in AuthPass, or write to us in the forum.',
      ),
      de: (
        'Dieser Link ist abgelaufen',
        'Er gilt drei Tage. Wenn das Gerät nicht deines ist, melde es in '
            'AuthPass ab, oder schreib uns im Forum.',
      ),
    ),
    EmailTokenState.unknown || EmailTokenState.valid => _unknownLink(language),
  };
  return _errorPage(title, text, language);
}

String stopEmailChangePage(String token, {required Language language}) => page(
  language: language,
  title: language.pick(
    en: 'Keep the address of your account?',
    de: 'Adresse deines Kontos behalten?',
  ),
  body:
      '''
${language.pick(en: '''
<p>Somebody asked to change it. If you stop that, you go on signing in with the address you have now.</p>''', de: '''
<p>Jemand möchte sie ändern. Wenn du das stoppst, meldest du dich weiter mit deiner jetzigen Adresse an.</p>''')}
<form action="?" method="POST">
<input type="hidden" name="token" value="${_escape.convert(token)}">
<button>${language.pick(en: 'Stop it', de: 'Stoppen')}</button>
</form>
<p class="quiet">${language.pick(en: 'You want the new address? Close this page, and it changes as planned.', de: 'Du willst die neue Adresse? Dann schließe diese Seite, und sie ändert sich wie geplant.')}</p>''',
);

String stopEmailChangeSuccessPage(Language language) => page(
  language: language,
  title: language.pick(en: 'The address stays', de: 'Die Adresse bleibt'),
  body: language.pick(
    en: '''
<p>Somebody who is signed in to your account asked to change it. If you don’t know that device, sign it out now, in the settings of AuthPass Cloud.</p>''',
    de: '''
<p>Jemand, der bei deinem Konto angemeldet ist, wollte sie ändern. Wenn du das Gerät nicht kennst, melde es jetzt ab, in den Einstellungen von AuthPass Cloud.</p>''',
  ),
);

/// Explains why the link for keeping the address doesn't work.
String stopEmailChangeError(EmailTokenState state, Language language) {
  assert(state != EmailTokenState.valid);
  final (title, text) = switch (state) {
    EmailTokenState.used || EmailTokenState.expired => language.pick(
      en: (
        'There is nothing to stop any more',
        'The address changed already, or somebody stopped it. If you can’t '
            'sign in with your address any more, write to us in the forum.',
      ),
      de: (
        'Es gibt nichts mehr zu stoppen',
        'Die Adresse wurde schon geändert, oder jemand hat es gestoppt. Wenn '
            'du dich mit deiner Adresse nicht mehr anmelden kannst, schreib '
            'uns im Forum.',
      ),
    ),
    EmailTokenState.unknown || EmailTokenState.valid => _unknownLink(language),
  };
  return _errorPage(title, text, language);
}

String stopDeletionPage(String token, {required Language language}) => page(
  language: language,
  title: language.pick(en: 'Keep your account?', de: 'Dein Konto behalten?'),
  body:
      '''
${language.pick(en: '''
<p>Somebody asked to delete it, with its vaults, its mail addresses and their mail.</p>''', de: '''
<p>Jemand möchte es löschen, mit seinen Tresoren, seinen Mailadressen und deren E-Mails.</p>''')}
<form action="?" method="POST">
<input type="hidden" name="token" value="${_escape.convert(token)}">
<button>${language.pick(en: 'Keep the account', de: 'Konto behalten')}</button>
</form>
<p class="quiet">${language.pick(en: 'You want to delete it? Close this page, and it happens as planned.', de: 'Du willst es löschen? Dann schließe diese Seite, und es passiert wie geplant.')}</p>''',
);

String stopDeletionSuccessPage(Language language) => page(
  language: language,
  title: language.pick(en: 'Your account stays', de: 'Dein Konto bleibt'),
  body: language.pick(
    en: '''
<p>A device which was signed in to it asked to delete it. If you don’t know that device, sign it out now, in the settings of AuthPass Cloud.</p>''',
    de: '''
<p>Ein Gerät, das bei deinem Konto angemeldet war, wollte es löschen. Wenn du das Gerät nicht kennst, melde es jetzt ab, in den Einstellungen von AuthPass Cloud.</p>''',
  ),
);

/// Explains why the link for keeping the account doesn't work.
String stopDeletionError(EmailTokenState state, Language language) {
  assert(state != EmailTokenState.valid);
  final (title, text) = switch (state) {
    EmailTokenState.used || EmailTokenState.expired => language.pick(
      en: (
        'There is nothing to stop any more',
        'Somebody stopped it, or the account is deleted already. Within 7 days '
            'after that you can sign in and take it back.',
      ),
      de: (
        'Es gibt nichts mehr zu stoppen',
        'Jemand hat es gestoppt, oder das Konto ist schon gelöscht. Innerhalb '
            'von 7 Tagen danach kannst du dich anmelden und es zurückholen.',
      ),
    ),
    EmailTokenState.unknown || EmailTokenState.valid => _unknownLink(language),
  };
  return _errorPage(title, text, language);
}

(String, String) _unknownLink(Language language) => language.pick(
  en: (
    'This link does not work',
    'Please check that you opened the whole link. '
        'If that does not help, write to us in the forum.',
  ),
  de: (
    'Dieser Link funktioniert nicht',
    'Bitte prüfe, ob du den ganzen Link geöffnet hast. '
        'Wenn das nicht hilft, schreib uns im Forum.',
  ),
);

String _errorPage(String title, String text, Language language) => page(
  language: language,
  title: title,
  body:
      '''
<p>$text</p>
<p class="quiet">${language.pick(en: 'It still doesn’t work?', de: 'Es funktioniert immer noch nicht?')} <a href="https://forum.authpass.app/c/user-help/error-reports/11" target="_blank" rel="noopener">${language.pick(en: 'Ask in our forum', de: 'Frag in unserem Forum')}</a>.</p>''',
);

/// Explains why a link for signing in or for deleting doesn't work.
String emailTokenError(
  Env env,
  EmailTokenState state,
  EmailTokenPurpose purpose,
) {
  assert(state != EmailTokenState.valid);
  assert(
    purpose == EmailTokenPurpose.signIn ||
        purpose == EmailTokenPurpose.deleteAccount,
  );
  final askAgain = switch (purpose) {
    EmailTokenPurpose.signIn ||
    EmailTokenPurpose.endDevice ||
    EmailTokenPurpose.stopEmailChange ||
    EmailTokenPurpose.stopDeletion =>
      'go back to AuthPass and ask for a new email',
    EmailTokenPurpose.deleteAccount =>
      '<a href="${AuthPassCloudUrlResolve().userDeleteGet().resolveUri(env.baseUri)}">ask for a new email</a>',
  };
  final (title, text) = switch ((state, purpose)) {
    (EmailTokenState.used, EmailTokenPurpose.deleteAccount) => (
      'This link was used already',
      'If you deleted your account with it, everything is done. '
          'Otherwise $askAgain.',
    ),
    (EmailTokenState.used, _) => (
      'This link was used already',
      'It works only once. If AuthPass did not go on by itself, $askAgain.',
    ),
    (EmailTokenState.expired, _) => (
      'This link has expired',
      'It works for one hour. Please $askAgain.',
    ),
    // Nothing is left of an account, also not the link which deleted it.
    (_, EmailTokenPurpose.deleteAccount) => (
      'This link does not work',
      'If you deleted your account with it, everything is done. '
          'Otherwise check that you opened the whole link, or $askAgain.',
    ),
    (_, _) => (
      'This link does not work',
      'Please check that you opened the whole link. '
          'If that does not help, $askAgain.',
    ),
  };
  return _errorPage(title, text, Language.en);
}

String noEmailAddressError() => genericErrorContent(
  'Please go back and check what you typed.',
  title: 'This is not an email address',
);

String deleteUserByEmailFormInput() => page(
  title: 'Delete your account',
  body: '''
<p>Which address do you sign in to AuthPass Cloud with? We send you an email, so you can confirm it.</p>
<form action="?" method="POST">
<label for="email">Email address</label>
<input type="email" id="email" name="email" autocomplete="email" required>
<button>Send the email</button>
</form>''',
);

String deleteUserEmailVerificationSent() => page(
  title: 'Check your email',
  body: '''
<p>If there is an account for this address, you get an email now. To delete the account, open the link in it. It works for one hour.</p>
<p class="quiet">If none arrives, please check the address and the spam folder. There is also a limit of emails for one day, so it can work again tomorrow.</p>''',
);

String deleteUserEmailConfirmationPage(String token) => page(
  title: 'Delete your account?',
  body:
      '''
<p>This deletes your vaults, your mail addresses and your mail in AuthPass Cloud, and signs out all your devices.</p>
<p>For 7 days you can sign in and take it back. After that, everything is erased.</p>
<p>Copies of a vault on your devices stay.</p>
<form action="?" method="POST">
<input type="hidden" name="token" value="${_escape.convert(token)}">
<button class="danger">Delete the account</button>
</form>
<p class="quiet">You want to keep it? Close this page, and nothing happens.</p>''',
);

/// Everything is erased at [erasedAt], or already if that is null.
String deleteUserSuccessPage(DateTime? erasedAt) => page(
  title: 'Your account is deleted',
  body: erasedAt == null
      ? '''
<p>Nothing is left of it. You can close this page.</p>'''
      : '''
<p>All your devices are signed out. On ${Language.en.day(erasedAt.toUtc())}, its vaults, mail addresses and mail are erased.</p>
<p>You changed your mind? Until then you can sign in and take it back.</p>
<p class="quiet">You can close this page.</p>''',
);

String genericErrorContent(String message, {String? title}) => page(
  title: title ?? 'Something went wrong',
  body: '<p>${_escape.convert(message)}</p>',
);
