import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../state/auth_providers.dart';
import '../../state/deleted_accounts.dart';

/// Deleting the cloud account, end to end.
///
/// The SERVER erases it (firebase/functions/src/account.ts): every band, the
/// relay jars behind the public tip pages, the Stripe connections, the
/// devices, the link codes, the watermark — and the Firebase Auth user itself,
/// last of all. Only once that callable ANSWERS does this device let go of its copy: cached
/// secrets, band data, the session slot, the directory row.
///
/// Server first, deliberately. A local wipe that ran ahead of a refused call
/// would leave the artist holding an account they can no longer see — and
/// therefore no longer delete.
///
/// A function rather than a method on [AuthController], for the same reason
/// runCloudUpload is one: the scrub needs the ACTIVE PROFILE'S repository to
/// name the bands, and that repository is built downstream of the auth state.
/// A controller reaching back down for it is a circular dependency Riverpod
/// refuses to build.
///
/// Returns the webhook endpoints the server knew, which it has no key to remove
/// at Stripe, and whether the account was still the open one when it went.
/// Throws [AccountCallError] when the server refused: nothing local is touched,
/// because the account still exists.
///
/// [onDeleted] runs as soon as the server has answered.
typedef AccountDeletion = Future<({List<String> stranded, bool wasOpen})>
    Function({Future<void> Function()? onDeleted});

/// The deletion of the open account, to be run later. Everything it needs is
/// taken from [ref] now: the artist can leave the screen [ref] belongs to, or
/// open another account, before it runs and while it does.
({String uid, AccountDeletion run})? accountDeletion(WidgetRef ref) {
  final user = ref.read(authControllerProvider).user;
  if (user == null) return null;
  final leave = ref.read(leaveAccountProvider);
  final deletedAccounts = ref.read(deletedAccountsProvider);
  final service = ref.read(accountServiceProvider)(user.uid);
  return (
    uid: user.uid,
    run: ({onDeleted}) => deletedAccounts.exceptWhile(user.uid, () async {
          final stranded = await service.deleteAccount();
          await onDeleted?.call();
          return (stranded: stranded, wasOpen: await leave(user.uid));
        }),
  );
}
