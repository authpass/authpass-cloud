import 'dart:convert';

import 'package:authpass_cloud_backend/src/dao/tables/filecloud_tables_enum.dart';
import 'package:authpass_cloud_shared/authpass_cloud_shared.dart';
import 'package:clock/clock.dart';
import 'package:logging/logging.dart';
import 'package:openapi_base/src/openapi_client_base.dart';
import 'package:test/test.dart';

import '../endpoint/endpoint_test.dart';

final _logger = Logger('filecloud_cleanup_test');

void main() {
  _logger.fine('starting tests...');

  const fileName = 'foo.kdbx';
  final content = utf8.encode('test');
  var now = DateTime.utc(2020, 1, 1);

  endpointTest('cleanup files', (endpoint) async {
    await withClock(Clock((() => now)), () async {
      await EndpointTestUtil.createUserConfirmed(endpoint);
      final result = await endpoint
          .filecloudFilePost(content, fileName: fileName)
          .requireSuccess();
      expect(result.versionToken, isNotEmpty);
      expect(result.fileToken, isNotEmpty);

      FilecloudFilePutResponseBody200? lastResponse;
      Future<void> putFileVersion() async {
        final v = await endpoint
            .filecloudFilePut(
              content,
              fileToken: result.fileToken,
              versionToken: lastResponse?.versionToken ?? result.versionToken,
            )
            .requireSuccess();
        lastResponse = v;
      }

      final createFileConfig = [
        const MapEntry(10, Duration(days: 7)),
        const MapEntry(5, Duration(days: 1)),
        const MapEntry(5, Duration(hours: 24)),
        const MapEntry(5, Duration(hours: 12)),
        const MapEntry(5, Duration(hours: 1)),
        const MapEntry(5, Duration(minutes: 30)),
        const MapEntry(1, Duration(hours: 11)),
      ];

      for (final e in createFileConfig) {
        for (int i = 0; i < e.key; i++) {
          now = now.add(e.value);
          await putFileVersion();
        }
      }

      final before = await endpoint.db.tables.fileCloud.countStats(endpoint.db);
      expect(before.fileCount, 1);
      expect(before.fileContentCount, 37);

      {
        final cleaned = await endpoint.db.tables.fileCloud.cleanup(endpoint.db);
        _logger.fine('cleaned debug: $cleaned');
        final debug = await endpoint.db.tables.fileCloud.listFileContentDebug(
          endpoint.db,
        );
        for (final v in debug) {
          _logger.fine(
            'VERSION: ${(v.versionSignificance?.name ?? '').padLeft(15)}: ${now.difference(v.createdAt)}',
          );
        }
        final stats = await endpoint.db.tables.fileCloud.countStats(
          endpoint.db,
        );
        expect(stats.fileCount, 1);
        expect(stats.fileContentCount, 22);
      }

      // another 25 hours, and there should be no more first of hour versions,
      // except for the one before the current version.
      now = now.add(const Duration(hours: 25));
      {
        await endpoint.db.tables.fileCloud.cleanup(endpoint.db);
        final stats = await endpoint.db.tables.fileCloud.countStats(
          endpoint.db,
        );
        expect(stats.fileCount, 1);
        expect(stats.fileContentCount, 11);
      }

      // another 5 years later, only the current and the previous one are left.
      now = now.add(const Duration(days: 5 * 365));
      {
        await endpoint.db.tables.fileCloud.cleanup(endpoint.db);
        final stats = await endpoint.db.tables.fileCloud.countStats(
          endpoint.db,
        );
        expect(stats.fileCount, 1);
        expect(stats.fileContentCount, 2);
      }
    });
  });

  endpointTest('cleanup keeps the version before the current one', (
    endpoint,
  ) async {
    var now = DateTime.utc(2024, 3, 11, 9);
    await withClock(Clock(() => now), () async {
      final fileCloud = endpoint.db.tables.fileCloud;
      await EndpointTestUtil.createUserConfirmed(endpoint);
      final file = await endpoint
          .filecloudFilePost(content, fileName: fileName)
          .requireSuccess();
      var versionToken = file.versionToken;

      Future<void> putFileVersion() async {
        final response = await endpoint
            .filecloudFilePut(
              content,
              fileToken: file.fileToken,
              versionToken: versionToken,
            )
            .requireSuccess();
        versionToken = response.versionToken;
      }

      Future<List<int>> cleanupAndListVersions() async {
        await fileCloud.cleanup(endpoint.db);
        final versions = await fileCloud.listFileContentDebug(endpoint.db);
        return versions.map((e) => e.contentCount).toList()..sort();
      }

      now = now.add(const Duration(minutes: 5));
      await putFileVersion();

      // version 2 is long past its retention time when it is replaced.
      now = now.add(const Duration(days: 35));
      await putFileVersion();
      now = now.add(const Duration(hours: 1));
      expect(await cleanupAndListVersions(), [1, 2, 3]);

      // only the last replaced version is kept, version 2 expires.
      await putFileVersion();
      expect(await cleanupAndListVersions(), [1, 3, 4]);

      // it is kept no matter how old it gets..
      now = now.add(const Duration(days: 5 * 365));
      expect(await cleanupAndListVersions(), [3, 4]);

      // ..but not when the user deleted the file.
      await endpoint.filecloudFileDeletePost(FileId(fileToken: file.fileToken));
      expect(await cleanupAndListVersions(), [4]);
    });
  });
}
