import 'dart:convert';

import 'package:authpass_cloud_backend/src/dao/tables/user_tables.dart';
import 'package:authpass_cloud_backend/src/endpoint/authpass_endpoint.dart';
import 'package:authpass_cloud_backend/src/util/forbidden_exception.dart';
import 'package:authpass_cloud_shared/authpass_cloud_shared.dart';
import 'package:clock/clock.dart';
import 'package:mockito/mockito.dart';
import 'package:openapi_base/openapi_base.dart';
import 'package:test/test.dart';

import 'endpoint_test.dart';

/// A device with one vault, at a time which the test moves.
class _Device(final AuthPassCloudImpl endpoint) {
  DateTime now = DateTime.utc(2027, 1, 10, 12);
  late AuthTokenEntity user;
  late String fileToken;
  late String versionToken;

  void login(AuthTokenEntity token) =>
      when(endpoint.request.headerParameter('Authorization'))
          .thenReturn(['Bearer ${token.token}']);

  void later(Duration duration) => now = now.add(duration);

  Future<void> createVault() async {
    user = (await EndpointTestUtil.createUserConfirmed(endpoint))!;
    final file = await endpoint
        .filecloudFilePost(utf8.encode('vault'), fileName: 'Personal.kdbx')
        .requireSuccess();
    fileToken = file.fileToken;
    versionToken = file.versionToken;
  }

  Future<String> attach({bool? unsaved, String? file}) async =>
      (await endpoint
              .filecloudAttachmentPost(
                utf8.encode('attachment'),
                fileToken: file ?? fileToken,
                unsaved: unsaved,
              )
              .requireSuccess())
          .attachmentToken;

  /// Like an app which doesn't tell what the vault contains.
  Future<void> saveSilently() async {
    versionToken =
        (await endpoint
                .filecloudFilePut(
                  utf8.encode('vault'),
                  fileToken: fileToken,
                  versionToken: versionToken,
                )
                .requireSuccess())
            .versionToken;
  }

  Future<List<String>> tell({
    List<String> inUse = const [],
    List<String> earlier = const [],
    List<String> remembered = const [],
    String? file,
  }) async => (await report(
    inUse: inUse,
    earlier: earlier,
    remembered: remembered,
    file: file,
  )).missingTokens;

  /// Stores the name like older versions of the server did.
  Future<void> storeName(String id, String name) => endpoint.db.execute(
    'UPDATE filecloud_attachment SET name = @name WHERE id = @id',
    values: {'id': id, 'name': name},
  );

  /// The names the vault gets, by the id of the attachment.
  Future<Map<String, String>> storedNames({
    List<String> inUse = const [],
    List<String> earlier = const [],
    List<String> remembered = const [],
  }) async => {
    for (final stored in (await report(
      inUse: inUse,
      earlier: earlier,
      remembered: remembered,
    )).storedNames) ...{stored.attachmentToken: stored.name},
  };

  Future<FilecloudAttachmentUsagePostResponseBody200> report({
    List<String> inUse = const [],
    List<String> earlier = const [],
    List<String> remembered = const [],
    String? file,
  }) => endpoint
      .filecloudAttachmentUsagePost(
        AttachmentUsage(
          file: FileId(fileToken: file ?? fileToken),
          versionToken: versionToken,
          inUse: inUse,
          earlierVersions: earlier,
          remembered: remembered,
        ),
      )
      .requireSuccess();

  Future<void> save({
    List<String> inUse = const [],
    List<String> earlier = const [],
  }) async {
    await saveSilently();
    await tell(inUse: inUse, earlier: earlier);
  }

  Future<List<AttachmentInfo>> list([List<String> files = const []]) async =>
      (await endpoint
              .filecloudAttachmentListPost(
                FilecloudAttachmentListPostSchema(fileTokens: files),
              )
              .requireSuccess())
          .attachments;

  Future<List<String>> delete(List<String> ids) async =>
      (await endpoint
              .filecloudAttachmentDeletePost(
                AttachmentTokens(attachmentTokens: ids),
              )
              .requireSuccess())
          .attachmentTokens;

  Future<List<String>> restore(List<String> ids) async =>
      (await endpoint
              .filecloudAttachmentRestorePost(
                AttachmentTokens(attachmentTokens: ids),
              )
              .requireSuccess())
          .attachmentTokens;

  Future<List<int>> retrieve(String id) => endpoint
      .filecloudAttachmentRetrievePost(AttachmentId(attachmentToken: id))
      .requireSuccess();

  Future<int> cleanup() =>
      endpoint.db.tables.fileCloud.cleanupAttachments(endpoint.db);
}

