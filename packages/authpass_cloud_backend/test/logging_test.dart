import 'dart:async';
import 'dart:io';

import 'package:authpass_cloud_backend/src/cli/serve_command.dart';
import 'package:authpass_cloud_backend/src/cli/smtpd_command.dart';
import 'package:authpass_cloud_backend/src/dao/database_access.dart';
import 'package:authpass_cloud_backend/src/dao/tables/account_deletion_tables.dart';
import 'package:authpass_cloud_backend/src/dao/tables/email_change_tables.dart';
import 'package:authpass_cloud_backend/src/dao/tables/email_tables.dart';
import 'package:authpass_cloud_backend/src/dao/tables/filecloud_tables.dart';
import 'package:authpass_cloud_backend/src/dao/tables/sent_email_tables.dart';
import 'package:authpass_cloud_backend/src/dao/tables/sign_in_tables.dart';
import 'package:authpass_cloud_backend/src/dao/tables/user_tables.dart';
import 'package:authpass_cloud_backend/src/endpoint/authpass_endpoint.dart';
import 'package:authpass_cloud_backend/src/env/config.dart';
import 'package:authpass_cloud_backend/src/env/env.dart';
import 'package:authpass_cloud_backend/src/env/prod.dart';
import 'package:authpass_cloud_backend/src/server.dart';
import 'package:authpass_cloud_backend/src/service/crypto_service.dart';
import 'package:authpass_cloud_backend/src/service/email_delivery_service.dart';
import 'package:authpass_cloud_backend/src/service/email_service.dart';
import 'package:authpass_cloud_backend/src/service/service_provider.dart';
import 'package:authpass_cloud_backend/src/util/backend_logging.dart';
import 'package:authpass_cloud_backend/src/util/exception_middleware.dart';
import 'package:authpass_cloud_shared/authpass_cloud_shared.dart';
import 'package:clock/clock.dart';
import 'package:logging/logging.dart';
import 'package:mailer/mailer.dart' as mailer;
import 'package:mockito/mockito.dart' show Fake;
import 'package:openapi_base/openapi_base.dart';
import 'package:postgres_utils/postgres_utils.dart';
import 'package:shelf/shelf.dart' as shelf;
import 'package:shelf/shelf_io.dart' as shelf_io;
import 'package:smtpd/smtpd.dart';
import 'package:test/test.dart';

const _recipient = 'private-recipient@example.invalid';
const _sender = 'private-sender@example.invalid';
const _url = 'https://example.invalid/confirm?token=private-token';
final _email = EmailConfig(
  fromAddress: _sender,
  smtp: EmailSmtpConfig(
    host: 'private-host.invalid',
    username: 'private-user',
    password: 'private-password',
  ),
);
final _env = ProdEnv(
  ConfigFileRoot(
    email: _email,
    secrets: EmptySecrets(),
    database: defaultDatabaseConfig,
    mailbox: MailboxConfig(defaultHost: 'example.invalid'),
  ),
);

/// Exercise the production appender and inspect all fields, including ones
/// that a particular console formatter might omit.
Future<String> _capture(Future<void> Function() body) async {
  final output = StringBuffer();
  final records = <LogRecord>[];
  final previousLevel = Logger.root.level;
  final previousHierarchy = hierarchicalLoggingEnabled;
  await runZoned(
    () async {
      configureBackendLogging();
      final subscription = Logger.root.onRecord.listen(records.add);
      try {
        await body();
      } finally {
        await subscription.cancel();
        Logger('authpass').clearListeners();
        Logger('authpass').level = null;
        Logger.root.level = previousLevel;
        hierarchicalLoggingEnabled = previousHierarchy;
      }
    },
    zoneSpecification: ZoneSpecification(
      print: (_, _, _, line) => output.writeln(line),
    ),
  );
  expect(records, isNotEmpty);
  for (final record in records) {
    expect(record.message, isNot(contains('private-')));
    expect(record.object, isNull);
    expect(record.error, isNull);
    expect(record.stackTrace, isNull);
  }
  expect(output.toString(), isNot(contains('private-')));
  return output.toString();
}

