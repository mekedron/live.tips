import 'dart:async';

import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_auth/firebase_auth.dart'
    show FirebaseAuth, FirebaseAuthException, GoogleAuthProvider, UserInfo;
import 'package:firebase_auth_mocks/firebase_auth_mocks.dart';
import 'package:firebase_core/firebase_core.dart' show FirebaseApp;
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' show ClientException;
import 'package:live_tips/data/firebase/account_sessions.dart';
import 'package:live_tips/data/firebase/auth_bridge.dart';
import 'package:live_tips/data/firebase/auth_service.dart';
import 'package:live_tips/data/firebase/link_codes.dart';
import 'package:live_tips/data/firebase/sign_in_methods.dart';
import 'package:live_tips/data/local_store.dart';
import 'package:live_tips/domain/app_account.dart';
import 'package:live_tips/domain/pending_redirect.dart';
import 'package:live_tips/domain/sign_in_method.dart';
import 'package:live_tips/domain/sign_out_note.dart';
import 'package:live_tips/state/auth_providers.dart';
import 'package:live_tips/state/providers.dart';
import 'package:live_tips/state/sign_in_error.dart';
import 'package:live_tips/state/sign_out_others.dart';

import 'helpers.dart';

/// Adding and removing a Google or Apple account: what the server hears, in
/// which order, and what stays when a step fails.

const _uid = 'uid_ana';
const _foreign = SignInMethod(
    kind: AccountKind.google, id: 'google-max', email: 'max@example.com');

AuthUser _ana(List<SignInMethod> methods) => AuthUser(
    uid: _uid,
    kind: methods.isEmpty ? AccountKind.anonymous : methods.first.kind,
    displayName: 'Ana',
    email: methods.firstOrNull?.email,
    methods: methods);

class _Error extends FirebaseFunctionsException {
  _Error(String code, [Object? details])
      : super(code: code, message: 'no', details: details);
}

_Error _error(String code) => _Error(code);

_Error _refusal(MethodRefusal refusal) =>
    _Error('failed-precondition', {'reason': refusal.reason});

/// Answers every request with [error].
class _Server extends Fake implements FirebaseFunctions {
  _Server(this.error);

  final Object error;

  @override
  FirebaseApp get app => throw error;
}

/// Google's sheet, where the artist picks their account at once.
class _Phone extends AuthService {
  _Phone(this._auth) : super(_auth);

  final FirebaseAuth? _auth;

  @override
  Future<AuthUser?> signInWithGoogle({bool link = false}) async =>
      toAuthUser((await _auth!.signInWithCredential(
              GoogleAuthProvider.credential(idToken: 'id')))
          .user!);
}

typedef _World = ({
  ProviderContainer container,
  LocalStore local,
  FakeAuthService auth,
  FakeSignInMethodService server,
  List<Uri> launched,
});

Future<_World> _world(
  List<SignInMethod> methods, {
  KeptMethods? list,
  bool web = false,
  PendingRedirect? pending,
  BridgeResponse? bridge,
  List<SignInMethod>? afterTrip,
  Object? noToken,
}) async {
  final local = await seededStore();
  await local.saveAccountsDirectory(AccountsDirectory.initial()
      .withAccount(
          const AppAccount(id: _uid, name: 'Ana', kind: AccountKind.google))
      .withActive(_uid));
  if (pending != null) await local.savePendingRedirect(pending);
  final auth = FakeAuthService(
      user: _ana(methods), nextUser: _ana(afterTrip ?? methods));
  final server = FakeSignInMethodService(auth, list: list);
  final launched = <Uri>[];
  final container = ProviderContainer(overrides: [
    localStoreProvider.overrideWithValue(local),
    secureStoreProvider.overrideWithValue(FakeSecureStore()),
    initialApiKeyProvider.overrideWithValue(null),
    authServiceProvider.overrideWithValue(auth),
    signInMethodServiceProvider.overrideWithValue((_) => server),
    webRedirectSignInProvider.overrideWithValue(web),
    bridgeResponseProvider.overrideWithValue(bridge),
    bridgeLauncherProvider.overrideWithValue((uri) async => launched.add(uri)),
    linkTokenMinterProvider.overrideWithValue((_) async {
      auth.log.add('token');
      if (noToken != null) throw noToken;
      auth.onToken?.call();
      return kOwnToken;
    }),
  ]);
  addTearDown(container.dispose);
  return (
    container: container,
    local: local,
    auth: auth,
    server: server,
    launched: launched,
  );
}

extension on _World {
  AuthController get controller =>
      container.read(authControllerProvider.notifier);

