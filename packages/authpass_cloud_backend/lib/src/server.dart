import 'dart:io';

import 'package:authpass_cloud_backend/src/dao/account_deletion_repository.dart';
import 'package:authpass_cloud_backend/src/dao/database_access.dart';
import 'package:authpass_cloud_backend/src/dao/email_change_repository.dart';
import 'package:authpass_cloud_backend/src/dao/email_repository.dart';
import 'package:authpass_cloud_backend/src/dao/filecloud_repository.dart';
import 'package:authpass_cloud_backend/src/dao/user_repository.dart';
import 'package:authpass_cloud_backend/src/dao/website_repository.dart';
import 'package:authpass_cloud_backend/src/endpoint/authpass_endpoint.dart';
import 'package:authpass_cloud_backend/src/endpoint/email_confirmation.dart';
import 'package:authpass_cloud_backend/src/endpoint/sign_in_link.dart';
import 'package:authpass_cloud_backend/src/env/config.dart';
import 'package:authpass_cloud_backend/src/env/env.dart';
import 'package:authpass_cloud_backend/src/service/crypto_service.dart';
import 'package:authpass_cloud_backend/src/service/email_service.dart';
import 'package:authpass_cloud_backend/src/service/service_provider.dart';
import 'package:authpass_cloud_backend/src/util/backend_logging.dart';
import 'package:authpass_cloud_backend/src/util/cors_middleware.dart';
import 'package:authpass_cloud_backend/src/util/exception_middleware.dart';
import 'package:authpass_cloud_backend/src/util/header_middleware.dart';
import 'package:authpass_cloud_shared/authpass_cloud_shared.dart';
import 'package:logging/logging.dart';
import 'package:meta/meta.dart';
import 'package:neat_periodic_task/neat_periodic_task.dart';
import 'package:openapi_base/openapi_base.dart' hide OpenApiShelfServer;
// The conditional export's no-op server lacks the VM's pipeline hook.
// ignore: implementation_imports
import 'package:openapi_base/src/server/openapi_shelf_server.dart';
import 'package:shelf/shelf.dart' as shelf;

final _logger = Logger('authpass.server');

class BackendServer({required final Env env}) {
  Future<ServiceProvider> prepareServiceProviderAndDatabase() async {
    final serviceProvider = ServiceProvider(
      env: env,
      cryptoService: CryptoService(),
      emailService: _createEmailService(env),
    );

    final db = serviceProvider.createDatabaseAccess();
    await db.prepareDatabase();
    await db.dispose();
    return serviceProvider;
  }

  EmailService _createEmailService(Env env) {
    if (env.config.email.smtp is EmailSmtpConfig) {
      return MailerEmailService(emailConfig: env.config.email);
    }
    if (!env.assertEnabled) {
      throw StateError(
        'Assertions are not enabled, '
        'no fake email service allowed.',
      );
    }
    return FakeEmailService();
  }
}

/// OpenAPI installs Shelf's URL logger outside the customizable pipeline.
/// Wrap the complete handler so neither it nor Shelf's uncaught error handler
/// writes request data to the console.
class BackendHttpServer extends OpenApiShelfServer {
  BackendHttpServer(super.router, {super.customizePipeline});

  @override
  shelf.Handler preparePipeline() {
    final handler = super.preparePipeline();
    return (request) async {
      try {
        final response = await withoutLibraryPrints(() => handler(request));
        _logger.info('HTTP request completed (${response.statusCode}).');
        return response;
      } on shelf.HijackException {
        rethrow;
      } catch (e) {
        _logger.severe('HTTP request failed (${e.runtimeType}).');
        return shelf.Response.internalServerError();
      }
    };
  }
}

class Server extends BackendServer {
  Server({required super.env});

  Future<void> run() async {
    _logger.fine('Starting HTTP server.');

    final serviceProvider = await prepareServiceProviderAndDatabase();

    final server = createHttpServer(serviceProvider);
    final scheduler = _prepareScheduler(serviceProvider)..start();
    final process = await withSafeHttpErrors(() => startListener(server));
    _logger.info('HTTP server listening.');
    final exitCode = await process.exitCode;
    _logger.fine('exitCode from server: $exitCode');
    await scheduler.stop();
    _logger.fine('Stopped scheduler.');
  }

  @visibleForTesting
  BackendHttpServer createHttpServer(ServiceProvider serviceProvider) =>
      BackendHttpServer(
        AuthPassCloudRouter(AuthPassEndpointProvider(serviceProvider)),
        customizePipeline: (pipeline) => pipeline
            .addMiddleware(
              customizeHeaders({HttpHeaders.serverHeader: 'AuthPass Cloud'}),
            )
            .addMiddleware(SignInLink.middleware)
            .addMiddleware(
              customizeHeaders(
                pageHeaders,
                mimeType: ContentType.html.mimeType,
              ),
            )
            .addMiddleware(
              corsHeaders(
                exposeHeaders: ['etag'],
                allowHeaders: ['filename', 'filetoken', 'versiontoken'],
                originChecker: originOneOfPrefix([
                  'https://web.authpass.app',
                  'https://authpass.github.io',
                  // FIXME remove localhost.
                  'http://localhost',
                ]),
              ),
            )
            .addMiddleware(handleOpenApiException()),
      );