void main() {
  test(
    'inbound mail is stored intact and only the outcome is logged',
    () async {
      final db = _Database();
      final output = await _capture(() async {
        final status = await EmailDeliveryService().deliverEmail(
          db,
          'From $_sender\nDelivered-To: $_recipient\n'
          'Subject: private-subject\n\nprivate-body\n',
        );
        expect(status, MailSystemStatusCodes.success);
        expect(db.tables.email.subject, 'private-subject');
        expect(db.tables.email.stored, contains('private-body'));
      });
      expect(output, contains('Inbound email stored'));
    },
  );

  test('MIME decoder diagnostics cannot print malformed headers', () async {
    final db = _Database();
    const subject = '=?private-charset?Q?private-subject?=';
    final output = await _capture(() async {
      final status = await EmailDeliveryService().deliverEmailTo(
        db,
        sender: _sender,
        recipient: _recipient,
        content: 'Subject: $subject\r\n\r\nprivate-body',
      );
      expect(status, MailSystemStatusCodes.success);
      expect(db.tables.email.subject, subject);
    });
    expect(output, contains('Inbound email stored'));
  });

  test(
    'malformed, unknown and disabled destinations retain failure codes',
    () async {
      final db = _Database();
      final service = EmailDeliveryService();
      final output = await _capture(() async {
        final invalid = await service.deliverEmail(
          db,
          'private-invalid\nprivate-body',
        );
        expect(invalid.isSuccess, isFalse);
        for (final address in ['private-unknown@example.invalid', _recipient]) {
          db.tables.email.disabled = true;
          final status = await service.deliverEmailTo(
            db,
            sender: _sender,
            recipient: address,
            content: 'Subject: private-subject\r\n\r\nprivate-body',
          );
          expect(status, MailSystemStatusCodes.failureBadDestinationAddress);
        }
        expect(db.tables.email.stored, isNull);
      });
      expect(output, contains('From header'));
      expect(output, contains('Unknown destination'));
      expect(output, contains('Mailbox disabled'));
    },
  );

  test(
    'fake and real send paths keep links and credentials out of logs',
    () async {
      final output = await _capture(() async {
        await FakeEmailService().sendEmailConfirmationForUserDeleteToken(
          _recipient,
          _url,
        );
        final service = MailerEmailService(
          emailConfig: _email,
          send: (message, server, {timeout}) async {
            expect(server.password, 'private-password');
            expect(message.recipients.single, _recipient);
            expect(message.text, contains(_url));
            expect(message.html, contains(_url));
            expect(timeout, const Duration(seconds: 5));
            return _Report();
          },
        );
        await service.sendEmailConfirmationToken(
          _recipient,
          _url,
          device: 'A device',
          isNew: false,
        );
      });
      expect(output, contains('Simulated outbound email'));
      expect(output, contains('Outbound email sent'));
    },
  );

  test(
    'SMTP rejection is rethrown without logging the server response',
    () async {
      final error = mailer.SmtpClientCommunicationException(
        'private-reply $_recipient',
      );
      final service = MailerEmailService(
        emailConfig: _email,
        send: (_, _, {timeout}) async => throw error,
      );
      final output = await _capture(() async {
        await expectLater(
          service.sendEmailConfirmationToken(
            _recipient,
            _url,
            device: 'A device',
            isNew: false,
          ),
          throwsA(same(error)),
        );
      });
      expect(output, contains('Outbound email failed'));
    },
  );

  test('mailer validation problems cannot print invalid recipients', () async {
    final output = await _capture(() async {
      final service = MailerEmailService(emailConfig: _email);
      // Validation fails before a connection is opened.
      await expectLater(
        service.sendEmailConfirmationToken(
          'private-invalid-address',
          _url,
          device: 'A device',
          isNew: false,
        ),
        throwsA(isA<mailer.SmtpMessageValidationException>()),
      );
    });
    expect(output, contains('Outbound email failed'));
  });

  test(
    'registration and deletion requests keep account details private',
    () async {
      final db = _Database();
      final provider = _FakeDatabaseProvider(_WorkingDatabase(db));
      final endpoint = AuthPassCloudImpl(
        provider,
        _Request(),
        db,
        RepositoryProviderImpl(provider, db),
      );
      final output = await _capture(() async {
        final registration = await endpoint
            .userRegisterPost(RegisterRequest(email: _recipient))
            .requireSuccess();
        expect(registration.authToken, 'private-auth');
        final deletion = await endpoint.userDeletePost(
          UserDeletePostSchema(email: _recipient),
        );
        expect(deletion.status, 200);
        await provider.background.idle();
      });
      expect(output, contains('Registration confirmation requested'));
      expect(output, contains('Account deletion confirmation requested'));
    },
  );

  test('failures after an answer only log their type', () async {
    final provider = _FakeDatabaseProvider(_FailingDatabase());
    final db = _Database();
    final endpoint = AuthPassCloudImpl(
      provider,
      _Request(),
      db,
      RepositoryProviderImpl(provider, db),
    );
    final output = await _capture(() async {
      await endpoint.userDeletePost(UserDeletePostSchema(email: _recipient));
      await provider.background.idle();
    });
    expect(
      output,
      contains('Email for deleting an account failed (StateError).'),
    );
  });

  test('authentication and lookup failures omit user inputs', () async {
    final db = _Database();
    final provider = ServiceProvider(
      env: _env,
      cryptoService: CryptoService(),
      emailService: FakeEmailService(),
    );
    final repo = RepositoryProviderImpl(provider, db);
    final endpoint = AuthPassCloudImpl(provider, _Request(), db, repo);
    final output = await _capture(() async {
      await expectLater(
        endpoint.checkStatusPost(xSecret: 'private-secret'),
        throwsA(isA<NotFoundException>()),
      );
      expect(await repo.user.confirmEmailAddress('private-confirmed'), (
        EmailTokenState.used,
        null,
      ));
      expect(await repo.user.deleteAccountForEmailToken('private-missing'), (
        EmailTokenState.unknown,
        null,
      ));
      await expectLater(
        repo.fileCloud.getFileDetails(null, fileToken: 'private-file'),
        throwsA(
          isA<NotFoundException>().having(
            (e) => e.message,
            'message',
            isNot(contains('private-')),
          ),
        ),
      );
      expect(
        await repo.website.findBestImage(
          Uri.parse('https://private-name:private-pass@example.invalid/'),
        ),
        isNull,
      );
    });
    expect(output, contains('Invalid secret'));
    expect(output, contains('Link refused (used)'));
    expect(output, contains('Link refused (unknown)'));
    expect(output, contains('user information'));
  });

  test(
    'OpenAPI and Shelf preserve responses without printing request data',
    () async {
      final output = await _capture(() async {
        final handler = BackendHttpServer(
          _Router(),
          customizePipeline: (p) => p.addMiddleware(handleOpenApiException()),
        ).preparePipeline();
        for (final status in [200, 404, 500]) {
          final response = await handler(
            shelf.Request(
              'GET',
              Uri.parse('https://example.invalid/$status?token=private-query'),
            ),
          );
          expect(response.statusCode, status);
          if (status == 404) {
            expect(await response.readAsString(), contains('private-error'));
          }
        }
      });
      expect(output, contains('HTTP request completed (200)'));
      expect(output, contains('Request rejected (HTTP 404)'));
      expect(output, contains('HTTP request failed'));
    },
  );

  test('Shelf rejects malformed URLs without writing them to stderr', () async {
    final request = _MalformedRequest();
    final errors = _CapturedStderr();
    final output = await _capture(() async {
      await IOOverrides.runZoned(
        () => withSafeHttpErrors(
          () => shelf_io.handleRequest(
            request,
            (_) => fail('Malformed request reached the handler'),
          ),
        ),
        stderr: () => errors,
      );
    });
    expect(request.response.statusCode, 400);
    expect(errors.lines, isEmpty);
    expect(output, contains('HTTP adapter error'));
  });

  test(
    'server startup protects listener errors and reports cleanup timeouts',
    () async {
      final errors = _CapturedStderr();
      final output = await _capture(() async {
        // Shelf installs its own async error handler only in the root error
        // zone. The test runner normally intercepts these errors first.
        final zone = Zone.root.fork(
          specification: ZoneSpecification(
            createTimer: (_, parent, zone, delay, callback) {
              // Let the stalled cleanup hit its deadline during shutdown.
              if (delay == const Duration(minutes: 10)) {
                delay = Duration.zero;
              }
              return parent.createTimer(zone, delay, callback);
            },
          ),
        );
        await zone.run(
          () => IOOverrides.runZoned(_TestServer().run, stderr: () => errors),
        );
      });
      expect(errors.lines, isEmpty);
      expect(output, contains('HTTP adapter error.'));
      expect(output, contains('Scheduled file cleanup failed.'));
      expect(output, contains('Stopped scheduler.'));
    },
  );

  test(
    'SMTP retries and cleanup failures have independent rate limits',
    () async {
      final server = Server(env: _env);
      final provider = _TestProvider(_FailingDatabase());
      final socket = _TestSocket();
      const bindError = SocketException('private-bind-error');
      var now = DateTime.utc(2026);
      var attempts = 0;
      final output = await _capture(
        () => withClock(Clock(() => now), () {
          return IOOverrides.runZoned(
            () => withSmtpBindLogging(() async {
              for (final second in [0, 1, 59, 60]) {
                now = DateTime.utc(2026).add(Duration(seconds: second));
                await expectLater(
                  ServerSocket.bind(InternetAddress.loopbackIPv4, 0),
                  throwsA(same(bindError)),
                );
                await expectLater(
                  server.runCleanup(provider),
                  throwsStateError,
                );
              }
              final bound = await ServerSocket.bind(
                InternetAddress.loopbackIPv6,
                2525,
                backlog: 8,
                v6Only: true,
                shared: true,
              );
              expect(bound, same(socket));
            }),
            serverSocketBind:
                (
                  address,
                  port, {
                  backlog = 0,
                  v6Only = false,
                  shared = false,
                }) async {
                  attempts++;
                  if (port == 0) {
                    throw bindError;
                  }
                  expect(address, InternetAddress.loopbackIPv6);
                  expect(port, 2525);
                  expect(backlog, 8);
                  expect(v6Only && shared, isTrue);
                  return socket;
                },
          );
        }),
      );
      expect(attempts, 5);
      expect('SMTP listener bind failed.'.allMatches(output), hasLength(2));
      expect('Scheduled file cleanup failed.'.allMatches(output), hasLength(2));
    },
  );

  test('SMTP failures keep database errors out of logs and replies', () async {
    final handler = AuthPassMailHandler(
      ServiceProvider(
        env: _env,
        cryptoService: CryptoService(),
        emailService: FakeEmailService(),
      ),
      _FailingDatabase(),
    );
    final client = _SmtpClient();
    const mail = MailObject(
      envelope: MailEnvelope(sender: _sender, recipient: [_recipient]),
      content: 'private-body',
    );
    final safeFailure = throwsA(
      isA<Exception>().having(
        (e) => e.toString(),
        'SMTP reply',
        'Exception: Mail processing failed.',
      ),
    );
    final output = await _capture(() async {
      await expectLater(handler.verifyAddress(client, _recipient), safeFailure);
      await expectLater(handler.handleMail(client, mail), safeFailure);
    });
    expect(output, contains('SMTP address verification failed'));
    expect(output, contains('SMTP delivery failed'));
  });

  test('YAML warnings omit configuration paths and source lines', () async {
    final output = await _capture(() async {
      final config = parseBackendConfig('''
%private-directive private-source
---
database: {}
email: {fromAddress: $_sender}
mailbox: {defaultHost: example.invalid}
secrets:
  recaptchaSecretKey: private-secret
  recaptchaSiteKey: private-site
  emailReceiveToken: private-token
  systemStatusSecret: private-status
''', sourceUrl: 'private-config.yaml');
      expect(config.secrets.emailReceiveToken, 'private-token');
    });
    expect(output, contains('YAML parser warning'));
  });

  test('even severe dependency records stay out of backend output', () async {
    final output = await _capture(() async {
      for (final name in [
        'smtpd_commands',
        'database_access',
        'Connection',
        'IRMessage',
        'openapi_shelf_server',
      ]) {
        Logger(name).severe('private-payload', StateError('private-error'));
      }
      Logger('authpass.test').finest('Safe diagnostic');
    });
    expect(output, contains('Safe diagnostic'));
  });
}