  Future<LinkResult> link(OAuthProviderKind kind, {SignInMethod? replaces}) =>
      controller.linkAccount(_uid, kind, replaces: replaces);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('on a phone', () {
    setUp(() => debugDefaultTargetPlatformOverride = TargetPlatform.iOS);
    tearDown(() => debugDefaultTargetPlatformOverride = null);

    test('an account without a list links at once and asks nothing', () async {
      final w = await _world([kAppleMethod]);
      final result = await w.link(OAuthProviderKind.google);
      expect(result.end, LinkEnd.linked);
      expect(result.added, kGoogleMethod);
      expect(w.auth.log, isEmpty);
      expect(w.controller.state.user?.methods, [kAppleMethod, kGoogleMethod]);
    });

    test('with a list the server knows the account before it is linked, and '
        'the session of the server comes back after it', () async {
      final w = await _world([kAppleMethod],
          list: {AccountKind.apple: kAppleMethod.id});
      w.auth.picks = kGoogleMethod;
      final result = await w.link(OAuthProviderKind.google);
      expect(result.end, LinkEnd.linked);
      expect(result.added, kGoogleMethod);
      expect(w.auth.log, [
        'token', 'pick', 'keep ${kGoogleMethod.id}', 'link', 'sign in again', //
      ]);
      expect(w.server.list, {
        AccountKind.apple: kAppleMethod.id,
        AccountKind.google: kGoogleMethod.id,
      });
    });

    test('a list that cannot be read counts as one', () async {
      final w = await _world([kAppleMethod]);
      w.auth.picks = kGoogleMethod;
      w.server.errors['kept'] = TimeoutException('offline');
      final result = await w.link(OAuthProviderKind.google);
      expect(result.end, LinkEnd.linked);
      expect(w.auth.log, contains('keep ${kGoogleMethod.id}'));
    });

    test('the own Google goes in for another one: with a list in one step',
        () async {
      final w = await _world([_foreign],
          list: {AccountKind.google: _foreign.id});
      w.auth.picks = kGoogleMethod;
      final result =
          await w.link(OAuthProviderKind.google, replaces: _foreign);
      expect(result.end, LinkEnd.linked);
      expect(w.auth.log, [
        'token', 'pick', 'sign in again', 'keep ${kGoogleMethod.id}', //
        'link', 'sign in again',
      ]);
      expect(w.auth.user!.methods, [kGoogleMethod]);
    });

    test('and without a list the server removes the other one, knowing who '
        'follows', () async {
      final w = await _world([_foreign]);
      w.auth.picks = kGoogleMethod;
      await w.link(OAuthProviderKind.google, replaces: _foreign);
      expect(w.auth.log, [
        'token', 'pick', 'sign in again', //
        'remove google for ${kGoogleMethod.id}', 'link', 'sign in again',
      ]);
    });

    test('the same account again changes nothing', () async {
      final w = await _world([_foreign]);
      w.auth.picks = _foreign;
      final result =
          await w.link(OAuthProviderKind.google, replaces: _foreign);
      expect(result.end, LinkEnd.same);
      expect(w.auth.log, ['token', 'pick']);
      expect(w.auth.user!.methods, [_foreign]);
    });

    test('a closed page changes nothing', () async {
      final w = await _world([_foreign]);
      final result =
          await w.link(OAuthProviderKind.google, replaces: _foreign);
      expect(result.end, LinkEnd.cancelled);
      expect(w.auth.log, ['token', 'pick']);
    });

    test('an account that opens another live.tips account removes nothing',
        () async {
      final w = await _world([_foreign]);
      w.auth.picks = kGoogleMethod;
      w.server.errors['remove'] = _refusal(MethodRefusal.inUse);
      final result =
          await w.link(OAuthProviderKind.google, replaces: _foreign);
      expect(result.end, LinkEnd.failed);
      expect(result.error?.kind, SignInErrorKind.inUse);
      expect(w.auth.user!.methods, [_foreign]);
      expect(w.auth.log, isNot(contains('link')));
    });

    test('without a session of the server nothing is removed', () async {
      final w = await _world([_foreign], noToken: StateError('offline'));
      final linked =
          await w.link(OAuthProviderKind.google, replaces: _foreign);
      expect(linked.end, LinkEnd.failed);
      expect(w.auth.log, ['token']);

      final two = await _world([kAppleMethod, kGoogleMethod],
          noToken: StateError('offline'));
      expect(await two.controller.unlinkProvider(AccountKind.google), isFalse);
      expect(two.auth.log, ['token']);
      expect(two.auth.user!.methods, hasLength(2));
    });
  });

