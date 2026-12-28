import 'dart:convert';

import 'package:authpass_cloud_backend/src/util/language.dart';

/// An email with a button, a code or both, as plain text and as HTML. It loads
/// nothing.
class EmailText({
  required final String subject,

  /// Before the button.
  required final List<String> intro,

  /// What the button says, and where it leads. Null without a button.
  final String? button,
  final String? url,

  /// Below the button, before the [code].
  final String? codeIntro,

  /// Digits to type in AuthPass.
  final String? code,

  /// At the end.
  required final List<String> outro,
  final Language language = Language.en,
}) {
  this : assert((button == null) == (url == null));

  String get _hello => language.pick(en: 'Hello,', de: 'Hallo,');
  String get _team =>
      language.pick(en: 'Your AuthPass team', de: 'Dein AuthPass-Team');
  String get _ifButtonFails => language.pick(
    en: 'If the button does nothing, open this address:',
    de: 'Falls der Knopf nichts tut, öffne diese Adresse:',
  );

  /// Leaves slashes as they are, so an address stays readable for programs.
  static const _escape = HtmlEscape(
    HtmlEscapeMode(escapeLtGt: true, escapeQuot: true, escapeApos: true),
  );

  /// In groups, as nobody can read ten digits in a row. AuthPass ignores spaces.
  String? get _codeInGroups => code?.replaceFirstMapped(
    RegExp(r'^(\d{3})(\d{3})(\d*)$'),
    (match) => '${match[1]} ${match[2]} ${match[3]}'.trim(),
  );

  String get text => [
    _hello,
    ...intro,
    ?url,
    ?codeIntro,
    ?_codeInGroups,
    ...outro,
    _team,
    // Some mail programs join the last line with what they add.
    '',
  ].join('\n\n');

  /// The button, and its address for the end of the email.
  (String, String) get _buttonHtml {
    final (button, url) = (this.button, this.url);
    if (button == null || url == null) {
      return ('', '');
    }
    final link = _escape.convert(url);
    return (
      '''
<table role="presentation" cellpadding="0" cellspacing="0" border="0" style="margin:24px 0"><tr><td bgcolor="#4b52ae" style="padding:14px 24px;border-radius:12px"><a href="$link" style="color:#ffffff;font-weight:bold;text-decoration:none">${_escape.convert(button)}</a></td></tr></table>
''',
      '''
<p style="margin:0;font-size:13px">$_ifButtonFails<br><a href="$link" style="word-break:break-all">$link</a></p>
''',
    );
  }

  String get html {
    String paragraph(String text) =>
        '<p style="margin:0 0 16px">${_escape.convert(text)}</p>';
    final (buttonHtml, linkHtml) = _buttonHtml;
    final belowButton = [
      if (codeIntro case final codeIntro?) ...[paragraph(codeIntro)],
      if (_codeInGroups case final code?) ...[
        '<p style="margin:0 0 16px;font-size:30px;font-weight:bold;'
            'letter-spacing:1px">${_escape.convert(code)}</p>',
      ],
      ...outro.map(paragraph),
    ].join('\n');
    return '''
<!DOCTYPE html>
<html lang="${language.name}">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>${_escape.convert(subject)}</title>
</head>
<body style="margin:0;padding:24px;font-family:sans-serif;font-size:16px;line-height:1.5">
<div style="max-width:480px;margin:0 auto">
${paragraph(_hello)}
${intro.map(paragraph).join('\n')}
$buttonHtml$belowButton
${paragraph(_team)}
$linkHtml</div>
</body>
</html>
''';
  }
}
