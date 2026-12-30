import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart' show FirebaseFunctions;
import 'package:firebase_auth/firebase_auth.dart' show FirebaseAuth;
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/legal.dart';
import '../data/firebase/account_service.dart';
import '../data/firebase/account_sessions.dart';
import '../data/firebase/auth_bridge.dart';
import '../data/firebase/emulators.dart';
import '../data/firebase/auth_service.dart';
import '../data/firebase/device_registry.dart';
import '../data/firebase/lasting_listeners.dart';
import '../data/firebase/callables.dart';
import '../data/firebase/sign_in_methods.dart';
import '../data/secure_store.dart';
import '../domain/app_account.dart';
import '../domain/device_kind.dart';
import '../domain/pending_redirect.dart';
import '../domain/sign_in_method.dart';
import '../domain/stripe_connection.dart';
import '../domain/tip_jar.dart';
import 'device_providers.dart';
import 'onboarding_draft.dart';
import 'providers.dart';
import 'set_settler.dart';
import 'sign_in_error.dart';

/// The per-account Firebase stacks, overridden in main() on platforms that
/// have Firebase. The default refuses everything — tests and the platforms
/// without Firebase run local-only, exactly as before.
final accountSessionsProvider =
    Provider<AccountSessions>((ref) => AccountSessions.unavailable());

/// Ticks on every session add/remove so the handle providers below re-resolve
/// — a sign-out must not leave anyone holding the dead account's Firestore.
final accountSessionsChangesProvider = StreamProvider<int>((ref) {
  var n = 0;
  return ref.watch(accountSessionsProvider).changes.map((_) => ++n);
});

/// The ACTIVE profile's Firebase handles. A cloud profile with a live
/// session resolves to that account's own instances — which is what lets the
/// whole repository/session/device stack work unchanged across N signed-in
/// accounts. Everything else (the local profile, a profile whose session
/// died) falls back to the DEFAULT app: the relay's transport home. Null
/// only where Firebase isn't at all (Windows/Linux, tests, a failed boot).
final firebaseAuthProvider = Provider<FirebaseAuth?>((ref) {
  final sessions = ref.watch(accountSessionsProvider);
  // No Firebase, no directory consultation: bare test containers (and the
  // platforms without Firebase) must resolve to null without needing a
  // LocalStore wired up.
  if (!sessions.available) return null;
  ref.watch(accountSessionsChangesProvider);
  final active =
      ref.watch(accountsDirectoryProvider.select((d) => d.activeAccountId));
  if (active != kLocalAccountId) {
    final session = sessions.sessionFor(active);
    if (session != null) return session.auth;
  }
  return sessions.defaultAuth;
});

final firestoreProvider = Provider<FirebaseFirestore?>((ref) {
  final sessions = ref.watch(accountSessionsProvider);
  if (!sessions.available) return null;
  ref.watch(accountSessionsChangesProvider);
  final active =
      ref.watch(accountsDirectoryProvider.select((d) => d.activeAccountId));
  if (active != kLocalAccountId) {
    final db = sessions.sessionFor(active)?.firestore;
    if (db != null) return db;
  }
  return sessions.defaultFirestore;
});

final authServiceProvider =
    Provider<AuthService>((ref) => AuthService(ref.watch(firebaseAuthProvider)));

/// Builds the [AuthService] a slot sign-in runs on — a seam so tests can
/// script the provider flows without a Firebase app behind them.
final slotAuthServiceFactoryProvider =
    Provider<AuthService Function(FirebaseAuth)>((ref) => AuthService.new);

/// Whether an Apple/Google sign-in leaves the page (for the auth bridge)
/// instead of opening a popup. TRUE ON ALL OF THE WEB, and there is no popup
/// path left at all — see the note on [AuthController.signInWithGoogle]. A
/// provider only so tests can drive the redirect machinery without a browser
/// under them.
final webRedirectSignInProvider = Provider<bool>((ref) => kIsWeb);

/// The bridge's answer, if this boot came back from one — parsed out of the
/// boot URL in main(), BEFORE Flutter's URL strategy scrubs the fragment
/// (exactly like the add-device `#c=` link). Null on every ordinary boot.
final bridgeResponseProvider = Provider<BridgeResponse?>((ref) => null);

/// Hands the browser to the bridge. A seam: the real thing navigates the page
/// away and cannot run under a test.
final bridgeLauncherProvider =
    Provider<Future<void> Function(Uri)>((ref) => launchAuthBridge);

/// Completes when the page that left for the bridge is back without an answer,
/// see [pageBroughtBack]. A seam: a test has no browser.
final pageBroughtBackProvider =
    Provider<Future<void> Function()>((ref) => pageBroughtBack);

/// Starts the app anew. A seam like the one above.
final pageReloaderProvider = Provider<void Function()>((ref) => reloadPage);

/// A seam like the ones above.
final signInTabProvider = Provider<SignInTab>((ref) => const SignInTab());

/// Mints the custom token a LINK carries to the bridge — the session of account
/// [uid] itself ([accountFunctionsProvider]), riding along so
/// `linkWithRedirect` upgrades that uid instead of signing somebody new in. A
/// seam so tests can script it without Cloud Functions underneath.
final linkTokenMinterProvider =
    Provider<Future<String> Function(String uid)>((ref) {
  return (uid) async {
    final functions = ref.read(accountFunctionsProvider)(uid);
    if (functions == null) throw const LinkRefusedException();
    final data = await callCallable(functions, 'mintSessionToken');
    final token = data['token'] as String?;
    if (token == null || token.isEmpty) {
      throw const AuthUnavailableException(
          'Sign-in is unavailable right now. Try again in a moment.');
    }
    return token;
  };
});

/// Where the requests of account [uid] go out, signed by that account and nobody
/// else: the server acts for whoever signs. The page and the list of accounts
/// may still name an account whose session is ending, and the default app may
/// hold another account, or the hidden sign-in for tip pages. Null when [uid] is
/// signed in nowhere: then nothing may be sent.
final accountFunctionsProvider =
    Provider<FirebaseFunctions? Function(String? uid)>((ref) => (uid) {
          if (uid == null) return null;
          final sessions = ref.read(accountSessionsProvider);
          if (sessions.isSignedIn(uid)) {
            return sessions.sessionFor(uid)!.functions(kFunctionsRegion);
          }
          return sessions.defaultAuth?.currentUser?.uid == uid
              ? sessions.defaultFunctions(kFunctionsRegion)
              : null;
        });

/// The sign-in methods of account [uid], which signs the requests itself.
final signInMethodServiceProvider =
    Provider<SignInMethodService Function(String uid)>(
        (ref) => (uid) => SignInMethodService(
              uid,
              functions: () => ref.read(accountFunctionsProvider)(uid),
              db: ref.read(accountSessionsProvider).sessionFor(uid)?.firestore ??
                  ref.read(firestoreProvider),
            ));

/// Which accounts open the open one, to show it. Null without a list.
final keptMethodsProvider = StreamProvider<KeptMethods?>((ref) {
  final uid = ref.watch(authControllerProvider.select((s) => s.user?.uid));
  ref.watch(firestoreProvider);
  return uid == null
      ? Stream.value(null)
      : keepListening(
          ref, uid, ref.read(signInMethodServiceProvider)(uid).watch);
});

/// Whether [answer], of a server that was asked by a new Google or Apple sign-in,
/// says that the account does not take this one any more. Only that clear word
/// counts: any other answer, or none within a few seconds, must not stop a
/// sign-in.
@visibleForTesting
Future<bool> saysMethodOff(Future<void> answer) async {
  try {
    await answer.timeout(const Duration(seconds: 5));
    return false;
  } catch (e) {
    return MethodRefusal.of(e) == MethodRefusal.off;
  }
}

/// Whether the account that has just signed in to [PendingSession] refuses this
/// sign-in: see [saysMethodOff].
final methodOffProvider =
    Provider<Future<bool> Function(PendingSession)>((ref) => (pending) async {
          final functions =
              pending.handles.functionsFor?.call(kFunctionsRegion);
          return functions != null &&
              await saysMethodOff(callCallable(functions, 'mintSessionToken'));
        });

/// The account-level callables (deleteAccount today) of account [uid], see
/// [accountFunctionsProvider].
final accountServiceProvider = Provider<AccountService Function(String uid)>(
    (ref) => (uid) =>
        AccountService(functions: ref.read(accountFunctionsProvider)(uid)));

/// [forgetCloudAccountOnDevice] for an account whose session has ended by
/// itself, which is why nobody can name its bands any more.
final forgetAccountProvider = Provider<Future<void> Function(String uid)>(
    (ref) => (uid) => forgetCloudAccountOnDevice(ref, uid, const []));

/// How an account and this device stand: [fetchAccountStanding], asked through
/// the default app, which is there whatever became of the account's own session.
final accountStandingProvider =
    Provider<Future<AccountStanding?> Function(String uid)>(
        (ref) => (uid) => fetchAccountStanding(
            ref
                .read(accountSessionsProvider)
                .defaultFunctions(kFunctionsRegion),
            uid,
            ref.read(deviceIdProvider)));

/// Whether this device may stay in account [uid], from which the artist signed it
/// out: [fetchMayStay], signed by the session of [uid] here. No without one.
final mayStayProvider = Provider<Future<bool> Function(String uid)>((ref) =>
    (uid) => fetchMayStay(
        ref.read(accountFunctionsProvider)(uid), ref.read(deviceIdProvider)));