class _CapturedStderr extends Fake implements Stdout {
  final lines = <Object?>[];
  @override
  void writeln([Object? value = '']) => lines.add(value);
}

class _MalformedRequest extends Fake implements HttpRequest {
  @override
  final headers = _Headers();
  @override
  final response = _Response();
  @override
  final connectionInfo = _ConnectionInfo();
  @override
  String get method => 'GET';
  @override
  String get protocolVersion => '1.1';
  @override
  Uri get requestedUri => Uri.parse('$_url&bad=%FF');
}

class _ConnectionInfo extends Fake implements HttpConnectionInfo {}

class _Headers extends Fake implements HttpHeaders {
  @override
  void forEach(void Function(String, List<String>) action) {}
  @override
  set chunkedTransferEncoding(bool value) {}
  @override
  set date(DateTime? value) {}
  @override
  void set(String name, Object value, {bool preserveHeaderCase = false}) {}
}

class _Response extends Fake implements HttpResponse {
  @override
  final headers = _Headers();
  @override
  int statusCode = 0;
  @override
  Future<void> addStream(Stream<List<int>> stream) => stream.drain<void>();
  @override
  Future<void> close() async {}
}

class _TestServer extends Server {
  _TestServer() : super(env: _env);

  @override
  Future<ServiceProvider> prepareServiceProviderAndDatabase() async =>
      _TestProvider(_StalledDatabase());

