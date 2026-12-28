import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:authpass_cloud_backend/src/dao/db_update_util.dart';
import 'package:authpass_cloud_backend/src/dao/tables/account_deletion_tables.dart';
import 'package:authpass_cloud_backend/src/dao/tables/filecloud_tables_enum.dart';
import 'package:authpass_cloud_backend/src/dao/tables/user_tables.dart';
import 'package:authpass_cloud_backend/src/service/crypto_service.dart';
import 'package:authpass_cloud_shared/authpass_cloud_shared.dart';
import 'package:clock/clock.dart';
import 'package:collection/collection.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:logging/logging.dart';
import 'package:openapi_base/openapi_base.dart';
import 'package:postgres/postgres.dart';
import 'package:postgres_utils/postgres_utils.dart';

part 'filecloud_tables.freezed.dart';
part 'filecloud_tables.g.dart';

final _logger = Logger('authpass.filecloud_tables');

class FileCloudTable({required final CryptoService cryptoService})
    extends TableBase
    with TableConstants {
  static const tableFile = 'filecloud_file';
  static const tableFileContent = 'filecloud_file_content';
  static const tableFileToken = 'filecloud_token';
  static const tableLog = 'filecloud_log';
  static const tableAttachment = 'filecloud_attachment';
  static const tableAttachmentTouch = 'filecloud_attachment_touch';

  /// What the versions of a file contain, see [_columnAttachmentsKnown].
  static const tableAttachmentUsage = 'filecloud_attachment_usage';

  /// enum of [VersionSignificance].
  static const typeVersionSignificance = 'version_significance';

  static const columnUserId = UserTable.columnUserId;
  static const _columnName = 'name';
  static const _columnLastContentId = 'last_content_id';

  /// a running counter how many content updates have been performed.
  static const _columnLastContentCount = 'last_content_count';
  static const _lastContentIdFkConstraint = '${_columnLastContentId}_fkey';
  static const _columnFileId = 'file_id';
  static const _columnBytes = 'bytes';
  static const _columnLength = 'length';
  static const _columnSignificance = 'version_significance';

  static const _columnLastAccessAt = 'last_access_at';

  /// the revision number of this content. see also [_columnLastContentCount]
  static const _columnContentCount = 'content_count';
  late final _columnDeletedAt = columnDeletedAt;
  static const _columnTokenType = 'token_type';
  static const _columnLabel = 'label';

  /// the "main" token created for the owner of this file.
  static const _columnOwnerToken = 'owner_token';
  static const _columnOwnerTokenFkConstraint = '${_columnOwnerToken}_fkey';
  static const _columnLogBody = 'log_body';
  static const _columnUpdatedAt = 'updated_at';
  String get specColumnUpdatedAt => '$_columnUpdatedAt $typeTimestampNotNull ';
  static const _columnToken = 'token';
  static const _columnAttachmentId = 'attachment_id';
  static const _columnContentId = 'content_id';
  static const _columnTouchAt = 'touch_at';
  static const _columnUnlinkAt = 'unlink_at';

  /// Uploaded for an entry which was not saved yet.
  static const _columnUnsaved = 'unsaved';
  static const _columnInUse = 'in_use';

  /// Whether [tableAttachmentUsage] has the attachments of this content.
  static const _columnAttachmentsKnown = 'attachments_known';

  /// How long deleted attachments can be brought back, and how long those wait
  /// which were not saved yet.
  static const attachmentRetention = Duration(days: 30);

  /// Newer attachments can't be deleted. Older apps don't say that an
  /// attachment is not saved yet.
  static const attachmentMinAge = Duration(days: 1);

  @override
  List<String> get tables => [tableFile, tableFileContent, tableFileToken];

  Future<void> createTables(DatabaseTransactionBase conn) async {
    await conn.execute('''
    CREATE TABLE $tableFile (
      $specColumnIdPrimaryKey,
      $specColumnCreatedAt,
      $specColumnUpdatedAt,
      $columnUserId uuid not null 
        REFERENCES ${UserTable.tableUser} ($columnId),
      $_columnName VARCHAR not null,
      $_columnLastContentId uuid not null
    );
    
    CREATE TABLE $tableFileContent (
      $specColumnIdPrimaryKey,
      $specColumnCreatedAt,
      $_columnFileId uuid not null
        REFERENCES $tableFile ($columnId),
      $columnUserId uuid not null 
        REFERENCES ${UserTable.tableUser} ($columnId),
      $_columnBytes bytea not null,
      $_columnLength int not null
    );
    
    ALTER TABLE $tableFile ADD CONSTRAINT $_lastContentIdFkConstraint
      FOREIGN KEY ($_columnLastContentId) 
      REFERENCES $tableFileContent ($columnId)
      DEFERRABLE INITIALLY DEFERRED;
    
    CREATE TABLE $tableFileToken (
      $_columnToken varchar not null primary key,
      $specColumnCreatedAt,
      $_columnFileId uuid not null
        REFERENCES $tableFile ($columnId)
    );
''');
  }

  Future<void> migrate10(DatabaseTransactionBase db) async {
    await db.execute('''
    ALTER TABLE $tableFile ADD $_columnOwnerToken VARCHAR;
    UPDATE $tableFile f SET $_columnOwnerToken = (SELECT ft.$_columnToken FROM $tableFileToken ft WHERE ft.$_columnFileId = f.$columnId);
    ALTER TABLE $tableFile ALTER $_columnOwnerToken SET NOT NULL;
    ALTER TABLE $tableFile ADD CONSTRAINT $_columnOwnerTokenFkConstraint
      FOREIGN KEY ($_columnOwnerToken) 
      REFERENCES $tableFileToken ($_columnToken)
      DEFERRABLE INITIALLY DEFERRED;
    ''');
  }

  Future<void> migrate11(DatabaseTransactionBase db) async {
    await db.execute('''
    CREATE TYPE $typeVersionSignificance AS ENUM (${v11Values.map((e) => "'${e.name}'").join(',')});
    ALTER TABLE $tableFileContent ADD COLUMN $_columnSignificance $typeVersionSignificance NULL;
    ''');
  }

  Future<void> migrate12(DatabaseTransactionBase db) async {
    await db.execute('''
    ALTER TYPE $typeVersionSignificance ADD VALUE '${VersionSignificance.firstVersion.name}';
    ''');
  }

  Future<void> migrate13(DatabaseTransactionBase db) async {
    await db.execute('''
    ALTER TABLE $tableFile ADD COLUMN $_columnDeletedAt $typeTimestamp NULL;
    ALTER TABLE $tableFileToken ADD COLUMN $_columnTokenType VARCHAR NOT NULL default '${FileTokenType.creator.name}';
    ALTER TABLE $tableFileToken ADD COLUMN $_columnLabel VARCHAR NOT NULL default '';
    ''');
  }

  Future<void> migrate15(DatabaseTransactionBase db) async {
    await db.execute('''
    ALTER TABLE $tableFile ADD COLUMN $_columnLastContentCount INT NULL;
    UPDATE $tableFile f SET $_columnLastContentCount = (
      SELECT COUNT(fc.$columnId) FROM $tableFileContent fc WHERE fc.$_columnFileId = f.$columnId 
    );
    ALTER TABLE $tableFile ALTER COLUMN $_columnLastContentCount SET NOT NULL;
    ALTER TABLE $tableFileContent ADD COLUMN $_columnContentCount INT NULL;
    UPDATE $tableFileContent fc SET $_columnContentCount = (
      SELECT COUNT(fc2.$columnId) FROM $tableFileContent fc2
      WHERE fc2.$_columnFileId = fc.$_columnFileId
        AND fc2.$columnCreatedAt <= fc.$columnCreatedAt
    );
    ALTER TABLE $tableFileContent ALTER COLUMN $_columnContentCount SET NOT NULL;
    
    CREATE TABLE $tableLog (
      $specColumnIdPrimaryKey,
      $specColumnCreatedAt,
      $_columnLogBody JSONB NOT NULL
    );
    CREATE INDEX ON $tableLog ($columnCreatedAt);
    ''');
  }

  Future<void> migrate16(DatabaseTransactionBase db) async {
    await db.execute('''
    ALTER TABLE $tableFile ADD COLUMN $_columnLastAccessAt $typeTimestamp NULL;
    UPDATE $tableFile SET $_columnLastAccessAt = $_columnUpdatedAt;
    ALTER TABLE $tableFile ALTER COLUMN $_columnLastAccessAt SET NOT NULL;
    ''');
  }

  Future<void> migrate17(DatabaseTransactionBase db) async {
    await db.execute('''
    CREATE TABLE $tableAttachment (
      $specColumnIdPrimaryKey,
      $specColumnCreatedAt,
      $specColumnUpdatedAt,
      $columnUserId uuid not null 
        REFERENCES ${UserTable.tableUser} ($columnId),
      $_columnName VARCHAR not null,
      $_columnBytes bytea not null,
      $_columnLength int not null
    );
    
    CREATE TABLE $tableAttachmentTouch (
      $_columnAttachmentId uuid not null 
        references $tableAttachment ($columnId),
      $columnUserId uuid not null 
        REFERENCES ${UserTable.tableUser} ($columnId),
      $_columnFileId uuid not null
        REFERENCES $tableFile ($columnId),
      $_columnTouchAt $typeTimestampNotNull,
      $_columnUnlinkAt $typeTimestamp,

      PRIMARY KEY ($_columnAttachmentId, $columnUserId, $_columnFileId)
    );
    ''');
  }

  Future<void> migrate23(DatabaseTransactionBase db) async {
    await db.execute('''
    ALTER TABLE $tableAttachment
      ADD COLUMN $_columnUnsaved BOOLEAN NOT NULL DEFAULT FALSE,
      ADD COLUMN $_columnDeletedAt $typeTimestamp;
    ALTER TABLE $tableFileContent
      ADD COLUMN $_columnAttachmentsKnown BOOLEAN NOT NULL DEFAULT FALSE;

    CREATE TABLE $tableAttachmentUsage (
      $_columnContentId uuid NOT NULL
        REFERENCES $tableFileContent ($columnId) ON DELETE CASCADE,
      $_columnAttachmentId uuid NOT NULL
        REFERENCES $tableAttachment ($columnId) ON DELETE CASCADE,
      $_columnInUse BOOLEAN NOT NULL,

      PRIMARY KEY ($_columnContentId, $_columnAttachmentId)
    );
    CREATE INDEX ON $tableAttachmentUsage ($_columnAttachmentId);
    CREATE INDEX ON $tableAttachment ($columnUserId);
    ''');
  }

  Future<String> insertAttachment(
    DatabaseTransactionBase db, {
    required UserEntity userEntity,
    required String fileId,
    required Uint8List bytes,
    bool unsaved = false,
  }) async {
    final now = clock.now().toUtc();
    final attachmentId = cryptoService.createSecureUuid();
    await db.executeInsert(tableAttachment, {
      columnId: attachmentId,
      columnUserId: userEntity.id,
      columnCreatedAt: now,
      _columnUpdatedAt: now,
      // Only older attachments have a name, see [handOverAttachmentNames].
      // TODO: drop the column.
      _columnName: '',
      _columnBytes: CustomBind(
        "decode(@$_columnBytes, 'base64')",
        base64.encode(bytes),
      ),
      _columnLength: bytes.length,
      _columnUnsaved: unsaved,
    });
    await db.executeInsert(tableAttachmentTouch, {
      _columnAttachmentId: attachmentId,
      columnUserId: userEntity.id,
      _columnFileId: fileId,
      _columnTouchAt: now,
    });
    return attachmentId;
  }

  /// Marks the attachments as used by the file. Ignores attachments which do
  /// not exist, so they do not prevent the others from being touched.
  Future<void> touchAttachment(
    DatabaseTransactionBase db, {
    required UserEntity userEntity,
    required String fileId,
    required List<String> attachmentIds,
  }) async {
    final now = clock.now().toUtc();
    final existing = await _lockAttachments(db, attachmentIds);
    await db.execute(
      '''
      UPDATE $tableAttachment SET $_columnUnsaved = FALSE
      WHERE $columnId = ANY(@attachmentIds) AND $_columnUnsaved
      ''',
      values: {'attachmentIds': existing},
    );
    for (final attachmentId in existing) {
      await db.execute(
        '''
        INSERT INTO $tableAttachmentTouch ($_columnAttachmentId,
          $columnUserId, $_columnFileId, $_columnTouchAt)
        SELECT a.$columnId, @userId, @fileId, @now
        FROM $tableAttachment a WHERE a.$columnId = @attachmentId
        ON CONFLICT ($_columnAttachmentId, $columnUserId, $_columnFileId)
          DO UPDATE SET $_columnTouchAt = EXCLUDED.$_columnTouchAt,
            $_columnUnlinkAt = NULL
        ''',
        values: {
          'attachmentId': attachmentId,
          'userId': userEntity.id,
          'fileId': fileId,
          'now': now,
        },
      );
    }
  }

  /// Marks the attachments as no longer used by the file. Like
  /// [touchAttachment], ignores attachments which do not exist.
  Future<void> unlinkAttachment(
    DatabaseTransactionBase db, {
    required UserEntity userEntity,
    required String fileId,
    required List<String> attachmentIds,
  }) async {
    final now = clock.now().toUtc();
    for (final attachmentId in await _lockAttachments(db, attachmentIds)) {
      // Unlinking must not count as a touch, so an existing touch date is kept.
      // Without one, the attachment was last known to be used when created.
      await db.execute(
        '''
        INSERT INTO $tableAttachmentTouch ($_columnAttachmentId,
          $columnUserId, $_columnFileId, $_columnTouchAt, $_columnUnlinkAt)
        SELECT a.$columnId, @userId, @fileId, a.$columnCreatedAt, @now
        FROM $tableAttachment a WHERE a.$columnId = @attachmentId
        ON CONFLICT ($_columnAttachmentId, $columnUserId, $_columnFileId)
          DO UPDATE SET $_columnUnlinkAt = EXCLUDED.$_columnUnlinkAt
        ''',
        values: {
          'attachmentId': attachmentId,
          'userId': userEntity.id,
          'fileId': fileId,
          'now': now,
        },
      );
    }
  }

  /// The files which are not deleted and contain an attachment or might do so,
  /// with an [AttachmentFileUsage]. Without a usage, the file no longer needs
  /// the attachment.
  late final _attachmentFiles =
      '''
      SELECT r.$_columnAttachmentId, f.$columnId AS $_columnFileId, CASE
        WHEN NOT c.$_columnAttachmentsKnown
          THEN '${AttachmentFileUsage.unknown.name}'
        WHEN u.$_columnInUse THEN '${AttachmentFileUsage.inUse.name}'
        WHEN u.$_columnAttachmentId IS NOT NULL
          THEN '${AttachmentFileUsage.earlierVersion.name}'
        WHEN r.saved THEN '${AttachmentFileUsage.savedState.name}'
      END AS usage
      FROM (
        SELECT $_columnAttachmentId, $_columnFileId, bool_or(saved) AS saved
        FROM (
          SELECT $_columnAttachmentId, $_columnFileId, FALSE AS saved
          FROM $tableAttachmentTouch WHERE $_columnUnlinkAt IS NULL
          UNION ALL
          SELECT au.$_columnAttachmentId, fc.$_columnFileId, TRUE
          FROM $tableAttachmentUsage au
          INNER JOIN $tableFileContent fc
            ON fc.$columnId = au.$_columnContentId
        ) relation
        GROUP BY $_columnAttachmentId, $_columnFileId
      ) r
      INNER JOIN $tableFile f
        ON f.$columnId = r.$_columnFileId AND f.$_columnDeletedAt IS NULL
      INNER JOIN $tableFileContent c ON c.$columnId = f.$_columnLastContentId
      LEFT JOIN $tableAttachmentUsage u
        ON u.$_columnContentId = c.$columnId
          AND u.$_columnAttachmentId = r.$_columnAttachmentId
      ''';

  /// Whether no file needs attachment `a`, or might need it.
  late final _attachmentIsFree =
      '''
      NOT EXISTS (
        SELECT 1 FROM ($_attachmentFiles) af
        WHERE af.$_columnAttachmentId = a.$columnId AND af.usage IN (
          '${AttachmentFileUsage.inUse.name}',
          '${AttachmentFileUsage.unknown.name}'
        )
      )
      ''';

  /// Locks the attachments until the end of the transaction, so that nobody
  /// deletes one while a file starts to use it. The statements afterwards see
  /// what others have changed until then. Returns those which exist.
  ///
  /// Whatever changes existing attachments or their use has to do this first,
  /// and always in the same order, or two requests could wait for each other.
  Future<List<String>> _lockAttachments(
    DatabaseTransactionBase db,
    Iterable<String> attachmentIds,
  ) async {
    final result = await db.query(
      '''
      SELECT $columnId::text FROM $tableAttachment
      WHERE $columnId = ANY(@attachmentIds)
      ORDER BY $columnId FOR NO KEY UPDATE
      ''',
      values: {'attachmentIds': _validIds(attachmentIds)},
    );
    return result.map((row) => row[0] as String).toList();
  }

  /// The ids come from vaults, so they can be anything.
  static List<String> _validIds(Iterable<String> ids) =>
      ids.where(_uuidPattern.hasMatch).toSet().toList();

  static final _uuidPattern = RegExp(
    r'^[0-9a-f]{8}(-[0-9a-f]{4}){3}-[0-9a-f]{12}$',
  );

  /// Stores which attachments the version [contentId] of the file contains.
  /// Brings back deleted ones which are in use, unless the version is outdated,
  /// like the offline copy of a device. Returns those which don't exist.
  Future<List<String>> reportAttachmentUsage(
    DatabaseTransactionBase db, {
    required UserEntity userEntity,
    required String fileId,
    required String contentId,
    required List<String> inUse,
    required List<String> earlierVersions,
    required List<String> remembered,
  }) async {
    final all = {...inUse, ...earlierVersions, ...remembered};
    final existing = await _lockAttachments(db, all);
    final contained = {
      ...inUse,
      ...earlierVersions,
    }.where(existing.contains).toList();
    // The content never changes, so what is known stays.
    final isNew =
        _uuidPattern.hasMatch(contentId) &&
        await db.execute(
              '''
              UPDATE $tableFileContent SET $_columnAttachmentsKnown = TRUE
              WHERE $columnId = @contentId AND $_columnFileId = @fileId
                AND NOT $_columnAttachmentsKnown
              ''',
              values: {'contentId': contentId, 'fileId': fileId},
            ) ==
            1;
    if (isNew) {
      await db.execute(
        '''
        INSERT INTO $tableAttachmentUsage ($_columnContentId,
          $_columnAttachmentId, $_columnInUse)
        SELECT @contentId, $columnId, $columnId = ANY(@inUse)
        FROM $tableAttachment WHERE $columnId = ANY(@contained)
        ''',
        values: {
          'contentId': contentId,
          'inUse': _validIds(inUse),
          'contained': contained,
        },
      );
    }
    await touchAttachment(
      db,
      userEntity: userEntity,
      fileId: fileId,
      attachmentIds: contained,
    );
    await db.execute(
      '''
      UPDATE $tableAttachment SET $_columnDeletedAt = NULL
      WHERE $columnId = ANY(@inUse) AND $_columnDeletedAt IS NOT NULL
        AND EXISTS (
          SELECT 1 FROM $tableFile
          WHERE $columnId = @fileId
            AND $_columnLastContentId::text = @contentId
        )
      ''',
      values: {
        'inUse': _validIds(inUse),
        'fileId': fileId,
        'contentId': contentId,
      },
    );
    return all.whereNot(existing.contains).toList();
  }

  /// Older versions of AuthPass sent the names of attachments. They belong into
  /// the vault, which can be the only one to know them after an attachment was
  /// removed from its entry.
  ///
  /// Removes the names of the attachments of the file which are [known] to its
  /// version [contentId], unless it is outdated. Returns the names of the
  /// others which [user] has added to the file.
  Future<List<AttachmentName>> handOverAttachmentNames(
    DatabaseTransactionBase db,
    UserEntity user, {
    required String fileId,
    required String contentId,
    required List<String> known,
  }) async {
    await db.execute(
      '''
      UPDATE $tableAttachment SET $_columnName = ''
      WHERE $columnId = ANY(@known) AND $columnUserId = @userId
        AND $_columnName <> ''
        AND EXISTS (
          SELECT 1 FROM $tableAttachmentTouch t
          WHERE t.$_columnAttachmentId = $tableAttachment.$columnId
            AND t.$_columnFileId = @fileId
        )
        AND EXISTS (
          SELECT 1 FROM $tableFile
          WHERE $columnId = @fileId
            AND $_columnLastContentId::text = @contentId
        )
      ''',
      values: {
        'known': _validIds(known),
        'userId': user.id,
        'fileId': fileId,
        'contentId': contentId,
      },
    );
    final result = await db.query(
      '''
      SELECT a.$columnId::text, a.$_columnName FROM $tableAttachment a
      WHERE a.$columnUserId = @userId AND a.$_columnName <> ''
        AND a.$columnId <> ALL(@known)
        AND EXISTS (
          SELECT 1 FROM $tableAttachmentTouch t
          WHERE t.$_columnAttachmentId = a.$columnId
            AND t.$_columnFileId = @fileId
        )
      ORDER BY a.$columnId
      ''',
      values: {'known': _validIds(known), 'userId': user.id, 'fileId': fileId},
    );
    return [
      for (final row in result) ...[
        AttachmentName(
          attachmentToken: row[0] as String,
          name: row[1] as String,
        ),
      ],
    ];
  }

  /// The attachments [user] has added, without those which are not saved yet.
  Future<List<AttachmentInfo>> listAttachments(
    DatabaseTransactionBase db,
    UserEntity user, {
    required List<String> fileTokens,
  }) async {
    final files = await db.query(
      '''
      SELECT af.$_columnAttachmentId::text, af.usage, t.$_columnToken,
        CASE WHEN t.$_columnToken IS NOT NULL THEN f.$_columnName END
      FROM ($_attachmentFiles) af
      INNER JOIN $tableAttachment a ON a.$columnId = af.$_columnAttachmentId
      INNER JOIN $tableFile f ON f.$columnId = af.$_columnFileId
      LEFT JOIN LATERAL (
        SELECT ft.$_columnToken FROM $tableFileToken ft
        WHERE ft.$_columnFileId = f.$columnId AND (
          (f.$columnUserId = @userId
            AND ft.$_columnToken = f.$_columnOwnerToken)
          OR (ft.$_columnToken = ANY(@fileTokens)
            AND ft.$_columnTokenType <> '${FileTokenType.creator.name}')
        )
        ORDER BY ft.$_columnToken = ANY(@fileTokens) DESC
        LIMIT 1
      ) t ON TRUE
      WHERE a.$columnUserId = @userId AND af.usage IS NOT NULL
      ''',
      values: {'userId': user.id, 'fileTokens': fileTokens},
    );
    final filesOf = files.groupListsBy((row) => row[0] as String);
    final now = clock.now().toUtc();
    final attachments = await db.query(
      '''
      SELECT a.$columnId::text, a.$columnCreatedAt, a.$_columnLength,
        a.$_columnDeletedAt, (
          SELECT MAX(at.$_columnTouchAt) FROM $tableAttachmentTouch at
          WHERE at.$_columnAttachmentId = a.$columnId
        ),
        a.$columnCreatedAt < @minAge AND $_attachmentIsFree,
        NULLIF(a.$_columnName, '')
      FROM $tableAttachment a
      WHERE a.$columnUserId = @userId AND NOT a.$_columnUnsaved
      ORDER BY a.$_columnLength DESC, a.$columnId
      ''',
      values: {'userId': user.id, 'minAge': now.subtract(attachmentMinAge)},
    );
    return attachments.map((row) {
      final id = row[0] as String;
      final deletedAt = row[3] as DateTime?;
      return AttachmentInfo(
        attachmentToken: id,
        name: row[6] as String?,
        createdAt: row[1] as DateTime,
        size: row[2] as int,
        deletedUntil: deletedAt?.add(attachmentRetention),
        seenAt: row[4] as DateTime?,
        deletable: deletedAt == null && row[5] as bool,
        files: [
          for (final file in filesOf[id] ?? const <ResultRow>[]) ...[
            AttachmentFile(
              usage: AttachmentFileUsage.values.byName(file[1] as String),
              fileToken: file[2] as String?,
              name: file[3] as String?,
            ),
          ],
        ],
      );
    }).toList();
  }

  /// Deletes the attachments which [user] has added, unless a file needs them
  /// or might need them. They can still be opened, and brought back until
  /// [attachmentRetention] is over. Returns those which are deleted.
  Future<List<String>> deleteAttachments(
    DatabaseTransactionBase db,
    UserEntity user,
    List<String> attachmentIds,
  ) async {
    final existing = await _lockAttachments(db, attachmentIds);
    final now = clock.now().toUtc();
    final result = await db.query(
      '''
      UPDATE $tableAttachment a
      SET $_columnDeletedAt = COALESCE(a.$_columnDeletedAt, @now)
      WHERE a.$columnId = ANY(@attachmentIds) AND a.$columnUserId = @userId
        AND a.$columnCreatedAt < @minAge AND $_attachmentIsFree
      RETURNING a.$columnId::text
      ''',
      values: {
        'attachmentIds': existing,
        'userId': user.id,
        'now': now,
        'minAge': now.subtract(attachmentMinAge),
      },
    );
    return result.map((row) => row[0] as String).toList();
  }

  /// Also keeps those which were not saved yet, because a vault outside of
  /// AuthPass Cloud has them. Returns those of [attachmentIds] which are not
  /// deleted any more.
  Future<List<String>> restoreAttachments(
    DatabaseTransactionBase db,
    UserEntity user,
    List<String> attachmentIds,
  ) async {
    final existing = await _lockAttachments(db, attachmentIds);
    final result = await db.query(
      '''
      UPDATE $tableAttachment
      SET $_columnDeletedAt = NULL, $_columnUnsaved = FALSE
      WHERE $columnId = ANY(@attachmentIds) AND $columnUserId = @userId
      RETURNING $columnId::text
      ''',
      values: {'attachmentIds': existing, 'userId': user.id},
    );
    return result.map((row) => row[0] as String).toList();
  }

  /// Removes attachments which were deleted, or never saved, more than
  /// [attachmentRetention] ago. Returns how many.
  Future<int> cleanupAttachments(DatabaseTransactionBase db) async {
    final outdated =
        '''
        (a.$_columnDeletedAt < @until
          OR (a.$_columnUnsaved AND a.$columnCreatedAt < @until))
        AND $_attachmentIsFree
        ''';
    final until = clock.now().toUtc().subtract(attachmentRetention);
    final candidates = await db.query(
      '''
      SELECT a.$columnId::text FROM $tableAttachment a WHERE $outdated
      ORDER BY a.$columnId LIMIT 1000
      ''',
      values: {'until': until},
    );
    if (candidates.isEmpty) {
      return 0;
    }
    final locked = await _lockAttachments(
      db,
      candidates.map((row) => row[0] as String),
    );
    // Somebody might have started to use one until it was locked.
    final confirmed = await db.query(
      '''
      SELECT a.$columnId::text FROM $tableAttachment a
      WHERE a.$columnId = ANY(@attachmentIds) AND $outdated
      ''',
      values: {'attachmentIds': locked, 'until': until},
    );
    final ids = confirmed.map((row) => row[0] as String).toList();
    await db.execute(
      '''
      DELETE FROM $tableAttachmentTouch
      WHERE $_columnAttachmentId = ANY(@attachmentIds)
      ''',
      values: {'attachmentIds': ids},
    );
    final count = await db.execute(
      'DELETE FROM $tableAttachment WHERE $columnId = ANY(@attachmentIds)',
      values: {'attachmentIds': ids},
    );
    _logger.info('Removed $count attachments.');
    return count;
  }

  Future<Uint8List?> loadAttachment(
    DatabaseTransactionBase db, {
    required String attachmentId,
  }) async {
    return await db
        .query(
          '''
    SELECT $_columnBytes FROM $tableAttachment WHERE $columnId = @attachmentId
    ''',
          values: {'attachmentId': attachmentId},
        )
        .singleOrNull((row) => row[0] as Uint8List);
  }

  Future<FileUpdated> insertFile(
    DatabaseTransactionBase db, {
    required UserEntity userEntity,
    required String name,
    required Uint8List bytes,
  }) async {
    final fileId = cryptoService.createSecureUuid();
    final contentId = cryptoService.createSecureUuid();
    final fileToken = cryptoService.createSecureToken(
      type: TokenType.fileToken,
    );

    await db.execute('SET CONSTRAINTS $_lastContentIdFkConstraint DEFERRED');
    await db.execute('SET CONSTRAINTS $_columnOwnerTokenFkConstraint DEFERRED');

    final now = clock.now().toUtc();

    await db.executeInsert(tableFile, {
      columnId: fileId,
      columnUserId: userEntity.id,
      columnCreatedAt: now,
      _columnUpdatedAt: now,
      _columnLastAccessAt: now,
      _columnName: name,
      _columnLastContentId: contentId,
      _columnOwnerToken: fileToken,
      _columnLastContentCount: 1,
    });
    await db.executeInsert(tableFileContent, {
      columnId: contentId,
      _columnFileId: fileId,
      columnCreatedAt: now,
      columnUserId: userEntity.id,
      _columnContentCount: 1,
      _columnBytes: CustomBind(
        "decode(@$_columnBytes, 'base64')",
        base64.encode(bytes),
      ),
      _columnLength: bytes.length,
      _columnSignificance: VersionSignificance.firstVersion.name,
    });
    await db.executeInsert(tableFileToken, {
      _columnToken: fileToken,
      _columnFileId: fileId,
    });
    return FileUpdated(versionToken: contentId, fileToken: fileToken);
  }

  Future<bool> deleteFile(
    DatabaseTransactionBase db, {
    required String fileId,
  }) async {
    final now = clock.now().toUtc();
    final count = await db.executeUpdate(
      tableFile,
      set: {_columnDeletedAt: now},
      where: {columnId: fileId, _columnDeletedAt: whereIsNull},
    );
    return count == 1;
  }

  Future<String> createFileToken(
    DatabaseTransactionBase db, {
    required String fileId,
    required String label,
    required FileTokenType fileTokenType,
  }) async {
    final newFileToken = cryptoService.createSecureToken(
      type: TokenType.fileToken,
    );

    await db.executeInsert(tableFileToken, {
      _columnToken: newFileToken,
      _columnFileId: fileId,
      _columnLabel: label,
      _columnTokenType: fileTokenType.name,
    });

    return newFileToken;
  }

  Future<FileUpdated> updateFileContent(
    DatabaseTransactionBase db, {
    required UserEntity userEntity,
    required String fileToken,
    required String lastVersionToken,
    required Uint8List bytes,
  }) async {
    final details = await db
        .query(
          '''
    SELECT f.$columnId, f.$_columnLastContentId, f.$_columnUpdatedAt, 
    f.$_columnLastContentCount
    FROM $tableFileToken ft 
    INNER JOIN $tableFile f ON ft.$_columnFileId = f.$columnId
    WHERE ft.$_columnToken = @token AND f.$_columnDeletedAt IS NULL
    ''',
          values: {'token': fileToken},
        )
        .singleOrNull((row) async {
          return _FileDetails(
            fileId: row[0] as String,
            lastVersionToken: row[1] as String,
            lastVersionDate: row[2] as DateTime,
            lastVersionCount: row[3] as int,
          );
        });
    if (details == null) {
      throw NotFoundException('Unable to find file.');
    }
    if (details.lastVersionToken != lastVersionToken) {
      throw ConflictException('Invalid version token');
    }

    final contentId = cryptoService.createSecureUuid();
    final contentCount = details.lastVersionCount + 1;
    final now = clock.now().toUtc();
    await db.executeInsert(tableFileContent, {
      columnId: contentId,
      _columnFileId: details.fileId,
      columnUserId: userEntity.id,
      columnCreatedAt: now,
      _columnContentCount: contentCount,
      _columnSignificance: VersionSignificance.forDates(
        details.lastVersionDate,
        now,
      )?.name,
      _columnBytes: CustomBind(
        "decode(@$_columnBytes, 'base64')",
        base64.encode(bytes),
      ),
      _columnLength: bytes.length,
    });
    // Not using executeUpdate, because it throws a StateError if the file was
    // changed or deleted in the meantime.
    final rows = await db.execute(
      '''
      UPDATE $tableFile SET
        $_columnLastContentId = @contentId,
        $_columnUpdatedAt = @now,
        $_columnLastContentCount = @contentCount
      WHERE $columnId = @fileId
        AND $_columnLastContentId = @lastVersionToken
        AND $_columnDeletedAt IS NULL
      ''',
      values: {
        'contentId': contentId,
        'now': now,
        'contentCount': contentCount,
        'fileId': details.fileId,
        'lastVersionToken': details.lastVersionToken,
      },
    );
    if (rows != 1) {
      _logger.warning('File update rejected due to a concurrent change.');
      throw ConflictException('Invalid content id. detected conflict.');
    }
    return FileUpdated(versionToken: contentId, fileToken: fileToken);
  }

  Future<FileContent?> selectFileContent(
    DatabaseTransactionBase db, {
    required String fileToken,
  }) async {
    final fc = await db
        .query(
          '''
    SELECT f.$columnId, fc.$columnId, fc.$_columnBytes, ft.$_columnTokenType,
      f.$columnUserId, f.$_columnLastAccessAt
    FROM $tableFileToken ft 
    INNER JOIN $tableFile f ON ft.$_columnFileId = f.$columnId
    INNER JOIN $tableFileContent fc ON fc.$columnId = f.$_columnLastContentId
    WHERE ft.$_columnToken = @token AND f.$_columnDeletedAt IS NULL
      AND ${AccountDeletionTable.isOpen('f.$columnUserId')}
    ''',
          values: {'token': fileToken},
        )
        .singleOrNull((row) async {
          final tokenType = FileTokenType.values.byName(row[3] as String);
          return FileContent(
            id: row[0] as String,
            versionToken: row[1] as String,
            body: row[2] as Uint8List,
            tokenType: tokenType,
            owner: UserEntity(id: row[4] as String),
            lastAccessAt: row[5] as DateTime,
          );
        });
    if (fc != null) {
      final now = clock.now().toUtc();
      if (now.difference(fc.lastAccessAt).inHours > 1) {
        await db.executeUpdate(
          tableFile,
          set: {_columnLastAccessAt: now},
          where: {columnId: fc.id},
        );
      }
    }
    return fc;
  }

  /// Finds the file for any kind of token. Callers have to check what the
  /// current user is allowed to do with it.
  Future<FileInfoDto?> getFile(
    DatabaseTransactionBase db, {
    required String fileToken,
  }) async => (await _listFiles(
    db,
    where: 'ft.$_columnToken = @fileToken',
    values: {'fileToken': fileToken},
  )).firstOrNull;

  /// All files owned by [user], no matter who saved them last.
  Future<List<FileInfo>> listAllFiles(
    DatabaseTransactionBase db,
    UserEntity user,
  ) async => (await _listFiles(
    db,
    where:
        'f.$columnUserId = @userId '
        'AND ft.$_columnToken = f.$_columnOwnerToken',
    values: {'userId': user.id},
  )).map((e) => e.fileInfo).toList();

  Future<List<FileInfoDto>> _listFiles(
    DatabaseTransactionBase db, {
    required String where,
    required Map<String, Object?> values,
  }) async {
    final rows = await db.query('''
        SELECT 
          $_fileInfoSelect
           
        FROM $tableFile f
          INNER JOIN $tableFileContent fc 
            ON fc.$columnId = f.$_columnLastContentId
          INNER JOIN $tableFileToken ft ON ft.$_columnFileId = f.$columnId 
          
        WHERE f.$_columnDeletedAt IS NULL AND $where
          AND ${AccountDeletionTable.isOpen('f.$columnUserId')}
        ORDER BY f.$_columnUpdatedAt DESC
        ''', values: values);
    return rows.map(_fileInfoParse).toList();
  }

  late final _fileInfoSelect =
      '''
            ft.$_columnToken, f.$_columnLastContentId,
          f.$_columnName, f.$columnCreatedAt, f.$_columnUpdatedAt, 
          fc.$_columnLength,
          f.$columnUserId, f.$columnId, ft.$_columnTokenType
  ''';

  FileInfoDto _fileInfoParse(ResultRow row) {
    final tokenType = FileTokenType.values.byName(row[8] as String);
    return FileInfoDto(
      fileId: row[7] as String,
      tokenType: tokenType,
      owner: UserEntity(id: row[6] as String),
      fileInfo: FileInfo(
        fileToken: row[0] as String,
        versionToken: row[1] as String,
        name: row[2] as String,
        createdAt: row[3] as DateTime,
        updatedAt: row[4] as DateTime,
        size: row[5] as int,
        readOnly: tokenType.isReadOnly,
      ),
    );
  }

  Future<List<FileTokenDto>> listFileTokens(
    DatabaseTransactionBase db, {
    required String fileId,
  }) async {
    final rows = await db.query(
      '''
    SELECT 
      ft.$_columnToken,
      ft.$_columnTokenType,
      ft.$columnCreatedAt,
      ft.$_columnLabel
    FROM $tableFileToken ft 
      INNER JOIN $tableFile f ON f.$columnId = ft.$_columnFileId
    WHERE
      f.$_columnDeletedAt IS NULL AND f.$columnId = @fileId
    ''',
      values: {'fileId': fileId},
    );
    return rows.map((row) {
      final fileTokenType = FileTokenType.values.byName(row[1] as String);
      return FileTokenDto(
        fileTokenType: fileTokenType,
        fileTokenInfo: FileTokenInfo(
          fileToken: row[0] as String,
          createdAt: row[2] as DateTime,
          label: row[3] as String,
          readOnly: fileTokenType.isReadOnly,
        ),
      );
    }).toList();
  }

  Future<SystemStatusFileCloud> countStats(DatabaseTransactionBase db) async {
    final f = await db.query('''
    SELECT COUNT(f.id), SUM(fc.$_columnLength) 
    FROM $tableFile f 
      INNER JOIN $tableFileContent fc 
        ON f.$_columnLastContentId = fc.$columnId
    ''').single;
    final fc = await db.query('SELECT COUNT(*) FROM $tableFileContent').single;
    final now = clock.now().toUtc();
    final yesterday = now.subtract(const Duration(hours: 24));
    final dayBefore = yesterday.subtract(const Duration(hours: 24));
    Future<int> countLastAccessFiles({
      required DateTime minAge,
      required DateTime lastAccessSince,
    }) async {
      final lastAccess = await db
          .query(
            '''SELECT COUNT(*) FROM $tableFile 
          WHERE $_columnLastAccessAt > @lastAccessSince
            AND $columnCreatedAt < @minAge
      ''',
            values: {'lastAccessSince': lastAccessSince, 'minAge': minAge},
          )
          .single;
      return lastAccess[0] as int;
    }

    final attachments = await db.query('''
    SELECT COUNT($columnId), SUM($_columnLength) FROM $tableAttachment
    ''').single;

    // final untouched = await db.query('''
    // SELECT COUNT(
    //   SELECT $_columnFileId, MAX($_columnTouchAt) FROM $tableAttachmentTouch
    //   GROUP BY $_columnFileId
    //   < @lastMonth
    // ''', values: {
    //       'lastMonth': clock.now().toUtc().subtract(const Duration(days: 31)),
    //     }).singleOrNull((row) => [row[0] as int]) ??
    //     [0];
    final untouched =
        await db
            .query(
              '''
    SELECT COUNT(distinct a.$columnId) FROM $tableAttachment a
    WHERE NOT EXISTS (SELECT id FROM $tableAttachmentTouch t
    WHERE t.$_columnAttachmentId = a.$columnId AND t.$_columnTouchAt > @lastMonth)
    ''',
              values: {
                'lastMonth': clock.now().toUtc().subtract(
                  const Duration(days: 31),
                ),
              },
            )
            .singleOrNull((row) => [row[0] as int? ?? 0]) ??
        [0];

    return SystemStatusFileCloud(
      fileCount: f[0] as int,
      fileTotalLength: f[1] as int? ?? 0,
      fileContentCount: fc[0] as int,
      countRecentlyAccessed: await countLastAccessFiles(
        minAge: dayBefore,
        lastAccessSince: yesterday,
      ),
      countWeekAccessed: await countLastAccessFiles(
        minAge: now.subtract(const Duration(days: 14)),
        lastAccessSince: now.subtract(const Duration(days: 7)),
      ),
      attachmentCount: attachments[0] as int? ?? 0,
      attachmentLength: attachments[1] as int? ?? 0,
      attachmentUntouchedMonth: untouched[0],
    );
  }

  @visibleForTesting
  Future<List<FileContentDebug>> listFileContentDebug(
    DatabaseTransactionBase db,
  ) async {
    final query = await db.query('''
        SELECT fc.$columnCreatedAt, fc.$_columnSignificance::text,
          fc.$_columnContentCount
        FROM $tableFileContent fc
        ''');
    return query
        .map(
          (e) => FileContentDebug(
            createdAt: e[0] as DateTime,
            versionSignificance: switch (e[1]) {
              final String name => VersionSignificance.values.byName(name),
              _ => null,
            },
            contentCount: e[2] as int,
          ),
        )
        .toList(growable: false);
  }

  /// Closing the connection waits for the running statement, so the statements
  /// together must not take longer than [timeout].
  Future<List<CleanupStats>> cleanup(
    DatabaseTransactionBase db, {
    Duration timeout = const Duration(minutes: 10),
  }) async {
    final cleanups = {
      // cleanup firstOfHour when older than 24 hours
      VersionSignificance.firstOfHour: const Duration(hours: 24),
      VersionSignificance.firstOfDay: const Duration(days: 7),
      VersionSignificance.firstOfWeek: const Duration(days: 21),
      VersionSignificance.firstOfMonth: const Duration(days: 120),
      VersionSignificance.firstOfYear: const Duration(days: 900),
      VersionSignificance.firstVersion: const Duration(days: 1800),
    };
    final totalTime = Stopwatch()..start();
    final singleStopwatch = Stopwatch()..start();
    final ret = await (() async* {
      for (final cleanup in cleanups.entries) {
        singleStopwatch.reset();
        final remaining = timeout - totalTime.elapsed;
        if (remaining <= Duration.zero) {
          throw TimeoutException('File cleanup took too long.', timeout);
        }
        final count = await _cleanup(
          db,
          cleanup.key,
          cleanup.value,
          timeout: remaining,
        );
        yield CleanupStats(
          timeMs: singleStopwatch.elapsedMilliseconds,
          count: count,
          versionSignificance: cleanup.key,
        );
      }
    })().toList();
    final cleanupCount = ret.fold<int>(
      0,
      (previousValue, element) => previousValue + element.count,
    );
    await _insertLogDebug(
      db,
      CleanupStatsLog(
        timeMs: totalTime.elapsedMilliseconds,
        cleanupCount: cleanupCount,
        cleanupStats: ret,
      ),
    );
    return ret;
  }

  Future<void> _insertLogDebug(
    DatabaseTransactionBase db,
    DebugLogBody logBody,
  ) async {
    await db.executeInsert(tableLog, {
      columnId: cryptoService.createSecureUuid(),
      columnCreatedAt: clock.now().toUtc(),
      _columnLogBody: logBody.toJson(),
    });
  }

  /// Deletes versions up to [significance] which are older than [duration].
  ///
  /// The age counts from when a version was created, so it could be deleted
  /// right after it was replaced. Therefore the version before the current one
  /// is always kept, unless the user deleted the file.
  Future<int> _cleanup(
    DatabaseTransactionBase db,
    VersionSignificance significance,
    Duration duration, {
    required Duration timeout,
  }) async {
    return await db.execute(
      '''
    DELETE FROM $tableFileContent  fc
    WHERE ( 
      fc.$_columnSignificance IS NULL 
      OR fc.$_columnSignificance <= @significance
    ) AND fc.$columnCreatedAt < @until
    AND NOT EXISTS (SELECT FROM $tableFile f WHERE f.$_columnLastContentId = fc.$columnId)
    AND NOT EXISTS (
      SELECT FROM $tableFile f
      WHERE f.$columnId = fc.$_columnFileId
        AND f.$_columnDeletedAt IS NULL
        AND f.$_columnLastContentCount - 1 = fc.$_columnContentCount
    )
    ''',
      values: {
        'significance': significance.name,
        'until': clock.now().toUtc().subtract(duration),
      },
      timeoutInSeconds: (timeout.inMilliseconds / 1000).ceil(),
    );
  }

  /// How many vaults [user] has, also if the account is closed.
  Future<int> countFiles(DatabaseTransactionBase db, UserEntity user) => db
      .query(
        '''
        SELECT COUNT(*) FROM $tableFile
        WHERE $columnUserId = @userId AND $_columnDeletedAt IS NULL
        ''',
        values: {'userId': user.id},
      )
      .single
      .then((row) => row[0] as int);

  /// Whether [user] has a vault or an attachment, also a deleted one.
  Future<bool> hasFiles(DatabaseTransactionBase db, UserEntity user) => db
      .query(
        '''
        SELECT EXISTS (SELECT 1 FROM $tableFile WHERE $columnUserId = @userId)
          OR EXISTS (SELECT 1 FROM $tableAttachment WHERE $columnUserId = @userId)
        ''',
        values: {'userId': user.id},
      )
      .single
      .then((row) => row[0] as bool);

  Future<DbUpdateTracker> deleteAllForUser(
    DatabaseTransactionBase db,
    UserEntity user,
  ) async {
    // Only one account is deleted at a time, until the end of the transaction.
    // Otherwise two users could each rely on the touch of the other one, and
    // both would be deleted.
    await db.query(
      "SELECT 1 FROM pg_advisory_xact_lock(hashtext('filecloud.deleteUser'))",
    );
    final ret = DbUpdateTracker('filecloud');
    final untouchedAttachmentIds = <String>[];
    // Deletes the touches of all users in files of this user, and the touches
    // of this user in files of other users. The latter are kept if no other
    // user touched the attachment in that file, because they are the only
    // sign that the file still needs it.
    await ret.track(tableAttachmentTouch, () async {
      final result = await db.query(
        '''
        DELETE FROM $tableAttachmentTouch at
        WHERE at.$_columnFileId IN (
            SELECT $columnId FROM $tableFile WHERE $columnUserId = @userId)
          OR (at.$columnUserId = @userId AND NOT (
            at.$_columnUnlinkAt IS NULL
            AND NOT EXISTS (SELECT 1 FROM $tableAttachmentTouch other
              WHERE other.$_columnAttachmentId = at.$_columnAttachmentId
                AND other.$_columnFileId = at.$_columnFileId
                AND other.$columnUserId <> @userId
                AND other.$_columnUnlinkAt IS NULL)
            AND EXISTS (SELECT 1 FROM $tableFile f
              WHERE f.$columnId = at.$_columnFileId
                AND f.$_columnDeletedAt IS NULL)
          ))
        RETURNING at.$_columnAttachmentId::text
        ''',
        values: {'userId': user.id},
      );
      untouchedAttachmentIds.addAll(result.map((row) => row[0] as String));
      return result;
    });
    // Besides the attachments of this user, this deletes those which had been
    // kept for a file of this user when the user who added them was deleted.
    await ret.track(
      tableAttachment,
      () async => await db.query(
        '''
        DELETE FROM $tableAttachment a
        WHERE (a.$columnUserId = @userId
            OR (a.$columnId = ANY(@untouchedIds)
              AND EXISTS (SELECT 1 FROM ${UserTable.tableUser} u
                WHERE u.$columnId = a.$columnUserId
                  AND u.$columnDeletedAt IS NOT NULL)))
          AND NOT EXISTS (SELECT 1 FROM $tableAttachmentTouch at
            WHERE at.$_columnAttachmentId = a.$columnId)
        ''',
        values: {'userId': user.id, 'untouchedIds': untouchedAttachmentIds},
      ),
    );
    await ret.track(
      tableFileToken,
      () async => await db.query(
        'DELETE FROM $tableFileToken WHERE $_columnFileId IN (SELECT $columnId FROM $tableFile WHERE $columnUserId = @userId)',
        values: {'userId': user.id},
      ),
    );
    await ret.track(
      tableFileContent,
      () async => await db.query(
        'DELETE FROM $tableFileContent WHERE $_columnFileId IN (SELECT $columnId FROM $tableFile WHERE $columnUserId = @userId)',
        values: {'userId': user.id},
      ),
    );
    await ret.track(
      tableFile,
      () async => await db.query(
        'DELETE FROM $tableFile WHERE $columnUserId = @userId',
        values: {'userId': user.id},
      ),
    );
    return ret;
  }
}