/// Every profile this device knows (the local one plus signed-in Firebase
/// accounts) and which is active. Persisted device-wide in prefs.
class AccountsDirectoryNotifier extends Notifier<AccountsDirectory> {
  @override
  AccountsDirectory build() =>
      ref.read(localStoreProvider).readAccountsDirectory() ??
      AccountsDirectory.initial();

  Future<void> _commit(AccountsDirectory next) async {
    state = next;
    await ref.read(localStoreProvider).saveAccountsDirectory(next);
  }

  Future<void> upsert(AppAccount account) => _commit(state.withAccount(account));

  Future<void> setActive(String id) async {
    if (!state.contains(id)) return;
    await _commit(state.withActive(id));
  }

  Future<void> remove(String id) => _commit(state.withoutAccount(id));

  Future<void> rename(String id, String name) async {
    final entry = state.accounts.where((a) => a.id == id).firstOrNull;
    if (entry == null) return;
    await _commit(state.withAccount(entry.copyWith(name: name.trim())));
  }
}

final accountsDirectoryProvider =
    NotifierProvider<AccountsDirectoryNotifier, AccountsDirectory>(
        AccountsDirectoryNotifier.new);

/// The accounts (uids, or [kLocalAccountId]) the "terms changed" notice has
/// nothing left to ask in this run of the app: they accepted, or they said
/// "Not now". In memory on purpose — the next start asks the stored record
/// again.
///
/// An acceptance is known here BEFORE its write reaches the server. Whoever
/// reads the server alone sees "never accepted" while that write is in flight.
class TermsSettledNotifier extends Notifier<Set<String>> {
  @override
  Set<String> build() => const {};

  void add(String accountId) {
    if (!state.contains(accountId)) state = {...state, accountId};
  }
}

final termsSettledProvider =
    NotifierProvider<TermsSettledNotifier, Set<String>>(
        TermsSettledNotifier.new);

/// Records that the terms were accepted on this device without an account, by
/// creating a tip page beside the acceptance line or by the "terms changed"
/// notice. Best effort: it never blocks either.
final recordLocalTermsAcceptanceProvider =
    Provider<Future<void> Function(String language)>((ref) => (language) async {
          ref.read(termsSettledProvider.notifier).add(kLocalAccountId);
          try {
            await ref.read(localStoreProvider).saveTermsAcceptance(
                  version: kTermsVersion,
                  language: language,
                  acceptedAtMs: DateTime.now().millisecondsSinceEpoch,
                );
          } catch (e) {
            debugPrint('local terms acceptance write failed: $e');
          }
        });

/// Whether a device-only Stripe key sits in browser storage rather than a
/// keychain: flutter_secure_storage has only localStorage on the web. A
/// provider so tests can render the browser's wording.
final keyInBrowserStorageProvider = Provider<bool>((ref) => kIsWeb);

class AuthState {
  const AuthState({this.user, this.busy = false, this.error});

  /// The signed-in Firebase user, or null (local mode / signed out).
  final AuthUser? user;

  /// A sign-in/out is in flight — buttons disable, spinners spin.
  final bool busy;

  /// The last sign-in failure. Cleared on the next attempt.
  final SignInError? error;

  AuthState copyWith({
    AuthUser? user,
    bool clearUser = false,
    bool? busy,
    SignInError? error,
    bool clearError = false,
  }) =>
      AuthState(
        user: clearUser ? null : (user ?? this.user),
        busy: busy ?? this.busy,
        error: clearError ? null : (error ?? this.error),
      );
}

/// How adding a Google or Apple account ended ([AuthController.linkAccount]).
enum LinkEnd {
  /// On the web: the page is leaving for the sign-in page.
  away,
  cancelled,

  /// The artist picked the very account that was to be replaced. Nothing changed.
  same,
  failed,
  linked,
}

class LinkResult {
  const LinkResult(this.end, {this.user, this.added, this.error});

  final LinkEnd end;
  final AuthUser? user;

  /// What the artist's own sign-in linked.
  final SignInMethod? added;
  final SignInError? error;
}

/// How often each account has shown a new session here, or news of its session.
/// The same account stays open meanwhile, so nothing else tells.
class NewSessions extends Notifier<Map<String, int>> {
  @override
  Map<String, int> build() => const {};

  void add(String uid) => state = {...state, uid: (state[uid] ?? 0) + 1};
}

final newSessionsProvider =
    NotifierProvider<NewSessions, Map<String, int>>(NewSessions.new);

/// The stream of [listen], which reads from account [uid]. When the server
/// refused it, it goes on with the next session of the account here.
Stream<T> keepListening<T>(Ref ref, String uid, Stream<T> Function() listen) {
  final listeners = LastingListeners();
  ref.listen(
      newSessionsProvider.select((s) => s[uid]), (_, _) => listeners.again());
  return listeners.keep(listen);
}

/// Owns the Firebase Auth session: sign-in (Apple/Google/anonymous), account
/// linking, the account name, and sign-out. Mirrors every signed-in user
/// into the accounts directory so the switcher can list it, and keeps a
/// users/{uid} profile doc in Firestore (best effort — offline sign-ins
/// catch up through Firestore's write queue).
class AuthController extends Notifier<AuthState> {
  StreamSubscription<AuthUser?>? _sub;

  /// True while [_run] owns [AuthState.user]. The userChanges stream fires in
  /// the middle of a sign-in, before [_adopt] has put the new account in the
  /// directory — and [_asAccount] would read that half-finished moment as
  /// "not an account" and wipe the user out from under us.
  bool _signingIn = false;

  /// How often "Sign out everywhere else" has begun here, by account. It ends all
  /// sessions from before, also the one that an older token would open.
  final _cuts = <String, int>{};

  int _cutOf(String uid) => _cuts[uid] ?? 0;

  /// The last sign-in with a token of each account that is on its way.
  final _turns = <String, Future<void>>{};

  /// "Sign out everywhere else" of account [uid] begins: no token that was asked
  /// for until now is used any more.
  void beginCut(String uid) => _cuts[uid] = _cutOf(uid) + 1;

  /// Runs [signIn] for account [uid] after the one before it, whose answer may
  /// come at any time: the last one asked for is the session that stays.
  Future<AuthUser?> _inTurn(
      String uid, Future<AuthUser?> Function() signIn) {
    final before = _turns[uid];
    final mine = before == null ? signIn() : before.then((_) => signIn());
    final done = mine.then<void>((_) {}, onError: (Object _) {});
    _turns[uid] = done;
    unawaited(done.then((_) {
      if (identical(_turns[uid], done)) _turns.remove(uid);
    }));
    return mine;
  }

  /// A token for the open account [uid], good for [signInAgain] until the next
  /// [beginCut].
  Future<({String token, int cut})> _ownToken(String uid) async {
    final cut = _cutOf(uid);
    return (token: await ref.read(linkTokenMinterProvider)(uid), cut: cut);
  }

  @override
  AuthState build() {
    ref.onDispose(() => _sub?.cancel());
    final service = ref.watch(authServiceProvider);
    _sub?.cancel();
    String? heard;
    _sub = service.userChanges().listen((user) {
      // Another tab of this browser has signed out the other devices: its new
      // session is this one's, too.
      if (user != null && user.uid == heard) {
        ref.read(newSessionsProvider.notifier).add(user.uid);
      }
      heard = user?.uid;
      if (_signingIn) return;
      // A profile switch swaps the service out from under this listener:
      // its cancel comes with the REBUILD, but a queued event (the old
      // stream's replay) can still land first — and writing it would
      // clobber the new account's state right after the flush. Stale
      // generation, stale event: drop it.
      if (ref.read(authServiceProvider) != service) return;
      final account = _asAccount(user);
      state = state.copyWith(user: account, clearUser: account == null);
    });
    return AuthState(user: _asAccount(service.currentUser));
  }

  /// The Firebase user, IF it is an account this app should present as one.
  ///
  /// The relay signs in anonymously out of band, purely as a transport
  /// credential for the jar callables and the tip listener (see [RelayAuth]) —
  /// a local-profile artist has no account and must not acquire one by using
  /// the relay. That uid is a Firebase user like any other, so it surfaces on
  /// [AuthService.userChanges]; everything downstream of [AuthState.user] (the
  /// signed-in row in Settings, the switcher, the cloud-upload offer, the
  /// device registry) must not see it.
  ///
  /// The directory is the discriminator, not the kind: an *explicit*
  /// anonymous sign-in is a real account here (the "continue without an
  /// account" path), and [_adopt] records it. A transport uid never is.
  AuthUser? _asAccount(AuthUser? user) {
    if (user == null || user.kind != AccountKind.anonymous) return user;
    return ref.read(accountsDirectoryProvider).contains(user.uid) ? user : null;
  }

  bool get available => ref.read(authServiceProvider).available;

