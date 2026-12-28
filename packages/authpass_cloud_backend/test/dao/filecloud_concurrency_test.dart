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
  late DatabaseAccess secondDb;
  late DatabaseAccess monitorDb;
  late UserEntity user;
  late FileUpdated file;

  setUp(() async {
    db = await TestUtils.setUpDatabase();
    addTearDown(() => TestUtils.tearDown(db));
    secondDb = TestUtils.createDatabaseAccess(db.config);
    addTearDown(secondDb.dispose);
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

  /// Runs [concurrent] on another connection while the transaction of [change]
  /// is not committed yet, and expects that it has to wait for the commit.
  Future<void> runDuring(
    Future<void> Function(DatabaseTransaction db) change,
    Future<void> Function() concurrent,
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
    final second = concurrent();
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
    await second;
  }

  /// Saves the file while the transaction of [change] is not committed yet,
  /// and expects that the save is rejected as a conflict.
  Future<void> expectConflictWith(
    Future<void> Function(DatabaseTransaction db) change,
  ) => runDuring(
    change,
    () => expectLater(
      secondDb.run((db) => save(db, 'late')),
      throwsA(isA<ConflictException>()),
    ),
  );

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

  test('two users of an attachment deleted at the same time', () async {
    // both used the attachment in the file of [user], who still needs it.
    final (uploader, other) = await db.run((db) async {
      final fileCloud = db.tables.fileCloud;
      Future<UserEntity> createUser(String email) async =>
          (await db.tables.user.insertUser(
            db,
            email,
            'unit test',
          )).authToken!.user;
      final uploader = await createUser('uploader@example.com');
      final other = await createUser('other@example.com');
      final details = await fileCloud.getFile(db, fileToken: file.fileToken);
      final attachment = await fileCloud.insertAttachment(
        db,
        userEntity: uploader,
        fileId: details!.fileId,
        bytes: utf8.encode('test'),
      );
      await fileCloud.touchAttachment(
        db,
        userEntity: other,
        fileId: details.fileId,
        attachmentIds: [attachment],
      );
      return (uploader, other);
    });

    await runDuring(
      (db) => db.tables.fileCloud.deleteAllForUser(db, other),
      () => secondDb.run(
        (db) => db.tables.fileCloud.deleteAllForUser(db, uploader),
      ),
    );
    expect(await value('SELECT COUNT(*) FROM filecloud_attachment'), 1);
    expect(await value('SELECT COUNT(*) FROM filecloud_attachment_touch'), 1);
  });

  group('an attachment', () {
    late String attachment;
    late FileInfoDto details;

    setUp(() async {
      await db.run((db) async {
        final fileCloud = db.tables.fileCloud;
        details = (await fileCloud.getFile(db, fileToken: file.fileToken))!;
        attachment = await fileCloud.insertAttachment(
          db,
          userEntity: user,
          fileId: details.fileId,
          bytes: utf8.encode('test'),
        );
        await db.execute(
          "UPDATE filecloud_attachment SET created_at = now() - interval '9 days'",
        );
      });
    });

    Future<List<String>> report(
      DatabaseTransaction db,
      FileUpdated version, {
      required bool inUse,
    }) => db.tables.fileCloud.reportAttachmentUsage(
      db,
      userEntity: user,
      fileId: details.fileId,
      contentId: version.versionToken,
      inUse: inUse ? [attachment] : [],
      earlierVersions: [],
      remembered: inUse ? [] : [attachment],
    );

    test('deleted while a vault starts to use it', () async {
      await db.run((db) => report(db, file, inUse: false));
      late List<String> deleted;
      await runDuring(
        (db) async {
          final saved = await save(db, 'with the attachment');
          await report(db, saved, inUse: true);
        },
        () async {
          deleted = await secondDb.run(
            (db) =>
                db.tables.fileCloud.deleteAttachments(db, user, [attachment]),
          );
        },
      );
      expect(deleted, isEmpty);
      expect(await value('SELECT deleted_at FROM filecloud_attachment'), null);
    });

    test('used by a vault while it is deleted', () async {
      await db.run((db) => report(db, file, inUse: false));
      final saved = await db.run((db) => save(db, 'with the attachment'));
      // The delete only starts after the version is known, so that it works.
      await db.run((db) => report(db, saved, inUse: false));
      await runDuring((db) async {
        expect(
          await db.tables.fileCloud.deleteAttachments(db, user, [attachment]),
          [attachment],
        );
      }, () => secondDb.run((db) => report(db, saved, inUse: true)));
      expect(await value('SELECT deleted_at FROM filecloud_attachment'), null);
    });

    Future<void> touch(DatabaseTransaction db) =>
        db.tables.fileCloud.touchAttachment(
          db,
          userEntity: user,
          fileId: details.fileId,
          attachmentIds: [attachment],
        );

    test('found by an older app while it is deleted', () async {
      await db.run((db) async {
        await report(db, file, inUse: false);
        await db.execute('DELETE FROM filecloud_attachment_touch');
        await save(db, 'with the attachment');
      });
      late List<String> deleted;
      await runDuring(touch, () async {
        deleted = await secondDb.run(
          (db) => db.tables.fileCloud.deleteAttachments(db, user, [attachment]),
        );
      });
      expect(deleted, isEmpty);
    });

    test('found by an older app while it is removed for good', () async {
      await db.run((db) async {
        await db.tables.fileCloud.unlinkAttachment(
          db,
          userEntity: user,
          fileId: details.fileId,
          attachmentIds: [attachment],
        );
        await db.execute(
          "UPDATE filecloud_attachment SET deleted_at = now() - interval '31 days'",
        );
      });
      late int removed;
      await runDuring(touch, () async {
        removed = await secondDb.run(
          (db) => db.tables.fileCloud.cleanupAttachments(db),
        );
      });
      expect(removed, 0);
      expect(await value('SELECT COUNT(*) FROM filecloud_attachment'), 1);
    });

    test('used by a vault while it is removed for good', () async {
      await db.run((db) => report(db, file, inUse: false));
      await db.run(
        (db) => db.execute(
          "UPDATE filecloud_attachment SET deleted_at = now() - interval '31 days'",
        ),
      );
      late List<String> missing;
      await runDuring(
        (db) async =>
            expect(await db.tables.fileCloud.cleanupAttachments(db), 1),
        () async {
          missing = await secondDb.run((db) => report(db, file, inUse: true));
        },
      );
      expect(missing, [attachment]);
    });
  });
}
