import 'dart:async';
import 'dart:convert';

import 'package:authpass_cloud_backend/src/dao/database_access.dart';
import 'package:authpass_cloud_backend/src/dao/tables/filecloud_tables.dart';
import 'package:authpass_cloud_backend/src/dao/tables/user_tables.dart';
import 'package:openapi_base/openapi_base.dart';
import 'package:test/test.dart';

import '../test_utils.dart';

void main() {
  late DatabaseAccess db;
  late DatabaseAccess saveDb;
  late DatabaseAccess monitorDb;
  late UserEntity user;
  late FileUpdated file;

  setUp(() async {
    db = await TestUtils.setUpDatabase();
    addTearDown(() => TestUtils.tearDown(db));
    saveDb = TestUtils.createDatabaseAccess(db.config);
    addTearDown(saveDb.dispose);
    monitorDb = TestUtils.createDatabaseAccess(db.config);
    addTearDown(monitorDb.dispose);

    await db.run((db) async {
      final confirm = await db.tables.user.insertUser(
        db,
        'test@example.com',
        'unit test',
      );
      user = confirm.authToken!.user;
      file = await db.tables.fileCloud.insertFile(
        db,
        userEntity: user,
        name: 'foo.kdbx',
        bytes: utf8.encode('test'),
      );
    });
  });

  Future<Object?> value(String sql) =>
      monitorDb.run((db) async => (await db.query(sql)).single.first);

  Future<FileUpdated> save(DatabaseTransaction db, String content) =>
      db.tables.fileCloud.updateFileContent(
        db,
        userEntity: user,
        fileToken: file.fileToken,
        lastVersionToken: file.versionToken,
        bytes: utf8.encode(content),
      );

  /// Saves the file while the transaction of [change] is not committed yet,
  /// and expects that the save is rejected as a conflict.
  Future<void> expectConflictWith(
    Future<void> Function(DatabaseTransaction db) change,
  ) async {
    final changed = Completer<void>();
    final commit = Completer<void>();
    // a failed test must not leave the transaction open.
    addTearDown(() {
      if (!commit.isCompleted) {
        commit.complete();
      }
    });
    final changing = db.run((db) async {
      await change(db);
      changed.complete();
      await commit.future;
    });
    await Future.any([changed.future, changing]);

    // does not see the change yet, and then waits for it.
    final conflict = expectLater(
      saveDb.run((db) => save(db, 'late')),
      throwsA(isA<ConflictException>()),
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
    await changing;
    await conflict;
  }

  test('file deleted while it is saved', () async {
    await expectConflictWith((db) async {
      final details = await db.tables.fileCloud.getFile(
        db,
        fileToken: file.fileToken,
      );
      await db.tables.fileCloud.deleteFile(db, fileId: details!.fileId);
    });
    expect(await value('SELECT COUNT(*) FROM filecloud_file_content'), 1);
  });

  test('file saved twice at the same time', () async {
    await expectConflictWith((db) => save(db, 'first'));
    expect(await value('SELECT COUNT(*) FROM filecloud_file_content'), 2);
    final content = await monitorDb.run(
      (db) =>
          db.tables.fileCloud.selectFileContent(db, fileToken: file.fileToken),
    );
    expect(utf8.decode(content!.body), 'first');
  });
}
