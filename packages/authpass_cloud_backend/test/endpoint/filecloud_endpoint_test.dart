import 'dart:convert';

import 'package:authpass_cloud_backend/src/dao/tables/filecloud_tables.dart';
import 'package:authpass_cloud_backend/src/dao/tables/user_tables.dart';
import 'package:authpass_cloud_backend/src/endpoint/authpass_endpoint.dart';
import 'package:authpass_cloud_backend/src/util/forbidden_exception.dart';
import 'package:authpass_cloud_shared/authpass_cloud_shared.dart';
import 'package:clock/clock.dart';
import 'package:logging/logging.dart';
import 'package:mockito/mockito.dart';
import 'package:openapi_base/openapi_base.dart';
import 'package:test/test.dart';

import 'endpoint_test.dart';

final _logger = Logger('filecloud_endpoint_test');

void main() {
  _logger.fine('starting tests...');

  const fileName = 'foo.kdbx';
  final content = utf8.encode('test');
  final content2 = utf8.encode('test2');
  final content3 = utf8.encode('test3');

  group('filecloud file test', () {
    endpointTest('fail anonymous', (endpoint) async {
      when(endpoint.request.headerParameter('Authorization')).thenReturn([]);
      final result = endpoint.filecloudFilePost(content, fileName: fileName);
      expect(result, throwsA(isA<UnauthorizedException>()));
    });
    endpointTest('create file', (endpoint) async {
      await EndpointTestUtil.createUserConfirmed(endpoint);
      final result = await endpoint
          .filecloudFilePost(content, fileName: fileName)
          .requireSuccess();
      expect(result.versionToken, isNotEmpty);
      expect(result.fileToken, isNotEmpty);
    });
    endpointTest('update success', (endpoint) async {
      var fakeDate = DateTime(2020);
      final clock = Clock(() => fakeDate);
      await withClock(clock, () async {
        await EndpointTestUtil.createUserConfirmed(endpoint);
        final created = await endpoint
            .filecloudFilePost(content, fileName: fileName)
            .requireSuccess();
        final response = await endpoint
            .filecloudFilePut(
              content2,
              fileToken: created.fileToken,
              versionToken: created.versionToken,
            )
            .requireSuccess();
        fakeDate = fakeDate.add(const Duration(days: 14));
        final response2 = await endpoint
            .filecloudFilePut(
              content3,
              fileToken: created.fileToken,
              versionToken: response.versionToken,
            )
            .requireSuccess();
        expect(created.versionToken, isNot(response.versionToken));
        expect(response.versionToken, isNot(response2.versionToken));
        final getResponse = await endpoint
            .filecloudFileRetrievePost(FileId(fileToken: created.fileToken))
            .requireSuccess();
        expect(getResponse, content3);
      });
    });
    endpointTest('update conflict', (endpoint) async {
      await EndpointTestUtil.createUserConfirmed(endpoint);
      final created = await endpoint
          .filecloudFilePost(content, fileName: fileName)
          .requireSuccess();
      try {
        // ignore: unused_local_variable
        final response = await endpoint
            .filecloudFilePut(
              content,
              fileToken: created.fileToken,
              versionToken: 'wrong',
            )
            .requireSuccess();
        fail('Did not throw conflict.');
      } catch (e) {
        expect(e, isA<ConflictException>());
      }
    });
    endpointTest('Delete file', (endpoint) async {
      await EndpointTestUtil.createUserConfirmed(endpoint);
      final result = await endpoint
          .filecloudFilePost(content, fileName: fileName)
          .requireSuccess();
      expect(result.versionToken, isNotEmpty);
      expect(result.fileToken, isNotEmpty);

      await endpoint.filecloudFileDeletePost(
        FileId(fileToken: result.fileToken),
      );

      try {
        await endpoint.filecloudFileRetrievePost(
          FileId(fileToken: result.fileToken),
        );
        fail('should throw');
      } catch (e) {
        expect(e, isA<NotFoundException>());
      }

      final list = await endpoint.filecloudFileGet().requireSuccess();
      expect(list.files, isEmpty);

      try {
        await endpoint.filecloudFileMetadataPost(
          FileId(fileToken: result.fileToken),
        );
        fail('should have thrown.');
      } catch (e) {
        expect(e, isA<NotFoundException>());
      }
    });
    endpointTest('Load file', (endpoint) async {
      await EndpointTestUtil.createUserConfirmed(endpoint);
      final result = await endpoint
          .filecloudFilePost(content, fileName: fileName)
          .requireSuccess();
      expect(result.versionToken, isNotEmpty);
      expect(result.fileToken, isNotEmpty);

      final response = await endpoint.filecloudFileRetrievePost(
        FileId(fileToken: result.fileToken),
      );
      expect(response.headers['etag']?.first, result.versionToken);
    });
    endpointTest('Update lastAccessAt', (endpoint) async {
      var now = DateTime.utc(2020, 1, 1);
      await withClock(Clock(() => now), () async {
        await EndpointTestUtil.createUserConfirmed(endpoint);
        final result = await endpoint
            .filecloudFilePost(content, fileName: fileName)
            .requireSuccess();
        expect(result.versionToken, isNotEmpty);
        expect(result.fileToken, isNotEmpty);

        now = now.add(const Duration(minutes: 5));

        Future<FileContent> load() async {
          final fc = await endpoint.db.tables.fileCloud.selectFileContent(
            endpoint.db,
            fileToken: result.fileToken,
          );
          if (fc == null) {
            fail('fc must not be null');
          }
          return fc;
        }

        Future<SystemStatusFileCloud> stats() async {
          return await endpoint.db.tables.fileCloud.countStats(endpoint.db);
        }

        // should still be the old value.
        expect((await load()).lastAccessAt, DateTime.utc(2020, 1, 1));
        expect((await load()).lastAccessAt, DateTime.utc(2020, 1, 1));
        expect((await load()).lastAccessAt, DateTime.utc(2020, 1, 1));
        expect((await stats()).countRecentlyAccessed, 0);
        now = now.add(const Duration(hours: 48));
        expect((await stats()).countRecentlyAccessed, 0);
        expect((await load()).lastAccessAt, DateTime.utc(2020, 1, 1));
        expect((await load()).lastAccessAt, now);

        expect((await stats()).countRecentlyAccessed, 1);
        now = now.add(const Duration(days: 2));
        expect((await stats()).countRecentlyAccessed, 0);
        await load();
        expect((await stats()).countRecentlyAccessed, 1);
        now = now.add(const Duration(days: 2));
        expect((await stats()).countRecentlyAccessed, 0);
      });
    });
    endpointTest('list files', (endpoint) async {
      await EndpointTestUtil.createUserConfirmed(endpoint);
      final result = await endpoint
          .filecloudFilePost(content, fileName: fileName)
          .requireSuccess();
      expect(result.versionToken, isNotEmpty);
      expect(result.fileToken, isNotEmpty);

      final list1 = await endpoint.filecloudFileGet().requireSuccess();
      expect(list1.files, hasLength(1));

      await EndpointTestUtil.createUserConfirmed(
        endpoint,
        email: 'second@example.com',
      );
      final list2 = await endpoint.filecloudFileGet().requireSuccess();
      expect(list2.files, hasLength(0));

      final result2 = await endpoint
          .filecloudFilePost(content, fileName: fileName)
          .requireSuccess();
      final list3 = await endpoint.filecloudFileGet().requireSuccess();
      expect(list3.files, hasLength(1));
      final f = list3.files.single;
      expect(f.fileToken, result2.fileToken);
      expect(f.versionToken, result2.versionToken);
      expect(f.size, content.length);
    });
  });
  group('file cloud share', () {
    endpointTest('create tokens', (endpoint) async {
      await EndpointTestUtil.createUserConfirmed(endpoint);
      final result = await endpoint
          .filecloudFilePost(content, fileName: fileName)
          .requireSuccess();
      expect(result.versionToken, isNotEmpty);
      expect(result.fileToken, isNotEmpty);

      final tokenResponse = await endpoint.filecloudFileTokenCreatePost(
        FilecloudFileTokenCreatePostSchema(
          fileToken: result.fileToken,
          label: 'foo',
          readOnly: true,
        ),
      );
      final token = tokenResponse.requireSuccess();
      expect(token.fileToken, isNotEmpty);

      final list = await endpoint
          .filecloudFileTokenListPost(FileId(fileToken: result.fileToken))
          .requireSuccess();
      expect(list.tokens, hasLength(1));
      expect(list.tokens.single.fileToken, token.fileToken);

      EndpointTestUtil.clearAuthToken(endpoint);

      final metadata = await endpoint
          .filecloudFileMetadataPost(FileId(fileToken: token.fileToken))
          .requireSuccess();
      expect(metadata.readOnly, true);
    });
  });
  group('shared file access', () {
    late AuthTokenEntity owner;
    late AuthTokenEntity other;
    late String fileToken;
    late String versionToken;

    void login(AuthPassCloudImpl endpoint, AuthTokenEntity token) =>
        when(endpoint.request.headerParameter('Authorization'))
            .thenReturn(['Bearer ${token.token}']);

    /// Creates a file of [owner] and a share token for it.
    /// Afterwards [other] is logged in.
    Future<String> share(
      AuthPassCloudImpl endpoint, {
      required bool readOnly,
    }) async {
      owner = (await EndpointTestUtil.createUserConfirmed(endpoint))!;
      final file = await endpoint
          .filecloudFilePost(content, fileName: fileName)
          .requireSuccess();
      fileToken = file.fileToken;
      versionToken = file.versionToken;
      final token = await endpoint
          .filecloudFileTokenCreatePost(
            FilecloudFileTokenCreatePostSchema(
              fileToken: fileToken,
              label: 'share',
              readOnly: readOnly,
            ),
          )
          .requireSuccess();
      other = (await EndpointTestUtil.createUserConfirmed(endpoint))!;
      return token.fileToken;
    }

    Future<void> put(AuthPassCloudImpl endpoint, String token) => endpoint
        .filecloudFilePut(
          content2,
          fileToken: token,
          versionToken: versionToken,
        )
        .requireSuccess();
    Future<List<int>> retrieve(AuthPassCloudImpl endpoint, String token) =>
        endpoint
            .filecloudFileRetrievePost(FileId(fileToken: token))
            .requireSuccess();
    Future<FileInfo> metadata(AuthPassCloudImpl endpoint, String token) =>
        endpoint
            .filecloudFileMetadataPost(FileId(fileToken: token))
            .requireSuccess();
    Future<String> attach(AuthPassCloudImpl endpoint, String token) async =>
        (await endpoint
                .filecloudAttachmentPost(
                  content,
                  fileName: 'foo.bar',
                  fileToken: token,
                )
                .requireSuccess())
            .attachmentToken;

    endpointTest('readonly token only allows reading', (endpoint) async {
      final token = await share(endpoint, readOnly: true);
      expect(await retrieve(endpoint, token), content);
      expect((await metadata(endpoint, token)).readOnly, true);
      await expectLater(
        put(endpoint, token),
        throwsA(isA<ForbiddenException>()),
      );
      await expectLater(
        attach(endpoint, token),
        throwsA(isA<ForbiddenException>()),
      );

      login(endpoint, owner);
      expect(await retrieve(endpoint, fileToken), content);
    });
    endpointTest('owner token is useless for other users', (endpoint) async {
      await share(endpoint, readOnly: false);
      for (final request in [put, retrieve, metadata, attach]) {
        await expectLater(
          request(endpoint, fileToken),
          throwsA(isA<NotFoundException>()),
        );
      }
      EndpointTestUtil.clearAuthToken(endpoint);
      await expectLater(
        metadata(endpoint, fileToken),
        throwsA(isA<NotFoundException>()),
      );
    });
    endpointTest('deleted file can not be updated', (endpoint) async {
      final token = await share(endpoint, readOnly: false);
      login(endpoint, owner);
      await endpoint.filecloudFileDeletePost(FileId(fileToken: fileToken));
      for (final t in [fileToken, token]) {
        await expectLater(put(endpoint, t), throwsA(isA<NotFoundException>()));
      }
    });
    endpointTest('file stays with its owner after another user saved it', (
      endpoint,
    ) async {
      final token = await share(endpoint, readOnly: false);
      await put(endpoint, token);
      expect((await metadata(endpoint, token)).readOnly, false);
      await attach(endpoint, token);

      final otherFiles = await endpoint.filecloudFileGet().requireSuccess();
      expect(otherFiles.files, isEmpty);
      // sharing and deleting is up to the owner.
      await expectLater(
        endpoint.filecloudFileTokenCreatePost(
          FilecloudFileTokenCreatePostSchema(
            fileToken: token,
            label: 'other',
            readOnly: false,
          ),
        ),
        throwsA(isA<ForbiddenException>()),
      );
      await expectLater(
        endpoint.filecloudFileTokenListPost(FileId(fileToken: token)),
        throwsA(isA<NotFoundException>()),
      );
      await expectLater(
        endpoint.filecloudFileDeletePost(FileId(fileToken: token)),
        throwsA(isA<NotFoundException>()),
      );

      login(endpoint, owner);
      final files = await endpoint.filecloudFileGet().requireSuccess();
      expect(files.files.single.fileToken, fileToken);
      expect(await retrieve(endpoint, fileToken), content2);
      await metadata(endpoint, fileToken);
      await attach(endpoint, fileToken);
      final tokens = await endpoint
          .filecloudFileTokenListPost(FileId(fileToken: fileToken))
          .requireSuccess();
      expect(tokens.tokens.single.fileToken, token);
      await endpoint.filecloudFileDeletePost(FileId(fileToken: fileToken));
      final remaining = await endpoint.filecloudFileGet().requireSuccess();
      expect(remaining.files, isEmpty);
    });
    endpointTest('share token works before the other user saved', (
      endpoint,
    ) async {
      final token = await share(endpoint, readOnly: false);
      expect((await metadata(endpoint, token)).readOnly, false);
      await attach(endpoint, token);
    });
    endpointTest('delete user whose file was used by another user', (
      endpoint,
    ) async {
      final token = await share(endpoint, readOnly: false);
      final fileCloud = endpoint.db.tables.fileCloud;
      login(endpoint, owner);
      final attachment = await attach(endpoint, fileToken);

      login(endpoint, other);
      final ownFile = await endpoint
          .filecloudFilePost(content, fileName: fileName)
          .requireSuccess();
      final ownAttachment = await attach(endpoint, ownFile.fileToken);
      await endpoint
          .filecloudAttachmentTouchPost(
            AttachmentTouch(
              file: FileId(fileToken: token),
              attachmentTokens: [attachment],
            ),
          )
          .requireSuccess();
      await put(endpoint, token);

      await fileCloud.deleteAllForUser(endpoint.db, owner.user);

      final stats = await fileCloud.countStats(endpoint.db);
      expect(stats.fileCount, 1);
      expect(stats.fileContentCount, 1);
      expect(stats.attachmentCount, 1);
      expect(await retrieve(endpoint, ownFile.fileToken), content);
      final retrieved = await endpoint
          .filecloudAttachmentRetrievePost(
            AttachmentId(attachmentToken: ownAttachment),
          )
          .requireSuccess();
      expect(retrieved, content);
    });
    endpointTest('delete user who attached to the file of another user', (
      endpoint,
    ) async {
      final token = await share(endpoint, readOnly: false);
      final attachment = await attach(endpoint, token);
      final ownFile = await endpoint
          .filecloudFilePost(content, fileName: fileName)
          .requireSuccess();
      final ownAttachment = await attach(endpoint, ownFile.fileToken);

      await endpoint.db.tables.fileCloud.deleteAllForUser(
        endpoint.db,
        other.user,
      );

      // the owner of the file did not touch it yet, but still needs it.
      login(endpoint, owner);
      Future<List<int>> retrieveAttachment(String id) => endpoint
          .filecloudAttachmentRetrievePost(AttachmentId(attachmentToken: id))
          .requireSuccess();
      expect(await retrieveAttachment(attachment), content);
      await expectLater(
        retrieveAttachment(ownAttachment),
        throwsA(isA<NotFoundException>()),
      );

      // nobody needs it any more once the file is gone as well.
      await endpoint.db.execute(
        'UPDATE ${UserTable.tableUser} SET deleted_at = now() WHERE id = @id',
        values: {'id': other.user.id},
      );
      await endpoint.db.tables.fileCloud.deleteAllForUser(
        endpoint.db,
        owner.user,
      );
      await expectLater(
        retrieveAttachment(attachment),
        throwsA(isA<NotFoundException>()),
      );
    });
    endpointTest('delete users whose attachment was copied to another file', (
      endpoint,
    ) async {
      // the entry with the attachment of [uploader] was copied by [other] to
      // the file of [owner], who did not open the file since then.
      final token = await share(endpoint, readOnly: false);
      final uploader = (await EndpointTestUtil.createUserConfirmed(endpoint))!;
      final uploaderFile = await endpoint
          .filecloudFilePost(content, fileName: fileName)
          .requireSuccess();
      final attachment = await attach(endpoint, uploaderFile.fileToken);
      login(endpoint, other);
      await endpoint
          .filecloudAttachmentTouchPost(
            AttachmentTouch(
              file: FileId(fileToken: token),
              attachmentTokens: [attachment],
            ),
          )
          .requireSuccess();

      Future<void> deleteUser(UserEntity user) async {
        await endpoint.db.tables.fileCloud.deleteAllForUser(endpoint.db, user);
        await endpoint.db.execute(
          'UPDATE ${UserTable.tableUser} SET deleted_at = now() WHERE id = @id',
          values: {'id': user.id},
        );
      }

      Future<List<int>> retrieveAttachment() => endpoint
          .filecloudAttachmentRetrievePost(
            AttachmentId(attachmentToken: attachment),
          )
          .requireSuccess();
      await deleteUser(other.user);
      await deleteUser(uploader.user);
      login(endpoint, owner);
      expect(await retrieveAttachment(), content);

      // nobody needs it any more once the last file is gone.
      await deleteUser(owner.user);
      await expectLater(
        retrieveAttachment(),
        throwsA(isA<NotFoundException>()),
      );
    });
    endpointTest('delete user keeps no data which is not needed', (
      endpoint,
    ) async {
      final token = await share(endpoint, readOnly: false);
      login(endpoint, owner);
      final deletedFile = await endpoint
          .filecloudFilePost(content, fileName: fileName)
          .requireSuccess();
      final deletedShare = await endpoint
          .filecloudFileTokenCreatePost(
            FilecloudFileTokenCreatePostSchema(
              fileToken: deletedFile.fileToken,
              label: 'share',
              readOnly: false,
            ),
          )
          .requireSuccess();
      final ownerAttachment = await attach(endpoint, fileToken);

      login(endpoint, other);
      AttachmentTouch body(String attachment) => AttachmentTouch(
        file: FileId(fileToken: token),
        attachmentTokens: [attachment],
      );
      await endpoint
          .filecloudAttachmentTouchPost(body(ownerAttachment))
          .requireSuccess();
      final unlinked = await attach(endpoint, token);
      await endpoint
          .filecloudAttachmentUnlinkPost(body(unlinked))
          .requireSuccess();
      await attach(endpoint, deletedShare.fileToken);
      login(endpoint, owner);
      await endpoint
          .filecloudFileDeletePost(FileId(fileToken: deletedFile.fileToken))
          .requireSuccess();

      await endpoint.db.tables.fileCloud.deleteAllForUser(
        endpoint.db,
        other.user,
      );

      Future<List<Object?>> column(String sql) async =>
          (await endpoint.db.query(sql)).map((row) => row.first).toList();
      expect(await column('SELECT id::text FROM filecloud_attachment'), [
        ownerAttachment,
      ]);
      expect(
        await column('SELECT user_id::text FROM filecloud_attachment_touch'),
        [owner.user.id],
      );
    });
    endpointTest('touch and unlink check the token', (endpoint) async {
      final token = await share(endpoint, readOnly: true);
      login(endpoint, owner);
      final attachment = await attach(endpoint, fileToken);
      login(endpoint, other);

      AttachmentTouch body(String token) => AttachmentTouch(
        file: FileId(fileToken: token),
        attachmentTokens: [attachment],
      );
      await expectLater(
        endpoint.filecloudAttachmentTouchPost(body(fileToken)),
        throwsA(isA<NotFoundException>()),
      );
      await expectLater(
        endpoint.filecloudAttachmentUnlinkPost(body(fileToken)),
        throwsA(isA<NotFoundException>()),
      );
      await expectLater(
        endpoint.filecloudAttachmentUnlinkPost(body(token)),
        throwsA(isA<ForbiddenException>()),
      );
      // reading a file is enough to use its attachments.
      await endpoint.filecloudAttachmentTouchPost(body(token)).requireSuccess();
    });
    endpointTest('file deleted while another user saves it', (endpoint) async {
      await share(endpoint, readOnly: false);
      login(endpoint, owner);
      await endpoint.filecloudFileDeletePost(FileId(fileToken: fileToken));
      // skips the check of the repository, which ran before the deletion.
      await expectLater(
        endpoint.db.tables.fileCloud.updateFileContent(
          endpoint.db,
          userEntity: owner.user,
          fileToken: fileToken,
          lastVersionToken: versionToken,
          bytes: content2,
        ),
        throwsA(isA<NotFoundException>()),
      );
    });
  });
  group('attachments', () {
    final attachmentContent = utf8.encode('foo');
    final attachmentContent2 = utf8.encode('foo');
    endpointTest('create tokens', (endpoint) async {
      var fakeDate = DateTime.utc(2020);
      final clock = Clock(() => fakeDate);
      await withClock(clock, () async {
        await EndpointTestUtil.createUserConfirmed(endpoint);
        final result = await endpoint
            .filecloudFilePost(content, fileName: fileName)
            .requireSuccess();
        expect(result.versionToken, isNotEmpty);
        expect(result.fileToken, isNotEmpty);

        final a = await endpoint
            .filecloudAttachmentPost(
              attachmentContent,
              fileName: 'foo.bar',
              fileToken: result.fileToken,
            )
            .requireSuccess();
        expect(a.attachmentToken, isNotEmpty);
        final a2 = await endpoint
            .filecloudAttachmentPost(
              attachmentContent2,
              fileName: 'foo.bar',
              fileToken: result.fileToken,
            )
            .requireSuccess();
        expect(a2.attachmentToken, isNotEmpty);
        expect(a.attachmentToken, isNot(a2.attachmentToken));

        final body = await endpoint
            .filecloudAttachmentRetrievePost(
              AttachmentId(attachmentToken: a.attachmentToken),
            )
            .requireSuccess();
        expect(body, attachmentContent);

        final fileCloud = endpoint.db.tables.fileCloud;
        {
          final stats = await fileCloud.countStats(endpoint.db);
          expect(stats.attachmentCount, 2);
          expect(
            stats.attachmentLength,
            attachmentContent.length + attachmentContent2.length,
          );
          expect(stats.attachmentUntouchedMonth, 0);
        }

        fakeDate = fakeDate.add(const Duration(days: 120));
        {
          final stats = await fileCloud.countStats(endpoint.db);
          expect(stats.attachmentUntouchedMonth, 2);
        }

        await endpoint
            .filecloudAttachmentTouchPost(
              AttachmentTouch(
                file: FileId(fileToken: result.fileToken),
                attachmentTokens: [a.attachmentToken],
              ),
            )
            .requireSuccess();
        {
          final stats = await fileCloud.countStats(endpoint.db);
          expect(stats.attachmentUntouchedMonth, 1);
        }
      });
    });
    endpointTest('unlink does not count as touch', (endpoint) async {
      final createdAt = DateTime.utc(2020);
      var now = createdAt;
      await withClock(Clock(() => now), () async {
        final owner = await EndpointTestUtil.createUserConfirmed(endpoint);
        final file = await endpoint
            .filecloudFilePost(content, fileName: fileName)
            .requireSuccess();
        final attachment = await endpoint
            .filecloudAttachmentPost(
              attachmentContent,
              fileName: 'foo.bar',
              fileToken: file.fileToken,
            )
            .requireSuccess();

        final share = await endpoint
            .filecloudFileTokenCreatePost(
              FilecloudFileTokenCreatePostSchema(
                fileToken: file.fileToken,
                label: 'share',
                readOnly: false,
              ),
            )
            .requireSuccess();
        final body = AttachmentTouch(
          file: share,
          attachmentTokens: [
            // attachments which do not exist (any more) are ignored.
            '00000000-0000-4000-8000-000000000000',
            attachment.attachmentToken,
          ],
        );
        Future<void> touch() =>
            endpoint.filecloudAttachmentTouchPost(body).requireSuccess();
        Future<void> unlink() =>
            endpoint.filecloudAttachmentUnlinkPost(body).requireSuccess();
        Future<List<Object?>> touchRow(AuthTokenEntity? token) async =>
            (await endpoint.db.query(
              'SELECT touch_at, unlink_at FROM filecloud_attachment_touch '
              'WHERE user_id = @userId',
              values: {'userId': token!.user.id},
            )).single.toList();

        final touchedAt = now = now.add(const Duration(days: 10));
        await touch();
        now = now.add(const Duration(days: 120));
        await unlink();
        expect(await touchRow(owner), [touchedAt, now]);

        // another user of the file, who never touched the attachment.
        final other = await EndpointTestUtil.createUserConfirmed(endpoint);
        await unlink();
        expect(await touchRow(other), [createdAt, now]);

        final stats = await endpoint.db.tables.fileCloud.countStats(
          endpoint.db,
        );
        expect(stats.attachmentUntouchedMonth, 1);

        // touching links the attachment again.
        await touch();
        expect(await touchRow(other), [now, null]);
      });
    });
  });
}