void main() {
  void deviceTest(
    String description,
    Future<void> Function(_Device device) body,
  ) => endpointTest(description, (endpoint) async {
    final device = _Device(endpoint);
    await withClock(Clock(() => device.now), () async {
      await device.createVault();
      await body(device);
    });
  });

  AttachmentFileUsage? usage(AttachmentInfo info) =>
      info.files.singleOrNull?.usage;

  const day = Duration(days: 1);
  const month = Duration(days: 31);

  group('what a vault needs', () {
    deviceTest('follows the saved versions', (device) async {
      final id = await device.attach();
      expect(
        usage((await device.list()).single),
        AttachmentFileUsage.unknown,
        reason: 'nobody told anything yet',
      );

      await device.save(inUse: [id]);
      device.later(day * 2);
      var info = (await device.list()).single;
      expect(info.attachmentToken, id);
      expect(info.size, 'attachment'.length);
      expect(info.createdAt, DateTime.utc(2027, 1, 10, 12));
      expect(info.seenAt, DateTime.utc(2027, 1, 10, 12));
      expect(info.deletable, false);
      expect(usage(info), AttachmentFileUsage.inUse);
      expect(info.files.single.name, 'Personal.kdbx');
      expect(info.files.single.fileToken, device.fileToken);

      await device.save(earlier: [id]);
      info = (await device.list()).single;
      expect(usage(info), AttachmentFileUsage.earlierVersion);
      expect(info.deletable, true);

      await device.save();
      info = (await device.list()).single;
      expect(usage(info), AttachmentFileUsage.savedState);
      expect(info.deletable, true);

      // an older app has saved the vault.
      await device.saveSilently();
      info = (await device.list()).single;
      expect(usage(info), AttachmentFileUsage.unknown);
      expect(info.deletable, false);
      expect(await device.delete([id]), isEmpty);
    });
    deviceTest('is known without older versions of the vault', (device) async {
      final id = await device.attach();
      await device.save();
      device.later(day * 2);
      final info = (await device.list()).single;
      expect(info.attachmentToken, id);
      expect(info.files, isEmpty);
      expect(info.deletable, true);
    });
    deviceTest('never changes for a version', (device) async {
      final id = await device.attach();
      await device.save(inUse: [id]);
      await device.tell();
      expect(usage((await device.list()).single), AttachmentFileUsage.inUse);
    });
    deviceTest('goes away with the version', (device) async {
      final id = await device.attach();
      await device.save(inUse: [id]);
      await device.save();
      expect(
        usage((await device.list()).single),
        AttachmentFileUsage.savedState,
      );
      await device.save();
      device.later(day * 2);
      await device.endpoint.db.tables.fileCloud.cleanup(device.endpoint.db);
      expect((await device.list()).single.files, isEmpty);
    });
    deviceTest('goes away with the vault', (device) async {
      final id = await device.attach();
      await device.save(inUse: [id]);
      device.later(day * 2);
      await device.endpoint.filecloudFileDeletePost(
        FileId(fileToken: device.fileToken),
      );
      expect((await device.list()).single.files, isEmpty);
      expect(await device.delete([id]), [id]);
    });
    deviceTest('has ids which the server does not know', (device) async {
      const unknown = '00000000-0000-4000-8000-000000000000';
      final id = await device.attach();
      expect(
        await device.tell(inUse: [id, "'; not an id"], remembered: [unknown]),
        unorderedEquals(["'; not an id", unknown]),
      );
      expect(usage((await device.list()).single), AttachmentFileUsage.inUse);
      expect(await device.delete(["'; not an id", unknown]), isEmpty);
      expect(await device.restore(["'; not an id", unknown]), isEmpty);
    });
  });

  group('a name from before', () {
    deviceTest('moves into the vault', (device) async {
      final id = await device.attach();
      await device.storeName(id, 'Passport.pdf');
      expect(await device.storedNames(), {id: 'Passport.pdf'});
      expect((await device.list()).single.name, 'Passport.pdf');

      // saving failed, or it was an older app.
      await device.saveSilently();
      expect(await device.storedNames(), {id: 'Passport.pdf'});

      await device.saveSilently();
      expect(await device.storedNames(remembered: [id]), isEmpty);
      expect((await device.list()).single.name, isNull);
      expect(await device.storedNames(), isEmpty);
    });
    deviceTest('goes away if the vault has the attachment', (device) async {
      final used = await device.attach();
      final earlier = await device.attach();
      await device.storeName(used, 'Used.pdf');
      await device.storeName(earlier, 'Earlier.pdf');
      expect(
        await device.storedNames(inUse: [used], earlier: [earlier]),
        isEmpty,
      );
      expect((await device.list()).map((info) => info.name), [null, null]);
    });
    deviceTest('stays if only an offline copy knows it', (device) async {
      final id = await device.attach();
      await device.storeName(id, 'Passport.pdf');
      final outdated = device.versionToken;
      await device.saveSilently();
      device.versionToken = outdated;
      await device.tell(inUse: [id]);
      expect((await device.list()).single.name, 'Passport.pdf');
    });
    deviceTest('is not for other vaults', (device) async {
      final id = await device.attach();
      await device.storeName(id, 'Passport.pdf');
      final other = await device.endpoint
          .filecloudFilePost(utf8.encode('other'), fileName: 'Other.kdbx')
          .requireSuccess();
      device
        ..fileToken = other.fileToken
        ..versionToken = other.versionToken;
      expect(await device.storedNames(), isEmpty);
      // Like after "save as", when the other vault still misses it.
      expect(await device.storedNames(remembered: [id]), isEmpty);
      expect((await device.list()).single.name, 'Passport.pdf');
    });
  });

  group('deleting', () {
    deviceTest('can be undone for 30 days', (device) async {
      final id = await device.attach();
      await device.save(earlier: [id]);
      device.later(day * 2);
      final deletedAt = device.now;
      expect(await device.delete([id]), [id]);
      device.later(day * 29);
      // a second time does not start over.
      expect(await device.delete([id]), [id]);
      final info = (await device.list()).single;
      expect(info.deletedUntil, deletedAt.add(const Duration(days: 30)));
      expect(info.deletable, false);
      expect(await device.cleanup(), 0);
      expect(await device.retrieve(id), utf8.encode('attachment'));

      expect(await device.restore([id]), [id]);
      expect((await device.list()).single.deletedUntil, isNull);
      device.later(month);
      expect(await device.cleanup(), 0);

      expect(await device.delete([id]), [id]);
      device.later(month);
      expect(await device.cleanup(), 1);
      expect(await device.list(), isEmpty);
      await expectLater(device.retrieve(id), throwsA(isA<NotFoundException>()));
      expect(await device.tell(earlier: [id]), [id]);
    });
    deviceTest('is refused on the first day', (device) async {
      final id = await device.attach();
      await device.save();
      expect((await device.list()).single.deletable, false);
      expect(await device.delete([id]), isEmpty);
      device.later(day * 2);
      expect(await device.delete([id]), [id]);
    });
    deviceTest('is undone by a vault which uses it', (device) async {
      final id = await device.attach();
      await device.save();
      device.later(day * 2);
      await device.delete([id]);
      await device.save(earlier: [id]);
      expect((await device.list()).single.deletedUntil, isNotNull);
      await device.save(inUse: [id]);
      expect((await device.list()).single.deletedUntil, isNull);
    });
    deviceTest('is not undone by an offline copy', (device) async {
      final id = await device.attach();
      await device.save(inUse: [id]);
      final offlineCopy = device.versionToken;
      await device.save();
      device.later(day * 2);
      expect(await device.delete([id]), [id]);
      device.versionToken = offlineCopy;
      expect(await device.tell(inUse: [id]), isEmpty);
      expect((await device.list()).single.deletedUntil, isNotNull);
    });
    deviceTest('waits for a vault which an older app has saved', (
      device,
    ) async {
      final id = await device.attach();
      await device.save();
      device.later(day * 2);
      await device.delete([id]);
      await device.saveSilently();
      device.later(month);
      expect(await device.cleanup(), 0);
      await device.tell(inUse: [id]);
      expect((await device.list()).single.deletedUntil, isNull);
    });
    deviceTest('is only for those who added it', (device) async {
      final id = await device.attach();
      await device.save();
      device.later(day * 2);
      await EndpointTestUtil.createUserConfirmed(device.endpoint);
      expect(await device.list([device.fileToken]), isEmpty);
      expect(await device.delete([id]), isEmpty);
      device.login(device.user);
      expect(await device.delete([id]), [id]);
      await EndpointTestUtil.createUserConfirmed(device.endpoint);
      expect(await device.restore([id]), isEmpty);
    });
    deviceTest('needs a sign in', (device) async {
      EndpointTestUtil.clearAuthToken(device.endpoint);
      for (final request in <Future<Object?> Function()>[
        device.list,
        device.tell,
        () => device.delete([]),
        () => device.restore([]),
      ]) {
        await expectLater(request(), throwsA(isA<UnauthorizedException>()));
      }
    });
  });

  group('an upload', () {
    deviceTest('for an entry which is never saved goes away', (device) async {
      final id = await device.attach(unsaved: true);
      await device.save();
      expect(await device.list(), isEmpty);
      device.later(day * 29);
      expect(await device.cleanup(), 0);
      device.later(day * 2);
      expect(await device.cleanup(), 1);
      await expectLater(device.retrieve(id), throwsA(isA<NotFoundException>()));
    });
    deviceTest('stays once the entry is saved', (device) async {
      final id = await device.attach(unsaved: true);
      await device.save(inUse: [id]);
      await device.save();
      device.later(month);
      expect(await device.cleanup(), 0);
      expect((await device.list()).single.attachmentToken, id);
    });
    deviceTest('stays if a vault outside of AuthPass Cloud has it', (
      device,
    ) async {
      final id = await device.attach(unsaved: true);
      await device.save();
      expect(await device.restore([id]), [id]);
      device.later(month);
      expect(await device.cleanup(), 0);
      expect((await device.list()).single.attachmentToken, id);
    });
    deviceTest('stays if an older app finds it in the vault', (device) async {
      final id = await device.attach(unsaved: true);
      await device.saveSilently();
      await device.endpoint
          .filecloudAttachmentTouchPost(
            AttachmentTouch(
              file: FileId(fileToken: device.fileToken),
              attachmentTokens: [id],
            ),
          )
          .requireSuccess();
      device.later(month);
      expect(await device.cleanup(), 0);
      expect((await device.list()).single.attachmentToken, id);
    });
  });

  group('a shared vault', () {
    Future<String> share(_Device device, {bool readOnly = false}) async =>
        (await device.endpoint
                .filecloudFileTokenCreatePost(
                  FilecloudFileTokenCreatePostSchema(
                    fileToken: device.fileToken,
                    label: 'share',
                    readOnly: readOnly,
                  ),
                )
                .requireSuccess())
            .fileToken;

    deviceTest('keeps what somebody else has added', (device) async {
      final token = await share(device);
      final other = (await EndpointTestUtil.createUserConfirmed(
        device.endpoint,
      ))!;
      final id = await device.attach(file: token);
      device.login(device.user);
      await device.save(inUse: [id]);
      device.later(day * 2);
      expect(await device.list(), isEmpty, reason: 'others have added it');

      device.login(other);
      final file = (await device.list([token])).single.files.single;
      expect(file.usage, AttachmentFileUsage.inUse);
      expect(file.fileToken, token);
      expect(file.name, 'Personal.kdbx');

      // the vault is no longer in the app of [other], or the token is a guess.
      for (final tokens in [
        <String>[],
        [device.fileToken],
      ]) {
        final info = (await device.list(tokens)).single;
        expect(info.files.single.usage, AttachmentFileUsage.inUse);
        expect(info.files.single.fileToken, isNull);
        expect(info.files.single.name, isNull);
        expect(info.deletable, false);
      }
      expect(await device.delete([id]), isEmpty);

      // both have opened the vault, which must not matter afterwards.
      await device.tell(inUse: [id], file: token);
      device.login(device.user);
      await device.save();
      device.login(other);
      expect((await device.list()).single.deletable, true);
      expect(await device.delete([id]), [id]);
    });
    deviceTest('only gives old names to who added it', (device) async {
      final id = await device.attach();
      await device.storeName(id, 'Passport.pdf');
      final own = device.fileToken;
      device.fileToken = await share(device);
      await EndpointTestUtil.createUserConfirmed(device.endpoint);
      expect(await device.storedNames(), isEmpty);
      expect(await device.storedNames(remembered: [id]), isEmpty);
      device
        ..fileToken = own
        ..login(device.user);
      expect((await device.list()).single.name, 'Passport.pdf');
    });
    deviceTest('is not described by those who can only read', (device) async {
      final token = await share(device, readOnly: true);
      await EndpointTestUtil.createUserConfirmed(device.endpoint);
      await expectLater(
        device.tell(file: token),
        throwsA(isA<ForbiddenException>()),
      );
      await expectLater(device.tell(), throwsA(isA<NotFoundException>()));
    });
    deviceTest('and accounts can be deleted', (device) async {
      final token = await share(device);
      final other = (await EndpointTestUtil.createUserConfirmed(
        device.endpoint,
      ))!;
      final id = await device.attach(file: token);
      device.login(device.user);
      final own = await device.attach();
      await device.save(inUse: [id, own]);
      final fileCloud = device.endpoint.db.tables.fileCloud;
      await fileCloud.deleteAllForUser(device.endpoint.db, other.user);
      expect(await device.retrieve(id), utf8.encode('attachment'));
      await fileCloud.deleteAllForUser(device.endpoint.db, device.user.user);
      await expectLater(
        device.retrieve(own),
        throwsA(isA<NotFoundException>()),
      );
    });
  });
}
