import 'dart:async';
import 'dart:convert';

import 'package:authpass_cloud_backend/src/dao/db_update_util.dart';
import 'package:authpass_cloud_backend/src/dao/tables/email_change_tables.dart';
import 'package:authpass_cloud_backend/src/service/crypto_service.dart';
import 'package:authpass_cloud_shared/authpass_cloud_shared.dart';
import 'package:clock/clock.dart';
import 'package:crypto/crypto.dart';
import 'package:logging/logging.dart';
import 'package:meta/meta.dart';
import 'package:postgres_utils/postgres_utils.dart';

final _logger = Logger('authpass.user_tables');

enum AuthTokenStatus { created, active, disabled }

/// What a link in an email is for, and how long it works. The names are stored.
enum EmailTokenPurpose(final Duration lifetime) {
  signIn(Duration(hours: 1)),
  deleteAccount(Duration(hours: 1)),

  /// Ends the sign-in of the device which the email was about. Nobody waits for
  /// that email, so it has more time.
  endDevice(Duration(days: 3)),

  /// Keeps the address of the account, while it is going to change. Longer than
  /// [EmailChangeTable.waitingTime], as the server only looks once an hour.
  stopEmailChange(Duration(days: 4)),

  /// Keeps the account, while it is going to be closed. Also a day longer than
  /// that takes.
  stopDeletion(Duration(days: 4)),
}

enum EmailTokenState { valid, used, expired, unknown }

const _missingValue = '____';