  /// On the WEB these do not return a user: they hand the browser to the
  /// provider ([_startRedirect]) and the app is torn down by the navigation.
  /// The result is claimed on the next boot by [consumePendingRedirect], which
  /// routes it through the very same slot/adopt path a native sign-in takes.
  ///
  /// There is no popup path any more, on any browser. Popups are blocked on
  /// iOS Safari unless they open inside a direct user gesture (the await before
  /// Firebase opens one is already enough to lose it), and inside an installed
  /// PWA the popup opens in a context that cannot post its result back — so it
  /// never errors, it just hangs. A "try popup, fall back on error" scheme
  /// cannot see that hang; the only way for a spinner to have no path to
  /// running forever is to not open a popup at all.
  ///
  /// [origin] is where the user was, so the return leg can put them back.
  ///
  /// [linkTo] adds the sign-in to that account instead of signing in: the one
  /// the artist sees while tapping. When it is not the open account any more, or
  /// is signed out here, nothing is linked and nobody is signed in.
  ///
  /// [termsLanguage] is the language of the acceptance line ([LegalNotice])
  /// shown beside the button. Null — the default — means the line was not on
  /// screen, and nothing is recorded: an acceptance is only ever what a person
  /// did in front of that sentence, never a side effect of a session.
  Future<AuthUser?> signInWithApple({
    String? linkTo,
    RedirectOrigin origin = RedirectOrigin.app,
    String? termsLanguage,
  }) =>
      _signInWith(OAuthProviderKind.apple, linkTo, origin, termsLanguage);

  Future<AuthUser?> signInWithGoogle({
    String? linkTo,
    RedirectOrigin origin = RedirectOrigin.app,
    String? termsLanguage,
  }) =>
      _signInWith(OAuthProviderKind.google, linkTo, origin, termsLanguage);

  Future<AuthUser?> _signInWith(OAuthProviderKind kind, String? linkTo,
      RedirectOrigin origin, String? termsLanguage) async {
    if (linkTo != null) {
      final result = await linkAccount(linkTo, kind,
          origin: origin, termsLanguage: termsLanguage);
      return result.user;
    }
    if (ref.read(webRedirectSignInProvider)) {
      return _startRedirect(kind,
          linkTo: null, origin: origin, termsLanguage: termsLanguage);
    }
    return _run(
        (s) => kind == OAuthProviderKind.apple
            ? s.signInWithApple()
            : s.signInWithGoogle(),
        provider: kind,
        termsLanguage: termsLanguage);
  }

  /// Adds an account of this [kind] to account [uid], the open one: the only way
  /// a sign-in method is added.
  ///
  /// An account with a list of its methods ([KeptMethods]) refuses a session
  /// that came in with any other. So the server is told first, with the id from
  /// the artist's own choice, and then the account is linked. On the web the id
  /// is known only after the trip: [consumePendingRedirect] tells it then.
  ///
  /// [replaces] is one of the same kind that goes for it. Firebase holds one of
  /// each kind, so it has to go first. Where the phone knows the new one before
  /// that, the server checks that it is free. The caller notes on the device what
  /// is going on ([SignOutNote]).
  Future<LinkResult> linkAccount(
    String uid,
    OAuthProviderKind provider, {
    RedirectOrigin origin = RedirectOrigin.app,
    SignInMethod? replaces,
    String? termsLanguage,
  }) async {
    if (state.busy) return const LinkResult(LinkEnd.cancelled);
    final kind = AccountKind.values.byName(provider.name);
    if (ref.read(webRedirectSignInProvider)) {
      String? token;
      if (replaces != null) {
        state = state.copyWith(busy: true, clearError: true);
        try {
          _toLink(uid);
          // First, so that nothing is removed when there is no way on.
          token = await ref.read(linkTokenMinterProvider)(uid);
          await ref
              .read(signInMethodServiceProvider)(uid)
              .remove(kind, forReplacement: true);
        } catch (e) {
          return _linkFailed(e, provider);
        } finally {
          state = state.copyWith(busy: false);
        }
      }
      await _startRedirect(provider,
          linkTo: uid,
          origin: origin,
          linkToken: token,
          termsLanguage: termsLanguage);
      final error = state.error;
      return error == null
          ? const LinkResult(LinkEnd.away)
          : LinkResult(LinkEnd.failed, error: error);
    }

    state = state.copyWith(busy: true, clearError: true);
    _signingIn = true;
    try {
      final service = _toLink(uid);
      final methods = ref.read(signInMethodServiceProvider)(uid);
      // Without an answer as if there were one: that way is right for both.
      final listed = await methods.kept().then((list) => list != null,
          onError: (Object _) => true);
      // As long as the artist is on the page of Google or Apple.
      void stillHere() {
        if (_signedIn(uid) == null) throw const LinkRefusedException();
      }

      final AuthUser? user;
      SignInMethod? added;
      if (!listed && replaces == null) {
        user = await (kind == AccountKind.apple
            ? service.signInWithApple(link: true)
            : service.signInWithGoogle(link: true));
        if (user == null) return const LinkResult(LinkEnd.cancelled);
        added = user.methodOf(kind);
      } else {
        // The phone's own session came in with Google or Apple, maybe with the
        // very account that goes. This one is good whatever is linked.
        final own = await _ownToken(uid);
        Future<void> ownSession() async {
          stillHere();
          if (!await signInAgain(service, uid, own.token, cut: own.cut)) {
            throw TimeoutException('no new session');
          }
        }

        if (service.canPick(kind)) {
          final picked = await service.pick(kind);
          if (picked == null) return const LinkResult(LinkEnd.cancelled);
          if (picked.method == replaces) return const LinkResult(LinkEnd.same);
          stillHere();
          if (replaces != null) await ownSession();
          final kept = listed && await methods.keep(picked.method);
          if (replaces != null && !kept) {
            await methods.remove(kind,
                forReplacement: true, newId: picked.method.id);
          }
          // Firebase's library on the phone refuses a second account of a kind
          // that it still remembers.
          if (replaces != null) await service.refresh();
          user = await service.link(picked, uid: uid);
          added = picked.method;
        } else {
          // Its page links at once, so the server could only be told afterwards,
          // and the session would be refused in between.
          if (listed) {
            return _linkFailed(
                const MethodRefusedException(MethodRefusal.ownSession), provider);
          }
          await ownSession();
          await methods.remove(kind, forReplacement: true);
          await service.refresh();
          user = await service.signInWithApple(link: true);
          if (user == null) return const LinkResult(LinkEnd.cancelled);
          added = user.methodOf(kind);
        }
        stillHere();
        // The link made this a session of the new account. It opens the account,
        // so a failure here costs nothing.
        await signInAgain(service, uid, own.token, cut: own.cut);
      }
      stillHere();
      if (user == null) return const LinkResult(LinkEnd.cancelled);
      if (termsLanguage != null) _settleTerms(uid);
      state = state.copyWith(user: user, busy: false);
      await _adopt(user);
      if (termsLanguage != null) {
        unawaited(_recordTermsAcceptance(uid, termsLanguage));
      }
      return LinkResult(LinkEnd.linked, user: user, added: added);
    } catch (e) {
      return _linkFailed(e, provider);
    } finally {
      _signingIn = false;
      if (state.busy) state = state.copyWith(busy: false);
    }
  }

  LinkResult _linkFailed(Object e, OAuthProviderKind provider) {
    debugPrint('link failed: $e');
    // Android reports the closed page of Apple as an error.
    if (e is FirebaseException && SignInError.isCancel(e.code)) {
      return const LinkResult(LinkEnd.cancelled);
    }
    final error = SignInError.of(e, provider: provider.name);
    state = state.copyWith(busy: false, error: error);
    return LinkResult(LinkEnd.failed, error: error);
  }

  /// Asks Firebase about account [uid] on [service]. In a browser a reload only
  /// adds: Firebase's web library keeps every sign-in it has ever seen on this
  /// session, also one that was removed since. A new session starts clean.
  Future<AuthUser?> _reread(AuthService service, String uid) async {
    final user = await service.refresh();
    if (user?.uid != uid || !ref.read(webRedirectSignInProvider)) return user;
    final own = await _ownToken(uid);
    if (!await signInAgain(service, uid, own.token, cut: own.cut)) {
      throw TimeoutException('no new session');
    }
    return service.currentUser;
  }

  /// Account [uid] as the server knows it now, for a decision that would be wrong
  /// with an old answer. Throws without one. When the server says that the
  /// session here is over, it ends, and this returns null.
  ///
  /// An answer from before "Sign out everywhere else" says nothing about the
  /// session after it, so it counts as none.
  Future<AuthUser?> refreshUser(String uid) async {
    final service = _signedIn(uid);
    if (service == null) return null;
    final cut = _cutOf(uid);
    final AuthUser? user;
    try {
      user = await _reread(service, uid).timeout(const Duration(seconds: 15));
    } on FirebaseException catch (e) {
      if (cut != _cutOf(uid) ||
          !const {
            'user-token-expired',
            'invalid-user-token',
            'user-not-found',
            'user-disabled',
          }.contains(e.code)) {
        rethrow;
      }
      if (service.currentUser?.uid == uid) await service.signOut();
      if (state.user?.uid == uid) state = state.copyWith(clearUser: true);
      return null;
    }
    if (cut != _cutOf(uid)) throw TimeoutException('an answer from before');
    if (user != null && state.user?.uid == user.uid) {
      state = state.copyWith(user: user);
      // The row in the switcher names the sign-in, too.
      final row = ref
          .read(accountsDirectoryProvider)
          .accounts
          .where((a) => a.id == uid)
          .firstOrNull;
      if (row != null && (row.kind != user.kind || row.email != user.email)) {
        await ref
            .read(accountsDirectoryProvider.notifier)
            .upsert(row.copyWith(kind: user.kind, email: user.email));
      }
    }
    return user;
  }

  /// A guest account needs no provider page, so it never redirects — the same
  /// in-page sign-in on every platform.
  Future<AuthUser?> signInAnonymously({String? termsLanguage}) =>
      _run((s) => s.signInAnonymously(), termsLanguage: termsLanguage);

