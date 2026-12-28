import 'package:authpass_cloud_backend/src/dao/database_access.dart';
import 'package:authpass_cloud_backend/src/dao/tables/account_deletion_tables.dart';
import 'package:authpass_cloud_backend/src/dao/tables/sign_in_tables.dart';
import 'package:authpass_cloud_backend/src/dao/tables/user_tables.dart';
import 'package:authpass_cloud_backend/src/dao/user_repository.dart';
import 'package:authpass_cloud_backend/src/util/language.dart';
import 'package:authpass_cloud_shared/authpass_cloud_shared.dart';
import 'package:logging/logging.dart';

final _logger = Logger('authpass.account_deletion_repository');

/// What came out of asking to delete an account. If it only starts to wait, the
/// [stopToken] is for the email about that, which has to go out before it
/// counts.
class AccountDeletionStart({
  required final AccountDeletionEntity deletion,
  required final EmailConfirmEntity? stopToken,
});

/// Closes accounts, gives them back and erases them. Closing needs a code from
/// the address or some days in which somebody can stop it.
///
/// Whoever locks several things here does it in this order, like signing in: the
/// request for a code, the address, the account.
class AccountDeletionRepository(final DatabaseTransaction db) {
  /// Closes the account of [device] with the [code], which has to be checked
  /// before. Without one, that waits. Returns null if the code was used or the
  /// device was signed out meanwhile.
  Future<AccountDeletionStart?> start(
    AuthTokenEntity device, {
    required ({String secret, String code})? code,
    required Language language,
  }) async {
    final user = device.user;
    final confirmedBy = code == null
        ? null
        : await db.tables.signIn.use(
            db,
            secret: code.secret,
            code: code.code,
            purpose: CodePurpose.deleteAccount,
            user: user,
          );
    await db.tables.user.lockUser(db, user);
    final deviceNow = await db.tables.user.findAuthToken(
      db,
      tokenId: device.id,
    );
    final email = await db.tables.user.findEmailOfUser(db, user);
    if (deviceNow?.status != AuthTokenStatus.active || email == null) {
      return null;
    }
    if (code != null) {
      // The address can have changed since the code was sent.
      return confirmedBy == email.emailAddress
          ? AccountDeletionStart(deletion: await close(email), stopToken: null)
          : null;
    }
    final isNew = await db.tables.accountDeletion.start(
      db,
      device,
      language: language,
    );
    return AccountDeletionStart(
      deletion: (await db.tables.accountDeletion.find(db, user))!,
      stopToken: !isNew
          ? null
          : await db.tables.user.insertEmailConfirmToken(
              db,
              email,
              purpose: EmailTokenPurpose.stopDeletion,
              authToken: device,
            ),
    );
  }

  /// Whether the account of [user] waits to be closed. Then asking again changes
  /// nothing.
  Future<bool> isPlanned(UserEntity user) async =>
      await db.tables.accountDeletion.find(db, user) != null;

  /// Closes the account of [email], which has to be locked. Nobody is signed in
  /// any more, and nothing which waits goes on.
  Future<AccountDeletionEntity> close(EmailEntity email) async {
    final user = email.user;
    await db.tables.accountDeletion.close(db, user);
    await db.tables.emailChange.stop(db, user);
    await db.tables.signIn.deleteAllForUser(db, user);
    await db.tables.user.endEmailTokens(db, email);
    await db.tables.user.endAllAuthTokens(db, user);
    _logger.info('Account closed.');
    return (await db.tables.accountDeletion.find(db, user))!;
  }

  /// What somebody can take back who signs in to the account of [user]. Null if
  /// it isn't closed.
  Future<DeletedAccount?> findDeleted(UserEntity user) async {
    final deletion = await db.tables.accountDeletion.find(db, user);
    if (deletion == null || !deletion.isClosed) {
      return null;
    }
    final mailboxes = await db.tables.email.findMailboxAll(db, user);
    return DeletedAccount(
      deletedAt: deletion.closesAt,
      erasedAt: deletion.erasesAt,
      vaultCount: await db.tables.fileCloud.countFiles(db, user),
      mailboxCount: mailboxes.length,
    );
  }

  /// Gives back the account for which [device] got a code, and signs it in.
  /// Returns a link to end that again, or null if the account isn't closed any
  /// more.
  Future<EmailConfirmEntity?> restore(AuthTokenEntity device) async {
    final email = await _lockClosed(device, forDeleting: false);
    if (email == null) {
      return null;
    }
    await reopen(device.user);
    await db.tables.user.activateAuthToken(db, device.id);
    return await db.tables.user.insertEmailConfirmToken(
      db,
      email,
      purpose: EmailTokenPurpose.endDevice,
      authToken: device,
    );
  }

  /// Opens the account of [user] again. Lock it before.
  Future<void> reopen(UserEntity user) async {
    await db.tables.accountDeletion.remove(db, user);
    _logger.info('Account taken back.');
  }

  /// Erases the account for which [device] got a code. Returns false if it isn't
  /// closed any more.
  Future<bool> erase(AuthTokenEntity device) async {
    final email = await _lockClosed(device, forDeleting: true);
    if (email == null) {
      return false;
    }
    await UserRepository(db).deleteAccount(email);
    return true;
  }

  /// The address of the closed account, if [device] still waits to get in there.
  Future<EmailEntity?> _lockClosed(
    AuthTokenEntity device, {
    required bool forDeleting,
  }) async {
    await db.tables.user.lockUser(db, device.user, forDeleting: forDeleting);
    final now = await db.tables.user.findAuthToken(db, tokenId: device.id);
    final deletion = await db.tables.accountDeletion.find(db, device.user);
    if (now == null ||
        !now.waitsForClosedAccount ||
        deletion == null ||
        !deletion.isClosed) {
      return null;
    }
    return await db.tables.user.findEmailOfUser(db, device.user);
  }

  /// Closes or erases what waited long enough. Does nothing if somebody stopped
  /// that meanwhile. An account only closes if [tellClosed] works, which gets its
  /// address.
  Future<void> finish(
    AccountDeletionEntity due, {
    required Future<void> Function(
      String address,
      AccountDeletionEntity deletion,
    )
    tellClosed,
  }) async {
    await db.tables.user.lockUser(db, due.user, forDeleting: true);
    final deletion = await db.tables.accountDeletion.find(db, due.user);
    if (deletion == null || !deletion.isDue) {
      return;
    }
    final email = await db.tables.user.findEmailOfUser(db, due.user);
    if (email == null) {
      // Another version of the server erased it.
      _logger.warning('An account without an address was to be deleted.');
      await db.tables.accountDeletion.remove(db, due.user);
      return;
    }
    if (!deletion.isClosed) {
      await tellClosed(email.emailAddress, await close(email));
      return;
    }
    final devices = await db.tables.user.findDevices(db, due.user);
    if (devices.isNotEmpty) {
      // Only a version of the server which doesn't know closed accounts can have
      // let them in. Better keep it than erase what somebody uses.
      _logger.severe('A closed account is in use, so it stays.');
      await reopen(due.user);
      return;
    }
    await UserRepository(db).deleteAccount(email);
  }

  /// Keeps the account of [user], if it isn't closed yet.
  /// Returns false if it is.
  Future<bool> stop(UserEntity user) async {
    await db.tables.user.lockUser(db, user);
    await db.tables.accountDeletion.stop(db, user);
    return !await isPlanned(user);
  }
}