  @override
  Future<StoppableProcessBase> startListener(BackendHttpServer server) async {
    final requests = StreamController<HttpRequest>();
    shelf_io.serveRequests(requests.stream, server.preparePipeline());
    requests.addError(StateError('private-listener-error'));
    await requests.close();
    return _StoppedProcess();
  }
}

class _StoppedProcess extends Fake implements StoppableProcessBase {
  @override
  Future<int> get exitCode async => 0;
}

class _TestProvider extends Fake implements ServiceProvider {
  _TestProvider(this.database);
  final DatabaseAccess database;

  @override
  DatabaseAccess createDatabaseAccess() => database;
}

class _FakeDatabaseProvider extends ServiceProvider {
  _FakeDatabaseProvider(this.database)
    : super(
        env: _env,
        cryptoService: CryptoService(),
        emailService: FakeEmailService(),
      );
  final DatabaseAccess database;

  @override
  DatabaseAccess createDatabaseAccess() => database;
}

class _WorkingDatabase extends Fake implements DatabaseAccess {
  _WorkingDatabase(this.transaction);
  final DatabaseTransaction transaction;

  @override
  Future<T> run<T>(Future<T> Function(DatabaseTransaction) block) =>
      block(transaction);

  @override
  Future<void> dispose() async {}
}

