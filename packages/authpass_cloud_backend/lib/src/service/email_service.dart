import 'package:authpass_cloud_backend/src/env/config.dart';
import 'package:authpass_cloud_backend/src/service/email_text.dart';
import 'package:authpass_cloud_backend/src/util/backend_logging.dart';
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
  });

  /// Tells that [device] is signed in now. The page at [url] ends that.
  Future<void> sendNewDevice(
    String recipient,
    String url, {
    required String device,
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
          'You read this on that device?',
        ],
        button: 'Sign in here',
        url: url,
        codeIntro:
            'You read it somewhere else? Type this code on the other device:',
        code: code,
        outro: [
          'Link and code work once, for 10 minutes. Never tell the code to '
              'anybody. Nobody from AuthPass will ask you for it.',
          'Not you? Ignore this email, and nobody gets in.',
        ],
      ),
    );
  }

  @override
  Future<void> sendNewDevice(
    String recipient,
    String url, {
    required String device,
  }) async {
    await sendEmail(
      recipient: recipient,
      email: EmailText(
        subject: 'New device in your AuthPass Cloud account',
        intro: [
          '$device is signed in to your AuthPass Cloud account now.',
          'Was this you? Then there is nothing to do.',
          'Not you? Sign it out on this page:',
        ],
        button: 'Open the page',
        url: url,
        outro: [
          'The link works once, within three days.',
          'If it was not you, somebody may be able to read your email. So also '
              'change the password of your mailbox.',
        ],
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
