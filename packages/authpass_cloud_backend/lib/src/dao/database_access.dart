import 'package:authpass_cloud_backend/src/dao/tables/account_deletion_tables.dart';
import 'package:authpass_cloud_backend/src/dao/tables/email_change_tables.dart';
import 'package:authpass_cloud_backend/src/dao/tables/email_tables.dart';
import 'package:authpass_cloud_backend/src/dao/tables/filecloud_tables.dart';
import 'package:authpass_cloud_backend/src/dao/tables/sent_email_tables.dart';
import 'package:authpass_cloud_backend/src/dao/tables/sign_in_tables.dart';
import 'package:authpass_cloud_backend/src/dao/tables/user_tables.dart';
import 'package:authpass_cloud_backend/src/dao/tables/website_tables.dart';
import 'package:authpass_cloud_backend/src/service/crypto_service.dart';
import 'package:postgres/postgres.dart';
import 'package:postgres_utils/postgres_utils.dart';

class DatabaseTransaction(super.conn, super.tables)
    extends DatabaseTransactionBase<AuthPassTables>;

class DatabaseAccess
    extends DatabaseAccessBase<DatabaseTransaction, AuthPassTables> {
  DatabaseAccess({required CryptoService cryptoService, required super.config})
    : super(
        tables: AuthPassTables(cryptoService: cryptoService),
        migrations: AuthPassMigrationsProvider(),
        // The database is only reachable in the internal network and does not
        // offer TLS, which postgres would require by default.
        connectionSettings: const ConnectionSettings(
          sslMode: SslMode.disable,
          // Requests must not wait for the default of 5 minutes.
          queryTimeout: Duration(seconds: 30),
        ),
      );

  @override
  DatabaseTransaction createDatabaseTransaction(
    TxSession conn,
    AuthPassTables tables,
  ) {
    return DatabaseTransaction(conn, tables);
  }

  /// Several processes start at the same time. Only one of them may migrate,
  /// and the others have to see its result.
  @override
  Future<void> prepareDatabase() async {
    const key = "hashtext('database.migration')";
    // Belongs to the connection, so it outlasts the transactions.
    await run((db) => db.query('SELECT 1 FROM pg_advisory_lock($key)'));
    try {
      await super.prepareDatabase();
    } catch (_) {
      // Without the connection the lock is gone, too. What went wrong before
      // that is more interesting.
      await _unlock(key).catchError((Object _) {});
      rethrow;
    }
    await _unlock(key);
  }

  Future<void> _unlock(String key) async {
    await run((db) => db.query('SELECT pg_advisory_unlock($key)'));
  }
}

class AuthPassTables({required final CryptoService cryptoService})
    extends TablesBase {
  late final UserTable user = UserTable(cryptoService: cryptoService);
  late final EmailTable email = EmailTable(cryptoService: cryptoService);
  late final WebsiteTable website = WebsiteTable(cryptoService: cryptoService);
  late final FileCloudTable fileCloud = FileCloudTable(
    cryptoService: cryptoService,
  );
  final SentEmailTable sentEmail = SentEmailTable();
  final EmailChangeTable emailChange = EmailChangeTable();
  final AccountDeletionTable accountDeletion = AccountDeletionTable();
  late final SignInTable signIn = SignInTable(cryptoService: cryptoService);

  @override
  List<TableBase> get tables => [
    user,
    email,
    website,
    sentEmail,
    signIn,
    emailChange,
    accountDeletion,
  ];
}

class AuthPassMigrationsProvider
    extends MigrationsProvider<DatabaseTransaction, AuthPassTables> {
  @override
  List<Migrations<DatabaseTransaction, AuthPassTables>> get migrations {
    return [
      Migrations(
        id: 1,
        up: (conn) async {
          await conn.tables.user.createTables(conn);
        },
      ),
      Migrations(
        id: 2,
        up: (db) async {
          await db.tables.email.createTables(db);
        },
      ),
      // dummy migration to indicate a required clean database ;)
      Migrations(id: 3, up: (db) async {}),
      Migrations(id: 4, up: (db) async => await db.tables.email.migrate4(db)),
      Migrations(id: 5, up: (db) async => await db.tables.email.migrate5(db)),
      Migrations(
        id: 6,
        up: (db) async => await db.tables.website.createTables(db),
      ),
      Migrations(id: 7, up: (db) async => await db.tables.website.migrate7(db)),
      Migrations(id: 8, up: (db) async => await db.tables.user.migrate8(db)),
      Migrations(
        id: 9,
        up: (db) async => await db.tables.fileCloud.createTables(db),
      ),
      Migrations(
        id: 10,
        up: (db) async => await db.tables.fileCloud.migrate10(db),
      ),
      Migrations(id: 11, up: (db) async => db.tables.fileCloud.migrate11(db)),
      Migrations(id: 12, up: (db) async => db.tables.fileCloud.migrate12(db)),
      Migrations(id: 13, up: (db) async => db.tables.fileCloud.migrate13(db)),
      Migrations(id: 14, up: (db) async => db.tables.website.migrate14(db)),
      Migrations(id: 15, up: (db) async => db.tables.fileCloud.migrate15(db)),
      Migrations(id: 16, up: (db) async => db.tables.fileCloud.migrate16(db)),
      Migrations(id: 17, up: (db) async => db.tables.fileCloud.migrate17(db)),
      Migrations(id: 18, up: (db) async => db.tables.user.migrate18(db)),
      Migrations(id: 19, up: (db) async => db.tables.user.migrate19(db)),
      Migrations(
        id: 20,
        up: (db) async => db.tables.sentEmail.createTables(db),
      ),
      Migrations(id: 21, up: (db) async => db.tables.user.migrate21(db)),
      Migrations(id: 22, up: (db) async => db.tables.sentEmail.migrate22(db)),
      Migrations(id: 23, up: (db) async => db.tables.fileCloud.migrate23(db)),
      Migrations(id: 24, up: (db) async => db.tables.user.migrate24(db)),
      Migrations(
        id: 25,
        up: (db) async {
          await db.tables.signIn.createTables(db);
          await db.tables.user.migrate25(db);
        },
      ),
      Migrations(id: 26, up: (db) async => db.tables.user.migrate26(db)),
      Migrations(
        id: 27,
        up: (db) async {
          await db.tables.signIn.migrate27(db);
          await db.tables.emailChange.createTables(db);
        },
      ),
      Migrations(
        id: 28,
        up: (db) async => db.tables.accountDeletion.createTables(db),
      ),
    ];
  }
}