  test('Apple on Android: not with a list, and without one the other Apple goes '
      'first', () async {
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    addTearDown(() => debugDefaultTargetPlatformOverride = null);
    const other = SignInMethod(kind: AccountKind.apple, id: 'apple-max');
    final kept = await _world([kGoogleMethod],
        list: {AccountKind.google: kGoogleMethod.id});
    expect(kept.controller.canAdd(AccountKind.apple, kept.server.list), isFalse);
    expect(kept.controller.canAdd(AccountKind.google, kept.server.list), isTrue);
    expect((await kept.link(OAuthProviderKind.apple)).end, LinkEnd.failed);
    expect(kept.auth.user!.methods, [kGoogleMethod]);

    final w = await _world([other]);
    expect(w.controller.canAdd(AccountKind.apple, null), isTrue);
    final result = await w.link(OAuthProviderKind.apple, replaces: other);
    expect(result.end, LinkEnd.linked);
    expect(result.added, kAppleMethod);
    expect(w.auth.log, [
      'token', 'sign in again', 'remove apple for somebody', 'sign in again', //
    ]);
  });

  group('on the web', () {
    PendingRedirect trip(RedirectOrigin origin) => PendingRedirect(
        appName: 'acct_slot_0',
        provider: 'google',
        link: true,
        uid: _uid,
        origin: origin,
        nonce: 'n1');
    BridgeResponse back({String? id, String? error}) => BridgeResponse(
        nonce: 'n1',
        token: error == null ? 'token' : null,
        linkedId: id,
        error: error);

    test('the way on is there before the other account goes', () async {
      final w = await _world([_foreign], web: true);
      final result =
          await w.link(OAuthProviderKind.google, replaces: _foreign);
      expect(result.end, LinkEnd.away);
      expect(w.auth.log, ['token', 'remove google for somebody']);
      expect(w.launched.single.fragment, contains(kOwnToken));

      final not = await _world([_foreign],
          web: true, noToken: StateError('offline'));
      final failed =
          await not.link(OAuthProviderKind.google, replaces: _foreign);
      expect(failed.end, LinkEnd.failed);
      expect(not.auth.log, ['token']);
      expect(not.launched, isEmpty);
    });

    test('back from the page the server hears the id that was linked', () async {
      final w = await _world([kAppleMethod],
          web: true,
          list: {AccountKind.apple: kAppleMethod.id},
          pending: trip(RedirectOrigin.settings),
          bridge: back(id: kGoogleMethod.id),
          afterTrip: [kAppleMethod, kGoogleMethod]);
      final resume = await w.controller.consumePendingRedirect();
      expect(resume?.user?.uid, _uid);
      expect(resume?.linkedId, kGoogleMethod.id);
      expect(w.server.list?[AccountKind.google], kGoogleMethod.id);
    });

    for (final (what, list, errors, limit) in [
      ('without a list the server is not asked for more', null, <String>[], 0),
      ('no answer about the list', null, ['kept', 'keep'], 0),
      ('a list, and an error', <AccountKind, String>{}, ['keep'], 0),
      ('a list, and no answer', <AccountKind, String>{}, <String>[], 30),
    ]) {
      final silent = what.startsWith('without');
      testWidgets('a link that went through counts: $what', (tester) async {
        final w = (await tester.runAsync(() => _world([kAppleMethod],
            web: true,
            list: list,
            pending: trip(RedirectOrigin.settings),
            bridge: back(id: kGoogleMethod.id),
            afterTrip: [kAppleMethod, kGoogleMethod])))!;
        for (final name in errors) {
          w.server.errors[name] = TimeoutException('offline');
        }
        if (limit > 0) w.server.silent = true;
        RedirectResume? resume;
        unawaited(
            w.controller.consumePendingRedirect().then((r) => resume = r));
        await tester.pump();
        if (limit > 0) {
          expect(resume, isNull);
          await tester.pump(Duration(seconds: limit));
        }
        await tester.pump();
        expect(resume?.user?.methods, [kAppleMethod, kGoogleMethod]);
        expect(w.controller.state.user?.uid, _uid);
        expect(w.controller.state.busy, isFalse);
        expect(resume?.error?.kind,
            silent ? isNull : SignInErrorKind.notAdded);
        if (silent) expect(w.auth.log, isEmpty);
      });
    }

    test('another Google that was linked during the trip is not kept',
        () async {
      for (final bridge in [
        back(id: kGoogleMethod.id),
        back(error: 'auth/provider-already-linked'),
      ]) {
        final w = await _world([_foreign],
            web: true,
            list: {},
            pending: trip(RedirectOrigin.signOutOthers),
            bridge: bridge);
        final resume = await w.controller.consumePendingRedirect();
        expect(resume?.user, isNull, reason: 'it is not what they added');
        expect(w.auth.log, isEmpty);
        expect(w.server.list, isEmpty);
      }
    });

    test('nor is the one that the artist has called foreign', () async {
      final w = await _world([_foreign],
          web: true,
          list: {},
          pending: trip(RedirectOrigin.signOutOthers),
          bridge: back(id: _foreign.id));
      await w.local.saveSignOutNote(_uid, const SignOutNote(marked: [_foreign]));
      final resume = await w.controller.consumePendingRedirect();
      expect(resume?.linkedId, _foreign.id);
      expect(w.server.list, isEmpty);
    });
  });

