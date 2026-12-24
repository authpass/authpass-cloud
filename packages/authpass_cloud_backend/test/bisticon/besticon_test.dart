import 'dart:io';
import 'dart:typed_data';

import 'package:authpass_cloud_backend/src/companyimage/besticon.dart';
import 'package:image/image.dart';
import 'package:test/test.dart';

/// Response of the local website for one path.
typedef _Page = ({int status, Map<String, String> headers, List<int> body});

_Page _html(String html, {int status = HttpStatus.ok}) => (
  status: status,
  headers: {HttpHeaders.contentTypeHeader: 'text/html; charset=utf-8'},
  body: html.codeUnits,
);

_Page _redirect(String location) => (
  status: HttpStatus.found,
  headers: {HttpHeaders.locationHeader: location},
  body: const [],
);

_Page _image(Uint8List bytes, String type, {int status = HttpStatus.ok}) => (
  status: status,
  headers: {HttpHeaders.contentTypeHeader: type},
  body: bytes,
);

Uint8List _png(int size) =>
    PngEncoder().encode(Image(width: size, height: size));

/// Uses a local server only, since real websites change or block requests.
void main() {
  late Uri website;
  late Map<String, _Page> pages;

  setUp(() async {
    pages = {};
    final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    addTearDown(() => server.close(force: true));
    website = Uri.parse('http://127.0.0.1:${server.port}/');
    server.listen((request) async {
      final page =
          pages[request.uri.path] ??
          _html('not found', status: HttpStatus.notFound);
      final response = request.response..statusCode = page.status;
      page.headers.forEach(response.headers.set);
      if (page.body.isNotEmpty) {
        response.add(page.body);
      }
      await response.close();
    });
  });

  Future<FetchImageResult> fetchImages() async {
    final bestIcon = BestIcon();
    addTearDown(bestIcon.dispose);
    return await bestIcon.fetchImages(website);
  }

  test('finds images linked in the page', () async {
    pages = {
      '/': _html(
        '<link rel="icon" href="/icon.png">'
        '<link rel="apple-touch-icon" href="touch.png">'
        '<div class="logo"><img src="/logo.png"></div>'
        '<script type="application/ld+json">'
        '{"logo": "${website.resolve('/linked-data.png')}"}</script>'
        '<script type="application/ld+json">invalid</script>',
      ),
      '/icon.png': _image(_png(16), 'image/png'),
      '/touch.png': _image(_png(180), 'image/png'),
      '/logo.png': _image(_png(64), 'image/png'),
      '/linked-data.png': _image(_png(512), 'image/png'),
    };

    final result = await fetchImages();

    expect(result.urlCanonical, website);
    expect(
      result.images.map((image) => (image.fileName, image.imageLinkType)),
      unorderedEquals([
        ('icon.png', ImageLinkType.favico),
        ('touch.png', ImageLinkType.favico),
        ('logo.png', ImageLinkType.logoGuessed),
        ('linked-data.png', ImageLinkType.logo),
      ]),
    );
    final touch = result.images.singleWhere((e) => e.fileName == 'touch.png');
    expect((touch.width, touch.height), (180, 180));
    expect(touch.bytes, pages['/touch.png']!.body);
  });

  test('converts a guessed favicon.ico to png', () async {
    final ico = IcoEncoder().encode(Image(width: 32, height: 32));
    pages = {
      '/': _html('<title>No icon</title>'),
      '/favicon.ico': _image(ico, 'image/x-icon'),
    };

    final image = (await fetchImages()).images.single;

    expect(image.imageLinkType, ImageLinkType.favicoGuessed);
    expect((image.fileName, image.mimeType), ('favicon.ico.png', 'image/png'));
    expect(image.originalByteLength, ico.length);
    expect(PngDecoder().isValidFile(image.bytes), isTrue);
  });

  test('resolves images against the target of relative redirects', () async {
    pages = {
      '/': _redirect('/account/login'),
      '/account/login': _redirect('signin/'),
      '/account/signin/': _html('<link rel="icon" href="icon.png">'),
      '/account/signin/icon.png': _image(_png(16), 'image/png'),
    };

    final result = await fetchImages();

    expect(result.urlCanonical, website.resolve('/account/signin/'));
    expect(
      result.images.single.uri,
      '${website.resolve('/account/signin/icon.png')}',
    );
  });

  test('gives up on endless redirects', () async {
    pages = {'/': _redirect('/')};
    await expectLater(fetchImages(), throwsStateError);
  });

  test('ignores broken images', () async {
    pages = {
      '/': _html(
        '<link rel="icon" href="/ok.png">'
        '<link rel="icon" href="/missing.png">'
        '<link rel="icon" href="/empty.png">'
        '<link rel="icon" href="/text.png">',
      ),
      '/ok.png': _image(_png(16), 'image/png'),
      '/empty.png': _image(
        Uint8List(0),
        'image/png',
        status: HttpStatus.noContent,
      ),
      '/text.png': _html('not an image'),
    };

    final result = await fetchImages();

    expect(result.images.map((image) => image.fileName), ['ok.png']);
  });

  test('reports a website which refuses the request', () async {
    pages = {'/': _html('forbidden', status: HttpStatus.forbidden)};
    await expectLater(
      fetchImages(),
      throwsA(
        isA<ResponseException>().having(
          (e) => e.response.statusCode,
          'statusCode',
          HttpStatus.forbidden,
        ),
      ),
    );
  });
}
