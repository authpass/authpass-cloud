import 'package:authpass_cloud_backend/src/env/config.dart';
import 'package:authpass_cloud_backend/src/util/backend_logging.dart';
import 'package:enough_mail/enough_mail.dart' as enough;
import 'package:logging/logging.dart';
import 'package:mailer/mailer.dart' as mailer;
import 'package:mailer/smtp_server.dart' as smtp;
import 'package:meta/meta.dart';

final _logger = Logger('authpass.email_service');

abstract class EmailService {
  Future<void> sendEmailConfirmationToken(String recipient, String url);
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
  Future<void> sendEmailConfirmationToken(String recipient, String url) async {
    await sendEmail(
      recipient: recipient,
      subject: 'Email Confirmation',
      body:
          '''
Hello,

Please confirm your email address by visiting the following URL:
  $url

The link works once, within one hour.

Best Regards,
  Your AuthPass Team.
    ''',
    );
  }

  @override
  Future<void> sendEmailConfirmationForUserDeleteToken(
    String recipient,
    String url,
  ) async {
    await sendEmail(
      recipient: recipient,
      subject: 'Delete Account: Email Confirmation',
      body:
          '''
Hello,

To delete your account please visit the following URL and confirm your email address:
  $url

The link works once, within one hour.

Best Regards,
  Your AuthPass Team.
    ''',
    );
  }

  @protected
  Future<void> sendEmail({
    required String recipient,
    required String subject,
    required String body,
  });
}

class FakeEmailService extends EmailServiceImpl {
  @override
  Future<void> sendEmail({
    String? recipient,
    String? subject,
    String? body,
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
    String? recipient,
    String? subject,
    String? body,
  }) async {
    _logger.fine('Sending outbound email.');
    final message = mailer.Message()
      ..from = mailer.Address(emailConfig.fromAddress, emailConfig.fromName)
      ..recipients.add(recipient)
      ..subject = subject
      ..text = body;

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
