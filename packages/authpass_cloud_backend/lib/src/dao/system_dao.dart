import 'package:authpass_cloud_backend/src/dao/database_access.dart';
import 'package:authpass_cloud_backend/src/env/config.dart';
import 'package:authpass_cloud_shared/authpass_cloud_shared.dart';

class SystemDao(final DatabaseTransaction db, final ConfigFileRoot config) {
  Future<SystemStatus> getStats() async {
    final stopwatch = Stopwatch()..start();
    return SystemStatus(
      user: await db.tables.user.countUsers(db),
      website: await db.tables.website.countStats(db),
      mailbox: await db.tables.email.countMailbox(db),
      fileCloud: await db.tables.fileCloud.countStats(db),
      sentEmail: await _countSentEmails(),
      signIn: await _countSignIns(),
      queryTime: stopwatch.elapsedMilliseconds,
    );
  }

  Future<SystemStatusSignIn> _countSignIns() async {
    final count = await db.tables.signIn.count(db);
    return SystemStatusSignIn(
      wrongTries: count.wrongTries,
      addressesTriedOut: count.addressesTriedOut,
      isUnusual: count.isUnusual,
    );
  }

  Future<SystemStatusSentEmail> _countSentEmails() async {
    final count = await db.tables.sentEmail.count(db);
    final limit = config.email.limits.inTotal;
    return SystemStatusSentEmail(
      count: count.all,
      limit: limit,
      isLimitNear: count.all * 2 >= limit,
      withoutSender: count.withoutSender,
    );
  }
}
