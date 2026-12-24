import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:collection/collection.dart';
import 'package:dartx/dartx.dart' show IterableDistinctBy;
import 'package:html/parser.dart' show parse;
import 'package:http/http.dart';
import 'package:http/io_client.dart';
import 'package:image/image.dart';
import 'package:logging/logging.dart';

final _logger = Logger('authpass.besticon');

const _maxImageFileSize = 10 * 1024 * 1024;

class ImageInfo({
  /// the original uri from which the image was downloaded.
  required final String uri,

  /// the file name of the image. if the image was reencoded this might
  /// be different from [uri].
  required final String fileName,
  required final String mimeType,
  required final Uint8List bytes,

  /// when the image was re encoded, this contains
  /// the size of the original image.
  required final int? originalByteLength,
  required final int width,
  required final int height,
  required final double brightness,
  required final ImageLinkType imageLinkType,
}) {
  double score({int optimalSize = 512, int optimalRatio = 1}) {
    final image = this;
    // const optimalSize = 512;
    // const optimalRatio = 1;
    // right now, this scoring only works for square images ;-)
    assert(optimalRatio == 1);

    final sizeScoreDistance = (optimalSize - max(image.width, image.height))
        .abs();
    final sizeScore = sizeScoreDistance == 0
        ? 1
        : 1 - (max(0.01, sizeScoreDistance) / optimalSize);
    final ratio = image.width > image.height
        ? image.height / image.width
        : image.width / image.height;
    assert(ratio <= 1, 'something went wrong $width vs $height = $ratio');
    assert(ratio > 0);
    final ratioScore = ratio;
    return (sizeScore + ratioScore) / 2;
  }

  @override
  String toString() {
    return 'ImageInfo{uri: $uri, mimeType: $mimeType, size: $width x $height, brightness: $brightness, type: $imageLinkType}';
  }
}

extension IterableImageInfo<T extends Iterable<ImageInfo>> on T {
  String toDebugString() => map((e) => 'score: ${e.score()}: $e').join('\n');
}

class ImageLink({required final ImageLinkType type, required final Uri uri});

enum ImageLinkType {
  logo,

  /// favicons mentioned in html code.
  favico,

  /// Guessed from the path.
  favicoGuessed,

  /// logos guessed by looking for named img elements.
  logoGuessed,
}

class ResponseException({required final Response response})
    implements Exception {
  String debugString() {
    return '${toString()}\n${response.body}';
  }

  @override
  String toString() {
    return 'Invalid response ${response.statusCode} for '
        '${response.request?.url}';
  }
}

const _cssPathsLink = [
  "link[rel='icon']",
  "link[rel='shortcut icon']",
  "link[rel='apple-touch-icon']",
  "link[rel='apple-touch-icon-precomposed']",

  // Capitalized variants, TODO: refactor
  "link[rel='ICON']",
  "link[rel='SHORTCUT ICON']",
  "link[rel='APPLE-TOUCH-ICON']",
  "link[rel='APPLE-TOUCH-ICON-PRECOMPOSED']",
];

const _cssPathMeta = ["meta[itemprop='image']"];

const _cssLogoImgPaths = [
  '.logo img',
  '.site-logo img',
  'img.logo',
  'img#logo',
  '.navbar-brand img',
  '.brand img',
];

const _iconPaths = [
  '/favicon.ico',
  '/apple-touch-icon.png',
  '/apple-touch-icon-precomposed.png',
];

class _CssPathLink({
  required final String cssPath,
  required final String linkAttribute,
  required final ImageLinkType linkType,
}) {
  @override
  String toString() {
    return '_CssPathLink{cssPath: $cssPath, linkAttribute: $linkAttribute, linkType: $linkType}';
  }
}

Iterable<_CssPathLink> _createCssPathLinks(
  List<String> cssPaths,
  String linkAttribute,
  ImageLinkType type,
) => cssPaths.map(
  (e) => _CssPathLink(cssPath: e, linkAttribute: linkAttribute, linkType: type),
);

final _cssPaths =
    _createCssPathLinks(_cssPathsLink, 'href', ImageLinkType.favico)
        .followedBy(
          _createCssPathLinks(
            _cssLogoImgPaths,
            'src',
            ImageLinkType.logoGuessed,
          ),
        )
        .followedBy(
          _createCssPathLinks(
            _cssPathMeta,
            'content',
            ImageLinkType.logoGuessed,
          ),
        )
        .toList();