class UserTable({required final CryptoService cryptoService})
    extends TableBase
    with TableConstants {
  static const tableUser = '"user"';
  static const tableAuthToken = 'auth_token';
  static const _columnStatus = 'status';
  static const _tableEmail = 'user_email';
  static const columnUserId = 'user_id';
  static const _tableEmailConfirm = 'user_email_confirm';
  static const _columnToken = 'token';

  /// reference from email token to auth token.
  static const _columnAuthTokenId = 'auth_token_id';
  static const _columnEmailId = 'email_id';
  static const _columnPurpose = 'purpose';
  static const _columnEmailAddress = 'email_address';
  static const _columnConfirmedAt = 'confirmed_at';
  static const _typeStatus = 'AuthTokenStatus';
  static const columnUserAgent = 'user_agent';
  static const _columnLastUsedAt = 'last_used_at';
  static const _columnEndedAt = 'ended_at';

  /// Whether the device typed a code from the email, or got it through the link.
  static const _columnWithCode = 'with_code';

  /// Whether somebody reported the device as lost when signing it out.
  static const _columnIsLost = 'is_lost';
  // sha-256 hash of email address used when deleting.
  static const _columnDeletedBy = 'deleted_by';

  @override
  List<String> get tables => [
    tableUser,
    tableAuthToken,
    _tableEmail,
    _tableEmailConfirm,
  ];

  @override
  List<String> get types => [_typeStatus];

  Future<void> createTables(DatabaseTransactionBase conn) async {
    await conn.execute('''
    CREATE TABLE $tableUser (
      $columnId uuid primary key,
      $specColumnCreatedAt
    );
    CREATE TYPE $_typeStatus AS ENUM 
      (${AuthTokenStatus.values.map((e) => "'${e.name}'").join(',')});
    CREATE TABLE $tableAuthToken (
      $columnId uuid primary key,
      $columnUserId uuid not null references $tableUser ($columnId),
      $_columnToken varchar not null,
      $_columnStatus $_typeStatus not null,
      $specColumnCreatedAt,

      UNIQUE ($_columnToken)
    );
    CREATE TABLE $_tableEmail (
      $columnId uuid primary key,
      $columnUserId uuid not null references $tableUser ($columnId),
      $_columnEmailAddress varchar not null,
      $specColumnCreatedAt,
      $_columnConfirmedAt $typeTimestamp default null,
      
      UNIQUE ($_columnEmailAddress)
    );
    CREATE TABLE $_tableEmailConfirm (
      $_columnEmailId uuid not null references $_tableEmail ($columnId),
      $_columnToken varchar not null unique,
      $_columnAuthTokenId uuid references $tableAuthToken ($columnId),
      $_columnConfirmedAt $typeTimestamp default null,
      $specColumnCreatedAt
    );
    ''');
  }

  Future<void> migrate8(DatabaseTransactionBase db) async {
    await db.execute('''
    ALTER TABLE $tableAuthToken ADD $columnUserAgent VARCHAR NOT NULL DEFAULT 'unknown';
    ALTER TABLE $tableAuthToken ALTER $columnUserAgent DROP DEFAULT;
    ''');
  }

  Future<void> migrate18(DatabaseTransactionBase db) async {
    await db.execute('''
    ALTER TABLE $tableUser ADD COLUMN $columnDeletedAt $typeTimestamp NULL;
    ALTER TABLE $tableUser ADD COLUMN $_columnDeletedBy VARCHAR NULL;
    ''');
  }

  Future<void> migrate19(DatabaseTransactionBase db) async {
    // The default stays, as the previous version still runs during an update.
    await db.execute('''
    ALTER TABLE $_tableEmailConfirm ADD COLUMN $_columnPurpose VARCHAR
      NOT NULL DEFAULT '${EmailTokenPurpose.signIn.name}';
    ''');
  }

  Future<void> migrate21(DatabaseTransactionBase db) async {
    await db.execute('''
    ALTER TABLE $tableAuthToken
      ADD COLUMN $_columnLastUsedAt TIMESTAMP WITH TIME ZONE NULL,
      ADD COLUMN $_columnEndedAt TIMESTAMP WITH TIME ZONE NULL;
    CREATE INDEX ON $tableAuthToken ($columnUserId);
    ''');
  }

  Future<void> migrate24(DatabaseTransactionBase db) async {
    // Whoever signs out several devices meanwhile locks them in another order.
    await db.execute('LOCK TABLE $tableAuthToken IN SHARE ROW EXCLUSIVE MODE');
    await hashStoredTokens(db);
  }

  Future<void> migrate25(DatabaseTransactionBase db) async {
    // The default stays, as the previous version still runs during an update.
    await db.execute('''
    ALTER TABLE $tableAuthToken
      ADD COLUMN $_columnWithCode BOOLEAN NOT NULL DEFAULT FALSE;
    ''');
  }

  Future<void> migrate26(DatabaseTransactionBase db) async {
    await db.execute('''
    ALTER TABLE $tableAuthToken
      ADD COLUMN $_columnIsLost BOOLEAN NOT NULL DEFAULT FALSE;
    ''');
  }

  /// The version before migration 24 still runs during an update, and can add a
  /// key as it is.
  Future<void> hashStoredTokens(DatabaseTransactionBase db) => db.execute('''
    UPDATE $tableAuthToken SET $_columnToken = $_hashOfStoredToken
      WHERE $_columnToken NOT LIKE '$_hashPrefix%'
    ''');

  String _normalizeEmail(String email) {
    return email.toLowerCase();
  }

  Future<EmailEntity?> findUserByEmail(
    DatabaseTransactionBase db,
    String email,
  ) async {
    email = _normalizeEmail(email);
    final query = await db.query(
      '''
      SELECT u.$columnId, e.$columnId, e.$_columnConfirmedAt FROM $tableUser u 
        INNER JOIN $_tableEmail e ON u.$columnId = e.$columnUserId
      WHERE e.$_columnEmailAddress = @email
    ''',
      values: {'email': email},
    );
    if (query.isEmpty) {
      return null;
    }
    final row = query.first;
    return EmailEntity(
      id: row[1] as String,
      emailAddress: email,
      confirmedAt: row[2] as DateTime?,
      user: UserEntity(id: row[0] as String),
    );
  }

  /// Makes a key. Only what this returns has it, as the table has its hash. It
  /// works right away if the device proved itself [withCode], otherwise once the
  /// link was used. For a closed account it waits until somebody took that back.
  Future<AuthTokenEntity> insertAuthToken(
    DatabaseTransactionBase db,
    UserEntity user,
    String userAgent, {
    bool withCode = false,
    bool isAccountClosed = false,
  }) async {
    final status = withCode && !isAccountClosed
        ? AuthTokenStatus.active
        : AuthTokenStatus.created;
    final tokenUuid = cryptoService.createSecureUuid();
    final authToken = cryptoService.createSecureToken(
      type: TokenType.emailConfirm,
    );
    await db.executeInsert(tableAuthToken, {
      columnId: tokenUuid,
      columnUserId: user.id,
      _columnToken: hashOfAuthToken(authToken),
      _columnStatus: status.name,
      columnUserAgent: userAgent,
      _columnWithCode: withCode,
    });
    return AuthTokenEntity(
      id: tokenUuid,
      token: authToken,
      status: status,
      user: user,
      userAgent: userAgent,
      withCode: withCode,
    );
  }

  /// The [authToken] is what the link is about. It starts to work once a link
  /// for signing in is used, or ends.
  Future<EmailConfirmEntity> insertEmailConfirmToken(
    DatabaseTransactionBase db,
    EmailEntity email, {
    required EmailTokenPurpose purpose,
    AuthTokenEntity? authToken,
  }) async {
    final emailToken = cryptoService.createSecureToken(
      type: TokenType.emailConfirm,
    );
    await db.execute(
      '''
          INSERT INTO $_tableEmailConfirm 
          ($_columnEmailId, $_columnToken, $_columnAuthTokenId, $_columnPurpose)
        values (@emailUuid, @emailToken, @authTokenId, @purpose);
    ''',
      values: {
        'emailUuid': email.id,
        'emailToken': emailToken,
        'authTokenId': authToken?.id,
        'purpose': purpose.name,
      },
    );
    return EmailConfirmEntity(
      email: email,
      token: emailToken,
      authToken: authToken,
      confirmedAt: null,
    );
  }

  /// By the clock of the database, which also set [columnCreatedAt].
  static String _emailTokenIsNew(EmailTokenPurpose purpose) =>
      "$_tableEmailConfirm.created_at > LOCALTIMESTAMP - INTERVAL '"
      "${purpose.lifetime.inMinutes} minutes'";

  Future<EmailTokenState> findEmailTokenState(
    DatabaseTransactionBase db,
    String token,
    EmailTokenPurpose purpose,
  ) async {
    final result = await db
        .query(
          '''
      SELECT $_columnConfirmedAt IS NULL, ${_emailTokenIsNew(purpose)}
      FROM $_tableEmailConfirm
      WHERE $_columnToken = @token AND $_columnPurpose = @purpose
      ''',
          values: {'token': token, 'purpose': purpose.name},
        )
        .singleOrNull((row) => (row[0] as bool, row[1] as bool));
    return switch (result) {
      null => EmailTokenState.unknown,
      (false, _) => EmailTokenState.used,
      (true, false) => EmailTokenState.expired,
      (true, true) => EmailTokenState.valid,
    };
  }

  /// What the device sent about itself which the link is about. Null if there is
  /// none.
  Future<String?> findUserAgentOfEmailToken(
    DatabaseTransactionBase db,
    String token,
  ) => db
      .query(
        '''
        SELECT a.$columnUserAgent FROM $tableAuthToken a
        INNER JOIN $_tableEmailConfirm c ON c.$_columnAuthTokenId = a.$columnId
        WHERE c.$_columnToken = @token
        ''',
        values: {'token': token},
      )
      .singleOrNull((row) => row[0] as String);

  /// Also waits for whoever adds something to the user. Only deleting needs that.
  /// Asking for a link takes as long as its email.
  static const _lockForDeleting = 'FOR UPDATE';
  static const _lockForChanging = 'FOR NO KEY UPDATE';

  /// Until the end of the transaction, whoever else wants to lock or delete the
  /// user has to wait.
  Future<void> lockUser(
    DatabaseTransactionBase db,
    UserEntity user, {
    bool forDeleting = false,
  }) async {
    await db.query(
      'SELECT 1 FROM $tableUser WHERE $columnId = @id '
      '${forDeleting ? _lockForDeleting : _lockForChanging}',
      values: {'id': user.id},
    );
  }

  /// Like [lockUser], for the one who got the link.
  Future<void> lockUserOfEmailToken(
    DatabaseTransactionBase db,
    String token, {
    required bool forDeleting,
  }) async {
    await db.query(
      '''
      SELECT 1 FROM $tableUser WHERE $columnId = (
        SELECT e.$columnUserId FROM $_tableEmail e
        INNER JOIN $_tableEmailConfirm c ON c.$_columnEmailId = e.$columnId
        WHERE c.$_columnToken = @token
      ) ${forDeleting ? _lockForDeleting : _lockForChanging}
      ''',
      values: {'token': token},
    );
  }

  /// Marks a link as used. Returns [EmailTokenState.valid] only once, also if
  /// several requests arrive at the same time.
  Future<EmailTokenState> useEmailToken(
    DatabaseTransactionBase db,
    String token,
    EmailTokenPurpose purpose,
  ) async {
    final updated = await db.execute(
      '''
      UPDATE $_tableEmailConfirm SET $_columnConfirmedAt = LOCALTIMESTAMP
      WHERE $_columnToken = @token AND $_columnPurpose = @purpose
        AND $_columnConfirmedAt IS NULL AND ${_emailTokenIsNew(purpose)}
      ''',
      values: {'token': token, 'purpose': purpose.name},
    );
    return updated == 1
        ? EmailTokenState.valid
        : await findEmailTokenState(db, token, purpose);
  }

  /// Never part of a key, as those are base64.
  static const _hashPrefix = 'sha256:';

  /// How the key [authToken] is stored. It is long and random, so a plain hash
  /// is enough.
  @visibleForTesting
  static String hashOfAuthToken(String authToken) =>
      '$_hashPrefix${sha256.convert(utf8.encode(authToken))}';

  /// Like [hashOfAuthToken], for a key which is stored as it is.
  static const _hashOfStoredToken =
      "'$_hashPrefix' || "
      "encode(sha256(convert_to($_columnToken, 'UTF8')), 'hex')";

  Future<AuthTokenEntity?> findAuthToken(
    DatabaseTransactionBase db, {
    String authToken = _missingValue,
    String tokenId = _missingValue,
  }) async {
    if (!identical(authToken, _missingValue)) {
      // What is stored as a hash must not work as a key itself.
      if (authToken.startsWith(_hashPrefix)) {
        return null;
      }
      final hash = hashOfAuthToken(authToken);
      return await _findAuthToken(db, '$_columnToken = @hash', {
            'hash': hash,
          }) ??
          // See [hashStoredTokens]. That can happen right now, so not only the
          // key itself.
          await _findAuthToken(db, '$_columnToken IN (@token, @hash)', {
            'token': authToken,
            'hash': hash,
          });
    }
    if (!identical(tokenId, _missingValue)) {
      return await _findAuthToken(db, '$columnId = @id', {'id': tokenId});
    }
    throw ArgumentError.notNull('either authToken or tokenId must be defined.');
  }

  Future<AuthTokenEntity?> _findAuthToken(
    DatabaseTransactionBase db,
    String where,
    Map<String, Object?> values,
  ) {
    return db
        .query('''
          SELECT $columnId, $columnUserId, $_columnStatus::text, $_isUseDue,
            $columnUserAgent, $_columnWithCode, $_columnIsLost
          FROM $tableAuthToken WHERE $where
          ''', values: values)
        .singleOrNull((row) {
          return AuthTokenEntity(
            id: row[0] as String,
            token: null,
            status: AuthTokenStatus.values.byName(row[2] as String),
            user: UserEntity(id: row[1] as String),
            isUseDue: row[3] as bool,
            userAgent: row[4] as String,
            withCode: row[5] as bool,
            isLost: row[6] as bool,
          );
        });
  }

  Future<EmailConfirmEntity?> findEmailConfirmToken(
    DatabaseTransactionBase db,
    String token,
  ) async {
    return await db
        .query(
          '''SELECT $_columnEmailId,
     $_columnToken, $_columnAuthTokenId, $_columnConfirmedAt 
     FROM $_tableEmailConfirm WHERE $_columnToken = @token ''',
          values: {'token': token},
        )
        .singleOrNull((row) async {
          final email = await findEmailById(db, row[0] as String);
          if (email == null) {
            return null;
          }
          final authToken = row[2] == null
              ? null
              : await findAuthToken(db, tokenId: row[2] as String);
          return EmailConfirmEntity(
            email: email,
            token: row[1] as String,
            authToken: authToken,
            confirmedAt: row[3] as DateTime?,
          );
        });
  }

  Future<EmailEntity?> findEmailById(
    DatabaseTransactionBase db,
    String emailId,
  ) async {
    return db
        .query(
          '''SELECT $columnUserId, $_columnEmailAddress, 
    $_columnConfirmedAt FROM $_tableEmail WHERE $columnId = @id''',
          values: {'id': emailId},
        )
        .singleOrNull((row) {
          return EmailEntity(
            id: emailId,
            emailAddress: row[1] as String,
            user: UserEntity(id: row[0] as String),
            confirmedAt: row[2] as DateTime?,
          );
        });
  }

  /// Creates an account if there is none. Then nobody proved yet that the address
  /// is theirs.
  Future<EmailEntity> findOrInsertUser(
    DatabaseTransactionBase db,
    String email,
  ) async {
    while (true) {
      // Another request can create or delete it at the same time.
      final found =
          await findUserByEmail(db, email) ?? await _insertUser(db, email);
      if (found != null) {
        return found;
      }
    }
  }

  /// Waits for whoever creates the same account. Returns null if that was done.
  Future<EmailEntity?> _insertUser(
    DatabaseTransactionBase db,
    String email,
  ) async {
    email = _normalizeEmail(email);
    final userUuid = cryptoService.createSecureUuid();
    final emailUuid = cryptoService.createSecureUuid();
    await db.executeInsert(tableUser, {columnId: userUuid});
    final inserted = await db.execute(
      '''
      INSERT INTO $_tableEmail ($columnId, $columnUserId, $_columnEmailAddress)
      VALUES (@id, @userId, @email)
      ON CONFLICT ($_columnEmailAddress) DO NOTHING
      ''',
      values: {'id': emailUuid, 'userId': userUuid, 'email': email},
    );
    if (inserted == 0) {
      await db.execute(
        'DELETE FROM $tableUser WHERE $columnId = @id',
        values: {'id': userUuid},
      );
      return null;
    }
    _logger.fine('Inserted new user.');
    return EmailEntity(
      id: emailUuid,
      emailAddress: email,
      user: UserEntity(id: userUuid),
      confirmedAt: null,
    );
  }

  /// Signs in the device with the key [id]. Never brings back one which ended.
  Future<void> activateAuthToken(DatabaseTransactionBase db, String id) async {
    await db.execute(
      '''
      UPDATE $tableAuthToken SET $_columnStatus = @active
      WHERE $columnId = @id AND $_columnStatus = @created
      ''',
      values: {
        'id': id,
        'active': AuthTokenStatus.active.name,
        'created': AuthTokenStatus.created.name,
      },
      expectedResultCount: 1,
    );
  }

  /// How exact the last use of a device is. Otherwise each request would write.
  static const lastUsedPrecision = Duration(hours: 1);
  static final _isUseDue =
      '($_columnLastUsedAt IS NULL OR $_columnLastUsedAt < CURRENT_TIMESTAMP '
      "- INTERVAL '${lastUsedPrecision.inMinutes} minutes')";

  /// Notes that the device with the key [id] is used now, and what it says about
  /// itself, as that changes with an update. Give this a transaction of its own,
  /// or requests of the same device wait for each other.
  Future<void> touchAuthToken(
    DatabaseTransactionBase db,
    String id, {
    required String? userAgent,
  }) => db.execute(
    '''
      UPDATE $tableAuthToken SET
        $_columnLastUsedAt = CURRENT_TIMESTAMP,
        $columnUserAgent = COALESCE(@userAgent, $columnUserAgent)
      WHERE $columnId = @id AND $_isUseDue
      ''',
    values: {'id': id, 'userAgent': userAgent},
  );

  /// The devices which are signed in, the one used last first.
  Future<List<DeviceEntity>> findDevices(
    DatabaseTransactionBase db,
    UserEntity user,
  ) async {
    final result = await db.query(
      '''
      SELECT $columnId, $columnUserAgent,
        $columnCreatedAt AT TIME ZONE current_setting('TimeZone'),
        $_columnLastUsedAt, $_columnWithCode
      FROM $tableAuthToken
      WHERE $columnUserId = @userId AND $_columnStatus = @active
      ORDER BY $_columnLastUsedAt DESC NULLS LAST, $columnCreatedAt DESC
      ''',
      values: {'userId': user.id, 'active': AuthTokenStatus.active.name},
    );
    return [
      for (final row in result) ...[
        DeviceEntity(
          id: row[0] as String,
          userAgent: row[1] as String,
          signedInAt: row[2] as DateTime,
          lastUsedAt: row[3] as DateTime?,
          withCode: row[4] as bool,
        ),
      ],
    ];
  }

  /// The key [id] never works again. It stays in the table, so that the device
  /// can still learn whether it [isLost]. Whoever deletes the account also
  /// deletes what is left of it.
  Future<void> endAuthToken(
    DatabaseTransactionBase db,
    String id, {
    bool isLost = false,
  }) => db.execute(
    '''
        UPDATE $tableAuthToken SET
          $_columnStatus = @disabled, $_columnEndedAt = CURRENT_TIMESTAMP,
          $_columnIsLost = @isLost
        WHERE $columnId = @id AND $_columnStatus <> @disabled
        ''',
    values: {
      'id': id,
      'disabled': AuthTokenStatus.disabled.name,
      'isLost': isLost,
    },
  );

  /// Notes that those [ids] are lost which are signed out and belong to [user].
  Future<void> markLost(
    DatabaseTransactionBase db,
    UserEntity user,
    Set<String> ids,
  ) async {
    for (final id in ids) {
      await db.execute(
        '''
        UPDATE $tableAuthToken SET $_columnIsLost = TRUE
        WHERE $columnId = @id AND $columnUserId = @userId
          AND $_columnStatus = @disabled
        ''',
        values: {
          'id': id,
          'userId': user.id,
          'disabled': AuthTokenStatus.disabled.name,
        },
      );
    }
  }

  /// Since the day before, the server records when a device is used.
  static final firstRecordedUse = DateTime.utc(2026, 12, 29);

  /// Signs out the devices which weren't used for so long.
  static const unusedLifetime = Duration(days: 180);

  /// Ends the keys which nobody used for [unusedLifetime]. That counts from the
  /// last use, from signing in or from [countFrom], whichever is latest. Skips
  /// those which somebody changes right now, as this runs again.
  Future<int> endUnusedAuthTokens(
    DatabaseTransactionBase db, {
    DateTime? countFrom,
  }) => db.execute(
    '''
    UPDATE $tableAuthToken SET
      $_columnStatus = @disabled, $_columnEndedAt = CURRENT_TIMESTAMP
    WHERE $columnId IN (
      SELECT $columnId FROM $tableAuthToken
      WHERE $_columnStatus = @active AND GREATEST(
        $_columnLastUsedAt,
        $columnCreatedAt AT TIME ZONE current_setting('TimeZone'),
        @countFrom
      ) < CURRENT_TIMESTAMP - INTERVAL '${unusedLifetime.inDays} days'
      FOR UPDATE SKIP LOCKED
    )
    ''',
    values: {
      'disabled': AuthTokenStatus.disabled.name,
      'active': AuthTokenStatus.active.name,
      'countFrom': countFrom ?? firstRecordedUse,
    },
  );

  Future<void> confirmEmail(
    DatabaseTransactionBase db,
    EmailEntity email,
    DateTime confirmedAt,
  ) async {
    if (email.confirmedAt == null) {
      await db.executeUpdate(
        _tableEmail,
        set: {_columnConfirmedAt: confirmedAt},
        where: {columnId: email.id},
      );
    }
  }

  /// The address with which somebody signs in to the account of [user].
  Future<EmailEntity?> findEmailOfUser(
    DatabaseTransactionBase db,
    UserEntity user,
  ) => db
      .query(
        '''
        SELECT $columnId, $_columnEmailAddress, $_columnConfirmedAt
        FROM $_tableEmail
        WHERE $columnUserId = @userId AND $_columnConfirmedAt IS NOT NULL
        ORDER BY $columnCreatedAt LIMIT 1
        ''',
        values: {'userId': user.id},
      )
      .singleOrNull(
        (row) => EmailEntity(
          id: row[0] as String,
          emailAddress: row[1] as String,
          user: user,
          confirmedAt: row[2] as DateTime?,
        ),
      );

  /// Replaces the address of [email] with [address], whose mail somebody can
  /// read. What was sent to the one before doesn't work any more.
  Future<void> changeEmailAddress(
    DatabaseTransactionBase db,
    EmailEntity email,
    String address,
  ) async {
    await db.executeUpdate(
      _tableEmail,
      set: {
        _columnEmailAddress: _normalizeEmail(address),
        _columnConfirmedAt: clock.now().toUtc(),
      },
      where: {columnId: email.id},
    );
    await endEmailTokens(db, email);
  }

  /// The links which were sent to [email] don't work any more.
  Future<void> endEmailTokens(
    DatabaseTransactionBase db,
    EmailEntity email,
  ) async {
    final values = {
      'emailId': email.id,
      'stop': [
        EmailTokenPurpose.stopEmailChange.name,
        EmailTokenPurpose.stopDeletion.name,
      ],
    };
    await db.execute('''
      DELETE FROM $_tableEmailConfirm
      WHERE $_columnEmailId = @emailId AND $_columnConfirmedAt IS NULL
        AND $_columnPurpose <> ALL(@stop::text[])
      ''', values: values);
    // The pages of these can still say that it is too late.
    await db.execute('''
      UPDATE $_tableEmailConfirm SET $_columnConfirmedAt = LOCALTIMESTAMP
      WHERE $_columnEmailId = @emailId AND $_columnConfirmedAt IS NULL
        AND $_columnPurpose = ANY(@stop::text[])
      ''', values: values);
  }

  /// Signs out all devices of [user], also those which are not signed in yet.
  Future<void> endAllAuthTokens(DatabaseTransactionBase db, UserEntity user) =>
      db.execute(
        '''
        UPDATE $tableAuthToken SET
          $_columnStatus = @disabled, $_columnEndedAt = CURRENT_TIMESTAMP
        WHERE $columnUserId = @userId AND $_columnStatus <> @disabled
        ''',
        values: {'userId': user.id, 'disabled': AuthTokenStatus.disabled.name},
      );

  Future<SystemStatusUser> countUsers(DatabaseTransactionBase db) async {
    final confirmed = await db
        .query(
          'SELECT COUNT(*), COUNT(distinct user_id) '
          ' FROM $_tableEmail WHERE $_columnConfirmedAt IS NOT NULL',
        )
        .single;
    final unconfirmed = await db
        .query(
          'SELECT COUNT(*) FROM $_tableEmail'
          ' WHERE $_columnConfirmedAt IS NULL',
        )
        .single;
    return SystemStatusUser(
      emailConfirmed: confirmed[0] as int,
      userConfirmed: confirmed[1] as int,
      emailUnconfirmed: unconfirmed[0] as int,
    );
  }

  Future<List<UserEmail>> findEmailsByUser(
    DatabaseTransactionBase db,
    UserEntity user,
  ) async {
    final result = await db.query(
      'SELECT $_columnEmailAddress, $_columnConfirmedAt FROM $_tableEmail WHERE $columnUserId = @userId',
      values: {'userId': user.id},
    );
    return result
        .map(
          (e) =>
              UserEmail(address: e[0] as String, confirmedAt: e[1] as DateTime),
        )
        .toList(growable: false);
  }

  Future<DbUpdateTracker> deleteUserAndAllReferences(
    DatabaseTransactionBase db,
    EmailEntity email,
  ) async {
    final user = email.user;
    final ret = DbUpdateTracker('user');
    await ret.track(
      _tableEmailConfirm,
      () async => await db.query(
        'DELETE FROM $_tableEmailConfirm WHERE $_columnEmailId IN (SELECT $columnId FROM $_tableEmail WHERE $columnUserId = @userId)',
        values: {'userId': user.id},
      ),
    );
    await ret.track(
      _tableEmail,
      () async => await db.query(
        'DELETE FROM $_tableEmail WHERE $columnUserId = @userId',
        values: {'userId': user.id},
      ),
    );
    await ret.track(
      tableAuthToken,
      () async => db.query(
        'DELETE FROM $tableAuthToken WHERE $columnUserId = @userId',
        values: {'userId': user.id},
      ),
    );
    final now = clock.now().toUtc();
    final deletedByEmailBytes = utf8.encode(email.emailAddress);
    final deletedBySha = sha256.convert(deletedByEmailBytes);
    await db.executeUpdate(
      tableUser,
      set: {columnDeletedAt: now, _columnDeletedBy: deletedBySha.toString()},
      where: {columnId: user.id},
    );
    return ret;
  }
}