  group('a new sign-in on a phone', () {
    Future<(ProviderContainer, FakeSecureStore)> signIn(Object answer) async {
      final local = await seededStore();
      final keys = FakeSecureStore({'key': 'kept'});
      final auth = MockFirebaseAuth(
          mockUser: MockUser(uid: _uid, email: 'ana@example.com'));
      var slots = <String, String>{};
      final container = ProviderContainer(overrides: [
        localStoreProvider.overrideWithValue(local),
        secureStoreProvider.overrideWithValue(keys),
        initialApiKeyProvider.overrideWithValue(null),
        accountSessionsProvider.overrideWithValue(AccountSessions(
          readSlots: () => slots,
          saveSlots: (next) async => slots = Map.of(next),
          openApp: (name) async =>
              SessionHandles(auth: auth, functionsFor: (_) => _Server(answer)),
          closeApp: (_) async {},
        )),
        slotAuthServiceFactoryProvider.overrideWithValue(_Phone.new),
      ]);
      addTearDown(container.dispose);
      await container.read(authControllerProvider.notifier).signInWithGoogle();
      return (container, keys);
    }

    test('that the account refuses leaves no trace', () async {
      final (container, keys) = await signIn(_refusal(MethodRefusal.off));
      final state = container.read(authControllerProvider);
      expect(state.error?.kind, SignInErrorKind.removed);
      expect(state.user, isNull);
      expect(state.busy, isFalse);
      expect(container.read(accountsDirectoryProvider).contains(_uid), isFalse);
      expect(container.read(accountSessionsProvider).liveUids, isEmpty);
      expect(keys.values, {'key': 'kept'});
    });

    final others = <String, Object>{
      'no internet': ClientException('offline'),
      'a server that is down': _error('unavailable'),
      'an error of the server': _error('internal'),
      'a refusal without that reason': _error('unauthenticated'),
      'another reason': _refusal(MethodRefusal.changed),
    };
    for (final MapEntry(key: what, value: error) in others.entries) {
      test('goes through with $what', () async {
        final (container, _) = await signIn(error);
        expect(container.read(authControllerProvider).error, isNull);
        expect(
            container.read(accountsDirectoryProvider).activeAccountId, _uid);
      });
    }

    testWidgets('does not wait longer than five seconds', (tester) async {
      bool? off;
      unawaited(
          saysMethodOff(Completer<void>().future).then((value) => off = value));
      await tester.pump(const Duration(milliseconds: 4900));
      expect(off, isNull);
      await tester.pump(const Duration(milliseconds: 200));
      expect(off, isFalse);
      expect(await saysMethodOff(Future.value()), isFalse);
    });
  });

  group('the account as the server knows it', () {
    test('a session that is over ends here, too', () async {
      final w = await _world([kGoogleMethod]);
      final ended = _Ended(w.auth.user);
      final container = ProviderContainer(overrides: [
        localStoreProvider.overrideWithValue(w.local),
        secureStoreProvider.overrideWithValue(FakeSecureStore()),
        initialApiKeyProvider.overrideWithValue(null),
        authServiceProvider.overrideWithValue(ended),
      ]);
      addTearDown(container.dispose);
      final auth = container.read(authControllerProvider.notifier);
      expect(await auth.refreshUser(_uid), isNull);
      expect(container.read(authControllerProvider).user, isNull);

      ended
        ..user = _ana([kGoogleMethod])
        ..code = 'network-request-failed';
      await expectLater(auth.refreshUser(_uid), throwsA(anything));
      expect(ended.user, isNotNull, reason: 'nobody knows');
    });
  });

