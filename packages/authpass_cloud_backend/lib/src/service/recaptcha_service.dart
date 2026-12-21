import 'dart:convert';

import 'package:http/http.dart';
import 'package:logging/logging.dart';
import 'package:quiver/check.dart';

final _logger = Logger('authpass.recaptcha_service');

class RecaptchaService {
  RecaptchaService({required this.secret});
  final String secret;
  late final Client _client = Client();

  Future<bool> verify(String response, [String? remoteIp]) async {
    final resp = await _client.post(
      Uri.parse('https://www.google.com/recaptcha/api/siteverify'),
      body: {
        'secret': secret,
        'response': response,
        if (remoteIp != null) ...{'remoteip': remoteIp},
      },
    );
    checkState(
      resp.statusCode == 200,
      message: () => 'reCAPTCHA request failed (HTTP ${resp.statusCode}).',
    );
    final respJson = json.decode(resp.body) as Map<String, dynamic>;
    final isSuccess = respJson['success'] as bool?;
    _logger.finer('reCAPTCHA success: $isSuccess');
    return isSuccess ?? false;
  }
}