  /// Redeems the custom token of a new device (the QR handshake, the venue
  /// tablet): it signs a NEW account in and gets its own slot.
  Future<AuthUser?> signInWithCustomToken(String token,
          {String? termsLanguage}) =>
      _run((s) => s.signInWithCustomToken(token), termsLanguage: termsLanguage);

  /// Redeems the token the server mints for a session this device ALREADY
  /// holds, the kill switch's way back in (#34): account [uid] signs in again
  /// on its own instance, [service]. Nothing is adopted, so whichever account
  /// is open stays open.
  ///
  /// [cut] is what [_ownToken] said. Without it the token is good in any case.
  Future<bool> signInAgain(AuthService service, String uid, String token,
      {int? cut}) async {
    try {
      final user = await _inTurn(
          uid,
          () async => cut != null && cut != _cutOf(uid)
              ? null
              : await service.signInWithCustomToken(token));
      if (user == null) return false;
      ref.read(newSessionsProvider.notifier).add(uid);
      // The SDK may have dropped the ended session, and its news of the new
      // one is lost while another sign-in runs.
      if (state.user == null &&
          ref.read(accountsDirectoryProvider).activeAccountId == uid) {
        state = state.copyWith(user: user);
      }
      return true;
    } catch (e) {
      debugPrint('signing in again failed: $e');
      return false;
    }
  }

  /// The ONLY door into an account: every sign-in the artist actually asked
  /// for comes through here, and only what comes through here is adopted.
  ///
  /// A fresh sign-in runs on a NEW slot ([AccountSessions.begin]) so the
  /// accounts already signed in on this device are never disturbed. For a link see
  /// [linkAccount]. Where slots don't exist (no Firebase, tests that
  /// stub [authServiceProvider]) the active service is the only door there is
  /// — today's single-session behavior, unchanged.
  Future<AuthUser?> _run(
    Future<AuthUser?> Function(AuthService) attempt, {
    OAuthProviderKind? provider,
    String? termsLanguage,
  }) async {
    if (state.busy) return null;
    state = state.copyWith(busy: true, clearError: true);
    _signingIn = true;
    final sessions = ref.read(accountSessionsProvider);
    PendingSession? pending;
    try {
      final AuthService service;
      if (sessions.available) {
        pending = await sessions.begin();
        service = ref.read(slotAuthServiceFactoryProvider)(pending.auth);
      } else {
        service = ref.read(authServiceProvider);
      }
      final user = await attempt(service);
      if (user == null) {
        // Cancelled in the provider's own UI — the empty slot goes back.
        if (pending != null) await sessions.abandon(pending);
        state = state.copyWith(busy: false);
        return null;
      }
      // Before anything on this device knows of the account: a sign-in that it
      // refuses must leave no trace, and no stored key may go with it.
      if (pending != null &&
          provider != null &&
          await ref.read(methodOffProvider)(pending)) {
        throw const MethodRefusedException(MethodRefusal.off);
      }
      // Before the commit: when it replaces the ended session of the open
      // account, that alone publishes the user.
      if (termsLanguage != null) _settleTerms(user.uid);
      if (pending != null) {
        await sessions.commit(pending, user.uid);
        // The account was still signed in, so its session was kept, and a
        // sign-out that was under way has ended that one meanwhile.
        if (!sessions.isAlive(user.uid)) {
          state = state.copyWith(busy: false);
          return null;
        }
      }
      // Publish the user BEFORE flipping the directory: the repository
      // provider selects on (active profile, signed-in uid), and adopting
      // first would rebuild it against a stale null user.
      state = state.copyWith(user: user, busy: false);
      await _adopt(user);
      if (termsLanguage != null) {
        unawaited(_recordTermsAcceptance(user.uid, termsLanguage));
      }
      return user;
    } catch (e) {
      if (pending != null) unawaited(sessions.abandon(pending));
      debugPrint('sign-in failed: $e');
      state = state.copyWith(
          busy: false,
          // Android reports the closed page of Apple as an error.
          error: e is FirebaseException && SignInError.isCancel(e.code)
              ? null
              : SignInError.of(e, provider: provider?.name));
      return null;
    } finally {
      _signingIn = false;
    }
  }

  /// The web half of [_run]: opens the slot, writes down everything the return
  /// leg will need, and hands the browser to the auth bridge (never to the
  /// in-page SDK redirect — see auth_bridge.dart for why that flow can only
  /// lose in Safari). Nothing after the navigation runs — this whole app
  /// instance is about to be destroyed — so the record MUST be persisted
  /// before the navigation starts, not after.
  ///
  /// Returns null: on the web a sign-in has no synchronous result. Callers
  /// treat that exactly as they treat a cancellation (stay put), and the page
  /// leaves under them.
  Future<AuthUser?> _startRedirect(
    OAuthProviderKind kind, {
    required String? linkTo,
    required RedirectOrigin origin,
    String? linkToken,
    String? termsLanguage,
  }) async {
    if (state.busy) return null;
    state = state.copyWith(busy: true, clearError: true);
    _signingIn = true;
    final sessions = ref.read(accountSessionsProvider);
    final store = ref.read(localStoreProvider);
    PendingSession? pending;
    try {
      final String appName;
      if (linkTo == null && sessions.available) {
        // A fresh sign-in gets its OWN app, same as the native path — and
        // begin() enforces the account cap HERE, before the page leaves, so
        // "this device is full" is an error on the button and not a surprise
        // after the whole Google round trip.
        pending = await sessions.begin();
        appName = pending.appName;
      } else {
        // A link upgrades the CURRENT user in place. Its session travels to
        // the bridge as a custom token, so linkWithRedirect over there runs
        // as this uid — and everything the guest owns stays on it.
        if (linkTo != null) _toLink(linkTo);
        appName = (linkTo == null ? null : sessions.appNameFor(linkTo)) ??
            AccountSessions.defaultSlot;
        if (linkTo != null) {
          linkToken ??= await ref.read(linkTokenMinterProvider)(linkTo);
        }
      }
      final nonce = newBridgeNonce();
      await store.savePendingRedirect(PendingRedirect(
        appName: appName,
        provider: kind.name,
        link: linkTo != null,
        uid: linkTo,
        origin: origin,
        draft: ref.read(onboardingDraftProvider)?.toJson(),
        startedAtMs: DateTime.now().millisecondsSinceEpoch,
        nonce: nonce,
        termsLanguage: termsLanguage,
        tabNoted: ref.read(signInTabProvider).note(nonce),
      ));
      await ref.read(bridgeLauncherProvider)(bridgeSignInUri(
        bridgeUrl: authBridgeUrl,
        provider: kind.name,
        returnUrl: Uri.base.removeFragment(),
        nonce: nonce,
        linkToken: linkToken,
      ));
      // The browser may keep this page and bring it back later, also after the
      // sign-in has finished in a newer one. What it knows is old by then, and
      // it would save its old list of accounts over the new one. So it starts
      // anew, busy until then: the start ends an open sign-in and puts the
      // onboarding draft back.
      final reload = ref.read(pageReloaderProvider);
      unawaited(ref.read(pageBroughtBackProvider)().then((_) => reload()));
      // The page is on its way out; the spinner rides along with it. If the
      // navigation somehow never happens, the record is still on disk and the
      // next boot clears it (a redirect with no response is "nothing happened").
      return null;
    } catch (e) {
      if (pending != null) unawaited(sessions.abandon(pending));
      await store.clearPendingRedirect();
      debugPrint('redirect sign-in failed to start: $e');
      state = state.copyWith(busy: false, error: SignInError.of(e));
      return null;
    } finally {
      _signingIn = false;
    }
  }