class DecodedImage(
  final Image? image,
  final Decoder decoder, {
  final Uint8List? encodedBytes,
  final String? encodedMimetype,

  /// file extension including `.`, e.g. `.webp`
  final String? encodedFileExtension,
}) {
  this
    : assert(
        (encodedBytes == null &&
                encodedMimetype == null &&
                encodedFileExtension == null) ||
            (encodedBytes != null &&
                encodedMimetype != null &&
                encodedFileExtension != null),
      ),
      assert(
        encodedFileExtension == null || encodedFileExtension.startsWith('.'),
      );
}

class BestIcon({
  /// Limits loading the page, including redirects, and then each image.
  /// Callers hold a database transaction, so an unresponsive website must
  /// not keep them waiting.
  final Duration requestTimeout = const Duration(seconds: 10),
}) {
  final Client _client = IOClient(
    HttpClient()..connectionTimeout = const Duration(seconds: 5),
  );

  /// Runs [load] and aborts its requests once [requestTimeout] is over.
  Future<T> _withTimeout<T>(
    Future<T> Function(Future<void> abortTrigger) load,
  ) async {
    final abort = Completer<void>();
    final timer = Timer(requestTimeout, abort.complete);
    try {
      return await load(abort.future);
    } on RequestAbortedException {
      throw TimeoutException('No complete response.', requestTimeout);
    } finally {
      timer.cancel();
    }
  }

  Future<Response> _requestGet(
    Uri uri,
    Future<void> abortTrigger, {
    int count = 0,
  }) async {
    if (count > 10) {
      throw StateError('Too many redirects for $uri, after $count.');
    }
    final req = AbortableRequest('GET', uri, abortTrigger: abortTrigger)
      ..followRedirects = false;
    final response = await Response.fromStream(await _client.send(req));
    final location = response.headers[HttpHeaders.locationHeader];
    if (location != null) {
      final locationUri = uri.resolve(location);
      return await _requestGet(locationUri, abortTrigger, count: count + 1);
    }

    _requireSuccess(response);
    return response;
  }

  /// Decodes the given image. If it is of a format which the
  /// client might not understand, we re-encode it to png.
  DecodedImage? _decodeImageAndReEncode(Uint8List bytes) {
    final decoder = findDecoderForData(bytes);
    if (decoder == null) {
      return null;
    }
    if (decoder is IcoDecoder) {
      // extract the largest image and encode it to webp.
      final image = decoder.decodeImageLargest(bytes)!;
      final pngBytes = PngEncoder().encode(image);
      if (pngBytes.isEmpty) {
        _logger.severe('Unable to encode image to webp.');
      }

      return DecodedImage(
        image,
        decoder,
        encodedBytes: pngBytes,
        encodedMimetype: 'image/png',
        encodedFileExtension: '.png',
      );
    }
    return DecodedImage(decoder.decode(bytes), decoder);
  }

  Future<FetchImageResult> fetchImages(Uri uri) async {
    final imageLinkResult = await _findImageLinks(uri);
    final imageLinks = imageLinkResult.value;
    final images = (await Future.wait(
      imageLinks.map((imageLink) async {
        try {
          final response = await _withTimeout(
            (abortTrigger) async => Response.fromStream(
              await _client.send(
                AbortableRequest(
                  'GET',
                  imageLink.uri,
                  abortTrigger: abortTrigger,
                ),
              ),
            ),
          );
          _requireSuccess(response, acceptOnly: HttpStatus.ok);
          final contentType = ArgumentError.checkNotNull(
            response.headers[HttpHeaders.contentTypeHeader],
            HttpHeaders.contentTypeHeader,
          );
          final ct = ContentType.parse(contentType);
          final imageBytes = response.bodyBytes;
          if (imageBytes.lengthInBytes > _maxImageFileSize) {
            _logger.warning('Image too large (${imageBytes.length} bytes).');
            return null;
          }
          final decoded = _decodeImageAndReEncode(imageBytes);
          final decodedImage = decoded?.image;
          if (decoded == null || decodedImage == null) {
            _logger.fine(
              'Unable to decode image (${imageBytes.length} bytes).',
            );
            return null;
          }
          final fileName = imageLink.uri.pathSegments.last;

          final brightness = _analyseImageBrightnessRatio(decodedImage);
          return ImageInfo(
            uri: imageLink.uri.toString(),
            fileName: fileName + (decoded.encodedFileExtension ?? ''),
            mimeType: decoded.encodedMimetype ?? ct.mimeType,
            bytes: decoded.encodedBytes ?? imageBytes,
            originalByteLength: decoded.encodedBytes == null
                ? null
                : imageBytes.length,
            width: decodedImage.width,
            height: decodedImage.height,
            brightness: brightness,
            imageLinkType: imageLink.type,
          );
        } on ResponseException catch (e) {
          if (e.response.statusCode == 404 &&
              imageLink.type == ImageLinkType.favicoGuessed) {
            // completely ignore guessed paths.
          } else {
            _logger.fine('Image fetch failed (HTTP ${e.response.statusCode}).');
          }
          return null;
        } catch (e) {
          _logger.severe('Image fetch failed (${e.runtimeType}).');
          return null;
        }
      }),
    )).nonNulls.toList();
    return FetchImageResult(urlCanonical: imageLinkResult.key, images: images);
  }

  Future<MapEntry<Uri, List<ImageLink>>> _findImageLinks(Uri uri) async {
    final response = await _withTimeout(
      (abortTrigger) => _requestGet(uri, abortTrigger),
    );
    final baseUri = response.request?.url ?? uri;
    _requireSuccess(response);
    final dom = parse(response.body, sourceUrl: baseUri.toString());

    return MapEntry(
      baseUri,
      _cssPaths
          .expand((cssPath) {
            _logger.finer('looking for $cssPath');
            return dom.querySelectorAll(cssPath.cssPath).map((el) {
              final link = el.attributes[cssPath.linkAttribute];
              if (link == null) {
                _logger.warning('Missing image link attribute.');
                return null;
              }
              _logger.fine('Found $cssPath');
              return ImageLink(
                type: cssPath.linkType,
                uri: baseUri.resolve(link),
              );
            });
          })
          .followedBy(
            _iconPaths.map(
              (e) => ImageLink(
                type: ImageLinkType.favicoGuessed,
                uri: baseUri.resolve(e),
              ),
            ),
          )
          .followedBy(
            dom.querySelectorAll('script[type="application/ld+json"]').map((e) {
              final jsonText = e.text;
              try {
                final ldJson = json.decode(jsonText) as Map<String, dynamic>;
                final dynamic logo = ldJson['logo'];
                if (logo is String) {
                  return ImageLink(
                    type: ImageLinkType.logo,
                    uri: Uri.parse(logo),
                  );
                }
              } catch (e) {
                _logger.severe(
                  'Linked data parsing failed (${e.runtimeType}).',
                );
              }
              return null;
            }),
          )
          .nonNulls
          .distinctBy((e) => e.uri)
          .toList(),
    );
  }

  void _requireSuccess(Response response, {int? acceptOnly}) {
    if (response.statusCode < 200 || response.statusCode > 299) {
      throw ResponseException(response: response);
    }
    if (acceptOnly != null && response.statusCode != acceptOnly) {
      throw ResponseException(response: response);
    }
  }

  /// returns the ratio of dark pixel to bright pixels.
  /// https://stackoverflow.com/a/35914745/109219
  double _analyseImageBrightnessRatio(Image image) {
    final histogram = List.generate(256, (index) => 0, growable: false);
    var count = 0;
    final imageData = image.data;
    if (imageData == null) {
      throw StateError('Unable to analyze image., image.data is null.');
    }
    for (final pixel in imageData) {
      final alpha = pixel.a;
      if (alpha > 200) {
        continue;
      }
      final r = pixel.r;
      final g = pixel.g;
      final b = pixel.b;
      count++;
      final brightness = (0.2126 * r + 0.7152 * g + 0.0722 * b).toInt();
      histogram[brightness]++;
    }
    if (count == 0) {
      _logger.warning('No non-transparent pixels founds.');
      return 1;
    }

    // Count pixels with brightness less then 10
    final darkPixelCount = histogram.sublist(0, 10).sum;
    return darkPixelCount / count;
  }

  /// Closes all connections.
  void dispose() {
    _client.close();
  }
}

class FetchImageResult({
  required final Uri? urlCanonical,
  required final List<ImageInfo> images,
}) {
  @override
  String toString() {
    return 'FetchImageResult{urlCanonical: $urlCanonical, images: $images}';
  }
}
