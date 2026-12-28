import 'dart:typed_data';

import 'package:authpass_cloud_backend/src/dao/database_access.dart';
import 'package:authpass_cloud_backend/src/dao/tables/filecloud_tables.dart';
import 'package:authpass_cloud_backend/src/dao/tables/filecloud_tables_enum.dart';
import 'package:authpass_cloud_backend/src/dao/tables/user_tables.dart';
import 'package:authpass_cloud_backend/src/env/env.dart';
import 'package:authpass_cloud_backend/src/service/crypto_service.dart';
import 'package:authpass_cloud_backend/src/util/forbidden_exception.dart';
import 'package:authpass_cloud_shared/authpass_cloud_shared.dart';
import 'package:logging/logging.dart';
import 'package:openapi_base/openapi_base.dart';

final _logger = Logger('authpass.filecloud_repository');

typedef AttachmentReport = ({List<String> missing, List<AttachmentName> names});

class FileCloudRepository({
  required final DatabaseTransaction db,
  required final CryptoService cryptoService,
  required final Env env,
}) {
  Future<FileUpdated> createFile(
    UserEntity user,
    String fileName,
    Uint8List bytes,
  ) async {
    return db.tables.fileCloud.insertFile(
      db,
      userEntity: user,
      name: fileName,
      bytes: bytes,
    );
  }

  Future<FileUpdated> updateFile(
    UserEntity user, {
    required String fileToken,
    required String versionToken,
    required Uint8List bytes,
  }) async {
    await _requireFile(user, fileToken: fileToken, forWriting: true);
    return await db.tables.fileCloud.updateFileContent(
      db,
      userEntity: user,
      fileToken: fileToken,
      lastVersionToken: versionToken,
      bytes: bytes,
    );
  }

  /// Finds the file for [fileToken], if [user] is allowed to use that token:
  /// the creator token only works for the owner of the file, and readonly
  /// tokens can not be used [forWriting].
  Future<FileInfoDto> _requireFile(
    UserEntity? user, {
    required String fileToken,
    bool forWriting = false,
  }) async {
    final file = await db.tables.fileCloud.getFile(db, fileToken: fileToken);
    if (file == null ||
        (file.tokenType == FileTokenType.creator && file.owner != user)) {
      throw NotFoundException('Unable to find file.');
    }
    if (forWriting && file.tokenType.isReadOnly) {
      throw ForbiddenException('This file is readonly.');
    }
    return file;
  }

  /// returns false if file was not found.
  Future<bool> deleteFile(UserEntity user, {required String fileToken}) async {
    final file = await db.tables.fileCloud.getFile(db, fileToken: fileToken);
    if (file == null) {
      return false;
    }
    if (file.owner != user) {
      _logger.warning('Denied file deletion by a non-owner.');
      return false;
    }
    return await db.tables.fileCloud.deleteFile(db, fileId: file.fileId);
  }

  Future<FileContent> retrieveFileContent({
    required UserEntity? user,
    required String fileToken,
  }) async {
    final fc = await db.tables.fileCloud.selectFileContent(
      db,
      fileToken: fileToken,
    );
    if (fc == null ||
        (fc.tokenType == FileTokenType.creator && fc.owner != user)) {
      throw NotFoundException('Unable to find file.');
    }
    return fc;
  }

  Future<FileInfo> getFileDetails(
    UserEntity? user, {
    required String fileToken,
  }) async {
    final file = await _requireFile(user, fileToken: fileToken);
    return file.fileInfo;
  }

  Future<List<FileInfo>> listAllFiles(UserEntity user) async {
    return db.tables.fileCloud.listAllFiles(db, user);
  }

  Future<String> createToken(
    UserEntity user, {
    required String label,
    required String fileToken,
    required bool readOnly,
  }) async {
    final type = readOnly ? FileTokenType.shareReadonly : FileTokenType.share;
    final f = await _requireFile(user, fileToken: fileToken);
    if (f.owner != user) {
      throw ForbiddenException('Only the owner can share a file right now.');
    }
    return await db.tables.fileCloud.createFileToken(
      db,
      fileId: f.fileId,
      label: label,
      fileTokenType: type,
    );
  }

  Future<List<FileTokenInfo>> listFileTokens(
    UserEntity user, {
    required String fileToken,
  }) async {
    final file = await db.tables.fileCloud.getFile(db, fileToken: fileToken);
    if (file == null || file.owner != user) {
      throw NotFoundException('Unable to find file.');
    }
    return (await db.tables.fileCloud.listFileTokens(db, fileId: file.fileId))
        .where((e) => e.fileTokenType != FileTokenType.creator)
        .map((e) => e.fileTokenInfo)
        .toList();
  }

  Future<String> createAttachment(
    UserEntity user, {
    required Uint8List bytes,
    required String fileToken,
    bool unsaved = false,
  }) async {
    final file = await _requireFile(
      user,
      fileToken: fileToken,
      forWriting: true,
    );
    return await db.tables.fileCloud.insertAttachment(
      db,
      userEntity: user,
      fileId: file.fileId,
      bytes: bytes,
      unsaved: unsaved,
    );
  }

  /// Returns those of the given attachments which don't exist, and the names
  /// which the file should remember.
  Future<AttachmentReport> reportAttachmentUsage(
    UserEntity user,
    AttachmentUsage usage,
  ) async {
    // The attachments of others can be deleted because of this, so only those
    // who could also remove them from the file may tell.
    final file = await _requireFile(
      user,
      fileToken: usage.file.fileToken,
      forWriting: true,
    );
    final missing = await db.tables.fileCloud.reportAttachmentUsage(
      db,
      userEntity: user,
      fileId: file.fileId,
      contentId: usage.versionToken,
      inUse: usage.inUse,
      earlierVersions: usage.earlierVersions,
      remembered: usage.remembered,
    );
    final names = await db.tables.fileCloud.handOverAttachmentNames(
      db,
      user,
      fileId: file.fileId,
      contentId: usage.versionToken,
      known: [...usage.inUse, ...usage.earlierVersions, ...usage.remembered],
    );
    return (missing: missing, names: names);
  }

  Future<List<AttachmentInfo>> listAttachments(
    UserEntity user, {
    required List<String> fileTokens,
  }) => db.tables.fileCloud.listAttachments(db, user, fileTokens: fileTokens);

  /// Returns the ids of those which are deleted.
  Future<List<String>> deleteAttachments(
    UserEntity user,
    List<String> attachmentIds,
  ) => db.tables.fileCloud.deleteAttachments(db, user, attachmentIds);

  /// Returns the ids of those which are not deleted any more.
  Future<List<String>> restoreAttachments(
    UserEntity user,
    List<String> attachmentIds,
  ) => db.tables.fileCloud.restoreAttachments(db, user, attachmentIds);

  Future<void> touchAttachment(
    UserEntity user, {
    required String fileToken,
    required List<String> attachmentIds,
  }) async {
    final file = await _requireFile(user, fileToken: fileToken);
    await db.tables.fileCloud.touchAttachment(
      db,
      userEntity: user,
      fileId: file.fileId,
      attachmentIds: attachmentIds,
    );
  }

  Future<void> unlinkAttachment(
    UserEntity user, {
    required String fileToken,
    required List<String> attachmentIds,
  }) async {
    final file = await _requireFile(
      user,
      fileToken: fileToken,
      forWriting: true,
    );
    await db.tables.fileCloud.unlinkAttachment(
      db,
      userEntity: user,
      fileId: file.fileId,
      attachmentIds: attachmentIds,
    );
  }

  Future<Uint8List> retrieveAttachmentContent(String attachmentId) async {
    final data = await db.tables.fileCloud.loadAttachment(
      db,
      attachmentId: attachmentId,
    );
    if (data == null) {
      throw NotFoundException('Unable to find attachment.');
    }
    return data;
  }
}
