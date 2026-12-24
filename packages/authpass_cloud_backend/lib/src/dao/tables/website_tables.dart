import 'dart:convert';
import 'dart:typed_data';

import 'package:authpass_cloud_backend/src/companyimage/besticon.dart';
import 'package:authpass_cloud_backend/src/dao/database_access.dart';
import 'package:authpass_cloud_backend/src/service/crypto_service.dart';
import 'package:authpass_cloud_shared/authpass_cloud_shared.dart';
import 'package:clock/clock.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:postgres_utils/postgres_utils.dart';

part 'website_tables.freezed.dart';

class WebsiteTable({required final CryptoService cryptoService})
    extends TableBase
    with TableConstants {
  static const _tableWebsite = 'website';
  static const _tableWebsiteImage = 'website_image';

  static const _colUrl = 'url';
  static const _colFilename = 'filename';
  static const _colOriginalByteLength = 'original_byte_length';
  static const _colUrlCanonical = 'url_canonical';
  static const _colBestImage = 'best_image_id';
  static const _colWebsiteId = 'website_id';
  static const _colMimeType = 'mime_type';
  static const _colBytes = 'bytes';
  static const _colWidth = 'width';
  static const _colHeight = 'height';
  static const _colBrightness = 'brightness';
  static const _colUpdatedAt = 'updated_at';
  static const _colErrorCode = 'error_code';

  /// See [ImageLinkType]
  static const _colImageType = 'image_type';

  @override
  List<String> get tables => [_tableWebsite, _tableWebsiteImage];

  Future<void> createTables(DatabaseTransactionBase conn) async {
    await conn.execute('''
    CREATE TABLE $_tableWebsite (
      $specColumnIdPrimaryKey,
      $specColumnCreatedAt,
      $_colBestImage uuid null,
      $_colUrl varchar not null unique,
      $_colUrlCanonical varchar not null
    );
    CREATE TABLE $_tableWebsiteImage (
      $specColumnIdPrimaryKey,
      $specColumnCreatedAt,
      $_colWebsiteId uuid references $_tableWebsite ($columnId) not null,
      $_colUrl varchar not null,
      $_colMimeType varchar not null,
      $_colBytes bytea not null,
      $_colWidth int not null,
      $_colHeight int not null,
      $_colBrightness double precision not null,
      $_colImageType varchar not null
    );
    ALTER TABLE $_tableWebsite ADD FOREIGN KEY ($_colBestImage) REFERENCES $_tableWebsiteImage ($columnId);
    CREATE INDEX ${_tableWebsite}_${_colUrlCanonical}_idx ON $_tableWebsite ($_colUrlCanonical);
    ''');
  }

  Future<void> migrate7(DatabaseTransaction db) async {
    await db.execute('''
      ALTER TABLE $_tableWebsiteImage
        ADD $_colOriginalByteLength INT NULL,
        ADD $_colFilename VARCHAR NOT NULL DEFAULT '';
      ALTER TABLE $_tableWebsiteImage ALTER $_colFilename DROP DEFAULT;
    ''');
  }

  Future<void> migrate14(DatabaseTransaction db) async {
    await db.execute(
      'ALTER TABLE $_tableWebsite ADD $_colUpdatedAt $typeTimestampNotNull DEFAULT NOW();',
      timeoutInSeconds: 120,
    );
    await db.execute(
      'UPDATE $_tableWebsite SET $_colUpdatedAt = $columnCreatedAt;',
      timeoutInSeconds: 120,
    );
    await db.execute(
      'ALTER TABLE $_tableWebsite ADD $_colErrorCode VARCHAR NULL;',
      timeoutInSeconds: 120,
    );
  }

  Future<void> insertWebsite(
    DatabaseTransactionBase db,
    WebsiteEntity entity, {
    String? errorCode,
  }) async {
    await db.executeInsert(_tableWebsite, {
      columnId: entity.id,
      _colUrl: entity.url,
      _colUrlCanonical: entity.urlCanonical,
      _colErrorCode: errorCode,
      //      _colBestImage: bestImageId,
    });
  }

  // Future<void> updateWebsite(
  //     DatabaseTransaction db, WebsiteEntity entity, {String? errorCode}
  //     ) async {
  //   await db.executeUpdate(_tableWebsite, set: {
  //
  //   }, where: {});
  // }

  Future<WebsiteInfoDto?> findWebsite(
    DatabaseTransactionBase db,
    Uri uri,
  ) async {
    return await db
        .query(
          '''
    SELECT $columnId, $_colUrl, $_colUrlCanonical, $columnCreatedAt, $_colUpdatedAt, $_colErrorCode
    FROM $_tableWebsite
    WHERE $_colUrl = @url
    ''',
          values: {'url': uri.toString()},
        )
        .singleOrNull((row) {
          return WebsiteInfoDto(
            id: row[0] as String,
            url: row[1] as String,
            createdAt: row[3] as DateTime,
            updatedAt: row[4] as DateTime,
            errorCode: row[5] as String?,
          );
        });
  }

  Future<void> updateWebsite(
    DatabaseTransactionBase db, {
    required String websiteId,
    required String? bestImageId,
    required String? errorCode,
  }) async {
    await db.executeUpdate(
      _tableWebsite,
      set: {
        _colBestImage: bestImageId,
        _colErrorCode: errorCode,
        _colUpdatedAt: clock.now().toUtc(),
      },
      where: {columnId: websiteId},
    );
  }

  Future<String> insertWebsiteImage(
    DatabaseTransactionBase db,
    WebsiteEntity website,
    ImageInfo image,
  ) async {
    final uuid = cryptoService.createSecureUuid();
    await db.executeInsert(_tableWebsiteImage, {
      columnId: uuid,
      _colWebsiteId: website.id,
      _colUrl: image.uri,
      _colFilename: image.fileName,
      _colMimeType: image.mimeType,
      _colBytes: CustomBind(
        "decode(@$_colBytes, 'base64')",
        base64.encode(image.bytes),
      ),
      _colOriginalByteLength: image.originalByteLength,
      _colWidth: image.width,
      _colHeight: image.height,
      _colBrightness: image.brightness,
      _colImageType: image.imageLinkType.name,
    });
    return uuid;
  }

  Future<ImageInfo?> findBestImage(DatabaseTransactionBase db, Uri uri) async {
    final result = await db.query(
      '''
    SELECT i.$_colBytes, i.$_colWidth, i.$_colHeight, i.$_colUrl, i.$_colMimeType, i.$_colBrightness, i.$_colImageType,
      i.$_colOriginalByteLength, i.$_colFilename
    FROM $_tableWebsiteImage i
      INNER JOIN $_tableWebsite w ON i.$columnId = $_colBestImage
    WHERE w.$_colUrl = @url LIMIT 1
    ''',
      values: {'url': uri.toString()},
    );
    if (result.isEmpty) {
      return null;
    }
    final row = result.single;
    return ImageInfo(
      bytes: row[0] as Uint8List,
      width: row[1] as int,
      height: row[2] as int,
      uri: row[3] as String,
      mimeType: row[4] as String,
      brightness: row[5] as double,
      imageLinkType: ImageLinkType.values.byName(row[6] as String),
      originalByteLength: row[7] as int?,
      fileName: row[8] as String,
    );
  }

  Future<SystemStatusWebsite> countStats(DatabaseTransactionBase db) async {
    final c = await db
        .query(
          'SELECT count(id), count(distinct $_colUrlCanonical) from '
          '$_tableWebsite',
        )
        .single;
    return SystemStatusWebsite(
      websiteCount: c[0] as int,
      urlCanonicalCount: c[1] as int,
    );
  }
}

@freezed
abstract class WebsiteEntity with _$WebsiteEntity {
  const factory WebsiteEntity({
    required String id,
    required String url,
    required String urlCanonical,
  }) = _WebsiteEntity;
}

class WebsiteInfoDto({
  required final String id,
  required final String url,
  required final DateTime createdAt,
  required final DateTime updatedAt,
  required final String? errorCode,
});
