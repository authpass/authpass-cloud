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

  /// The [code] with which the [recipient] becomes the address of an account.
  Future<void> sendNewAddressCode(
    String recipient, {
    required String code,
    required String device,
    required Language language,
  });

  /// The [code] with which the account of the [recipient] gets another address.
  Future<void> sendChangeAddressCode(
    String recipient, {
    required String code,
    required String device,
    required Language language,
  });

  /// Tells that the account gets [newAddress] on the day of [changesAt]. The
  /// page at [url] stops that.
  Future<void> sendEmailChangeWaits(
    String recipient,
    String url, {
    required String newAddress,
    required DateTime changesAt,
    required String device,
    required Language language,
  });

  /// The [code] with which the account of the [recipient] is deleted.
  Future<void> sendDeleteAccountCode(
    String recipient, {
    required String code,
    required String device,
    required Language language,
  });

  /// Tells that the account is deleted on the day of [closesAt]. The page at
  /// [url] stops that.
  Future<void> sendDeletionWaits(
    String recipient,
    String url, {
    required DateTime closesAt,
    required String device,
    required Language language,
  });

  /// Tells that the account closed after nobody stopped it.
  Future<void> sendAccountClosed(
    String recipient, {
    required DateTime erasesAt,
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

  static String _typeThere(Language language) => language.pick(
    en: 'Was this you? Type this code there:',
    de: 'Warst du das? Dann gib dort diesen Code ein:',
  );

  static String _onlyOnce(Language language) => language.pick(
    en:
        'It works once, for 10 minutes. Never tell it to anybody. Nobody from '
        'AuthPass will ask you for it.',
    de:
        'Er funktioniert nur einmal, 10 Minuten lang. Gib ihn nie weiter. '
        'Niemand von AuthPass fragt dich danach.',
  );

  @override
  Future<void> sendNewAddressCode(
    String recipient, {
    required String code,
    required String device,
    required Language language,
  }) async {
    await sendEmail(
      recipient: recipient,
      email: EmailText(
        language: language,
        subject: language.pick(
          en: 'A new address for an AuthPass Cloud account',
          de: 'Eine neue Adresse für ein AuthPass-Cloud-Konto',
        ),
        intro: [
          language.pick(
            en:
                '$device asked to use this address for an AuthPass Cloud '
                'account.',
            de:
                '$device möchte diese Adresse für ein AuthPass-Cloud-Konto '
                'verwenden.',
          ),
        ],
        codeIntro: _typeThere(language),
        code: code,
        outro: [
          _onlyOnce(language),
          language.pick(
            en: 'Not you? Ignore this email, and nothing happens.',
            de:
                'Das warst nicht du? Dann ignoriere diese E-Mail, und nichts '
                'passiert.',
          ),
        ],
      ),
    );
  }

  @override
  Future<void> sendChangeAddressCode(
    String recipient, {
    required String code,
    required String device,
    required Language language,
  }) async {
    await sendEmail(
      recipient: recipient,
      email: EmailText(
        language: language,
        subject: language.pick(
          en: 'Change the address of your AuthPass Cloud account',
          de: 'Adresse deines AuthPass-Cloud-Kontos ändern',
        ),
        intro: [
          language.pick(
            en:
                '$device asked to change the address of your AuthPass Cloud '
                'account.',
            de:
                '$device möchte die Adresse deines AuthPass-Cloud-Kontos '
                'ändern.',
          ),
        ],
        codeIntro: _typeThere(language),
        code: code,
        outro: [_onlyOnce(language), _signThatDeviceOut(language)],
      ),
    );
  }

  @override
  Future<void> sendEmailChangeWaits(
    String recipient,
    String url, {
    required String newAddress,
    required DateTime changesAt,
    required String device,
    required Language language,
  }) async {
    final day = language.day(changesAt.toUtc());
    await sendEmail(
      recipient: recipient,
      email: EmailText(
        language: language,
        subject: language.pick(
          en: 'The address of your AuthPass Cloud account will change',
          de: 'Die Adresse deines AuthPass-Cloud-Kontos wird geändert',
        ),
        intro: language.pick(
          en: [
            '$device asked to change the address of your account to '
                '$newAddress. It did not confirm that with a code from this '
                'mailbox. So it only happens on $day.',
            'That was you? Then there is nothing to do.',
            'That wasn’t you? Stop it here. Then sign out that device in '
                'AuthPass, in the settings of AuthPass Cloud.',
          ],
          de: [
            '$device möchte die Adresse deines Kontos auf $newAddress ändern. '
                'Das wurde nicht mit einem Code aus diesem Postfach bestätigt. '
                'Darum passiert es erst am $day.',
            'Das warst du? Dann ist nichts zu tun.',
            'Das warst nicht du? Dann stoppe es hier. Melde danach das Gerät '
                'in AuthPass ab, in den Einstellungen von AuthPass Cloud.',
          ],
        ),
        button: language.pick(en: 'Stop it', de: 'Stoppen'),
        url: url,
        outro: [
          language.pick(
            en: 'The button opens a page of AuthPass Cloud, which asks again.',
            de:
                'Der Knopf öffnet eine Seite von AuthPass Cloud, die noch '
                'einmal fragt.',
          ),
        ],
      ),
    );
  }

  @override
  Future<void> sendDeleteAccountCode(
    String recipient, {
    required String code,
    required String device,
    required Language language,
  }) async {
    await sendEmail(
      recipient: recipient,
      email: EmailText(
        language: language,
        subject: language.pick(
          en: 'Delete your AuthPass Cloud account',
          de: 'Dein AuthPass-Cloud-Konto löschen',
        ),
        intro: [
          language.pick(
            en:
                '$device asked to delete your AuthPass Cloud account, with its '
                'vaults, its mail addresses and their mail.',
            de:
                '$device möchte dein AuthPass-Cloud-Konto löschen, mit seinen '
                'Tresoren, seinen Mailadressen und deren E-Mails.',
          ),
        ],
        codeIntro: _typeThere(language),
        code: code,
        outro: [_onlyOnce(language), _signThatDeviceOut(language)],
      ),
    );
  }

  static String _signThatDeviceOut(Language language) => language.pick(
    en:
        'Not you? Then keep the code to yourself. That device is signed in to '
        'your account. Sign it out in AuthPass, in the settings of AuthPass '
        'Cloud.',
    de:
        'Das warst nicht du? Dann behalte den Code für dich. Das Gerät ist bei '
        'deinem Konto angemeldet. Melde es in AuthPass ab, in den '
        'Einstellungen von AuthPass Cloud.',
  );

  @override
  Future<void> sendDeletionWaits(
    String recipient,
    String url, {
    required DateTime closesAt,
    required String device,
    required Language language,
  }) async {
    final day = language.day(closesAt.toUtc());
    await sendEmail(
      recipient: recipient,
      email: EmailText(
        language: language,
        subject: language.pick(
          en: 'Your AuthPass Cloud account will be deleted',
          de: 'Dein AuthPass-Cloud-Konto wird gelöscht',
        ),
        intro: language.pick(
          en: [
            '$device asked to delete your account, with its vaults, its mail '
                'addresses and their mail. It did not confirm that with a code '
                'from this mailbox. So it only happens on $day.',
            'That was you? Then there is nothing to do.',
            'That wasn’t you? Stop it here. Then sign out that device in '
                'AuthPass, in the settings of AuthPass Cloud.',
          ],
          de: [
            '$device möchte dein Konto löschen, mit seinen Tresoren, seinen '
                'Mailadressen und deren E-Mails. Das wurde nicht mit einem '
                'Code aus diesem Postfach bestätigt. Darum passiert es erst am '
                '$day.',
            'Das warst du? Dann ist nichts zu tun.',
            'Das warst nicht du? Dann stoppe es hier. Melde danach das Gerät '
                'in AuthPass ab, in den Einstellungen von AuthPass Cloud.',
          ],
        ),
        button: language.pick(en: 'Keep the account', de: 'Konto behalten'),
        url: url,
        outro: [
          language.pick(
            en:
                'The button opens a page of AuthPass Cloud, which asks again. '
                'After the account is deleted, you can still sign in for 7 '
                'days and take it back.',
            de:
                'Der Knopf öffnet eine Seite von AuthPass Cloud, die noch '
                'einmal fragt. Auch nach dem Löschen kannst du dich noch 7 '
                'Tage lang anmelden und das Konto zurückholen.',
          ),
        ],
      ),
    );
  }

  @override
  Future<void> sendAccountClosed(
    String recipient, {
    required DateTime erasesAt,
    required Language language,
  }) async {
    final day = language.day(erasesAt.toUtc());
    await sendEmail(
      recipient: recipient,
      email: EmailText(
        language: language,
        subject: language.pick(
          en: 'Your AuthPass Cloud account is deleted',
          de: 'Dein AuthPass-Cloud-Konto ist gelöscht',
        ),
        intro: language.pick(
          en: [
            'We wrote to you 3 days ago that somebody asked for that. Nobody '
                'stopped it, so all devices are signed out now.',
            'On $day, the vaults, the mail addresses and their mail are erased. '
                'You want to keep them? Sign in to AuthPass Cloud in AuthPass '
                'before that day, and take the account back.',
          ],
          de: [
            'Vor 3 Tagen haben wir dir geschrieben, dass jemand das möchte. '
                'Niemand hat es gestoppt, darum sind jetzt alle Geräte '
                'abgemeldet.',
            'Am $day werden die Tresore, die Mailadressen und deren E-Mails '
                'endgültig gelöscht. Du willst sie behalten? Dann melde dich '
                'vor diesem Tag in AuthPass bei AuthPass Cloud an, und hole das '
                'Konto zurück.',
          ],
        ),
        outro: const [],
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
