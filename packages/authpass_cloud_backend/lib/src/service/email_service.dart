import 'package:authpass_cloud_backend/src/env/config.dart';
import 'package:authpass_cloud_backend/src/service/email_text.dart';
import 'package:authpass_cloud_backend/src/util/backend_logging.dart';
import 'package:authpass_cloud_backend/src/util/language.dart';
import 'package:enough_mail/enough_mail.dart' as enough;
import 'package:logging/logging.dart';
import 'package:mailer/mailer.dart' as mailer;
import 'package:mailer/smtp_server.dart' as smtp;
import 'package:meta/meta.dart';

final _logger = Logger('authpass.email_service');

abstract class EmailService {
  /// Asks whether [device] may sign in. With [isNew], there is no account for
  /// the [recipient] yet.
  Future<void> sendEmailConfirmationToken(
    String recipient,
    String url, {
    required String device,
    required bool isNew,
  });

  /// The [code] for signing in, and the link at [url] which has it, too.
  Future<void> sendSignInCode(
    String recipient,
    String url, {
    required String code,
    required String device,
    required bool isNew,
    required Language language,
  });

  /// Tells that [device] is signed in now. The page at [url] ends that.
  Future<void> sendNewDevice(
    String recipient,
    String url, {
    required String device,
    required Language language,
  });
  Future<void> sendEmailConfirmationForUserDeleteToken(
    String recipient,
    String url,
  );
  Future<void> forwardMimeMessage(
    String mimeMessageContent,
    String recipientEmail,
  );
}

abstract class EmailServiceImpl extends EmailService {
  @override
  Future<void> sendEmailConfirmationToken(
    String recipient,
    String url, {
    required String device,
    required bool isNew,
  }) async {
    await sendEmail(
      recipient: recipient,
      email: EmailText(
        subject: 'Sign in to AuthPass Cloud',
        intro: [
          isNew
              ? '$device asked to create an AuthPass Cloud account for this '
                    'address.'
              : '$device asked to sign in to your AuthPass Cloud account.',
          'Was this you? Open this page, and confirm it there:',
        ],
        button: 'Open the page',
        url: url,
        outro: [
          'The link works once, within one hour.',
          'Not you? Ignore this email, and nobody gets in.',
        ],
      ),
    );
  }

  @override
  Future<void> sendSignInCode(
    String recipient,
    String url, {
    required String code,
    required String device,
    required bool isNew,
    required Language language,
  }) async {
    await sendEmail(
      recipient: recipient,
      email: EmailText(
        language: language,
        subject: language.pick(
          en: 'Sign in to AuthPass Cloud',
          de: 'Bei AuthPass Cloud anmelden',
        ),
        intro: [
          if (isNew) ...[
            language.pick(
              en:
                  '$device asked to create an AuthPass Cloud account for this '
                  'address.',
              de:
                  '$device möchte für diese Adresse ein Konto bei AuthPass '
                  'Cloud anlegen.',
            ),
          ] else ...[
            language.pick(
              en: '$device asked to sign in to your AuthPass Cloud account.',
              de:
                  '$device möchte sich bei deinem AuthPass-Cloud-Konto '
                  'anmelden.',
            ),
          ],
          language.pick(
            en: 'You read this on that device?',
            de: 'Du liest das auf demselben Gerät?',
          ),
        ],
        button: language.pick(en: 'Sign in here', de: 'Hier anmelden'),
        url: url,
        codeIntro: language.pick(
          en: 'You read it somewhere else? Type this code on the other device:',
          de:
              'Du liest es woanders? Dann gib diesen Code auf dem anderen '
              'Gerät ein:',
        ),
        code: code,
        outro: language.pick(
          en: [
            'Link and code work once, for 10 minutes. Never tell the code to '
                'anybody. Nobody from AuthPass will ask you for it.',
            'Not you? Ignore this email, and nobody gets in.',
          ],
          de: [
            'Link und Code funktionieren nur einmal, 10 Minuten lang. Gib '
                'den Code nie weiter. Niemand von AuthPass fragt dich danach.',
            'Das warst nicht du? Dann ignoriere diese E-Mail, und niemand '
                'kommt hinein.',
          ],
        ),
      ),
    );
  }

