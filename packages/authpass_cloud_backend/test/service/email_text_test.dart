import 'package:authpass_cloud_backend/src/service/email_text.dart';
import 'package:authpass_cloud_backend/src/util/device_name.dart';
import 'package:test/test.dart';

void main() {
  final email = EmailText(
    subject: 'Subject',
    intro: ['One & two', 'That was <you>?'],
    button: 'Open the page',
    url: 'https://cloud.example.com/page?token=a&other=b',
    outro: ['The end.'],
  );

  test('the plain text has the address in a line of its own', () {
    expect(email.text.split('\n'), contains(email.url));
    expect(email.text, startsWith('Hello,\n\nOne & two\n\nThat was <you>?'));
  });

  test('the HTML escapes everything and loads nothing', () {
    expect(email.html, contains('One &amp; two'));
    expect(email.html, contains('That was &lt;you&gt;?'));
    expect(
      email.html,
      contains('href="https://cloud.example.com/page?token=a&amp;other=b"'),
    );
    expect(email.html, isNot(contains(RegExp('<script|<link|<img|src='))));
  });

  test('a code comes in groups', () {
    for (final (code, groups) in [
      ('482913', '482 913'),
      ('4829130571', '482 913 0571'),
    ]) {
      final email = EmailText(
        subject: 'Subject',
        intro: [],
        button: 'Open the page',
        url: 'https://cloud.example.com',
        codeIntro: 'Type this:',
        code: code,
        outro: [],
      );
      expect(email.text, contains('\n\nType this:\n\n$groups\n\n'));
      expect(email.html, contains('>$groups</p>'));
    }
  });

  test('a device has a name from a fixed list', () {
    for (final (userAgent, name) in [
      ('AuthPass/1.10.0+1 (android) [design.codeux.authpass]', 'An Android'),
      ('AuthPass/1.10.0+1 (ios) [design.codeux.authpass]', 'An iPhone or iPad'),
      ('AuthPass/1.10.0+1 (macos) [design.codeux.authpass]', 'A Mac'),
      ('AuthPass/1.10.0+1 (windows) [design.codeux.authpass]', 'A Windows'),
      ('AuthPass/1.10.0+1 (linux) [design.codeux.authpass]', 'A Linux'),
      ('AuthPass/1.10.0+1 (web) [design.codeux.authpass]', 'A web browser'),
      ('Mozilla/5.0 (X11; Linux x86_64)', 'A web browser'),
      ('unknown', 'A device'),
      ('', 'A device'),
    ]) {
      expect(deviceName(userAgent), startsWith(name));
    }
  });
}
