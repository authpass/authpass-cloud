import 'dart:math';

import 'package:test/test.dart';

import '../test_utils.dart';

void main() {
  test('processes which start together migrate only once', () async {
    final setup = TestUtils.createDatabaseAccess(TestUtils.config);
    addTearDown(setup.dispose);
    final name = 'authpass_test_migration_${Random().nextInt(1000000)}';
    await setup.forTestCreateDatabase(name);
    final config = TestUtils.config.copyWith(databaseName: name);
    final processes = [
      for (var i = 0; i < 3; i++) ...[TestUtils.createDatabaseAccess(config)],
    ];
    addTearDown(() => setup.forTestDropDatabase(name));
    for (final process in processes) {
      addTearDown(process.dispose);
    }

    await Future.wait(processes.map((process) => process.prepareDatabase()));

    final db = processes.first;
    final migrations = db.migrations.migrations.map((e) => e.id);
    expect(
      await db.run(
        (db) async => [
          for (final row in await db.query(
            'SELECT version FROM authpass_migration ORDER BY version',
          )) ...[row[0]],
        ],
      ),
      migrations,
    );
  });
}
