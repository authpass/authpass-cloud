import 'package:authpass_cloud_backend/src/dao/database_access.dart';
import 'package:authpass_cloud_backend/src/env/env.dart';
import 'package:authpass_cloud_backend/src/service/crypto_service.dart';
import 'package:authpass_cloud_backend/src/service/email_delivery_service.dart';
import 'package:authpass_cloud_backend/src/service/email_service.dart';
import 'package:authpass_cloud_backend/src/service/recaptcha_service.dart';
import 'package:authpass_cloud_backend/src/util/background_tasks.dart';

class ServiceProvider({
  required final Env env,
  required final CryptoService cryptoService,
  required final EmailService emailService,
  RecaptchaService? recaptchaService,
}) {
  final RecaptchaService recaptchaService =
      recaptchaService ??
      RecaptchaService(secret: env.config.secrets.recaptchaSecretKey);
  final emailDeliveryService = EmailDeliveryService();
  final background = BackgroundTasks();

  DatabaseAccess createDatabaseAccess() =>
      DatabaseAccess(cryptoService: cryptoService, config: env.config.database);

  /// Runs [task] apart from the transaction of the request, so it stays even if
  /// the request fails.
  Future<T> inOwnTransaction<T>(
    Future<T> Function(DatabaseTransaction db) task,
  ) async {
    final access = createDatabaseAccess();
    try {
      return await access.run(task);
    } finally {
      await access.dispose();
    }
  }
}
