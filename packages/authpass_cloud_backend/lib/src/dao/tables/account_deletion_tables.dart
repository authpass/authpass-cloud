import 'package:authpass_cloud_backend/src/dao/tables/user_tables.dart';
import 'package:authpass_cloud_backend/src/util/language.dart';
import 'package:postgres_utils/postgres_utils.dart';

/// The accounts which are going to be closed, and those which are closed until
/// they are erased. A closed account keeps everything, but nobody gets to it.
class AccountDeletionTable extends TableBase with TableConstants {
  static const _tableAccountDeletion = 'user_account_deletion';
  static const _columnUserId = UserTable.columnUserId;

  /// The device which asked. Null if it was the web page.
  static const _columnAuthTokenId = 'auth_token_id';

  /// When it closes, unless somebody stops it.
  static const _columnClosesAt = 'closes_at';

  /// Null while it waits.
  static const _columnClosedAt = 'closed_at';

  /// In which language to say that the account is closed. Null if nobody waited
  /// for that.
  static const _columnLanguage = 'language';

  /// How long an account waits if nobody confirmed that with a code.
  static const waitingTime = Duration(days: 3);

  /// How long somebody can take a closed account back.
  static const restoreTime = Duration(days: 7);

  static final _erasesAt =
      "$_columnClosesAt + INTERVAL '${restoreTime.inHours} hours'";

  /// Whether the account with the id in [userColumn] isn't closed.
  static String isOpen(String userColumn) =>
      '''
      NOT EXISTS (
        SELECT 1 FROM $_tableAccountDeletion closed
        WHERE closed.$_columnUserId = $userColumn
          AND closed.$_columnClosedAt IS NOT NULL
      )''';

  @override
  List<String> get tables => [_tableAccountDeletion];

  Future<void> createTables(DatabaseTransactionBase db) async {
    await db.execute('''
    CREATE TABLE $_tableAccountDeletion (
      $_columnUserId uuid PRIMARY KEY
        REFERENCES ${UserTable.tableUser} ($columnId),
      $_columnAuthTokenId uuid NULL
        REFERENCES ${UserTable.tableAuthToken} ($columnId),
      $columnCreatedAt TIMESTAMP WITH TIME ZONE NOT NULL
        DEFAULT CURRENT_TIMESTAMP,
      $_columnClosesAt TIMESTAMP WITH TIME ZONE NOT NULL,
      $_columnClosedAt TIMESTAMP WITH TIME ZONE NULL,
      $_columnLanguage VARCHAR NULL
    );
    ''');
  }

  /// Starts to wait. Returns false if the account waits already, as asking again
  /// must not take longer.
  Future<bool> start(
    DatabaseTransactionBase db,
    AuthTokenEntity device, {
    required Language language,
  }) async =>
      await db.execute(
        '''
        INSERT INTO $_tableAccountDeletion ($_columnUserId, $_columnAuthTokenId,
          $_columnClosesAt, $_columnLanguage)
        VALUES (@userId, @authTokenId,
          CURRENT_TIMESTAMP + INTERVAL '${waitingTime.inHours} hours', @language)
        ON CONFLICT ($_columnUserId) DO NOTHING
        ''',
        values: {
          'userId': device.user.id,
          'authTokenId': device.id,
          'language': language.name,
        },
      ) ==
      1;

  /// Closes the account of [user] now. Does nothing if it is closed already.
  Future<void> close(DatabaseTransactionBase db, UserEntity user) => db.execute(
    '''
    INSERT INTO $_tableAccountDeletion AS d ($_columnUserId, $_columnClosesAt,
      $_columnClosedAt)
    VALUES (@userId, CURRENT_TIMESTAMP, CURRENT_TIMESTAMP)
    ON CONFLICT ($_columnUserId) DO UPDATE SET
      $_columnClosesAt = EXCLUDED.$_columnClosesAt,
      $_columnClosedAt = EXCLUDED.$_columnClosedAt
    WHERE d.$_columnClosedAt IS NULL
    ''',
    values: {'userId': user.id},
  );

  Future<AccountDeletionEntity?> find(
    DatabaseTransactionBase db,
    UserEntity user,
  ) async {
    final found = await _find(db, 'd.$_columnUserId = @userId', {
      'userId': user.id,
    });
    return found.singleOrNull;
  }

  /// Those which have to be closed or erased now.
  Future<List<AccountDeletionEntity>> findDue(DatabaseTransactionBase db) =>
      _find(db, '''
        CASE WHEN d.$_columnClosedAt IS NULL THEN d.$_columnClosesAt
          ELSE d.$_erasesAt END <= CURRENT_TIMESTAMP
        ''', {});

  Future<List<AccountDeletionEntity>> _find(
    DatabaseTransactionBase db,
    String where,
    Map<String, Object?> values,
  ) async => [
    for (final row in await db.query('''
      SELECT d.$_columnUserId::text, d.$_columnAuthTokenId::text,
        a.${UserTable.columnUserAgent}, d.$columnCreatedAt, d.$_columnClosesAt,
        d.$_erasesAt, d.$_columnClosedAt IS NOT NULL,
        CASE WHEN d.$_columnClosedAt IS NULL THEN d.$_columnClosesAt
          ELSE d.$_erasesAt END <= CURRENT_TIMESTAMP, d.$_columnLanguage
      FROM $_tableAccountDeletion d
      LEFT JOIN ${UserTable.tableAuthToken} a
        ON a.$columnId = d.$_columnAuthTokenId
      WHERE $where
      ORDER BY d.$_columnClosesAt
      ''', values: values)) ...[
      AccountDeletionEntity(
        user: UserEntity(id: row[0] as String),
        authTokenId: row[1] as String?,
        userAgent: row[2] as String?,
        requestedAt: row[3] as DateTime,
        closesAt: row[4] as DateTime,
        erasesAt: row[5] as DateTime,
        isClosed: row[6] as bool,
        isDue: row[7] as bool,
        language: Language.values.asNameMap()[row[8] as String?] ?? Language.en,
      ),
    ],
  ];

  /// Keeps the account of [user], if it isn't closed yet. Returns whether it was
  /// waiting. If [deviceIds] are given, only if one of these asked.
  Future<bool> stop(
    DatabaseTransactionBase db,
    UserEntity user, {
    Set<String>? deviceIds,
  }) async =>
      await db.execute(
        '''
        DELETE FROM $_tableAccountDeletion
        WHERE $_columnUserId = @userId AND $_columnClosedAt IS NULL AND (
          @deviceIds::text[] IS NULL
            OR $_columnAuthTokenId::text = ANY(@deviceIds::text[]))
        ''',
        values: {'userId': user.id, 'deviceIds': deviceIds?.toList()},
      ) >
      0;

  /// Forgets the deletion, also of a closed account. For taking it back, and for
  /// erasing it.
  Future<void> remove(DatabaseTransactionBase db, UserEntity user) =>
      db.execute(
        'DELETE FROM $_tableAccountDeletion WHERE $_columnUserId = @userId',
        values: {'userId': user.id},
      );
}

class AccountDeletionEntity({
  required final UserEntity user,

  /// Which device asked, and what it says about itself. Null if none did.
  required final String? authTokenId,
  required final String? userAgent,
  required final DateTime requestedAt,

  /// For a closed account, when that happened.
  required final DateTime closesAt,
  required final DateTime erasesAt,
  required final bool isClosed,

  /// Whether it has to be closed now, or erased if it is closed already.
  required final bool isDue,

  /// The one of the device which asked.
  required final Language language,
});
