import 'dart:async';
import 'dart:convert';

import 'package:test/test.dart';

import '../test_utils.dart';

void main() {
  test('file deleted by another connection while it is saved', () async {
    final db = await TestUtils.setUpDatabase();
    addTearDown(() => TestUtils.tearDown(db));
    final saveDb = TestUtils.createDatabaseAccess(db.config);
    addTearDown(saveDb.dispose);
    final monitorDb = TestUtils.createDatabaseAccess(db.config);
    addTearDown(monitorDb.dispose);

    final (user, file) = await db.run((db) async {
      final confirm = await db.tables.user.insertUser(
        db,
        'test@example.com',
        'unit test',
      );
      final user = confirm.authToken!.user;
      final file = await db.tables.fileCloud.insertFile(
        db,
        userEntity: user,
        name: 'foo.kdbx',
        bytes: utf8.encode('test'),
      );
      return (user, file);
    });

    Future<Object?> value(String sql) =>
        monitorDb.run((db) async => (await db.query(sql)).single.first);

    final deleted = Completer<void>();
    final commit = Completer<void>();
    final delete = db.run((db) async {
      final details = await db.tables.fileCloud.getFile(
        db,
        fileToken: file.fileToken,
      );
      await db.tables.fileCloud.deleteFile(db, fileId: details!.fileId);
      deleted.complete();
      await commit.future;
    });
    await deleted.future;

    // still sees the file, and then waits for the uncommitted deletion.
    final save = expectLater(
      saveDb.run(
        (db) => db.tables.fileCloud.updateFileContent(
          db,
          userEntity: user,
          fileToken: file.fileToken,
          lastVersionToken: file.versionToken,
          bytes: utf8.encode('test2'),
        ),
      ),
      throwsA(anything),
    );
    Future<Object?> countBlocked() => value(
      'SELECT COUNT(*) FROM pg_stat_activity '
      "WHERE datname = current_database() AND wait_event_type = 'Lock'",
    );
    for (var i = 0; i < 100 && await countBlocked() == 0; i++) {
      await Future<void>.delayed(const Duration(milliseconds: 50));
    }
    expect(await countBlocked(), 1);

    commit.complete();
    await delete;
    await save;
    expect(await value('SELECT COUNT(*) FROM filecloud_file_content'), 1);
  });
}
