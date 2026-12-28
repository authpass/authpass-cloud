import 'dart:convert';

import 'package:authpass_cloud_backend/src/dao/tables/user_tables.dart';
import 'package:authpass_cloud_backend/src/env/env.dart';
import 'package:authpass_cloud_shared/authpass_cloud_shared.dart';

String pageScaffold(
  Env env, {
  String Function()? script,
  required String Function() body,
}) {
  // language=html
  return '''<!DOCTYPE html>
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>AuthPass Cloud</title>
<link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bulma@0.9.3/css/bulma.min.css">
<!-- Google tag (gtag.js) -->
<script async src="https://www.googletagmanager.com/gtag/js?id=G-DXFKFQSWDG"></script>
<script>
  window.dataLayer = window.dataLayer || [];
  function gtag(){dataLayer.push(arguments);}
  gtag('js', new Date());

  gtag('config', 'G-DXFKFQSWDG');
</script>
<script src="https://www.google.com/recaptcha/api.js" async defer></script>
${script?.call() ?? ''}
<style>
body {
background-color: white;
}
input[type=email] {
padding: 8px;
    border-radius: 4px;
    border: 1px solid black;
    box-shadow: 1px 1px 4px rgba(0,0,0,0.5);
    display: block;
    width: 100%;
}
input[type=submit] {
    padding: 8px;
    margin-top: 16px;
    box-shadow: 1px 1px 4px rgba(0,0,0,0.5);
}
</style>
</head>
<body>
<div class="modal is-active">
  <div class="modal-background"></div>
  <div class="modal-content">
  <div class="box content">
    ${body()}
  </div>
  </div>
</div>
</body>
  ''';
}

String emailConfirmationPage(Env env, String? token) {
  return pageScaffold(
    env,
    script: () => '''
<script>
function onReturnCallback() {
  document.forms[0].submit();
}
</script>
''',
    body: () =>
        '''
    <form action="?" method="POST">
      <input type="hidden" name="token" value="$token" />
      <h2>Confirm your email address</h2>
      <p>Click the checkbox to confirm your email address.</p>
      <div class="g-recaptcha" data-sitekey="${env.config.secrets.recaptchaSiteKey}" data-callback="onReturnCallback"></div>
    </form>
  ''',
  );
}

String emailConfirmationSuccess(Env env) {
  return pageScaffold(
    env,
    body: () => ''' 
<p>Successfully confirmed your email address. Please go back to AuthPass app. 
You are now successfully authenticated.</p>
''',
  );
}

/// Explains why a link in an email doesn't work.
String emailTokenError(
  Env env,
  EmailTokenState state,
  EmailTokenPurpose purpose,
) {
  assert(state != EmailTokenState.valid);
  final askAgain = switch (purpose) {
    EmailTokenPurpose.signIn => 'go back to AuthPass and ask for a new email',
    EmailTokenPurpose.deleteAccount =>
      '<a href="${AuthPassCloudUrlResolve().userDeleteGet().resolveUri(env.baseUri)}">ask for a new email</a>',
  };
  final (title, text) = switch ((state, purpose)) {
    (EmailTokenState.used, _) => (
      'This link was used already',
      'It works only once. If AuthPass did not go on by itself, $askAgain.',
    ),
    (EmailTokenState.expired, _) => (
      'This link has run out',
      'It works for one hour. Please $askAgain.',
    ),
    // Nothing is left of an account, also not the link which deleted it.
    (_, EmailTokenPurpose.deleteAccount) => (
      'This link does not work',
      'If you deleted your account with it, everything is done. '
          'Otherwise check that you opened the whole link, or $askAgain.',
    ),
    (_, EmailTokenPurpose.signIn) => (
      'This link does not work',
      'Please check that you opened the whole link. '
          'If that does not help, $askAgain.',
    ),
  };
  return pageScaffold(
    env,
    body: () =>
        '''
<h2>$title</h2>
<p>$text</p>
<p>
  If the problem persists <a href="https://forum.authpass.app/c/user-help/error-reports/11" target="_blank">please contact support</a>.
</p>
''',
  );
}

String captchaError(Env env) => genericErrorContent(
  env,
  'Please go back and click the checkbox again.',
  title: 'The checkbox was not confirmed',
);

String noEmailAddressError(Env env) => genericErrorContent(
  env,
  'Please go back and check what you typed.',
  title: 'This is not an email address',
);

String deleteUserByEmailFormInput(Env env) {
  return pageScaffold(
    env,
    body: () => '''
  <h1>AuthPass Cloud: Delete user data</h1> 
<p>
To delete your user account please enter your email address.
</p>
<p>Afterwards you will receive an email to confirm your deletion process.</p>
<form action="?" method="POST">
<input type="email" name="email" placeholder="your.email@address.com" />
<input type="submit" value="Delete account" />
</form>
''',
  );
}

String deleteUserEmailVerificationSent(Env env) {
  return pageScaffold(
    env,
    body: () => '''
<p>
  If there is an account for this address, you get an email now. To delete the account, click the link in the email. It works for one hour.
</p>
<p>
  If none arrives, please check the address and the spam folder. There is also a limit of emails for one day, so it can work again tomorrow.
</p>
''',
  );
}

String deleteUserEmailConfirmationPage(Env env, String? token) {
  return pageScaffold(
    env,
    script: () => '''
<script>
function onReturnCallback() {
  document.forms[0].submit();
}
</script>
''',
    body: () =>
        '''
    <form action="?" method="POST">
      <input type="hidden" name="token" value="$token" />
      <h2>Delete your account</h2>
      <p>Click the checkbox to confirm deleting your account. <strong>This can't be undone.</strong></p>
      <div class="g-recaptcha" data-sitekey="${env.config.secrets.recaptchaSiteKey}" data-callback="onReturnCallback"></div>
    </form>
  ''',
  );
}

String deleteUserSuccessPage(Env env) {
  return pageScaffold(
    env,
    body: () => '''
<strong>Successfully deleted user data.</strong>
  ''',
  );
}

const _htmlEscape = HtmlEscape(HtmlEscapeMode.element);

String genericErrorContent(Env env, String message, {String? title}) {
  return pageScaffold(
    env,
    body: () =>
        '''
          <h2>${title ?? 'Error while processing request'}</h2>
          <p>${_htmlEscape.convert(message)}</p>''',
  );
}