@freezed
abstract class CleanupStats with _$CleanupStats {
  const factory CleanupStats({
    required int timeMs,
    required int count,
    required VersionSignificance versionSignificance,
  }) = _CleanupStats;

  factory CleanupStats.fromJson(Map<String, dynamic> json) =>
      _$CleanupStatsFromJson(json);
}

class FileInfoDto({
  required final String fileId,

  /// Type of the token which was used to find the file.
  required final FileTokenType tokenType,
  required final UserEntity owner,
  required final FileInfo fileInfo,
});

class FileTokenDto({
  required final FileTokenType fileTokenType,
  required final FileTokenInfo fileTokenInfo,
});

class FileContent({
  required final String id,
  required final String versionToken,
  required final Uint8List body,
  required final FileTokenType tokenType,
  required final UserEntity owner,
  required final DateTime lastAccessAt,
});

class _FileDetails({
  required final String fileId,
  required final String lastVersionToken,
  required final DateTime lastVersionDate,
  required final int lastVersionCount,
});

class FileUpdated({
  required final String versionToken,
  required final String fileToken,
});

@visibleForTesting
@freezed
abstract class FileContentDebug with _$FileContentDebug {
  const factory FileContentDebug({
    required DateTime createdAt,
    required VersionSignificance? versionSignificance,
    required int contentCount,
  }) = _FileContentDebug;
}

abstract class DebugLogBody {
  String get type;
  Map<String, dynamic> toJson();
}

@freezed
abstract class CleanupStatsLog with _$CleanupStatsLog implements DebugLogBody {
  const factory CleanupStatsLog({
    required int timeMs,
    required int cleanupCount,
    required List<CleanupStats> cleanupStats,
  }) = _CleanupStatsLog;
  const CleanupStatsLog._();

  factory CleanupStatsLog.fromJson(Map<String, dynamic> json) =>
      _$CleanupStatsLogFromJson(json);

  @JsonKey()
  @override
  String get type => 'cleanupStats';
}