class AuthTokenEntity({
  required final String id,

  /// The key itself. Only known right after it was made.
  required final String? token,
  required final AuthTokenStatus status,
  required final UserEntity user,

  /// What the device says about itself, see `deviceSystem`.
  required final String userAgent,

  /// Whether the last use on record is so old that this one has to be noted.
  final bool isUseDue = false,

  /// Whether the device signed in with a code.
  final bool withCode = false,

  /// Whether it was reported as lost when it was signed out.
  final bool isLost = false,
}) {
  /// Whether the right code was typed there, but the account is closed. Then the
  /// key can only take the account back or erase it.
  bool get waitsForClosedAccount =>
      withCode && status == AuthTokenStatus.created;
}

/// A device which is signed in. Its [id] is the one of its [AuthTokenEntity].
class DeviceEntity({
  required final String id,
  required final String userAgent,
  required final DateTime signedInAt,
  required final DateTime? lastUsedAt,
  required final bool withCode,
});

class UserEntity({required final String id}) {
  @override
  bool operator ==(Object other) => other is UserEntity && id == other.id;

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() => 'UserEntity{id: $id}';
}

class EmailEntity({
  required final String id,
  required final String emailAddress,
  required final UserEntity user,
  required final DateTime? confirmedAt,
});

class EmailConfirmEntity({
  required final EmailEntity email,
  required final String token,
  required final AuthTokenEntity? authToken,
  required final DateTime? confirmedAt,
});