class _StalledDatabase extends Fake implements DatabaseAccess {
  @override
  Future<T> run<T>(Future<T> Function(DatabaseTransaction) block) =>
      Completer<T>().future;

  @override
  Future<void> dispose() async {}
}

class _TestSocket extends Fake implements ServerSocket {}

class _SmtpClient extends Fake implements SmtpClient {}

class _FailingDatabase extends Fake implements DatabaseAccess {
  @override
  Future<T> run<T>(Future<T> Function(DatabaseTransaction) block) async {
    throw StateError('private-database-error');
  }

  @override
  Future<void> dispose() async {}
}

class _Router extends OpenApiServerRouterBase {
  @override
  void configure() {
    addRoute(
      '/200',
      'get',
      (_) async => CheckGetResponse.response200(),
      security: [],
    );
    addRoute(
      '/404',
      'get',
      (_) async => throw NotFoundException('private-error'),
      security: [],
    );
    addRoute(
      '/500',
      'get',
      (_) async => throw StateError('private-error'),
      security: [],
    );
  }
}

class _Report extends Fake implements mailer.SendReport {
  @override
  String toString() => 'private-report';
}

class _Request extends Fake implements OpenApiRequest {
  @override
  List<String> headerParameter(String name) => ['private-agent'];
}

class _Database extends Fake implements DatabaseTransaction {
  @override
  final _Tables tables = _Tables();
}

