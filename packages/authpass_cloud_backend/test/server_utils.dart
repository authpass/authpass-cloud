import 'dart:convert';

import 'package:authpass_cloud_backend/src/dao/database_access.dart';
import 'package:authpass_cloud_backend/src/env/config.dart';
import 'package:authpass_cloud_backend/src/env/env.dart';
import 'package:authpass_cloud_backend/src/server.dart';
import 'package:authpass_cloud_backend/src/service/crypto_service.dart';
import 'package:authpass_cloud_backend/src/service/email_service.dart';
import 'package:authpass_cloud_backend/src/service/email_text.dart';
import 'package:authpass_cloud_backend/src/service/service_provider.dart';
import 'package:meta/meta.dart';
import 'package:postgres_utils/postgres_utils.dart';
import 'package:shelf/shelf.dart' as shelf;
import 'package:test/test.dart';

import 'test_utils.dart';

/// Runs [callback] with a server which has a database of its own. Each request
/// has its own transaction, like in production.
@isTest
void serverTest(
  String description,
  Future<void> Function(TestServer server) callback, {
  EmailLimitConfig? limits,
  String mailHost = 'localhost',
}) {
  test(description, () async {
    final db = await TestUtils.setUpDatabase();
    try {
      final server = TestServer(db, limits: limits, mailHost: mailHost);
      await callback(server);
      await server.background();
    } finally {
      await TestUtils.tearDown(db);
    }
  });
}

class TestServer {
  TestServer(this.db, {EmailLimitConfig? limits, String mailHost = 'localhost'})
    : _env = TestEnv(db.config, limits: limits, mailHost: mailHost);

  final DatabaseAccess db;
  final emails = RecordingEmailService();
  final TestEnv _env;
  late final _provider = ServiceProvider(
    env: _env,
    cryptoService: CryptoService(),
    emailService: emails,
  );
  late final _server = Server(env: _env);
  late final shelf.Handler _handler = _server
      .createHttpServer(_provider)
      .preparePipeline();

  /// What the server does every hour.
  Future<void> cleanup() => _server.runCleanup(_provider);

  /// Waits for everything which goes on after an answer.
  Future<void> background() => _provider.background.idle();

  Future<TestResponse> get(
    String path, {
    Map<String, String> headers = const {},
    String? authToken,
  }) => _send('GET', path, headers: headers, authToken: authToken);

  Future<TestResponse> postJson(
    String path,
    Map<String, Object?> body, {
    Map<String, String> headers = const {},
    String? authToken,
  }) => _send(
    'POST',
    path,
    headers: headers,
    authToken: authToken,
    contentType: 'application/json',
    body: json.encode(body),
  );

  Future<TestResponse> postForm(
    String path,
    Map<String, String> body, {
    Map<String, String> headers = const {},
  }) => _send(
    'POST',
    path,
    headers: headers,
    contentType: 'application/x-www-form-urlencoded',
    body: Uri(queryParameters: body).query,
  );

  Future<TestResponse> post(
    String path, {
    Map<String, String> headers = const {},
  }) => _send('POST', path, headers: headers);

  /// What a browser asks before a page of [origin] may send a request.
  Future<TestResponse> preflight(String path, {required String origin}) =>
      _send('OPTIONS', path, headers: {'origin': origin});

  Future<TestResponse> _send(
    String method,
    String path, {
    Map<String, String> headers = const {},
    String? authToken,
    String? contentType,
    String? body,
  }) async {
    final response = await _handler(
      shelf.Request(
        method,
        _env.baseUri.resolve(path),
        headers: {
          'user-agent': 'AuthPass test',
          ...headers,
          'content-type': ?contentType,
          if (authToken != null) ...{'authorization': 'Bearer $authToken'},
        },
        body: body,
      ),
    );
    return TestResponse(
      response.statusCode,
      await response.readAsString(),
      response.headers,
    );
  }
}

class TestResponse {
  TestResponse(this.status, this.body, this.headers);

  final int status;
  final String body;
  final Map<String, String> headers;

  Map<String, Object?> get jsonBody =>
      json.decode(body) as Map<String, Object?>;
}

class SentEmail {
  SentEmail({required this.recipient, required this.email});

  final String recipient;
  final EmailText email;

  Uri get link =>
      Uri.parse(RegExp(r'https?://\S+').firstMatch(email.text)![0]!);

  String get token => link.queryParameters['token']!;

  /// The code as the email shows it, without spaces.
  String get code => RegExp(
    r'^\d{3} \d{3}(?: \d{4})?$',
    multiLine: true,
  ).firstMatch(email.text)![0]!.replaceAll(' ', '');
}

class RecordingEmailService extends EmailServiceImpl {
  final sent = <SentEmail>[];

  /// Thrown by the next attempts to send something.
  Object? failure;

  /// Sending takes until this completes.
  Future<void>? delay;

  @override
  Future<void> sendEmail({
    required String recipient,
    required EmailText email,
  }) async {
    await delay;
    if (failure case final failure?) {
      throw failure;
    }
    sent.add(SentEmail(recipient: recipient, email: email));
  }

  @override
  Future<void> forwardMimeMessage(
    String mimeMessageContent,
    String recipientEmail,
  ) => throw UnimplementedError();
}

class TestEnv extends Env {
  TestEnv(this.database, {this.limits, this.mailHost = 'localhost'});

  final DatabaseConfig database;
  final EmailLimitConfig? limits;

  /// Where the addresses of AuthPass Cloud itself are.
  final String mailHost;

  @override
  bool get debug => true;

  @override
  final baseUri = Uri.parse('https://cloud.example.com');

  @override
  final signInUri = Uri.parse('https://in.example.com');

  @override
  late final config = ConfigFileRoot(
    mailbox: MailboxConfig(defaultHost: mailHost),
    http: const HttpConfig(
      host: 'localhost',
      port: 8080,
      senderHeader: 'X-Sender',
    ),
    email: EmailConfig(fromAddress: 'fake@example.com', limits: limits),
    secrets: EmptySecrets(),
    database: database,
  );
}