  /// The return leg of a web sign-in, consumed ONCE, early in startup (see
  /// RedirectSignInGate). Everything a native sign-in does — slot commit,
  /// directory adopt, profile doc, the cloud-upload offer downstream of
  /// [AuthState.user] — happens here too, from the other side of a page reload.
  ///
  /// The bridge's answer arrives in the boot URL's fragment (parsed in main(),
  /// [bridgeResponseProvider]) and is believed only when it echoes the nonce
  /// the departing record wrote down. A custom token is then redeemed with
  /// [AuthService.signInWithCustomToken] — a plain API call on OUR origin, no
  /// iframes, no partitioned storage, nothing left for WebKit to lose. That
  /// determinism is the fix: the old getRedirectResult path completed
  /// sign-ins that no one ever heard about.
  ///
  /// Null when there was nothing pending: the overwhelmingly common boot.
  Future<RedirectResume?> consumePendingRedirect() async {
    final store = ref.read(localStoreProvider);
    final record = store.readPendingRedirect();
    if (record == null) return null;
    // A record left behind by a build that could still redirect, on a platform
    // that cannot: drop it rather than carry it forever.
    if (!ref.read(webRedirectSignInProvider)) {
      await store.clearPendingRedirect();
      return null;
    }
    // Another tab is on the sign-in page and needs the record when it is back.
    if (_isOfOtherTab(record)) return null;
    state = state.copyWith(busy: true, clearError: true);
    _signingIn = true;
    final sessions = ref.read(accountSessionsProvider);
    PendingSession? pending;
    try {
      await store.clearPendingRedirect();
      final response = ref.read(bridgeResponseProvider);
      // No response (backed out of the whole trip, or a record a crash left
      // behind), a response for some OTHER attempt (nonce mismatch), or an
      // explicit back-out on the provider's page: all "nothing happened".
      if (response == null ||
          response.nonce != record.nonce ||
          record.nonce.isEmpty ||
          response.cancelled ||
          SignInError.isCancel(response.error ?? '')) {
        state = state.copyWith(busy: false);
        return RedirectResume(record: record, user: null);
      }
      final failure = response.error;
      if (failure != null) {
        final user = _signedIn(record.uid)?.currentUser;
        if (failure == 'auth/provider-already-linked' &&
            // There it matters which account it is, and nobody has said so.
            record.origin != RedirectOrigin.signOutOthers &&
            user != null &&
            _hasLinked(record, user)) {
          // An attempt before this one went through after its time limit.
          state = state.copyWith(busy: false);
          await _adopt(user);
          return RedirectResume(record: record, user: user);
        }
        debugPrint('redirect sign-in refused: $failure');
        final error = SignInError.ofCode(failure, provider: record.provider);
        state = state.copyWith(busy: false, error: error);
        return RedirectResume(record: record, user: null, error: error);
      }
      final AuthService service;
      if (record.link) {
        // A LINK never opens a slot: the guest account keeps the session (and
        // the uid) it already had, and only gains a provider. Opening a slot
        // for it would leave two apps fighting over one uid — and a guest
        // whose session lost that fight is a guest with no way back in.
        //
        // The token signs in wherever it is redeemed, so the account has to be
        // signed in here BEFORE that. Otherwise it stays out, although the
        // sign-in page has linked it: the artist signed it out here.
        service = _signedIn(record.uid) ?? (throw const LinkRefusedException());
      } else if (sessions.available) {
        pending = await sessions.reopen(record.appName);
        service = pending == null
            ? ref.read(authServiceProvider)
            : ref.read(slotAuthServiceFactoryProvider)(pending.auth);
      } else {
        service = ref.read(authServiceProvider);
      }
      // A hard ceiling on what stands between the user and the app: whatever
      // happens to the network, the boot spinner ends.
      const limit = Duration(seconds: 30);
      final waited = Stopwatch()..start();
      Future<AuthUser?> redeem() =>
          service.signInWithCustomToken(response.token!);
      final signIn = record.link ? _inTurn(record.uid!, redeem) : redeem();
      final user = await signIn.timeout(limit, onTimeout: () {
        // Only a link: the app of a new sign-in is closed below, and with it
        // nothing can come of the answer any more.
        if (record.link) unawaited(_linkedLate(signIn, record, response));
        throw TimeoutException('no answer to the sign-in');
      });
      if (user == null) {
        if (pending != null) await sessions.abandon(pending);
        state = state.copyWith(busy: false);
        return RedirectResume(record: record, user: null);
      }
      SignInError? notAdded;
      if (record.link) {
        // Honesty checks on an upgrade: the token must resolve to the SAME
        // guest uid, now actually carrying the provider. Claiming success on
        // anything less would tell someone their guest account became a
        // Google/Apple account when it did not.
        if (!_hasLinked(record, user, linkedId: response.linkedId)) {
          state = state.copyWith(busy: false);
          return RedirectResume(record: record, user: null);
        }
        // Signed out here while the answer was on its way.
        if (_signedIn(user.uid) == null) throw const LinkRefusedException();
        notAdded =
            await _keepLinked(record, user, response, limit - waited.elapsed);
      }
      final termsLanguage = record.termsLanguage;
      if (termsLanguage != null) _settleTerms(user.uid);
      if (pending != null) {
        await sessions.commit(pending, user.uid);
        // As in [_run]: a sign-out has ended the session that was kept.
        if (!sessions.isAlive(user.uid)) {
          state = state.copyWith(busy: false);
          return RedirectResume(record: record, user: null);
        }
      }
      state = state.copyWith(user: user, busy: false);
      await _adopt(user);
      if (termsLanguage != null) {
        unawaited(_recordTermsAcceptance(user.uid, termsLanguage));
      }
      return RedirectResume(
          record: record,
          user: user,
          linkedId: response.linkedId,
          error: notAdded);
    } catch (e) {
      if (pending != null) unawaited(sessions.abandon(pending));
      await store.clearPendingRedirect();
      debugPrint('redirect sign-in failed: $e');
      final error = SignInError.of(e);
      state = state.copyWith(busy: false, error: error);
      return RedirectResume(record: record, user: null, error: error);
    } finally {
      _signingIn = false;
    }
  }

  /// Whether another tab of this browser left with [record] and may still come
  /// back. An answer in this tab counts wherever the sign-in began.
  bool _isOfOtherTab(PendingRedirect record) =>
      record.tabNoted &&
      ref.read(bridgeResponseProvider) == null &&
      ref.read(signInTabProvider).noted != record.nonce &&
      DateTime.now().millisecondsSinceEpoch - record.startedAtMs <
          const Duration(hours: 1).inMilliseconds;

  /// The sign-in of account [uid] on this device, and of nobody else: the
  /// default app may hold another account, or the hidden sign-in for tip pages.
  /// Null when [uid] is signed in nowhere. See [accountFunctionsProvider].
  AuthService? _signedIn(String? uid) {
    if (uid == null) return null;
    final open = ref.read(authServiceProvider);
    if (open.currentUser?.uid == uid) return open;
    final sessions = ref.read(accountSessionsProvider);
    return sessions.isSignedIn(uid)
        ? ref.read(slotAuthServiceFactoryProvider)(sessions.sessionFor(uid)!.auth)
        : null;
  }

  /// [_signedIn] for a link that starts now: only the open account gets one.
  AuthService _toLink(String uid) {
    final service = _signedIn(uid);
    if (service == null || state.user?.uid != uid) {
      throw const LinkRefusedException();
    }
    return service;
  }

  /// Whether [user] is the account that [record] wanted to link, with the
  /// sign-in it wanted: the very account [linkedId], if that is known.
  bool _hasLinked(PendingRedirect record, AuthUser user, {String? linkedId}) =>
      record.link &&
      user.uid == record.uid &&
      (linkedId == null || user.methods.isEmpty
          ? {user.kind, ...user.providers}
              .any((kind) => kind.name == record.provider)
          : user.methods.any(
              (m) => m.kind.name == record.provider && m.id == linkedId));

  /// Tells the server which account this trip has linked, when the live.tips
  /// account has a list. Only the sign-in page can say which one: another device
  /// may link one of the same kind meanwhile. And never one that the artist has
  /// just called somebody else's.
  ///
  /// The artist gets in whatever comes of it, and after [limit] at the latest.
  /// Returns what to tell them when the account may be missing on the list.
  Future<SignInError?> _keepLinked(PendingRedirect record, AuthUser user,
      BridgeResponse response, Duration limit) async {
    final id = response.linkedId;
    if (id == null) return null;
    final method =
        SignInMethod(kind: AccountKind.values.byName(record.provider), id: id);
    if (record.origin == RedirectOrigin.signOutOthers &&
        (ref
                .read(localStoreProvider)
                .readSignOutNote(user.uid)
                ?.marked
                .contains(method) ??
            false)) {
      return null;
    }
    final methods = ref.read(signInMethodServiceProvider)(user.uid);
    Future<void> keep() async {
      // Without an answer as if there were a list: that way is right for both.
      final listed = await methods.kept().then((list) => list != null,
          onError: (Object _) => true);
      if (listed) await methods.keep(method);
    }

    try {
      await keep().timeout(limit);
      return null;
    } catch (e) {
      debugPrint('$method not kept yet: $e');
      // The sign-out that follows writes the whole list itself.
      return record.origin == RedirectOrigin.signOutOthers
          ? null
          : SignInError.notAdded(record.provider);
    }
  }

  /// The answer to a link that came after the time limit. The sign-in page had
  /// linked the account before the app even asked, so it counts. Not when
  /// another account is open by now.
  Future<void> _linkedLate(Future<AuthUser?> signIn, PendingRedirect record,
      BridgeResponse response) async {
    final uid = record.uid!;
    final cut = _cutOf(uid);
    try {
      final user = await signIn;
      if (!ref.mounted ||
          user == null ||
          cut != _cutOf(uid) ||
          !_hasLinked(record, user, linkedId: response.linkedId) ||
          ref.read(accountsDirectoryProvider).activeAccountId != user.uid) {
        return;
      }
      // They have read that it takes too long. "Sign-in methods" shows the rest.
      await _keepLinked(record, user, response, const Duration(seconds: 30));
      if (!ref.mounted || cut != _cutOf(uid)) return;
      state = state.copyWith(user: user, clearError: true);
      await _adopt(user);
    } catch (e) {
      debugPrint('late link failed: $e');
    }
  }