  @protected
  Future<StoppableProcessBase> startListener(BackendHttpServer server) => server
      .startServer(address: env.config.http.host, port: env.config.http.port);

  static const _cleanupTimeout = Duration(minutes: 10);
  final _cleanupFailures = RateLimitedFailureLog(
    _logger,
    'Scheduled file cleanup failed.',
  );

  @visibleForTesting
  Future<void> runCleanup(ServiceProvider serviceProvider) {
    return _cleanupFailures.run(() async {
      final databaseAccess = serviceProvider.createDatabaseAccess();
      try {
        // On its own, as nobody can ask for an email until this is committed.
        await databaseAccess
            .run((db) => db.tables.sentEmail.cleanup(db))
            .timeout(_cleanupTimeout);
        await databaseAccess
            .run((db) => db.tables.signIn.cleanup(db))
            .timeout(_cleanupTimeout);
        await databaseAccess
            .run((db) => db.tables.user.hashStoredTokens(db))
            .timeout(_cleanupTimeout);
        // The scheduler also enforces this deadline, but swallows timeouts.
        await () async {
          _logger.fine('Running fileCloud cleanup.');
          await databaseAccess.run(
            (db) => db.tables.fileCloud.cleanup(db, timeout: _cleanupTimeout),
          );
          // On its own, as it locks in another order.
          await databaseAccess.run(
            (db) => db.tables.fileCloud.cleanupAttachments(db),
          );
        }().timeout(_cleanupTimeout);
        final ended = await databaseAccess
            .run((db) => db.tables.user.endUnusedAuthTokens(db))
            .timeout(_cleanupTimeout);
        if (ended > 0) {
          _logger.info('Signed out $ended devices which are not used.');
        }
        final changes = await databaseAccess
            .run((db) => db.tables.emailChange.findDue(db))
            .timeout(_cleanupTimeout);
        for (final change in changes) {
          // Each on its own, so that one which fails doesn't hold up the others.
          try {
            await databaseAccess
                .run((db) => EmailChangeRepository(db).finish(change))
                .timeout(_cleanupTimeout);
          } catch (error) {
            _logger.severe(
              'Changing an address failed (${error.runtimeType}).',
            );
          }
        }
        final deletions = await databaseAccess
            .run((db) => db.tables.accountDeletion.findDue(db))
            .timeout(_cleanupTimeout);
        for (final deletion in deletions) {
          try {
            await databaseAccess
                .run(
                  (db) => AccountDeletionRepository(db).finish(
                    deletion,
                    tellClosed: (address, closed) =>
                        serviceProvider.emailService.sendAccountClosed(
                          address,
                          erasesAt: closed.erasesAt,
                          language: closed.language,
                        ),
                  ),
                )
                .timeout(_cleanupTimeout);
          } catch (error) {
            _logger.severe(
              'Deleting an account failed (${error.runtimeType}).',
            );
          }
        }
      } finally {
        await databaseAccess.dispose();
      }
    });
  }

  NeatPeriodicTaskScheduler _prepareScheduler(
    ServiceProvider serviceProvider,
  ) => NeatPeriodicTaskScheduler(
    name: 'fileCloudCleanup',
    interval: const Duration(hours: 1),
    timeout: _cleanupTimeout,
    task: () => runCleanup(serviceProvider),
  );
}

class RepositoryProviderImpl(
  final ServiceProvider serviceProvider,
  final DatabaseTransaction db,
) extends RepositoryProvider {
  @override
  late final EmailRepository email = EmailRepository(
    db: db,
    cryptoService: serviceProvider.cryptoService,
    env: serviceProvider.env,
  );
  @override
  late final FileCloudRepository fileCloud = FileCloudRepository(
    db: db,
    cryptoService: serviceProvider.cryptoService,
    env: serviceProvider.env,
  );
  @override
  late final AccountDeletionRepository accountDeletion =
      AccountDeletionRepository(db);
  @override
  late final EmailChangeRepository emailChange = EmailChangeRepository(db);
  @override
  late final UserRepository user = UserRepository(db);
  @override
  late final WebsiteRepository website = WebsiteRepository(
    db,
    serviceProvider.cryptoService,
  );
}

class AuthPassEndpointProvider(final ServiceProvider serviceProvider)
    extends ApiEndpointProvider<AuthPassCloudImpl> {
  @override
  Future<U> invoke<U>(request, callback) async {
    final db = serviceProvider.createDatabaseAccess();
    try {
      return await db.run((conn) async {
        return await callback(
          AuthPassCloudImpl(
            serviceProvider,
            request,
            conn,
            RepositoryProviderImpl(serviceProvider, conn),
          ),
        );
      });
    } finally {
      await db.dispose();
    }
  }
}
