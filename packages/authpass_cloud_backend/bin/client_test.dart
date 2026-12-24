import 'dart:io';

import 'package:authpass_cloud_backend/src/util/backend_logging.dart';
import 'package:authpass_cloud_shared/authpass_cloud_shared.dart';
import 'package:logging/logging.dart';
import 'package:openapi_base/openapi_base.dart';

final _logger = Logger('authpass.client_test');

Future<void> main() async {
  configureBackendLogging();
  try {
    await _runClient();
  } catch (e) {
    _logger.severe('Client request failed (${e.runtimeType}).');
    exitCode = 255;
  }
}

Future<void> _runClient() async {
  _logger.fine('Starting Client ...');
  final requestSender = HttpRequestSender();
  //  const baseUri = 'https://virtserver.swaggerhub.com/hpoul/Testapi/1.0.0';
  const baseUri = 'https://cloud.authpass.app';
  final client = AuthPassCloudClient(Uri.parse(baseUri), requestSender);
  final registerResponse = (await client.userRegisterPost(
    RegisterRequest(email: 'hpoul.spain@gmail.com'),
  )).requireSuccess();
  _logger.info('Registration succeeded.');
  final authToken = registerResponse.authToken;
  client.setAuth(
    SecuritySchemes.authToken,
    SecuritySchemeHttpData(bearerToken: authToken),
  );

  while (true) {
    await Future<int>.delayed(const Duration(seconds: 5));
    final status = (await client.emailStatusGet()).requireSuccess();
    _logger.info('Confirmation status: ${status.status}');
    if (status.status == EmailStatusGetResponseBody200Status.confirmed) {
      _logger.info('Confirmed 🎉️');
      break;
    }
  }
  requestSender.dispose();
}
