import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/app_account.dart';
import 'auth_providers.dart';
import 'venue_providers.dart';

/// The open account when its sign-in has ended by itself, for example after
/// "Sign out everywhere else" on another phone. Null in every other case:
/// without internet nothing ends, a sign-in that failed to open at the start may
/// still be good, and a sign-out under way is the artist's own wish. A venue
/// tablet has its own way in and out.
final endedAccountProvider = Provider<AppAccount?>((ref) {
  final open = ref.watch(accountsDirectoryProvider).active;
  return !ref.watch(venueModeActiveProvider) && _hasEnded(ref, open)
      ? open
      : null;
});

/// The accounts of this device that need a new sign-in, the last one used
/// first. A restart leaves none of them open ([endedAccountProvider]).
final endedAccountsProvider = Provider<List<AppAccount>>((ref) {
  if (ref.watch(venueModeActiveProvider)) return const [];
  return [
    for (final account in ref.watch(accountsDirectoryProvider).accounts)
      if (_hasEnded(ref, account)) account,
  ]..sort((a, b) => b.lastUsedAtMs.compareTo(a.lastUsedAtMs));
});

bool _hasEnded(Ref ref, AppAccount account) {
  if (account.isLocal) return false;
  // The news of an end comes as a user who is gone.
  final uid = ref.watch(authControllerProvider.select((s) => s.user?.uid));
  ref.watch(accountSessionsChangesProvider);
  if (uid == account.id ||
      // Firebase did not start: nobody knows anything about any session.
      !ref.watch(authServiceProvider).available ||
      ref.read(leavingAccountsProvider).contains(account.id)) {
    return false;
  }
  final sessions = ref.watch(accountSessionsProvider);
  return sessions.sessionFor(account.id)?.hasEnded ??
      !sessions.hasSlot(account.id);
}