  /// Records [user] in the directory, makes it active, and freshens its
  /// users/{uid} profile doc.
  Future<void> _adopt(AuthUser user) async {
    final directory = ref.read(accountsDirectoryProvider.notifier);
    final existing = ref
        .read(accountsDirectoryProvider)
        .accounts
        .where((a) => a.id == user.uid)
        .firstOrNull;
    final entry = AppAccount(
      id: user.uid,
      // A name chosen in the app wins over the provider's; a fresh account
      // starts with whatever the provider knows.
      name: existing != null && existing.name.isNotEmpty
          ? existing.name
          : (user.displayName ?? ''),
      kind: user.kind,
      email: user.email,
      lastUsedAtMs: DateTime.now().millisecondsSinceEpoch,
    );
    await directory.upsert(entry);
    await directory.setActive(user.uid);
    // Signed in: the way back in need not be named any more.
    unawaited(ref.read(localStoreProvider).clearSignOutPress(user.uid));
    // The sign-in that just succeeded is PROOF under one-account-per-email:
    // no other signable account holds this email, so any other row claiming
    // it is an account that was deleted and re-created under the same address
    // — a row that can never be signed into again ([staleEmailTwins], #73).
    // Same broom as the venue stray path (VenueSessionNotifier._scrub), on
    // purpose: forgetCloudAccountOnDevice exists so that cleanup paths cannot
    // drift apart. A corpse's slot can still be "alive" here — Firebase
    // restores sessions from local persistence, so a deleted uid's slot
    // survives until the server refuses its token — and the broom ends it,
    // too. `const []` bandIds is the venue path's accepted limitation: a
    // non-active account's cached bands cannot be enumerated from here. Runs
    // AFTER setActive so the corpse is never the active entry when its row goes
    // (withoutAccount would bounce the active pointer to the local profile
    // mid-adopt).
    for (final twin in staleEmailTwins(
        entry, ref.read(accountsDirectoryProvider).accounts)) {
      await forgetCloudAccountOnDevice(ref, twin.id, const []);
    }
    unawaited(_writeProfileDoc(entry));
  }

  /// The page that asked has said it. Elsewhere it would be about nothing.
  void forgetError() {
    if (state.error != null) state = state.copyWith(clearError: true);
  }

  /// Whether the open account can get an account of this [kind] here. See
  /// [linkAccount] for the one that cannot.
  bool canAdd(AccountKind kind, KeptMethods? kept) =>
      kept == null ||
      ref.read(webRedirectSignInProvider) ||
      ref.read(authServiceProvider).canPick(kind);

  /// Whether [kind] may be detached from the signed-in account right now.
  ///
  /// Only while ANOTHER permanent method remains that opens the account ([kept]).
  /// Without one there is no way to sign in and no recovery. One that opens
  /// nothing can always go. The server refuses the same.
  bool canUnlink(AccountKind kind, KeptMethods? kept) {
    final methods = state.user?.methods ?? const <SignInMethod>[];
    final own = methods.where((m) => m.kind == kind).firstOrNull;
    return own != null &&
        (!kept.opens(own) ||
            methods.any((m) => m.kind != kind && kept.opens(m)));
  }

  /// Detaches [kind]. Returns false when it was refused or failed — the error is
  /// on [AuthState.error] either way, and nothing was removed.
  Future<bool> unlinkProvider(AccountKind kind) async {
    final user = state.user;
    if (user == null || state.busy) return false;
    state = state.copyWith(busy: true, clearError: true);
    try {
      final service = ref.read(authServiceProvider);
      if (!ref.read(webRedirectSignInProvider)) {
        // The session on a phone came in with Google or Apple, maybe with the one
        // that goes, and would end with it. This one stays.
        final own = await _ownToken(user.uid);
        if (!await signInAgain(service, user.uid, own.token, cut: own.cut)) {
          throw TimeoutException('no new session');
        }
      }
      await ref.read(signInMethodServiceProvider)(user.uid).remove(kind);
      AuthUser? updated;
      try {
        updated = await _reread(service, user.uid);
      } catch (e) {
        debugPrint('account not read after the unlink: $e');
      }
      final left = updated?.uid == user.uid
          ? updated!
          : AuthUser(
              uid: user.uid,
              kind: user.providers.where((k) => k != kind).firstOrNull ??
                  AccountKind.anonymous,
              displayName: user.displayName,
              email: user.email,
              methods: [
                for (final m in user.methods)
                  if (m.kind != kind) m,
              ],
            );
      state = state.copyWith(user: left, busy: false);
      // The switcher shows the account's method — an unlink that left the row
      // saying "Google" would be a lie about how you get back in.
      await _adopt(left);
      return true;
    } catch (e) {
      debugPrint('unlink failed: $e');
      state = state.copyWith(busy: false, error: SignInError.of(e));
      return false;
    }
  }

  /// Names the ACCOUNT (not a band): Firebase profile + directory + doc.
  Future<void> setAccountName(String name) async {
    final user = state.user;
    if (user == null) return;
    final trimmed = name.trim();
    if (trimmed.isEmpty) return;
    try {
      await ref.read(authServiceProvider).updateDisplayName(trimmed);
    } catch (_) {
      // The profile name is cosmetic; the directory + doc still update.
    }
    await ref.read(accountsDirectoryProvider.notifier).rename(user.uid, trimmed);
    final entry = ref
        .read(accountsDirectoryProvider)
        .accounts
        .where((a) => a.id == user.uid)
        .firstOrNull;
    if (entry != null) unawaited(_writeProfileDoc(entry));
  }

  Future<void> _writeProfileDoc(AppAccount entry) async {
    final db = ref.read(firestoreProvider);
    if (db == null) return;
    try {
      await db.doc('users/${entry.id}').set({
        'name': entry.name,
        'authProvider': entry.kind.name,
        'createdAtMs': FieldValue.serverTimestamp(),
      }, SetOptions(mergeFields: ['name', 'authProvider']));
    } catch (e) {
      debugPrint('profile doc write failed: $e');
    }
  }

  /// Called before the new account is published: the shell mounts on that, and
  /// the notice must already know this person has just accepted.
  void _settleTerms(String uid) =>
      ref.read(termsSettledProvider.notifier).add(uid);

  /// The acceptance given by the "terms changed" notice, or a repeat of one
  /// the server never confirmed. See [_recordTermsAcceptance].
  Future<void> recordTermsAcceptance(
    String uid,
    String language, {
    int? acceptedAtMs,
  }) =>
      _recordTermsAcceptance(uid, language, acceptedAtMs: acceptedAtMs);

  /// Notes on the account's own doc which terms were accepted, in which
  /// language, and when. Best effort: a failure is logged and never reaches
  /// the act it belongs to. [uid] must be the active account, which is what
  /// [firestoreProvider] resolves to.
  ///
  /// The acceptance stays on the device until the server confirms it, and the
  /// next start repeats an unconfirmed one ([termsNoticeProvider]) with
  /// [acceptedAtMs]: the time the person accepted, not the time of the retry.
  Future<void> _recordTermsAcceptance(
    String uid,
    String language, {
    int? acceptedAtMs,
  }) async {
    _settleTerms(uid);
    try {
      // Both resolved before the first await: the active account can change
      // during it, and the record belongs to [uid].
      final db = ref.read(firestoreProvider);
      final local = ref.read(localStoreProvider);
      if (db == null) return;
      await local.savePendingTermsAcceptance(
        uid,
        version: kTermsVersion,
        language: language,
        acceptedAtMs: acceptedAtMs ?? DateTime.now().millisecondsSinceEpoch,
      );
      await db.doc('users/$uid').set({
        'termsAcceptance': {
          'version': kTermsVersion,
          'language': language,
          'acceptedAt': acceptedAtMs == null
              ? FieldValue.serverTimestamp()
              : Timestamp.fromMillisecondsSinceEpoch(acceptedAtMs),
        },
      }, SetOptions(merge: true));
      await local.clearPendingTermsAcceptance(uid);
    } catch (e) {
      debugPrint('terms acceptance write failed: $e');
    }
  }

  /// Ends the session of [uid] and of nobody else, whichever account is open.
  /// When the artist signs in to [uid] again meanwhile, the new session ends,
  /// too, except with [unlessBack].
  ///
  /// Half of a sign-out, and the half that has nothing to do with this device's
  /// copy of the account: [signOutProvider] is the whole act, and every button
  /// that says "Sign out" goes through THAT. Calling this alone leaves the
  /// account's profiles cached and its row in the switcher — which is exactly
  /// the bug (#31), so don't.
  Future<void> endSession(String uid, {bool unlessBack = false}) async {
    final sessions = ref.read(accountSessionsProvider);
    try {
      await sessions.remove(uid);
      if (sessions.isAlive(uid)) {
        if (unlessBack) return;
        await sessions.remove(uid);
      }
      final service = ref.read(authServiceProvider);
      if (service.currentUser?.uid == uid) {
        // No slot to drop (a stubbed service in tests): sign out of the
        // instance the service fronts.
        await service.signOut();
      }
    } catch (e) {
      debugPrint('sign-out failed: $e');
    }
    if (state.user?.uid == uid) state = state.copyWith(clearUser: true);
  }
}

/// The bands of account [uid] while it is signed in and open. Once its session
/// is gone, the repository of the profile without an account stands in, and the
/// bands of that profile stay on this device.
List<String> cloudBandIds(Ref ref, String uid) => [
      if (ref.read(authControllerProvider).user?.uid == uid)
        for (final band in ref.read(accountDataRepositoryProvider).listBands())
          band.id,
    ];

/// The bands of [cloudBandIds] with the tip link each has in the account.
Map<String, TipJar?> cloudTipLinks(Ref ref, String uid) {
  final repo = ref.read(accountDataRepositoryProvider);
  return {for (final id in cloudBandIds(ref, uid)) id: repo.readTipJar(id)};
}

/// The bands of [now], each with its tip link when that is the one it had
/// [before]. Whether a key here fits a link that came since, nobody has checked.
Map<String, TipJar?> _settledTipLinks(
        Map<String, TipJar?> before, Map<String, TipJar?> now) =>
    {
      for (final MapEntry(key: id, value: link) in now.entries)
        id: link?.paymentLinkId == before[id]?.paymentLinkId ? link : null,
    };

