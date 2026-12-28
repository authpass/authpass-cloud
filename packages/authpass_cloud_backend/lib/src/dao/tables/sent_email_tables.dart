import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:meta/meta.dart';
import 'package:postgres_utils/postgres_utils.dart';

/// Counts the emails which anybody asked for without being signed in, also those
/// which are not sent because there is no account. Knows the recipients only as
/// a hash, and only for [window].
class SentEmailTable extends TableBase with TableConstants {
  static const _tableSentEmail = 'sent_email';
  static const _columnRecipientHash = 'recipient_hash';

  static const window = Duration(days: 1);
  static const _window = "INTERVAL '1 day'";

  /// Any number which no other lock of this database uses.
  static const _lock = 20;

  @override
  List<String> get tables => [_tableSentEmail];

  Future<void> createTables(DatabaseTransactionBase db) async {
    await db.execute('''
    CREATE TABLE $_tableSentEmail (
      $columnCreatedAt TIMESTAMP WITH TIME ZONE NOT NULL
        DEFAULT CURRENT_TIMESTAMP,
      $_columnRecipientHash VARCHAR NOT NULL
    );
    CREATE INDEX ON $_tableSentEmail ($columnCreatedAt);
    CREATE INDEX ON $_tableSentEmail ($_columnRecipientHash, $columnCreatedAt);
    ''');
  }

  /// Several addresses which end up in the same mailbox count as one.
  @visibleForTesting
  static String mailboxOf(String address) {
    final lower = address.toLowerCase();
    final at = lower.lastIndexOf('@');
    final plus = lower.indexOf('+');
    final name = lower.substring(0, plus > 0 && plus < at ? plus : at);
    final domain = lower.substring(at + 1);
    return _ignoresDots.contains(domain)
        ? '${name.replaceAll('.', '')}@gmail.com'
        : '$name@$domain';
  }

  /// Both are Gmail, where a.b@ is the same as ab@.
  static const _ignoresDots = {'gmail.com', 'googlemail.com'};

  /// Forgets what is older than [window].
  Future<void> cleanup(DatabaseTransactionBase db) => db.execute(
    'DELETE FROM $_tableSentEmail '
    'WHERE $columnCreatedAt <= CURRENT_TIMESTAMP - $_window',
  );

  /// Counts an email to [address] and returns null. If there were too many,
  /// counts nothing and returns when the next one can be sent.
  ///
  /// Has to run in a transaction which is not undone if sending fails.
  Future<DateTime?> add(
    DatabaseTransactionBase db,
    String address, {
    required int limitPerAddress,
    required int limitInTotal,
  }) async {
    final hash = sha256.convert(utf8.encode(mailboxOf(address))).toString();
    // Otherwise requests which arrive together would not see each other.
    await db.query('SELECT pg_advisory_xact_lock($_lock)');
    await cleanup(db);
    final nextAt =
        await db
                .query(
                  '''
      SELECT GREATEST(
        (SELECT $columnCreatedAt + $_window FROM $_tableSentEmail
          WHERE $_columnRecipientHash = @hash
          ORDER BY $columnCreatedAt DESC
          OFFSET ${limitPerAddress - 1} LIMIT 1),
        (SELECT $columnCreatedAt + $_window FROM $_tableSentEmail
          ORDER BY $columnCreatedAt DESC
          OFFSET ${limitInTotal - 1} LIMIT 1)
      )
      ''',
                  values: {'hash': hash},
                )
                .singleOrNull((row) => row[0])
            as DateTime?;
    if (nextAt == null) {
      await db.execute(
        'INSERT INTO $_tableSentEmail ($_columnRecipientHash) VALUES (@hash)',
        values: {'hash': hash},
      );
    }
    return nextAt;
  }

  /// How many emails count at the moment.
  Future<int> count(DatabaseTransactionBase db) async =>
      (await db.query(
            'SELECT COUNT(*) FROM $_tableSentEmail '
            'WHERE $columnCreatedAt > CURRENT_TIMESTAMP - $_window',
          )).single[0]!
          as int;
}