  @override
  Future<void> sendNewDevice(
    String recipient,
    String url, {
    required String device,
    required Language language,
  }) async {
    await sendEmail(
      recipient: recipient,
      email: EmailText(
        language: language,
        subject: language.pick(
          en: 'New device in your AuthPass Cloud account',
          de: 'Neues Gerät in deinem AuthPass-Cloud-Konto',
        ),
        intro: language.pick(
          en: [
            '$device is signed in to your AuthPass Cloud account now.',
            'Was this you? Then there is nothing to do.',
            'Not you? Sign it out on this page:',
          ],
          de: [
            '$device ist jetzt bei deinem AuthPass-Cloud-Konto angemeldet.',
            'Das warst du? Dann ist nichts zu tun.',
            'Das warst nicht du? Dann melde das Gerät auf dieser Seite ab:',
          ],
        ),
        button: language.pick(en: 'Open the page', de: 'Seite öffnen'),
        url: url,
        outro: language.pick(
          en: [
            'The link works once, within three days.',
            'If it was not you, somebody may be able to read your email. So '
                'also change the password of your mailbox.',
          ],
          de: [
            'Der Link funktioniert nur einmal, drei Tage lang.',
            'Wenn du es nicht warst, kann vielleicht jemand deine E-Mails '
                'lesen. Ändere dann auch das Passwort deines Postfachs.',
          ],
        ),
      ),
    );
  }

  @override
  Future<void> sendEmailConfirmationForUserDeleteToken(
    String recipient,
    String url,
  ) async {
    await sendEmail(
      recipient: recipient,
      email: EmailText(
        subject: 'Delete your AuthPass Cloud account',
        intro: [
          'Somebody asked on our website to delete your AuthPass Cloud '
              'account.',
          'Was this you? Open this page, and confirm it there:',
        ],
        button: 'Open the page',
        url: url,
        outro: [
          'The link works once, within one hour.',
          'Not you? Ignore this email, and your account stays.',
        ],
      ),
    );
  }

  @protected
  Future<void> sendEmail({required String recipient, required EmailText email});
}

class FakeEmailService extends EmailServiceImpl {
  @override
  Future<void> sendEmail({
    required String recipient,
    required EmailText email,
  }) async {
    _logger.info('Simulated outbound email.');
  }

  @override
  Future<void> forwardMimeMessage(
    String? mimeMessageContent,
    String recipientEmail,
  ) {
    throw UnimplementedError();
  }
}

class MailerEmailService({
  required final EmailConfig emailConfig,
  final Future<mailer.SendReport> Function(
        mailer.Message,
        smtp.SmtpServer, {
        Duration? timeout,
      })
      send =
      mailer.send,
}) extends EmailServiceImpl {
  final EmailSmtpConfig smtpConfig = ArgumentError.checkNotNull(
    emailConfig.smtp,
  );

  @override
  Future<void> sendEmail({
    required String recipient,
    required EmailText email,
  }) async {
    _logger.fine('Sending outbound email.');
    final message = mailer.Message()
      ..from = mailer.Address(emailConfig.fromAddress, emailConfig.fromName)
      ..recipients.add(recipient)
      ..subject = email.subject
      ..text = email.text
      ..html = email.html;

    final smtpServer = smtp.SmtpServer(
      smtpConfig.host,
      ssl: smtpConfig.ssl,
      port: smtpConfig.port,
      username: smtpConfig.username,
      password: smtpConfig.password,
      allowInsecure: smtpConfig.allowInsecure,
      ignoreBadCertificate: smtpConfig.ignoreBadCertificate,
    );
    try {
      await send(message, smtpServer, timeout: const Duration(seconds: 5));
      _logger.fine('Outbound email sent.');
    } catch (e) {
      _logger.severe('Outbound email failed (${e.runtimeType}).');
      rethrow;
    }
  }

  @override
  Future<void> forwardMimeMessage(
    String mimeMessageContent,
    String recipientEmail,
  ) {
    return withoutLibraryPrints(
      () => _forward(mimeMessageContent, recipientEmail),
    );
  }

  Future<void> _forward(
    String mimeMessageContent,
    String recipientEmail,
  ) async {
    final originalMessage = enough.MimeMessage.parseFromText(
      mimeMessageContent,
    );
    final newMessage = enough.MessageBuilder.prepareForwardMessage(
      originalMessage,
      from: originalMessage.to?.first,
    );
    newMessage.to = [enough.MailAddress(null, recipientEmail)];
    final message = newMessage.buildMimeMessage();

    final client = enough.SmtpClient(smtpConfig.host);
    // TODO: What happens on connection errors?
    await client.connectToServer(
      smtpConfig.host,
      smtpConfig.port,
      isSecure: smtpConfig.ssl,
    );
    await client.ehlo().expectOkStatus('ehlo');
    final username = smtpConfig.username;
    if (username != null) {
      await client
          .authenticate(username, smtpConfig.password ?? '')
          .expectOkStatus('login');
    }
    await client
        .sendMessage(message, use8BitEncoding: true)
        .expectOkStatus('send');
    await client.quit().expectOkStatus('quit');

    await client.disconnect();
  }
}

extension on Future<enough.SmtpResponse> {
  Future<enough.SmtpResponse> expectOkStatus(String message) async {
    final response = await this;
    if (!response.isOkStatus) {
      throw StateError('Error during SMTP command: $message');
    }
    return response;
  }
}
