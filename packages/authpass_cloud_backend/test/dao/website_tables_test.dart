import 'dart:typed_data';

import 'package:authpass_cloud_backend/src/companyimage/besticon.dart';
import 'package:authpass_cloud_backend/src/dao/tables/website_tables.dart';
import 'package:authpass_cloud_backend/src/service/crypto_service.dart';
import 'package:clock/clock.dart';
import 'package:test/test.dart';

import '../endpoint/endpoint_test.dart';

void main() {
  final uri = Uri.parse('https://example.com/');

  endpointTest('stores websites and their best image', (endpoint) async {
    final db = endpoint.db;
    final table = db.tables.website;
    final website = WebsiteEntity(
      id: CryptoService().createSecureUuid(),
      url: uri.toString(),
      urlCanonical: 'https://www.example.com/',
    );
    expect(await table.findWebsite(db, uri), isNull);
    expect(await table.findBestImage(db, uri), isNull);

    final beforeInsert = DateTime.now().toUtc();
    await table.insertWebsite(db, website, errorCode: 'empty');
    final inserted = (await table.findWebsite(db, uri))!;
    expect(inserted.id, website.id);
    expect(inserted.errorCode, 'empty');
    // Written by the database with its current time, which has to be UTC.
    expect(inserted.createdAt.isUtc, isTrue);
    expect(
      inserted.createdAt.difference(beforeInsert).abs(),
      lessThan(const Duration(minutes: 1)),
    );

    final bytes = Uint8List.fromList([0, 1, 127, 128, 255]);
    final imageId = await table.insertWebsiteImage(
      db,
      website,
      ImageInfo(
        uri: 'https://example.com/logo.ico',
        fileName: 'logo.ico.png',
        mimeType: 'image/png',
        bytes: bytes,
        originalByteLength: 7,
        width: 16,
        height: 32,
        brightness: 1,
        imageLinkType: ImageLinkType.favicoGuessed,
      ),
    );
    final now = DateTime.utc(2024, 2, 3, 4, 5, 6);
    await withClock(Clock.fixed(now), () async {
      await table.updateWebsite(
        db,
        websiteId: website.id,
        bestImageId: imageId,
        errorCode: null,
      );
    });
    final updated = (await table.findWebsite(db, uri))!;
    expect(updated.updatedAt, now);
    expect(updated.errorCode, isNull);

    final image = (await table.findBestImage(db, uri))!;
    expect(image.bytes, bytes);
    expect(image.uri, 'https://example.com/logo.ico');
    expect(image.fileName, 'logo.ico.png');
    expect(image.mimeType, 'image/png');
    expect(image.originalByteLength, 7);
    expect(image.width, 16);
    expect(image.height, 32);
    expect(image.brightness, 1.0);
    expect(image.imageLinkType, ImageLinkType.favicoGuessed);

    final stats = await table.countStats(db);
    expect(stats.websiteCount, 1);
    expect(stats.urlCanonicalCount, 1);
  });
}