/// What the bands of account [uid], with the tip links they had [before], keep
/// in it after a sign-out: for [forgetAccountBands]. The account may have changed
/// since, or another one is open.
Map<String, TipJar?> _keptLinks(
        Ref ref, String uid, Map<String, TipJar?> before) =>
    ref.read(authControllerProvider).user?.uid == uid
        ? _settledTipLinks(before, cloudTipLinks(ref, uid))
        : {for (final id in before.keys) id: null};

/// The accounts that are being signed out on this device right now. Shared by
/// every [DeviceRegistry]: a new one can come during the sign-out.
final leavingAccountsProvider = Provider<Set<String>>((ref) => {});

/// SIGN OUT, as the word promises: the account's Firebase session ends AND the
/// account leaves this device — the cached copies of its profiles, their
/// keychain secrets, the memory of which profile it was on, and its row in the
/// account switcher. Every button that says "Sign out" calls this one.
///
/// The row used to survive, as a collapsed "session ended — sign in again"
/// entry. That is a fast way back in on a device you own, and on a shared one
/// it is the previous artist's email address left on screen for the next one to
/// read (#31). Nothing is lost by dropping it: everything the account owns is
/// in the cloud, signing back in brings all of it back, and the dialog says so.
/// A "stay signed in for later" affordance, if it is ever wanted, is a
/// DIFFERENT button with an honest name — never the one called Sign out.
///
/// A session that DIES on its own — an expired slot, a revoked token, a restart
/// it didn't survive — is a different event and keeps its entry: that is what
/// the switcher's "session ended — selecting it signs in again" row is for, and
/// one tap through the provider brings the account back.
///
/// A provider rather than a method on [AuthController], for a structural
/// reason: the teardown must ask the account's OWN repository which profiles
/// this device cached, and [accountDataRepositoryProvider] watches the auth
/// controller — reading it from inside the controller is a circular dependency.
///
/// The artist may sign in to the same account again before all of this is done.
/// Until the session ends, the account is still signed in, and the sign-out
/// ends it all the same. After that the new sign-in wins: the rest stays as it
/// is. Not on a venue's tablet, where the account always goes.
///
/// The other tabs of the browser keep out of it, and follow when it is through
/// ([OtherTabsGuard]).
final signOutProvider = Provider<Future<void> Function()>((ref) => () async {
      final alone = ref.read(otherTabsProvider).startLeaving();
      try {
        await _signOut(ref, alone);
      } finally {
        (await alone)();
      }
    });

/// Writes to the account's device list once [alone] is there.
Future<void> _signOut(Ref ref, Future<void> alone) async {
  final uid = ref.read(authControllerProvider).user?.uid ??
      ref.read(accountsDirectoryProvider).activeAccountId;
  if (uid == kLocalAccountId) return;
  // Named while the account's repository is still standing: the sign-out
  // below swaps it for the local profile's, and the only list of the
  // profiles this device cached goes with it.
  final bandIds = cloudBandIds(ref, uid);
  final linksBefore = cloudTipLinks(ref, uid);
  // A guest cannot sign in again, so nobody would ever need the notes.
  final guest = ref.read(authControllerProvider).user?.kind ==
      AccountKind.anonymous;
  // Changes the server does not have yet get the same few seconds: the
  // sign-out deletes them with the rest of the stored copy.
  // So does the end of a set that was stopped here: it is no change
  // Firestore waits with, and its record goes with the sign-out as well.
  final sent = ref.read(accountSessionsProvider).flush(uid);
  final settler = ref.read(setSettlerProvider);
  final ended = settler.finish(uid, patience: AccountSessions.patience);
  // This device leaves the account's list and drops its push registration
  // while the account's session can still write it (afterwards the handle is
  // dead and the rules say no). Until the end of the sign-out nothing may
  // register it again. Best-effort with a short leash: an offline sign-out
  // must not hang on Firestore, and the server prunes dead tokens on the
  // first failed send anyway (functions/src/notifications.ts).
  final leaving = ref.read(leavingAccountsProvider)..add(uid);
  await alone;
  try {
    await ref
        .read(deviceRegistryProvider)
        .leave(uid)
        .timeout(const Duration(seconds: 3));
  } catch (e) {
    debugPrint('device entry not marked on sign-out: $e');
  }
  await sent;
  await ended;
  try {
    // Fans' names go first of all: stopping Firestore can take a while, and
    // the app may be closed meanwhile.
    await forgetSetsOf(ref, uid, bandIds, leaveNotes: !guest);
    // The artist may have opened another account during the wait. From here
    // on everything names [uid], and the open account stays as it is.
    final open = ref.read(accountsDirectoryProvider).activeAccountId == uid;
    final keeps = _keptLinks(ref, uid, linksBefore);
    if (open) {
      // The artist tapped "Sign out" — they are LEAVING this account, not
      // choosing where to land. The local mode must not have its lone profile
      // auto-opened under them: they are owed the chooser, so they can see
      // where they now are. Set BEFORE the flip, because that is what
      // schedules the reload this guards.
      ref.read(appStateProvider.notifier).holdPickerAfterAccountExit();
      // Before the session ends, so that the screens let go of it first.
      await ref
          .read(accountsDirectoryProvider.notifier)
          .setActive(kLocalAccountId);
    }
    final unlessBack =
        ref.read(localStoreProvider).readDeviceKind() != DeviceKind.venue;
    await ref
        .read(authControllerProvider.notifier)
        .endSession(uid, unlessBack: unlessBack);
    await forgetCloudAccountOnDevice(ref, uid, bandIds,
        keeps: keeps, leaveNotes: !guest, unlessBack: unlessBack);
    // The open profile may be one that just got its key back.
    if (!open) await ref.read(appStateProvider.notifier).refreshStripe();
  } finally {
    settler.left(uid);
    leaving.remove(uid);
    // Signed in again already, or the sign-out failed: whichever account is
    // open, this device can still see the tips of [uid].
    if (ref.read(accountSessionsProvider).isAlive(uid)) {
      unawaited(ref.read(accountRegistryProvider)(uid).undoLeave(uid));
    } else if (ref.read(authControllerProvider).user?.uid == uid) {
      // An open account without a slot of its own: the legacy session.
      unawaited(ref.read(deviceRegistryProvider).register(uid));
    }
  }
}

/// Account [uid] was deleted on the server: it goes from this device, and its
/// session ends.
/// The artist may have opened another account meanwhile, which stays as it is.
/// Returns whether [uid] was still the open one.
///
/// The same broom, in the same order, as the venue scrub: secrets first, while
/// the repository can still NAME the bands (after the sign-out the band list is
/// gone), then the prefs, then the session, then the directory row.
final leaveAccountProvider =
    Provider<Future<bool> Function(String uid)>((ref) => (uid) async {
          final local = ref.read(localStoreProvider);
          await forgetAccountBands(ref, uid, cloudBandIds(ref, uid));
          // For a deleted account [LocalStore.disownStripeLeftovers] forgets
          // this, too.
          await local.endCloudUpload(uid);
          // The account is gone; the device falls back to another it did not
          // choose. Land on the chooser, not auto-opened into the fallback's
          // lone profile — the same rule sign-out obeys
          // (holdPickerAfterAccountExit). Set before the session ends: from
          // then on the row can go (StripeLeftoversNotifier), which flips the
          // active account and schedules that reload. When the artist has
          // opened another account meanwhile, nothing flips.
          final open =
              ref.read(accountsDirectoryProvider).activeAccountId == uid;
          if (open) {
            ref.read(appStateProvider.notifier).holdPickerAfterAccountExit();
          }
          await ref.read(authControllerProvider.notifier).endSession(uid);
          // No collapsed switcher row this time: an ordinary sign-out keeps the
          // entry so you can come back, and there is nothing left to come back
          // to.
          await ref.read(accountsDirectoryProvider.notifier).remove(uid);
          // The open profile may be one that just got its key back.
          if (!open) await ref.read(appStateProvider.notifier).refreshStripe();
          return open;
        });

/// The artist signed this device out of account [uid] from another one: its
/// session here ends, and only then the account goes from this device. [bandIds]
/// are its bands and [linksBefore] their tip links, as [forgetAccountKeys] found
/// them: nobody can name them later.
///
/// Whoever calls this knows which session it is about, and nothing may be waited
/// for in between. After it has ended, a new sign-in wins, in another tab of the
/// browser as well: the rest stays, and this returns null. Otherwise it returns
/// whether [uid] was still the open account. A venue's tablet keeps nothing in any
/// case.
final leaveSignedOutProvider = Provider<
        Future<bool?> Function(String uid, Set<String> bandIds,
            Map<String, TipJar?> linksBefore)>(
    (ref) => (uid, bandIds, linksBefore) async {
          final local = ref.read(localStoreProvider);
          final sessions = ref.read(accountSessionsProvider);
          final directory = ref.read(accountsDirectoryProvider.notifier);
          final venue = local.readDeviceKind() == DeviceKind.venue;
          bool back() => !venue && sessions.isBack(uid);
          final bands = {...bandIds, ...cloudBandIds(ref, uid)}.toList();
          final keeps = _keptLinks(ref, uid, linksBefore);
          await ref
              .read(authControllerProvider.notifier)
              .endSession(uid, unlessBack: !venue);
          await forgetAccountBands(ref, uid, bands,
              keeps: keeps, unlessBack: !venue);
          if (back()) return null;
          await local.endCloudUpload(uid);
          if (back()) return null;
          // Land on the chooser, as after a sign-out: see [leaveAccountProvider].
          final open =
              ref.read(accountsDirectoryProvider).activeAccountId == uid;
          if (open) {
            ref.read(appStateProvider.notifier).holdPickerAfterAccountExit();
          }
          await directory.remove(uid);
          if (venue && sessions.isAlive(uid)) {
            await forgetCloudAccountOnDevice(ref, uid, bands);
          }
          // The open profile may be one that just got its key back.
          if (!open) await ref.read(appStateProvider.notifier).refreshStripe();
          return open;
        });

