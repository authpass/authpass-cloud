import 'package:authpass_cloud_backend/src/dao/db_update_util.dart';
import 'package:authpass_cloud_backend/src/dao/tables/user_tables.dart';
import 'package:authpass_cloud_backend/src/service/crypto_service.dart';
import 'package:authpass_cloud_shared/authpass_cloud_shared.dart';
import 'package:clock/clock.dart';
import 'package:logging/logging.dart';
import 'package:openapi_base/openapi_base.dart';
import 'package:postgres_utils/postgres_utils.dart';

final _logger = Logger('authpass.email_tables');

class EmailTable({required final CryptoService cryptoService})
    extends TableBase
    with TableConstants {
  static const _tableEmailMailbox = 'email_mailbox';
  static const _tableEmailMessage = 'email_message';
  static const columnUserId = UserTable.columnUserId;
  static const _columnLabel = 'label';
  static const subjectMaxLength = 200;

  /// client provided uuid so the client can match the mailbox with a
  /// password entry.
  static const _columnClientEntryUuid = 'client_entry_uuid';
  static const _columnAddress = 'address';
  static const _columnMailboxId = 'mailbox_id';
  static const _columnSubject = 'subject';

  /// message body (header + body) of the email.
  static const _columnMessage = 'message';
  static const _columnSize = 'size';
  static const _columnSender = 'sender';
  static const _columnReadAt = 'read_at';
  static const _columnDeletedAt = 'deleted_at';
  static const _columnDisabledAt = 'disabled_at';
  static const _columnHiddenAt = 'hidden_at';

  @override
  List<String> get tables => [_tableEmailMailbox, _tableEmailMessage];

  Future<void> createTables(DatabaseTransactionBase db) async {
    await db.execute('''
    CREATE TABLE $_tableEmailMailbox (
      $specColumnIdPrimaryKey,
      $_columnAddress varchar not null unique,
      $_columnLabel varchar not null,
      $_columnClientEntryUuid varchar not null,
      $columnUserId uuid not null 
        REFERENCES ${UserTable.tableUser} ($columnId),
      $specColumnCreatedAt
    );
    CREATE INDEX mailbox_address ON $_tableEmailMailbox ($_columnAddress);
    
    CREATE TABLE $_tableEmailMessage (
      $specColumnIdPrimaryKey,
      $_columnMailboxId uuid not null
        REFERENCES $_tableEmailMailbox ($columnId),
      $_columnMessage TEXT not null,
      $_columnSize INTEGER not null,
      $_columnSender VARCHAR not null,
      $_columnSubject VARCHAR($subjectMaxLength) not null,
      $_columnReadAt $typeTimestamp,
      $specColumnCreatedAt
    );
    ''');
  }

  Future<void> migrate4(DatabaseTransactionBase db) async {
    await db.execute('''
    ALTER TABLE $_tableEmailMessage ADD COLUMN $_columnDeletedAt $typeTimestamp
    ''');
  }

  Future<void> migrate5(DatabaseTransactionBase db) async {
    await db.execute('''
    ALTER TABLE $_tableEmailMailbox ADD COLUMN $_columnDeletedAt $typeTimestamp;
    ALTER TABLE $_tableEmailMailbox ADD COLUMN $_columnDisabledAt $typeTimestamp;
    ALTER TABLE $_tableEmailMailbox ADD COLUMN $_columnHiddenAt $typeTimestamp;
    ''');
  }

  Future<void> insertMailbox(
    DatabaseTransactionBase db, {
    required UserEntity userEntity,
    required String label,
    required String address,
    required String clientEntryUuid,
  }) async {
    if (!address.contains('@')) {
      throw ArgumentError('Address must be a full email address.');
    }

    final id = cryptoService.createSecureUuid();

    await db.executeInsert(_tableEmailMailbox, {
      columnId: id,
      columnUserId: userEntity.id,
      _columnAddress: address,
      _columnLabel: label,
      _columnClientEntryUuid: clientEntryUuid,
    });
  }

  Future<void> updateMailbox(
    DatabaseTransactionBase db,
    String mailboxId, {
    NewValue<String>? label,
    NewValue<String?>? clientEntryUuid,
    NewValue<DateTime?>? deletedAt,
    NewValue<DateTime?>? disabledAt,
    NewValue<DateTime?>? hiddenAt,
  }) async {
    await db.executeUpdate(
      _tableEmailMailbox,
      set: {
        if (label case (:final value)) _columnLabel: value,
        if (clientEntryUuid case (:final value)) _columnClientEntryUuid: value,
        if (deletedAt case (:final value)) _columnDeletedAt: value,
        if (disabledAt case (:final value)) _columnDisabledAt: value,
        if (hiddenAt case (:final value)) _columnHiddenAt: value,
      },
      where: {'id': mailboxId},
    );
  }

  Future<MailboxEntity?> findMailbox(
    DatabaseTransactionBase db, {
    String? address,
    String? mailboxId,
  }) async {
    assert(address != null || mailboxId != null);
    final where = SimpleWhere({
      _columnAddress: address,
      columnId: mailboxId,
    }, filterNullValues: true);
    return await db
        .query(
          '''SELECT $columnId, $_columnAddress, $columnUserId, $_columnDisabledAt 
            FROM $_tableEmailMailbox
            WHERE $_columnDeletedAt IS NULL AND ${where.sql()}''',
          values: where.conditions,
        )
        .singleOrNull(
          (row) => MailboxEntity(
            id: row[0] as String,
            address: row[1] as String,
            user: UserEntity(id: row[2] as String),
            deletedAt: null,
            disabledAt: row[3] as DateTime?,
          ),
        );
  }

  Future<List<Mailbox>> findMailboxAll(
    DatabaseTransactionBase db,
    UserEntity user,
  ) async {
    final result = await db.query(
      '''
        SELECT $columnId, $_columnAddress, $columnCreatedAt, 
                $_columnLabel, $_columnClientEntryUuid,
                $_columnDisabledAt
        FROM $_tableEmailMailbox 
        WHERE $columnUserId = @userId AND $_columnDeletedAt IS NULL
        ORDER BY $columnCreatedAt DESC
        ''',
      values: {'userId': user.id},
    );
    return result
        .map(
          (row) => Mailbox(
            id: ApiUuid.parse(row[0] as String),
            address: row[1] as String,
            createdAt: row[2] as DateTime,
            label: row[3] as String,
            entryUuid: row[4] as String,
            isDisabled: row[5] != null,
          ),
        )
        .toList();
  }

  Future<ApiUuid> insertMessage(
    DatabaseTransactionBase db, {
    required MailboxEntity mailbox,
    required String? sender,
    required String subject,
    required String message,
  }) async {
    final id = cryptoService.createSecureUuid();
    await db.executeInsert(_tableEmailMessage, {
      columnId: id,
      columnCreatedAt: clock.now().toUtc(),
      _columnMailboxId: mailbox.id,
      _columnMessage: message,
      _columnSender: sender,
      _columnSize: message.length,
      _columnSubject: subject.maxLength(subjectMaxLength),
    });
    return ApiUuid.parse(id);
  }

  Future<EmailMessageEntity?> findEmailForUser(
    DatabaseTransactionBase db,
    UserEntity user, {
    required String messageId,
  }) async {
    final list = await _findEmailsForUser(
      db,
      user,
      offset: 0,
      limit: 1,
      until: null,
      messageId: messageId,
    );
    if (list.isEmpty) {
      return null;
    }
    return list.first;
  }

  Future<List<EmailMessageEntity>> findEmailsForUser(
    DatabaseTransactionBase db,
    UserEntity user, {
    required int offset,
    required int limit,
    required DateTime until,
    DateTime? since,
  }) async {
    return await _findEmailsForUser(
      db,
      user,
      offset: offset,
      limit: limit,
      until: until,
      since: since,
    );
  }

  Future<List<EmailMessageEntity>> _findEmailsForUser(
    DatabaseTransactionBase db,
    UserEntity user, {
    required int offset,
    required int limit,
    required DateTime? until,
    DateTime? since,
    String? messageId,
  }) async {
    final sinceFilter = since == null ? '' : ' AND m.$columnCreatedAt > @since';
    final messageIdFilter = messageId == null ? '' : ' AND m.id = @messageId';
    final untilFilter = until == null
        ? ''
        : ' AND m.$columnCreatedAt <= @until ';
    final result = await db.query(
      '''
    SELECT m.$columnId, m.$_columnSubject, m.$_columnSender, 
      m.$columnCreatedAt, m.$_columnMailboxId, m.$_columnSize,
      m.$_columnReadAt, m.$_columnDeletedAt
    FROM $_tableEmailMessage m INNER JOIN $_tableEmailMailbox mb ON mb.$columnId = m.$_columnMailboxId
    WHERE 
      mb.$columnUserId = @userId 
      AND m.$_columnDeletedAt IS NULL
      AND mb.$_columnDeletedAt IS NULL
      $untilFilter
      $sinceFilter
      $messageIdFilter
    ORDER BY m.$columnCreatedAt DESC, m.$columnId
    LIMIT @limit OFFSET @offset
    ''',
      values: {
        'userId': user.id,
        'until': ?until,
        'limit': limit,
        'offset': offset,
        'since': ?since,
        'messageId': ?messageId,
      },
    );
    return result
        .map(
          (row) => EmailMessageEntity(
            id: row[0] as String,
            subject: row[1] as String,
            sender: row[2] as String,
            createdAt: row[3] as DateTime,
            mailboxEntryUuid: row[4] as String,
            size: row[5] as int,
            readAt: row[6] as DateTime?,
            deletedAt: row[7] as DateTime?,
          ),
        )
        .toList();
  }

  Future<String?> findEmailMessageBody(
    DatabaseTransactionBase db,
    UserEntity user, {
    required String messageId,
  }) async {
    final message = await db.query(
      '''SELECT m.$_columnMessage, mb.$columnUserId 
    FROM $_tableEmailMessage m 
      INNER JOIN $_tableEmailMailbox mb ON mb.$columnId = m.$_columnMailboxId
    WHERE m.$columnId = @id
      ''',
      values: {'id': messageId},
    );
    if (message.length > 1) {
      throw StateError('Message ID is not unique.');
    }
    if (message.isEmpty) {
      _logger.warning('Unknown message ID.');
      return null;
    }
    final row = message.first;

    final body = row[0] as String?;
    final userId = row[1] as String?;

    if (userId != user.id) {
      _logger.severe('Denied access to another account’s email.');
      return null;
    }
    return body;
  }

  /// update the read date of the given message.
  /// Before calling this method, makee sure it is a valid message id and
  /// the it belongs to the correct user.
  Future<void> updateMailMessage(
    DatabaseTransactionBase db, {
    required String messageId,
    required DateTime? readAt,
    required DateTime? deletedAt,
  }) async {
    await db.executeUpdate(
      _tableEmailMessage,
      set: {_columnReadAt: readAt, _columnDeletedAt: deletedAt},
      where: {'id': messageId},
    );
  }

  Future<UserEmailStatusEntity> userStatus(
    DatabaseTransactionBase db,
    UserEntity user,
  ) async {
    final result = await db.query(
      '''
    SELECT count(m.id) 
    FROM $_tableEmailMessage m 
      INNER JOIN $_tableEmailMailbox mb ON mb.$columnId = m.$_columnMailboxId
    WHERE mb.$_columnDeletedAt IS NULL 
      AND m.$_columnDeletedAt IS NULL 
      AND m.$_columnReadAt IS NULL
      AND mb.$columnUserId = @userId
     ''',
      values: {'userId': user.id},
    );

    final row = result.single;
    return UserEmailStatusEntity(messagesUnread: row[0] as int);
  }

  Future<int> messageMassUpdate(
    DatabaseTransactionBase db,
    UserEntity user,
    MailMassupdatePostSchemaFilter filter, {
    List<String>? messageIds,
    NewValue<DateTime?>? readAt,
  }) async {
    String? where;
    final whereValues = <String, Object?>{'userId': user.id};
    switch (filter) {
      case MailMassupdatePostSchemaFilter.messageIds:
        ArgumentError.checkNotNull(messageIds);
        where = ' AND m.$columnId = ANY(@messageIds)';
        whereValues['messageIds'] = messageIds;
        break;
      case MailMassupdatePostSchemaFilter.all:
        where = '';
        break;
    }

    final update = UpdateQueryHelper();
    update.addSet(_columnReadAt, readAt);
    update.checkHasValues();
    return await db.execute(
      '''
        UPDATE $_tableEmailMessage m
        SET ${update.setQuery}
        FROM $_tableEmailMailbox mb
        WHERE mb.$columnId = m.$_columnMailboxId
          AND mb.$columnUserId = @userId $where''',
      values: {...whereValues, ...update.setValues},
    );
  }

  Future<SystemStatusMailbox> countMailbox(DatabaseTransactionBase db) async {
    final mailbox = await db
        .query('SELECT COUNT(*) FROM $_tableEmailMailbox')
        .single;
    final message = await db
        .query(
          'SELECT COUNT(*), COUNT($_columnReadAt) '
          'FROM $_tableEmailMessage',
        )
        .single;
    return SystemStatusMailbox(
      mailboxCount: mailbox[0] as int,
      messageCount: message[0] as int,
      messageReadCount: message[1] as int,
    );
  }

  Future<bool> hasMailbox(DatabaseTransactionBase db, UserEntity user) => db
      .query(
        '''
        SELECT EXISTS (SELECT 1 FROM $_tableEmailMailbox
          WHERE $columnUserId = @userId)
        ''',
        values: {'userId': user.id},
      )
      .single
      .then((row) => row[0] as bool);

  Future<DbUpdateTracker> deleteAllForUser(
    DatabaseTransactionBase db,
    UserEntity user,
  ) async {
    final ret = DbUpdateTracker('email');
    await ret.track(
      _tableEmailMessage,
      () async => await db.query(
        'DELETE FROM $_tableEmailMessage WHERE $_columnMailboxId IN (SELECT $columnId FROM $_tableEmailMailbox WHERE $columnUserId = @userId)',
        values: {'userId': user.id},
      ),
    );
    await ret.track(
      _tableEmailMessage,
      () async => await db.query(
        'DELETE FROM $_tableEmailMailbox WHERE $columnUserId = @userId',
        values: {'userId': user.id},
      ),
    );
    return ret;
  }
}