  group('after "Sign out everywhere else" has begun', () {
    test('a sign-in that is on its way ends before the new one', () async {
      final w = await _world([], web: true);
      final slow = w.auth.redeeming = Completer<void>();
      final look = w.controller.refreshUser(_uid);
      final outdated = expectLater(look, throwsA(isA<TimeoutException>()));
      await pumpEventQueue();
      expect(w.auth.redeemedTokens, [kOwnToken]);

      w.controller.beginCut(_uid);
      final again = w.controller.signInAgain(w.auth, _uid, 'new');
      await pumpEventQueue();
      expect(w.auth.redeemedTokens, [kOwnToken], reason: 'it would be replaced');
      slow.complete();
      expect(await again, isTrue);
      expect(w.auth.redeemedTokens, [kOwnToken, 'new']);
      await outdated;
    });

    test('the end of the old session does not end the new one', () async {
      final w = await _world([kGoogleMethod], web: true);
      final asked = w.auth.refreshing = Completer<void>();
      final look = w.controller.refreshUser(_uid);
      final failed = expectLater(look, throwsA(isA<FirebaseAuthException>()));
      w.controller.beginCut(_uid);
      await w.controller.signInAgain(w.auth, _uid, 'new');
      asked.completeError(FirebaseAuthException(code: 'user-token-expired'));
      await failed;
      expect(w.auth.user, isNotNull);
      expect(w.controller.state.user?.uid, _uid);
    });

    test('a token asked for during it does not replace the new session',
        () async {
      final w = await _world([], web: true);
      w.controller.beginCut(_uid);
      late Future<SignOutOthersResult?> done;
      w.auth.onToken = () => done = w.container
          .read(signOutOthersProvider.notifier)
          .signIn(SignOutOthersResult(
              uid: _uid,
              service: w.auth,
              revoked: const RevokedSessions(revokedCount: 1, token: 'new')));
      await expectLater(
          w.controller.refreshUser(_uid), throwsA(isA<TimeoutException>()));
      expect((await done)?.signedIn, isTrue);
      expect(w.auth.redeemedTokens, ['new']);
    });

    test('and a token from before links nothing back in', () async {
      debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
      addTearDown(() => debugDefaultTargetPlatformOverride = null);
      final w = await _world([kAppleMethod, kGoogleMethod]);
      w.auth.onToken = () => w.controller.beginCut(_uid);
      expect(await w.controller.unlinkProvider(AccountKind.google), isFalse);
      expect(w.auth.redeemedTokens, isEmpty);
    });
  });

  test('Apple stands before Google, whichever was linked first', () {
    UserInfo info(String provider) => UserInfo.fromJson({
          'providerId': provider,
          'uid': provider,
          'isAnonymous': false,
          'isEmailVerified': true,
        });
    for (final first in ['google.com', 'apple.com']) {
      final second = first == 'google.com' ? 'apple.com' : 'google.com';
      final user = toAuthUser(
          MockUser(uid: _uid, providerData: [info(first), info(second)]));
      expect(user.providers, [AccountKind.apple, AccountKind.google]);
      expect('${user.kind.name}.com', first);
    }
  });

  test('a method that opens the account cannot be the last one to go', () async {
    final w = await _world([kAppleMethod, _foreign]);
    final list = {AccountKind.apple: kAppleMethod.id};
    expect(w.controller.canUnlink(AccountKind.apple, null), isTrue);
    expect(w.controller.canUnlink(AccountKind.apple, list), isFalse);
    expect(w.controller.canUnlink(AccountKind.google, list), isTrue);
  });

  test('the id comes from the token of Google or Apple', () {
    // {"sub":"123","email":"ana@example.com"}
    const token =
        'e30.eyJzdWIiOiIxMjMiLCJlbWFpbCI6ImFuYUBleGFtcGxlLmNvbSJ9.sig';
    final method = methodInToken(AccountKind.google, token);
    expect(method,
        const SignInMethod(kind: AccountKind.google, id: '123'));
    expect(method?.email, 'ana@example.com');
    for (final bad in [null, '', 'a.b.c', 'e30.e30.sig']) {
      expect(methodInToken(AccountKind.google, bad), isNull);
    }
  });

  test('an address made up by Apple is not one to recognize', () {
    for (final (email, hidden) in [
      ('k7x2m9q4tz@privaterelay.appleid.com', true),
      ('K7X2M9@PrivateRelay.AppleID.com', true),
      ('shy_owl.0x@private.icloud.com', true),
      ('ana@icloud.com', false),
      (null, false),
    ]) {
      final method =
          SignInMethod(kind: AccountKind.apple, id: '1', email: email);
      expect(method.emailHidden, hidden, reason: email);
      expect(method.knownEmail, hidden ? isNull : email);
    }
  });
}

class _Ended extends FakeAuthService {
  _Ended(AuthUser? user) : super(user: user);

  String code = 'user-token-expired';

  @override
  Future<AuthUser?> refresh() => throw FirebaseAuthException(code: code);
}
