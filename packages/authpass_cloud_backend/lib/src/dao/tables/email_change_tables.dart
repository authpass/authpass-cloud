import 'package:authpass_cloud_backend/src/dao/tables/user_tables.dart';
import 'package:postgres_utils/postgres_utils.dart';

/// The accounts whose address is going to change, because nobody confirmed that
/// with the current one. It isn't next to the current one in the table of
/// addresses, as every address there can be used.
class EmailChangeTable extends TableBase with TableConstants {
  static const _tableEmailChange = 'user_email_change';
  static const _columnUserId = UserTable.columnUserId;

  /// The new one. Somebody proved that they can read its mail.
  static const _columnEmailAddress = 'email_address';

  /// The device which asked.
  static const _columnAuthTokenId = 'auth_token_id';
  static const _columnChangesAt = 'changes_at';

  static const waitingTime = Duration(days: 3);

  @override
  List<String> get tables => [_tableEmailChange];

  Future<void> createTables(DatabaseTransactionBase db) async {
    await db.execute('''
    CREATE TABLE $_tableEmailChange (
      $_columnUserId uuid PRIMARY KEY
        REFERENCES ${UserTable.tableUser} ($columnId),
      $_columnEmailAddress VARCHAR NOT NULL,
      $_columnAuthTokenId uuid NOT NULL
        REFERENCES ${UserTable.tableAuthToken} ($columnId),
      $columnCreatedAt TIMESTAMP WITH TIME ZONE NOT NULL
        DEFAULT CURRENT_TIMESTAMP,
      $_columnChangesAt TIMESTAMP WITH TIME ZONE NOT NULL
    );
    CREATE INDEX ON $_tableEmailChange ($_columnEmailAddress);
    ''');
  }

  /// Starts to wait. An account waits for only one address, so this replaces an
  /// earlier one.
  Future<void> start(
    DatabaseTransactionBase db,
    AuthTokenEntity device,
    String address,
  ) => db.execute(
    '''
    INSERT INTO $_tableEmailChange ($_columnUserId, $_columnEmailAddress,
      $_columnAuthTokenId, $_columnChangesAt)
    VALUES (@userId, @address, @authTokenId,
      CURRENT_TIMESTAMP + INTERVAL '${waitingTime.inDays} days')
    ON CONFLICT ($_columnUserId) DO UPDATE SET
      $_columnEmailAddress = EXCLUDED.$_columnEmailAddress,
      $_columnAuthTokenId = EXCLUDED.$_columnAuthTokenId,
      $columnCreatedAt = EXCLUDED.$columnCreatedAt,
      $_columnChangesAt = EXCLUDED.$_columnChangesAt
    ''',
    values: {
      'userId': device.user.id,
      'address': address,
      'authTokenId': device.id,
    },
  );

  Future<EmailChangeEntity?> find(
    DatabaseTransactionBase db,
    UserEntity user,
  ) async {
    final found = await _find(db, 'c.$_columnUserId = @userId', {
      'userId': user.id,
    });
    return found.singleOrNull;
  }

  /// Those which waited long enough. With [address], only the ones to that.
  Future<List<EmailChangeEntity>> findDue(
    DatabaseTransactionBase db, {
    String? address,
  }) => _find(
    db,
    '''
    c.$_columnChangesAt <= CURRENT_TIMESTAMP
      AND (@address::varchar IS NULL OR c.$_columnEmailAddress = @address)
    ''',
    {'address': address},
  );

  Future<List<EmailChangeEntity>> _find(
    DatabaseTransactionBase db,
    String where,
    Map<String, Object?> values,
  ) async => [
    for (final row in await db.query('''
      SELECT c.$_columnUserId, c.$_columnEmailAddress, c.$_columnAuthTokenId,
        a.${UserTable.columnUserAgent}, c.$columnCreatedAt, c.$_columnChangesAt
      FROM $_tableEmailChange c
      INNER JOIN ${UserTable.tableAuthToken} a
        ON a.$columnId = c.$_columnAuthTokenId
      WHERE $where
      ORDER BY c.$_columnChangesAt
      ''', values: values)) ...[
      EmailChangeEntity(
        user: UserEntity(id: row[0] as String),
        address: row[1] as String,
        authTokenId: row[2] as String,
        userAgent: row[3] as String,
        requestedAt: row[4] as DateTime,
        changesAt: row[5] as DateTime,
      ),
    ],
  ];

  /// Returns true only once, and only if the [change] is due and still the same.
  Future<bool> finish(
    DatabaseTransactionBase db,
    EmailChangeEntity change,
  ) async =>
      await db.execute(
        '''
        DELETE FROM $_tableEmailChange
        WHERE $_columnUserId = @userId AND $_columnEmailAddress = @address
          AND $_columnChangesAt <= CURRENT_TIMESTAMP
        ''',
        values: {'userId': change.user.id, 'address': change.address},
      ) ==
      1;

  /// Returns whether [user] was waiting for another address. If [deviceIds] are
  /// given, only looks at what one of these asked for.
  Future<bool> stop(
    DatabaseTransactionBase db,
    UserEntity user, {
    Set<String>? deviceIds,
  }) async =>
      await db.execute(
        '''
        DELETE FROM $_tableEmailChange
        WHERE $_columnUserId = @userId AND (
          @deviceIds::text[] IS NULL
            OR $_columnAuthTokenId::text = ANY(@deviceIds::text[]))
        ''',
        values: {'userId': user.id, 'deviceIds': deviceIds?.toList()},
      ) >
      0;
}

class EmailChangeEntity({
  required final UserEntity user,

  /// The new one.
  required final String address,

  /// Which device asked, and what it says about itself.
  required final String authTokenId,
  required final String userAgent,
  required final DateTime requestedAt,
  required final DateTime changesAt,
});