class UserEmailStatusEntity({required final int messagesUnread});

/// Wraps the new value of a column, so that a missing wrapper (keep the current
/// value) differs from a `null` value.
typedef NewValue<T> = ({T value});

class UpdateQueryHelper {
  final Map<String, Object?> setValues = {};
  final List<String> _setQueryList = [];
  int varCount = 0;

  String get setQuery => _setQueryList.join(',');

  /// Attributes which were added using [addSet] but were ignored because there
  /// was no new value.
  final List<String> ignoredAttributes = [];

  void addSet(String attribute, NewValue<Object?>? newValue) {
    if (newValue == null) {
      ignoredAttributes.add(attribute);
      return;
    }
    final varName = 'setVar${varCount++}';
    setValues[varName] = newValue.value;
    _setQueryList.add('$attribute = @$varName');
  }

  void checkHasValues() {
    if (setValues.isEmpty) {
      throw ArgumentError(
        'No updates where specified. one of those have '
        'to be non-null: $ignoredAttributes',
      );
    }
  }
}

extension on String {
  String maxLength(int maxLength) {
    if (length > maxLength) {
      return substring(0, maxLength);
    }
    return this;
  }
}

class MailboxEntity({
  required final String id,
  required final String address,
  required final UserEntity user,
  required final DateTime? disabledAt,
  required final DateTime? deletedAt,
});

class EmailMessageEntity({
  required final String id,
  required final String subject,
  required final String sender,
  required final String mailboxEntryUuid,
  required final DateTime createdAt,
  required final int size,
  required final DateTime? readAt,
  required final DateTime? deletedAt,
}) {
  bool get isRead => readAt != null;

  EmailMessage toEmailMessage() => EmailMessage(
    id: ApiUuid.parse(id),
    subject: subject,
    sender: sender,
    mailboxEntryUuid: ApiUuid.parse(mailboxEntryUuid),
    createdAt: createdAt,
    size: size,
    isRead: readAt != null,
  );
}
