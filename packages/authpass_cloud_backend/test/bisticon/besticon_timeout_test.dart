import 'dart:async';
import 'dart:io';

import 'package:authpass_cloud_backend/src/companyimage/besticon.dart';
import 'package:image/image.dart';
import 'package:test/test.dart';

/// Uses local servers only.
void main() {
  const requestTimeout = Duration(milliseconds: 500);

  test('gives up on a website which never answers', () async {
    final server = await ServerSocket.bind(InternetAddress.loopbackIPv4, 0);
    addTearDown(server.close);
    final connectionClosed = Completer<void>();
    server.listen(
      (socket) => socket.listen(
        (_) {},
        onError: (Object _) {},
        onDone: () {
          socket.destroy();
          connectionClosed.complete();
        },
      ),
    );

    final bi = BestIcon(requestTimeout: requestTimeout);
    addTearDown(bi.dispose);
    await expectLater(
      bi.fetchImages(Uri.parse('http://127.0.0.1:${server.port}/')),
      throwsA(isA<TimeoutException>()),
    );
    // Without waiting for [BestIcon.dispose].
    await connectionClosed.future.timeout(const Duration(seconds: 5));
  });

  test('ignores an image which never arrives', () async {
    final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    addTearDown(() => server.close(force: true));
    server.listen((request) async {
      final response = request.response;
      switch (request.uri.path) {
        case '/':
          response.headers.contentType = ContentType.html;
          response.write(
            '<link rel="icon" href="/ok.png">'
            '<link rel="icon" href="/silent.png">',
          );
        case '/ok.png':
          response.headers.contentType = ContentType('image', 'png');
          response.add(PngEncoder().encode(Image(width: 4, height: 4)));
        case '/silent.png':
          return;
        default:
          response.statusCode = HttpStatus.notFound;
      }
      await response.close();
    });

    final bi = BestIcon(requestTimeout: requestTimeout);
    addTearDown(bi.dispose);
    final result = await bi.fetchImages(
      Uri.parse('http://127.0.0.1:${server.port}/'),
    );
    expect(result.images.map((image) => image.fileName), ['ok.png']);
  });
}
