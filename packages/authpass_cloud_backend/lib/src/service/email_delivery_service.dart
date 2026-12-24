import 'package:authpass_cloud_backend/src/dao/database_access.dart';
import 'package:authpass_cloud_backend/src/util/backend_logging.dart';
import 'package:enough_mail/enough_mail.dart';
import 'package:logging/logging.dart';
import 'package:smtpd/smtpd.dart';

final _logger = Logger('authpass.email_delivery_service');

class EmailDeliveryService {
  Future<MailSystemStatusCodes> deliverEmail(
    DatabaseTransaction db,
    String body,
  ) async {
    final firstLineIdx = body.indexOf('\n');
    final fromLine = body.substring(0, firstLineIdx);
    final rawMessage = body
        .substring(firstLineIdx + 1)
        .replaceAll('\n', '\r\n');

    if (!fromLine.startsWith('From ')) {
      _logger.shout('Invalid format. expected From header as first line.');
      return MailSystemStatusCodes.errorNetworkMisc.withMessage(
        'Missing From header.',
      );
    }
    final sender = fromLine.split(' ')[1];
    return await withoutLibraryPrints(
      () => _deliverEmailTo(db, sender, null, rawMessage),
    );
  }

  Future<MailSystemStatusCodes> deliverEmailTo(
    DatabaseTransaction db, {
    required String? sender,
    required String recipient,
    required String content,
  }) async {
    return await withoutLibraryPrints(
      () => _deliverEmailTo(db, sender, recipient, content),
    );
  }

  Future<bool> verifyAddressValid(
    DatabaseTransaction db,
    String recipient,
  ) async {
    final mailbox = await db.tables.email.findMailbox(db, address: recipient);
    return mailbox != null;
  }

  Future<MailSystemStatusCodes> _deliverEmailTo(
    DatabaseTransaction db,
    String? sender,
    String? recipient,
    String content,
  ) async {
    final message = MimeMessage.parseFromText(content);
    recipient ??= message.decodeHeaderValue('delivered-to');
    final mailbox = await db.tables.email.findMailbox(db, address: recipient);
    if (mailbox == null) {
      _logger.warning('Email rejected. Unknown destination.');
      return MailSystemStatusCodes.failureBadDestinationAddress;
    }
    if (mailbox.disabledAt != null) {
      _logger.warning('Email rejected. Mailbox disabled.');
      return MailSystemStatusCodes.failureBadDestinationAddress;
    }
    final subject = message.decodeHeaderValue('subject');
    final mimeData = message.mimeData;
    late String messageData;
    if (mimeData is TextMimeData) {
      messageData = mimeData.text;
    } else {
      throw StateError(
        'We only support TextMimeData. But was: ${mimeData.runtimeType}',
      );
    }
    await db.tables.email.insertMessage(
      db,
      mailbox: mailbox,
      sender: sender,
      subject: subject ?? '',
      message: messageData,
    );

    _logger.info('Inbound email stored.');
    return MailSystemStatusCodes.success;
  }
}
