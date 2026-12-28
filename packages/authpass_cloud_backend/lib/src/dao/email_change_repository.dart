import 'package:authpass_cloud_backend/src/dao/database_access.dart';
import 'package:authpass_cloud_backend/src/dao/tables/email_change_tables.dart';
import 'package:authpass_cloud_backend/src/dao/tables/sign_in_tables.dart';
import 'package:authpass_cloud_backend/src/dao/tables/user_tables.dart';
import 'package:authpass_cloud_backend/src/dao/user_repository.dart';
import 'package:logging/logging.dart';

final _logger = Logger('authpass.email_change_repository');

/// What came out of confirming a new address.
sealed class EmailChangeResult;

class EmailChanged extends EmailChangeResult;

/// It changes after some days. The [stopToken] is for the email to the current
/// address, which has to go out before this counts.
class EmailChangeWaits({
  required final EmailChangeEntity change,
  required final EmailConfirmEntity stopToken,
}) extends EmailChangeResult;

/// The new address has an account of its own, with something in it.
class EmailAddressInUse extends EmailChangeResult;

/// A code was used, or the device was signed out, since they were checked.
class EmailChangeOutdated({required final bool isCurrentAddress})
    extends EmailChangeResult;

/// Gives an account another address. The new one always proves itself with a
/// code. Then the current one confirms it with a code, too, or it has some days
/// to stop it.
///
/// Whoever locks several things here does it in this order, like signing in: the
/// request for a code, the address, the account.
class EmailChangeRepository(final DatabaseTransaction db) {
  /// Starts to wait for a code to the new address [email], or goes on with the
  /// request which has the [secret]. If the account asked for too many, returns
  /// when it can ask again.
  Future<({SignInRequestEntity? request, DateTime? nextAt})> startNewAddress(
    UserEntity user,
    String email, {
    required String? secret,
  }) async {
    final renewed = await _renew(user, email, CodePurpose.newAddress, secret);
    if (renewed != null) {
      return (request: renewed, nextAt: null);
    }
    await db.tables.user.lockUser(db, user);
    final nextAt = await db.tables.signIn.nextNewAddressAt(db, user);
    return (
      request: nextAt != null
          ? null
          : await db.tables.signIn.insert(
              db,
              email,
              purpose: CodePurpose.newAddress,
              user: user,
            ),
      nextAt: nextAt,
    );
  }

  /// Starts to wait for a code to the current address [email].
  Future<SignInRequestEntity> startCurrentAddress(
    UserEntity user,
    String email, {
    required CodePurpose purpose,
    required String? secret,
  }) async =>
      await _renew(user, email, purpose, secret) ??
      await db.tables.signIn.insert(db, email, purpose: purpose, user: user);

  Future<SignInRequestEntity?> _renew(
    UserEntity user,
    String email,
    CodePurpose purpose,
    String? secret,
  ) async => secret == null
      ? null
      : await db.tables.signIn.renewOrEnd(
          db,
          secret,
          email,
          purpose: purpose,
          user: user,
        );

  /// Uses the codes, which have to be checked before. Without [currentCode], the
  /// change waits.
  Future<EmailChangeResult> confirm(
    AuthTokenEntity device, {
    required ({String secret, String code}) newCode,
    required ({String secret, String code})? currentCode,
  }) async {
    final user = device.user;
    final address = await db.tables.signIn.use(
      db,
      secret: newCode.secret,
      code: newCode.code,
      purpose: CodePurpose.newAddress,
      user: user,
    );
    if (address == null) {
      return EmailChangeOutdated(isCurrentAddress: false);
    }
    final confirmedBy = currentCode == null
        ? null
        : await db.tables.signIn.use(
            db,
            secret: currentCode.secret,
            code: currentCode.code,
            purpose: CodePurpose.changeAddress,
            user: user,
          );
    await db.tables.signIn.lockEmail(db, address);
    await db.tables.user.lockUser(db, user);
    final deviceNow = await db.tables.user.findAuthToken(
      db,
      tokenId: device.id,
    );
    if (deviceNow?.status != AuthTokenStatus.active) {
      return EmailChangeOutdated(isCurrentAddress: false);
    }
    final email = await db.tables.user.findEmailOfUser(db, user);
    if (currentCode != null && confirmedBy != email?.emailAddress) {
      return EmailChangeOutdated(isCurrentAddress: true);
    }
    if (email == null) {
      return EmailChangeOutdated(isCurrentAddress: false);
    }
    if (!await _isFree(address, user)) {
      return EmailAddressInUse();
    }
    if (currentCode != null) {
      await _change(email, address);
      return EmailChanged();
    }
    await db.tables.emailChange.start(db, device, address);
    return EmailChangeWaits(
      change: (await db.tables.emailChange.find(db, user))!,
      stopToken: await db.tables.user.insertEmailConfirmToken(
        db,
        email,
        purpose: EmailTokenPurpose.stopEmailChange,
        authToken: device,
      ),
    );
  }

  /// Changes to [address] if somebody waited long enough for that. Whoever uses
  /// it now can't wait for the task which does that every hour.
  Future<void> finishDue({required String address}) async {
    final due = await db.tables.emailChange.findDue(
      db,
      address: address.toLowerCase(),
    );
    for (final change in due) {
      await finish(change);
    }
  }

  /// Does nothing if somebody stopped the [change] meanwhile. It can also be over
  /// because the new address has an account by now.
  Future<void> finish(EmailChangeEntity change) async {
    await db.tables.signIn.lockEmail(db, change.address);
    await db.tables.user.lockUser(db, change.user);
    if (!await db.tables.emailChange.finish(db, change)) {
      return;
    }
    final email = await db.tables.user.findEmailOfUser(db, change.user);
    if (email == null || !await _isFree(change.address, change.user)) {
      _logger.warning('The address of an account could not change.');
      return;
    }
    await _change(email, change.address);
  }

  /// Whether [user] can have the [address]. An account without anything in it
  /// doesn't count, like one which somebody made to try the new address.
  Future<bool> _isFree(String address, UserEntity user) async {
    final other = await db.tables.user.findUserByEmail(db, address);
    if (other == null || other.user == user) {
      return true;
    }
    // From now on, nobody can add something to it.
    await db.tables.user.lockUser(db, other.user, forDeleting: true);
    return !await db.tables.fileCloud.hasFiles(db, other.user) &&
        !await db.tables.email.hasMailbox(db, other.user);
  }

  /// Only if [_isFree].
  Future<void> _change(EmailEntity email, String address) async {
    final other = await db.tables.user.findUserByEmail(db, address);
    if (other != null && other.user != email.user) {
      await db.tables.user.lockUser(db, other.user, forDeleting: true);
      await UserRepository(db).deleteAccount(other);
    }
    await db.tables.emailChange.stop(db, email.user);
    // Whoever has the new address wasn't told that the account closes.
    await db.tables.accountDeletion.stop(db, email.user);
    await db.tables.user.changeEmailAddress(db, email, address);
    _logger.info('The address of an account changed.');
  }

  /// Keeps the current address of [user].
  Future<void> stop(UserEntity user) => db.tables.emailChange.stop(db, user);
}