/// Removes the Stripe keys of [bandIds], bands of account [uid], from this
/// device, and nothing else of them. A band that something else here has, too,
/// keeps its key there ([returnKey]), with its link in [tipLinks]. Returns whether
/// all of them are gone. One that is not stays noted.
Future<bool> forgetAccountKeys(Ref ref, String uid, Set<String> bandIds,
    Map<String, TipJar?> tipLinks) async {
  final local = ref.read(localStoreProvider);
  final shared = local.readDeviceKind() == DeviceKind.venue
      ? const <String>{}
      : local.bandsBesides(uid);
  var gone = true;
  for (final id in bandIds) {
    try {
      shared.contains(id)
          ? await returnKey(ref, id, from: uid, tipLink: tipLinks[id])
          : await ref.read(secureStoreProvider).removeAccountKey(id);
      await local.forgetStripeKeyBand(uid, id);
    } catch (_) {
      gone = false; // Locked keychain.
    }
  }
  return gone;
}

/// Drops the sets of account [uid] that this device holds, the running one of
/// each of [bandIds] included. For [leaveNotes] see [forgetAccountBands].
Future<void> forgetSetsOf(
  Ref ref,
  String uid,
  List<String> bandIds, {
  bool leaveNotes = false,
}) async {
  final local = ref.read(localStoreProvider);
  // A venue tablet keeps nothing of anybody.
  final venue = local.readDeviceKind() == DeviceKind.venue;
  await local.forgetStoppedSets(uid, leaveNotes: leaveNotes && !venue);
  final shared = venue ? const <String>{} : local.bandsBesides(uid);
  for (final id in bandIds) {
    if (!shared.contains(id)) await local.clearActiveSession(id);
  }
}

/// Drops what this device holds of the bands of account [uid]: their secrets
/// and local data, and which one was open. [bandIds] are bands the caller can
/// still name; the last open one and every band with a Stripe key here are known
/// anyway. A band that something else on this device has, too, stays, and so
/// does its key ([returnKey]). [leaveNotes] is for a sign-out after which the
/// artist may come back: see [StoppedSetNote].
///
/// [keeps] are the bands that stay in the account, with their tip links
/// ([cloudTipLinks]). Without it nothing is known about them: the account may
/// be deleted, and its links are off then.
///
/// With [unlessBack] the session of [uid] has ended before, and this stops as
/// soon as there is a new one: from then on the data belongs to that.
///
/// Can run twice: the second time finds nothing left to do.
Future<void> forgetAccountBands(
  Ref ref,
  String uid,
  List<String> bandIds, {
  Map<String, TipJar?> keeps = const {},
  bool leaveNotes = false,
  bool unlessBack = false,
}) async {
  final local = ref.read(localStoreProvider);
  bool back() => unlessBack && ref.read(accountSessionsProvider).isBack(uid);
  if (back()) return;
  await forgetSetsOf(ref, uid, bandIds, leaveNotes: leaveNotes);
  // A venue tablet keeps nothing of anybody.
  final shared = local.readDeviceKind() == DeviceKind.venue
      ? const <String>{}
      : local.bandsBesides(uid);
  final locked = <String>[];
  for (final id in {
    ...bandIds,
    ?local.readActiveCloudBand(uid),
    ...local.readStripeKeyBands(uid),
  }) {
    if (back()) return;
    if (shared.contains(id)) {
      try {
        if (keeps.containsKey(id)) await local.noteInAccount(uid, id);
        await returnKey(ref, id, from: uid, tipLink: keeps[id]);
      } catch (_) {
        locked.add(id);
      }
      continue;
    }
    try {
      await ref.read(secureStoreProvider).wipeAccount(id);
    } catch (_) {
      if (back()) return;
      // Locked keychain: tombstone so the boot-time retry finishes the job.
      await local.addPendingSecretWipe(id);
    }
    if (back()) return;
    await local.wipeAccount(id);
  }
  if (back()) return;
  await local.clearStripeKeyBands(uid);
  // Locked keychain: with the note the next look at the account tries again.
  for (final id in locked) {
    await local.noteStripeKeyBand(uid, id);
  }
  if (back()) return;
  await local.clearActiveCloudBand(uid);
  if (back()) return;
  await local.clearHeldSettings(uid);
  if (back()) return;
  await local.clearPendingTermsAcceptance(uid);
  if (back()) return;
  await local.clearSignOutNote(uid);
  await local.clearSignOutPress(uid);
}

/// Band [id] is gone from account [from] and stays here, because something else
/// on this device has it, too. The profile without an account finds a key only
/// under the name it had before the upload. The newer key wins, and none comes
/// back that the artist removed there.
///
/// [tipLink] is the one the account goes on using with its key. A profile that
/// ends up with that key and has no link gets it, too: otherwise the app would
/// ask the artist to make another one. Not when the two are known not to belong
/// together: the profile without an account never checks that.
Future<void> returnKey(Ref ref, String id,
    {required String from, TipJar? tipLink}) async {
  final local = ref.read(localStoreProvider);
  if (local.readAccountsRegistry()?.contains(id) != true) return;
  final secure = ref.read(secureStoreProvider);
  await secure.inTurn(id, () async {
    final key = await secure.readDeviceKey(id);
    if (key == null) return;
    final wins = switch (await secure.readLastKeyChange(id)) {
      LastKeyChange.account => true,
      LastKeyChange.replacesAccount || LastKeyChange.removedHere => false,
      LastKeyChange.besideAccount ||
      null => await secure.readApiKey(id) == null,
    };
    if (wins) await secure.writeApiKey(id, key);
    // After the key: a run that stops in between leaves no link beside a key of
    // another Stripe account.
    if (tipLink != null &&
        local.readTipJar(id) == null &&
        stripeKeyIsLive(key) == tipLink.livemode &&
        local.readStripeDeviceState(id).unfitFor != tipLink.paymentLinkId &&
        !local.readOffTipLinks().contains(tipLink.paymentLinkId) &&
        await secure.readApiKey(id) == key) {
      await local.saveTipJar(id, tipLink);
    }
    final others = local.readStripeKeyAccounts().difference({from});
    if (others.any((uid) => local.readStripeKeyBands(uid).contains(id))) return;
    // The note last: without it, a removed key would come back from a run that
    // stopped here.
    await secure.deleteDeviceKey(id);
    await secure.deleteLastKeyChange(id);
  });
}

/// Everything this device holds FOR the cloud account [uid], dropped: the
/// keychain secrets and device-local blobs of [bandIds] (the profiles it
/// cached), which profile it was on, and its entry in the account switcher.
/// Nothing in the cloud is touched — the account, its profiles, their tip pages
/// and their history are all in Firestore, and the next sign-in brings the lot
/// back.
///
/// Shared by [signOutProvider] and the venue broom (VenueSessionNotifier
/// `_scrub`) on purpose: "the artist signed out" and "the venue stint ended"
/// are the same act on this device, and the one place they disagreed is exactly
/// how sign-out came to leave an email address behind in the switcher while the
/// venue path scrubbed it. One teardown, so they cannot drift apart again.
///
/// [unlessBack] is for a caller that has ended the session: a new one means that
/// the artist signed in again, and the account stays. On a venue's tablet the
/// account goes all the same, with a session that came during the clean-up.
Future<void> forgetCloudAccountOnDevice(
  Ref ref,
  String uid,
  List<String> bandIds, {
  Map<String, TipJar?> keeps = const {},
  bool leaveNotes = false,
  bool unlessBack = false,
}) async {
  if (uid == kLocalAccountId) return; // the local profile is not an account
  final sessions = ref.read(accountSessionsProvider);
  bool back() => unlessBack && sessions.isAlive(uid);
  if (back()) return;
  // After a sign-out it is gone already. Any other account may still have one,
  // also one that failed to open at the start.
  await sessions.remove(uid);
  await forgetAccountBands(ref, uid, bandIds,
      keeps: keeps, leaveNotes: leaveNotes, unlessBack: unlessBack);
  if (back()) return;
  await ref.read(localStoreProvider).endCloudUpload(uid);
  // The switcher must not keep listing an account the artist deliberately
  // left. This also moves the active flag off [uid] when it was still there
  // (see AccountsDirectory.withoutAccount) — the device lands on the local
  // profile, exactly as sign-out always did.
  await ref.read(accountsDirectoryProvider.notifier).remove(uid);
  if (sessions.isAlive(uid) &&
      ref.read(localStoreProvider).readDeviceKind() == DeviceKind.venue) {
    await forgetCloudAccountOnDevice(ref, uid, bandIds);
  }
}

/// What a consumed redirect turned out to be: the record that was waiting, and
/// the user it produced (null = cancelled, or [error] when it failed). The
/// caller needs the RECORD, not just the user: only it knows whether this was
/// a link, and where in the app the flow started.
class RedirectResume {
  const RedirectResume(
      {required this.record, this.user, this.linkedId, this.error});

  final PendingRedirect record;
  final AuthUser? user;

  /// After a link: see [BridgeResponse.linkedId].
  final String? linkedId;
  final SignInError? error;
}

final authControllerProvider =
    NotifierProvider<AuthController, AuthState>(AuthController.new);