class _Tables extends Fake implements AuthPassTables {
  @override
  final _Email email = _Email();
  @override
  final user = _User();
  @override
  final fileCloud = _Files();
  @override
  final sentEmail = _SentEmail();
  @override
  final emailChange = _EmailChange();
  @override
  final accountDeletion = _AccountDeletion();
  @override
  final signIn = _SignIn();
}

class _SentEmail extends Fake implements SentEmailTable {
  @override
  Future<DateTime?> add(
    DatabaseTransactionBase db,
    String address, {
    required String? senderHash,
    required EmailLimitConfig limits,
  }) async => null;
}

class _Email extends Fake implements EmailTable {
  bool disabled = false;
  String? stored;
  String? subject;

  @override
  Future<MailboxEntity?> findMailbox(
    DatabaseTransactionBase db, {
    String? address,
    String? mailboxId,
  }) async {
    if (address != _recipient) {
      return null;
    }
    return MailboxEntity(
      id: 'private-mailbox',
      address: _recipient,
      user: UserEntity(id: 'private-user'),
      disabledAt: disabled ? DateTime.utc(2020) : null,
      deletedAt: null,
    );
  }

  @override
  Future<ApiUuid> insertMessage(
    DatabaseTransactionBase db, {
    required MailboxEntity mailbox,
    required String? sender,
    required String subject,
    required String message,
  }) async {
    expect(sender, _sender);
    this.subject = subject;
    stored = message;
    return ApiUuid.secure();
  }
}

class _EmailChange extends Fake implements EmailChangeTable {
  @override
  Future<List<EmailChangeEntity>> findDue(
    DatabaseTransactionBase db, {
    String? address,
  }) async => [];

  @override
  Future<bool> stop(
    DatabaseTransactionBase db,
    UserEntity user, {
    Set<String>? deviceIds,
  }) async => false;
}

class _AccountDeletion extends Fake implements AccountDeletionTable {
  @override
  Future<void> remove(DatabaseTransactionBase db, UserEntity user) async {}
}

class _SignIn extends Fake implements SignInTable {
  @override
  Future<void> deleteAllForUser(
    DatabaseTransactionBase db,
    UserEntity user,
  ) async {}
}

class _User extends Fake implements UserTable {
  @override
  Future<EmailEntity> findUserByEmail(
    DatabaseTransactionBase db,
    String email,
  ) async {
    return EmailEntity(
      id: 'private-id',
      emailAddress: email,
      user: UserEntity(id: 'private-user'),
      confirmedAt: DateTime.utc(2020),
    );
  }

  @override
  Future<EmailEntity> findOrInsertUser(
    DatabaseTransactionBase db,
    String email,
  ) => findUserByEmail(db, email);

  @override
  Future<AuthTokenEntity> insertAuthToken(
    DatabaseTransactionBase db,
    UserEntity user,
    String userAgent, {
    bool withCode = false,
    bool isAccountClosed = false,
  }) async {
    return AuthTokenEntity(
      id: 'private-auth-id',
      token: 'private-auth',
      status: AuthTokenStatus.created,
      user: user,
      userAgent: userAgent,
    );
  }

  @override
  Future<EmailConfirmEntity> insertEmailConfirmToken(
    DatabaseTransactionBase db,
    EmailEntity email, {
    required EmailTokenPurpose purpose,
    AuthTokenEntity? authToken,
  }) async {
    return EmailConfirmEntity(
      email: email,
      token: 'private-confirmation',
      authToken: authToken,
      confirmedAt: null,
    );
  }

  @override
  Future<void> lockUserOfEmailToken(
    DatabaseTransactionBase db,
    String token, {
    required bool forDeleting,
  }) async {}

  @override
  Future<EmailTokenState> useEmailToken(
    DatabaseTransactionBase db,
    String token,
    EmailTokenPurpose purpose,
  ) async => token == 'private-confirmed'
      ? EmailTokenState.used
      : EmailTokenState.unknown;
}

class _Files extends Fake implements FileCloudTable {
  @override
  Future<FileInfoDto?> getFile(
    DatabaseTransactionBase db, {
    required String fileToken,
  }) async => null;
}
