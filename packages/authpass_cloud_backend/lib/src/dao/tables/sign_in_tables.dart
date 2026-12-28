import 'dart:convert';

import 'package:authpass_cloud_backend/src/dao/tables/user_tables.dart';
import 'package:authpass_cloud_backend/src/service/crypto_service.dart';
import 'package:crypto/crypto.dart';
import 'package:postgres_utils/postgres_utils.dart';

/// What came out of trying a code. The names are part of the API.
enum SignInState {
  /// The code is right. It still has to be used, see [SignInTable.use].
  right,
  wrongCode,

  /// It had its time. Trying then doesn't count.
  expired,

  /// Used, replaced, tried too often, or never known.
  ended,
}

/// What a code is for. It works for nothing else. The names are stored.
enum CodePurpose {
  signIn,

  /// Goes to an address which an account wants to have.
  newAddress,

  /// Goes to the address of the account, before it changes.
  changeAddress,

  /// Goes to the address of the account, before that is closed.
  deleteAccount,
}

/// Somebody who waits for a code from an email. Whoever asks gets a secret, and
/// the code only works together with it. The account doesn't have to exist, and
/// nothing is created for it before the code was right.
class SignInTable({required final CryptoService cryptoService})
    extends TableBase
    with TableConstants {
  static const _tableSignIn = 'sign_in';
  static const _columnSecretHash = 'secret_hash';
  static const _columnLinkId = 'link_id';

  /// The address and the code are only there while the code works, or until the
  /// next cleanup.
  static const _columnEmailAddress = 'email_address';
  static const _columnCode = 'code';
  static const _columnEmailHash = 'email_hash';
  static const _columnWrongTries = 'wrong_tries';
  static const _columnExpiresAt = 'expires_at';
  static const _columnEndedAt = 'ended_at';
  static const _columnPurpose = 'purpose';

  /// Who asked. Null for signing in, as nobody knows that yet.
  static const _columnUserId = UserTable.columnUserId;

  static const _tableWrongTries = 'sign_in_wrong_tries';
  static const _columnLastAt = 'last_at';

  static const lifetime = Duration(minutes: 10);
  static const maxTries = 5;

  /// After so many wrong codes in a row for one address, its codes are longer
  /// until somebody signs in. So nobody gets locked out.
  static const triesBeforeLongCode = 20;
  static const _codeLength = 6;
  static const _longCodeLength = 10;

  /// How long an address counts as one with wrong tries. As a hash.
  static const _wrongTriesWindow = "INTERVAL '30 days'";

  /// How long a request is kept to be counted, without address and code.
  static const _window = "INTERVAL '1 day'";

  /// For how many new addresses an account can ask for a code within [_window].
  static const newAddressesPerAccount = 5;

  /// If there are so many addresses with so many wrong codes, somebody is
  /// guessing.
  static const _unusualAddresses = 10;
  static const _unusualTries = 3;

  /// Any number which no other lock with two numbers uses.
  static const _lock = 25;

  static final _newExpiry =
      "CURRENT_TIMESTAMP + INTERVAL '${lifetime.inMinutes} minutes'";

  @override
  List<String> get tables => [_tableSignIn, _tableWrongTries];

  Future<void> createTables(DatabaseTransactionBase db) async {
    await db.execute('''
    CREATE TABLE $_tableSignIn (
      $_columnSecretHash VARCHAR PRIMARY KEY,
      $_columnLinkId VARCHAR NOT NULL,
      $_columnEmailHash VARCHAR NOT NULL,
      $_columnEmailAddress VARCHAR NULL,
      $_columnCode VARCHAR NULL,
      $_columnWrongTries INT NOT NULL DEFAULT 0,
      $columnCreatedAt TIMESTAMP WITH TIME ZONE NOT NULL
        DEFAULT CURRENT_TIMESTAMP,
      $_columnExpiresAt TIMESTAMP WITH TIME ZONE NOT NULL,
      $_columnEndedAt TIMESTAMP WITH TIME ZONE NULL
    );
    CREATE INDEX ON $_tableSignIn ($columnCreatedAt);
    CREATE TABLE $_tableWrongTries (
      $_columnEmailHash VARCHAR PRIMARY KEY,
      $_columnWrongTries INT NOT NULL,
      $_columnLastAt TIMESTAMP WITH TIME ZONE NOT NULL
    );
    ''');
  }

  Future<void> migrate27(DatabaseTransactionBase db) async {
    // The default stays, as the previous version still runs during an update.
    await db.execute('''
    ALTER TABLE $_tableSignIn
      ADD COLUMN $_columnPurpose VARCHAR
        NOT NULL DEFAULT '${CodePurpose.signIn.name}',
      ADD COLUMN $_columnUserId uuid NULL
        REFERENCES ${UserTable.tableUser} ($columnId);
    ''');
  }

  static String _hash(String value) =>
      sha256.convert(utf8.encode(value)).toString();

  static String _emailHash(String email) => _hash(email.toLowerCase());

  /// Until the end of the transaction, nobody else can sign in with a code for
  /// [email]. Otherwise two of them could create the account.
  Future<void> lockEmail(DatabaseTransactionBase db, String email) async {
    await db.query(
      'SELECT pg_advisory_xact_lock($_lock, hashtext(@hash))',
      values: {'hash': _emailHash(email)},
    );
  }

  /// Makes a code for [email], and a secret for whoever asked. That is [user],
  /// unless it is for signing in.
  Future<SignInRequestEntity> insert(
    DatabaseTransactionBase db,
    String email, {
    CodePurpose purpose = CodePurpose.signIn,
    UserEntity? user,
  }) async {
    final request = SignInRequestEntity(
      secret: cryptoService.createSecureToken(type: TokenType.emailConfirm),
      linkId: cryptoService.createSecureToken(
        length: 16,
        type: TokenType.emailConfirm,
      ),
      code: cryptoService.createCode(
        await _needsLongCode(db, email) ? _longCodeLength : _codeLength,
      ),
    );
    await db.execute(
      '''
      INSERT INTO $_tableSignIn ($_columnSecretHash, $_columnLinkId,
        $_columnEmailHash, $_columnEmailAddress, $_columnCode, $_columnExpiresAt,
        $_columnPurpose, $_columnUserId)
      VALUES (@secretHash, @linkId, @emailHash, @email, @code, $_newExpiry,
        @purpose, @userId)
      ''',
      values: {
        'secretHash': _hash(request.secret),
        'linkId': request.linkId,
        'emailHash': _emailHash(email),
        'email': email.toLowerCase(),
        'code': request.code,
        'purpose': purpose.name,
        'userId': user?.id,
      },
    );
    return request;
  }

  Future<bool> _needsLongCode(DatabaseTransactionBase db, String email) async {
    final tries = await db
        .query(
          '''
          SELECT $_columnWrongTries FROM $_tableWrongTries
          WHERE $_columnEmailHash = @hash
            AND $_columnLastAt > CURRENT_TIMESTAMP - $_wrongTriesWindow
          ''',
          values: {'hash': _emailHash(email)},
        )
        .singleOrNull((row) => row[0] as int);
    return tries != null && tries >= triesBeforeLongCode;
  }

  /// Whether [user] asked for too many new addresses. Then returns when that is
  /// possible again. Lock the user before, or requests which arrive together
  /// don't see each other.
  Future<DateTime?> nextNewAddressAt(
    DatabaseTransactionBase db,
    UserEntity user,
  ) => db
      .query(
        '''
        SELECT $columnCreatedAt + $_window FROM $_tableSignIn
        WHERE $_columnUserId = @userId AND $_columnPurpose = @purpose
          AND $columnCreatedAt > CURRENT_TIMESTAMP - $_window
        ORDER BY $columnCreatedAt DESC
        OFFSET ${newAddressesPerAccount - 1} LIMIT 1
        ''',
        values: {'userId': user.id, 'purpose': CodePurpose.newAddress.name},
      )
      .singleOrNull((row) => row[0] as DateTime);

  /// Gives the request with this [secret] its full time again, if it still waits
  /// for a code to [email]. Otherwise ends it and returns null.
  Future<SignInRequestEntity?> renewOrEnd(
    DatabaseTransactionBase db,
    String secret,
    String email, {
    CodePurpose purpose = CodePurpose.signIn,
    UserEntity? user,
  }) async {
    final renewed = await db
        .query(
          '''
          UPDATE $_tableSignIn SET $_columnExpiresAt = $_newExpiry
          WHERE $_columnSecretHash = @secretHash AND $_works
            AND $_columnEmailAddress = @email AND $_columnPurpose = @purpose
            AND $_columnUserId IS NOT DISTINCT FROM @userId::uuid
          RETURNING $_columnLinkId, $_columnCode
          ''',
          values: {
            'secretHash': _hash(secret),
            'email': email.toLowerCase(),
            'purpose': purpose.name,
            'userId': user?.id,
          },
        )
        .singleOrNull(
          (row) => SignInRequestEntity(
            secret: secret,
            linkId: row[0] as String,
            code: row[1] as String,
          ),
        );
    if (renewed == null) {
      await _end(db, _hash(secret));
    }
    return renewed;
  }

  static const _works =
      '$_columnEndedAt IS NULL AND $_columnExpiresAt > CURRENT_TIMESTAMP';

  static const _forget = '$_columnEmailAddress = NULL, $_columnCode = NULL';

  Future<void> _end(DatabaseTransactionBase db, String secretHash) =>
      db.execute(
        '''
        UPDATE $_tableSignIn
        SET $_columnEndedAt = CURRENT_TIMESTAMP, $_forget
        WHERE $_columnSecretHash = @secretHash AND $_columnEndedAt IS NULL
        ''',
        values: {'secretHash': secretHash},
      );

  /// Counts the try if the [code] is wrong. Has to run in a transaction which is
  /// not undone afterwards.
  Future<({SignInState state, int triesLeft})> check(
    DatabaseTransactionBase db, {
    required String secret,
    required String code,
    CodePurpose purpose = CodePurpose.signIn,
    UserEntity? user,
  }) async {
    final secretHash = _hash(secret);
    // Tries which arrive together wait for each other here.
    final found = await db
        .query(
          '''
          SELECT $_columnCode, $_columnEmailHash, $_columnWrongTries,
            $_columnEndedAt IS NULL,
            $_columnExpiresAt > CURRENT_TIMESTAMP
          FROM $_tableSignIn
          WHERE $_columnSecretHash = @secretHash AND $_columnPurpose = @purpose
            AND $_columnUserId IS NOT DISTINCT FROM @userId::uuid
          FOR UPDATE
          ''',
          values: {
            'secretHash': secretHash,
            'purpose': purpose.name,
            'userId': user?.id,
          },
        )
        .singleOrNull(
          (row) => (
            code: row[0] as String?,
            emailHash: row[1] as String,
            wrongTries: row[2] as int,
            isOpen: row[3] as bool,
            hasTime: row[4] as bool,
          ),
        );
    if (found == null || !found.isOpen) {
      return (state: SignInState.ended, triesLeft: 0);
    }
    if (!found.hasTime || found.code == null) {
      return (state: SignInState.expired, triesLeft: 0);
    }
    if (found.code == code) {
      return (state: SignInState.right, triesLeft: maxTries - found.wrongTries);
    }
    await db.execute(
      '''
      UPDATE $_tableSignIn SET $_columnWrongTries = $_columnWrongTries + 1
      WHERE $_columnSecretHash = @secretHash
      ''',
      values: {'secretHash': secretHash},
    );
    await db.execute(
      '''
      INSERT INTO $_tableWrongTries AS t
        ($_columnEmailHash, $_columnWrongTries, $_columnLastAt)
      VALUES (@emailHash, 1, CURRENT_TIMESTAMP)
      ON CONFLICT ($_columnEmailHash) DO UPDATE SET
        $_columnWrongTries = t.$_columnWrongTries + 1,
        $_columnLastAt = CURRENT_TIMESTAMP
      ''',
      values: {'emailHash': found.emailHash},
    );
    final triesLeft = maxTries - found.wrongTries - 1;
    if (triesLeft <= 0) {
      await _end(db, secretHash);
      return (state: SignInState.ended, triesLeft: 0);
    }
    return (state: SignInState.wrongCode, triesLeft: triesLeft);
  }

  /// Ends the request and returns its address, if the [code] is right. Works only
  /// once, also if several requests arrive at the same time.
  Future<String?> use(
    DatabaseTransactionBase db, {
    required String secret,
    required String code,
    CodePurpose purpose = CodePurpose.signIn,
    UserEntity? user,
  }) => db
      .query(
        '''
        UPDATE $_tableSignIn s
        SET $_columnEndedAt = CURRENT_TIMESTAMP, $_forget
        FROM (
          SELECT $_columnSecretHash, $_columnEmailAddress FROM $_tableSignIn
          WHERE $_columnSecretHash = @secretHash AND $_works
            AND $_columnCode = @code AND $_columnPurpose = @purpose
            AND $_columnUserId IS NOT DISTINCT FROM @userId::uuid
          FOR UPDATE
        ) waiting
        WHERE s.$_columnSecretHash = waiting.$_columnSecretHash
        RETURNING waiting.$_columnEmailAddress
        ''',
        values: {
          'secretHash': _hash(secret),
          'code': code,
          'purpose': purpose.name,
          'userId': user?.id,
        },
      )
      .singleOrNull((row) => row[0] as String);

  /// Forgets what [user] asked for. For deleting the account.
  Future<void> deleteAllForUser(DatabaseTransactionBase db, UserEntity user) =>
      db.execute(
        'DELETE FROM $_tableSignIn WHERE $_columnUserId = @userId',
        values: {'userId': user.id},
      );

  /// Somebody signed in with this address.
  Future<void> forgetWrongTries(DatabaseTransactionBase db, String email) =>
      db.execute(
        'DELETE FROM $_tableWrongTries WHERE $_columnEmailHash = @hash',
        values: {'hash': _emailHash(email)},
      );

  /// Forgets the addresses and codes which ran out, and everything which doesn't
  /// count any more.
  Future<void> cleanup(DatabaseTransactionBase db) async {
    await db.execute('''
      DELETE FROM $_tableSignIn
      WHERE $columnCreatedAt <= CURRENT_TIMESTAMP - $_window
        AND $_columnExpiresAt <= CURRENT_TIMESTAMP
      ''');
    await db.execute('''
      UPDATE $_tableSignIn SET $_forget
      WHERE $_columnExpiresAt <= CURRENT_TIMESTAMP
        AND $_columnEmailAddress IS NOT NULL
      ''');
    await db.execute('''
      DELETE FROM $_tableWrongTries
      WHERE $_columnLastAt <= CURRENT_TIMESTAMP - $_wrongTriesWindow
      ''');
  }

  /// How many wrong codes there were in the last 24 hours, and for how many
  /// addresses there were several.
  Future<({int wrongTries, int addresses, bool isUnusual})> count(
    DatabaseTransactionBase db,
  ) async {
    final row = (await db.query('''
      SELECT COALESCE(SUM(tries), 0)::int,
        COUNT(*) FILTER (WHERE tries >= $_unusualTries)
      FROM (
        SELECT SUM($_columnWrongTries) AS tries FROM $_tableSignIn
        WHERE $columnCreatedAt > CURRENT_TIMESTAMP - $_window
        GROUP BY $_columnEmailHash
      ) addresses
      ''')).single;
    final addresses = row[1]! as int;
    return (
      wrongTries: row[0]! as int,
      addresses: addresses,
      isUnusual: addresses >= _unusualAddresses,
    );
  }
}

class SignInRequestEntity({
  /// Only for the device which asked.
  required final String secret,

  /// Tells which email a link is from. It isn't secret. Only signing in has a
  /// link.
  required final String linkId,

  /// Only for the email.
  required final String code,
});
