import 'dart:convert';

/// An email with one button, as plain text and as HTML. It loads nothing.
class EmailText({
  required final String subject,

  /// Before the button.
  required final List<String> intro,
  required final String button,
  required final String url,

  /// Below the button.
  required final List<String> outro,
}) {
  static const _hello = 'Hello,';
  static const _team = 'Your AuthPass team';

  /// Leaves slashes as they are, so an address stays readable for programs.
  static const _escape = HtmlEscape(
    HtmlEscapeMode(escapeLtGt: true, escapeQuot: true, escapeApos: true),
  );

  String get text => [
    _hello,
    ...intro,
    url,
    ...outro,
    _team,
    // Some mail programs join the last line with what they add.
    '',
  ].join('\n\n');

  String get html {
    String paragraph(String text) =>
        '<p style="margin:0 0 16px">${_escape.convert(text)}</p>';
    final link = _escape.convert(url);
    return '''
<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>${_escape.convert(subject)}</title>
</head>
<body style="margin:0;padding:24px;font-family:sans-serif;font-size:16px;line-height:1.5">
<div style="max-width:480px;margin:0 auto">
${paragraph(_hello)}
${intro.map(paragraph).join('\n')}
<table role="presentation" cellpadding="0" cellspacing="0" border="0" style="margin:24px 0"><tr><td bgcolor="#4b52ae" style="padding:14px 24px;border-radius:12px"><a href="$link" style="color:#ffffff;font-weight:bold;text-decoration:none">${_escape.convert(button)}</a></td></tr></table>
${outro.map(paragraph).join('\n')}
${paragraph(_team)}
<p style="margin:0;font-size:13px">If the button does nothing, open this address:<br><a href="$link" style="word-break:break-all">$link</a></p>
</div>
</body>
</html>
''';
  }
}
