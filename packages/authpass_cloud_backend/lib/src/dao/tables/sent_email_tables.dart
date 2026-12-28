import 'dart:convert';

import 'package:authpass_cloud_backend/src/env/config.dart';
import 'package:crypto/crypto.dart';
import 'package:meta/meta.dart';
import 'package:postgres_utils/postgres_utils.dart';

/// Counts the emails which anybody asked for without being signed in, also those
/// which are not sent because there is no account. Knows the recipients and
/// senders only as a hash, and only for [window].
class SentEmailTable extends TableBase with TableConstants {
  static const _tableSentEmail = 'sent_email';
  static const _columnRecipientHash = 'recipient_hash';

  /// Is null if it isn't known who asked for the email.
  static const _columnSenderHash = 'sender_hash';

  static const window = Duration(days: 1);
  static const _window = "INTERVAL '1 day'";
  static const _hour = "INTERVAL '1 hour'";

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

  Future<void> migrate22(DatabaseTransactionBase db) async {
    await db.execute('''
    ALTER TABLE $_tableSentEmail ADD COLUMN $_columnSenderHash VARCHAR NULL;
    CREATE INDEX ON $_tableSentEmail ($_columnSenderHash, $columnCreatedAt);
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
  /// counts nothing and returns when the next one can be sent. Without
  /// [senderHash], the limits for a sender don't apply.
  ///
  /// Has to run in a transaction which is not undone if sending fails.
  Future<DateTime?> add(
    DatabaseTransactionBase db,
    String address, {
    required String? senderHash,
    required EmailLimitConfig limits,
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
          OFFSET ${limits.perAddress - 1} LIMIT 1),
        (SELECT $columnCreatedAt + $_window FROM $_tableSentEmail
          ORDER BY $columnCreatedAt DESC
          OFFSET ${limits.inTotal - 1} LIMIT 1),
        (SELECT $columnCreatedAt + $_window FROM $_tableSentEmail
          WHERE $_columnSenderHash = @sender AND $_columnRecipientHash = @hash
          ORDER BY $columnCreatedAt DESC
          OFFSET ${limits.perSenderAndAddress - 1} LIMIT 1),
        ${_nextAddressAt(_window, limits.addressesPerSender)},
        ${_nextAddressAt(_hour, limits.addressesPerSenderAndHour)}
      )
      ''',
                  values: {'hash': hash, 'sender': senderHash},
                )
                .singleOrNull((row) => row[0])
            as DateTime?;
    if (nextAt == null) {
      await db.execute(
        'INSERT INTO $_tableSentEmail '
        '($_columnRecipientHash, $_columnSenderHash) VALUES (@hash, @sender)',
        values: {'hash': hash, 'sender': senderHash},
      );
    }
    return nextAt;
  }

  /// When the sender can write to one more address, or null if that is possible
  /// now. Never counts the address of this email, as it can be one of them.
  String _nextAddressAt(String window, int limit) =>
      '''
      (SELECT MAX($columnCreatedAt) + $window FROM $_tableSentEmail
        WHERE $_columnSenderHash = @sender AND $_columnRecipientHash <> @hash
          AND $columnCreatedAt > CURRENT_TIMESTAMP - $window
        GROUP BY $_columnRecipientHash
        ORDER BY MAX($columnCreatedAt) DESC
        OFFSET ${limit - 1} LIMIT 1)''';

  /// How many emails count at the moment, and for how many of them it isn't
  /// known who asked.
  Future<({int all, int withoutSender})> count(
    DatabaseTransactionBase db,
  ) async {
    final row = (await db.query(
      'SELECT COUNT(*), COUNT(*) FILTER (WHERE $_columnSenderHash IS NULL) '
      'FROM $_tableSentEmail '
      'WHERE $columnCreatedAt > CURRENT_TIMESTAMP - $_window',
    )).single;
    return (all: row[0]! as int, withoutSender: row[1]! as int);
  }
}
