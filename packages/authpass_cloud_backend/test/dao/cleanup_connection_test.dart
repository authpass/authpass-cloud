import 'dart:async';

import 'package:authpass_cloud_backend/src/dao/database_access.dart';
import 'package:authpass_cloud_backend/src/dao/tables/filecloud_tables.dart';
import 'package:authpass_cloud_backend/src/env/env.dart';
import 'package:authpass_cloud_backend/src/server.dart';
import 'package:authpass_cloud_backend/src/service/crypto_service.dart';
import 'package:authpass_cloud_backend/src/service/service_provider.dart';
import 'package:postgres_utils/postgres_utils.dart';
import 'package:test/test.dart';

import '../endpoint/endpoint_test.mocks.dart';
import '../test_utils.dart';

void main() {
  test('scheduled cleanup closes its database connection', () async {
    final db = await TestUtils.setUpDatabase();
    addTearDown(() => TestUtils.tearDown(db));
    final server = Server(env: DevEnv());
    final provider = _TestServiceProvider(db.config);

    Future<int> countConnections() => db.run((db) async {
      final rows = await db.query(
        'SELECT COUNT(*) FROM pg_stat_activity '
        'WHERE datname = current_database()',
      );
      return rows.single[0] as int;
    });

    expect(await countConnections(), 1);
    for (var i = 0; i < 3; i++) {
      await server.runCleanup(provider);
    }
    // the database takes a moment to notice closed connections.
    for (var i = 0; i < 20 && await countConnections() > 1; i++) {
      await Future<void>.delayed(const Duration(milliseconds: 100));
    }
    expect(await countConnections(), 1);
  });

  test('blocked cleanup gives up and closes its connection', () async {
    final db = await TestUtils.setUpDatabase();
    addTearDown(() => TestUtils.tearDown(db));
    final cleanupDb = TestUtils.createDatabaseAccess(db.config);

    final locked = Completer<void>();
    final release = Completer<void>();
    final blocker = db.run((db) async {
      await db.execute('LOCK TABLE ${FileCloudTable.tableFileContent}');
      locked.complete();
      await release.future;
    });
    await locked.future;

    final duration = Stopwatch()..start();
    await expectLater(
      cleanupDb.run(
        (db) => db.tables.fileCloud.cleanup(
          db,
          timeout: const Duration(seconds: 1),
        ),
      ),
      throwsA(anything),
    );
    await cleanupDb.dispose();
    expect(duration.elapsed, lessThan(const Duration(seconds: 10)));

    release.complete();
    await blocker;
  });
}

class _TestServiceProvider extends ServiceProvider {
  _TestServiceProvider(this.databaseConfig)
    : super(
        env: DevEnv(),
        cryptoService: CryptoService(),
        emailService: MockEmailService(),
      );

  final DatabaseConfig databaseConfig;

  @override
  DatabaseAccess createDatabaseAccess() =>
      TestUtils.createDatabaseAccess(databaseConfig);
}
