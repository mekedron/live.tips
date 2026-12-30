import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:fake_async/fake_async.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_auth_mocks/firebase_auth_mocks.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' show ClientException;
import 'package:live_tips/data/firebase/account_sessions.dart';
import 'package:live_tips/data/firebase/auth_bridge.dart';
import 'package:live_tips/data/firebase/auth_service.dart';
import 'package:live_tips/data/local_store.dart';
import 'package:live_tips/domain/app_account.dart';
import 'package:live_tips/domain/pending_redirect.dart';
import 'package:live_tips/l10n/app_locale.dart';
import 'package:live_tips/l10n/app_localizations.dart';
import 'package:live_tips/state/auth_providers.dart';
import 'package:live_tips/state/providers.dart';
import 'package:live_tips/state/sign_in_error.dart';

import 'helpers.dart';

/// Answers a sign-in when the test says so.
class _SlowAuth extends FakeAuthService {
  _SlowAuth({super.user});

  // Not before a test asks: it belongs to the clock that is running then.
  late final answer = Completer<AuthUser?>();

  @override
  Future<AuthUser?> signInWithCustomToken(String token) => answer.future;

  @override
  Future<AuthUser?> signInWithApple({bool link = false}) => answer.future;
}

const _guest = AuthUser(uid: 'uid_guest', kind: AccountKind.anonymous);
const _linked = AuthUser(
    uid: 'uid_guest',
    kind: AccountKind.google,
    email: 'casey@example.com',
    methods: [kGoogleMethod]);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  ProviderContainer containerWith(
    LocalStore local,
    _SlowAuth auth, {
    AccountSessions? sessions,
    BridgeResponse? bridge,
    bool web = true,
  }) {
    final container = ProviderContainer(overrides: [
      localStoreProvider.overrideWithValue(local),
      secureStoreProvider.overrideWithValue(FakeSecureStore()),
      initialApiKeyProvider.overrideWithValue(null),
      authServiceProvider.overrideWithValue(auth),
      if (sessions != null) accountSessionsProvider.overrideWithValue(sessions),
      slotAuthServiceFactoryProvider.overrideWithValue((_) => auth),
      webRedirectSignInProvider.overrideWithValue(web),
      bridgeResponseProvider.overrideWithValue(bridge),
      bridgeLauncherProvider.overrideWithValue((_) async {}),
    ]);
    addTearDown(container.dispose);
    return container;
  }

  PendingRedirect pending({bool link = false}) => PendingRedirect(
        appName: 'acct_slot_0',
        provider: 'google',
        link: link,
        uid: link ? 'uid_guest' : null,
        nonce: 'n1',
      );
  const token = BridgeResponse(nonce: 'n1', token: 'token');

  group('the time limit', () {
    test('says that it takes too long, leaves no account, and the next try can '
        'start', () async {
      final local = await seededStore();
      await local.savePendingRedirect(pending());
      final auth = _SlowAuth();
      var slots = <String, String>{};
      final closed = <String>[];

      fakeAsync((time) {
        final container = containerWith(local, auth,
            bridge: token,
            sessions: AccountSessions(
              readSlots: () => slots,
              saveSlots: (next) async => slots = Map.of(next),
              openApp: (_) async => SessionHandles(auth: MockFirebaseAuth()),
              closeApp: (name) async => closed.add(name),
            ));
        final controller = container.read(authControllerProvider.notifier);
        RedirectResume? resume;
        controller.consumePendingRedirect().then((r) => resume = r);
        time.elapse(const Duration(seconds: 29));
        expect(container.read(authControllerProvider).busy, isTrue);
        time.elapse(const Duration(seconds: 1));
        expect(resume?.error?.kind, SignInErrorKind.slow);
        expect(container.read(authControllerProvider).busy, isFalse);
        expect(closed, ['acct_slot_0'],
            reason: 'a late answer must find nobody to sign in');

        // It comes all the same.
        auth.answer.complete(const AuthUser(
            uid: 'uid_late', kind: AccountKind.google, email: 'l@example.com'));
        time.elapse(const Duration(seconds: 10));
        expect(slots, isEmpty);
        expect(container.read(authControllerProvider).user, isNull);
        expect(container.read(accountsDirectoryProvider).accounts,
            hasLength(1), reason: 'only the profile of this device');

        controller.signInWithGoogle();
        time.flushMicrotasks();
        final state = container.read(authControllerProvider);
        expect(state.busy, isTrue);
        expect(state.error, isNull);
        expect(local.readPendingRedirect(), isNotNull);
      });
    });

    Future<ProviderContainer> guest(_SlowAuth auth,
        {BridgeResponse bridge = token}) async {
      final local = await seededStore();
      await local.saveAccountsDirectory(AccountsDirectory.initial()
          .withAccount(const AppAccount(
              id: 'uid_guest', name: 'Foxes', kind: AccountKind.anonymous))
          .withActive('uid_guest'));
      await local.savePendingRedirect(pending(link: true));
      return containerWith(local, auth, bridge: bridge);
    }

    AppAccount entry(ProviderContainer container) =>
        container.read(accountsDirectoryProvider).active;

    test('a link that comes through after it counts', () async {
      final auth = _SlowAuth(user: _guest);
      final container = await guest(auth);
      fakeAsync((time) {
        container.read(authControllerProvider.notifier).consumePendingRedirect();
        time.elapse(const Duration(seconds: 30));
        expect(container.read(authControllerProvider).error?.kind,
            SignInErrorKind.slow);
        expect(entry(container).kind, AccountKind.anonymous);

        auth.answer.complete(_linked);
        time.elapse(const Duration(seconds: 1));
        final state = container.read(authControllerProvider);
        expect(state.user?.isGuest, isFalse);
        expect(state.error, isNull);
        expect(entry(container).kind, AccountKind.google);
        expect(entry(container).name, 'Foxes');
      });
    });

    test('a link that comes through after it changes nothing when another '
        'account is open by then', () async {
      final auth = _SlowAuth(user: _guest);
      final container = await guest(auth);
      fakeAsync((time) {
        container.read(authControllerProvider.notifier).consumePendingRedirect();
        time.elapse(const Duration(seconds: 30));
        final directory = container.read(accountsDirectoryProvider.notifier);
        directory.upsert(const AppAccount(
            id: 'uid_other', name: 'Owls', kind: AccountKind.apple));
        directory.setActive('uid_other');
        time.flushMicrotasks();

        auth.answer.complete(_linked);
        time.elapse(const Duration(seconds: 1));
        expect(entry(container).id, 'uid_other');
        expect(container.read(authControllerProvider).user?.kind,
            AccountKind.anonymous);
      });
    });

    test('a new try after a link that went through says that it worked',
        () async {
      final container = await guest(_SlowAuth(user: _linked),
          bridge: const BridgeResponse(
              nonce: 'n1', error: 'auth/provider-already-linked'));
      final resume = await container
          .read(authControllerProvider.notifier)
          .consumePendingRedirect();
      expect(resume?.error, isNull);
      expect(resume?.user?.uid, 'uid_guest');
      expect(entry(container).kind, AccountKind.google);
    });
  });

  test('Google added to an Apple account counts', () async {
    const both = AuthUser(
        uid: 'uid_guest',
        kind: AccountKind.apple,
        email: 'casey@example.com',
        methods: [kAppleMethod, kGoogleMethod]);
    final local = await seededStore();
    await local.savePendingRedirect(pending(link: true));
    final auth = _SlowAuth(user: _guest)..answer.complete(both);
    final container = containerWith(local, auth, bridge: token);
    final resume = await container
        .read(authControllerProvider.notifier)
        .consumePendingRedirect();
    expect(resume?.user?.providers, both.providers);
    expect(container.read(authControllerProvider).user?.providers,
        both.providers);
  });

  group('a sign-in in the app of a phone', () {
    Future<AuthState> fail(Object error) async {
      final auth = _SlowAuth();
      final container = containerWith(await seededStore(), auth, web: false);
      auth.answer.completeError(error);
      await container.read(authControllerProvider.notifier).signInWithApple();
      return container.read(authControllerProvider);
    }

    test('without internet', () async {
      final state =
          await fail(FirebaseAuthException(code: 'network-request-failed'));
      expect(state.busy, isFalse);
      expect(state.error?.kind, SignInErrorKind.offline);
    });

    test('with an error that nobody expected', () async {
      final state = await fail(StateError('Null check operator'));
      expect(state.busy, isFalse);
      expect(state.error?.kind, SignInErrorKind.failed);
    });

    test('with a sign-in that is off on our side names it', () async {
      final state =
          await fail(FirebaseAuthException(code: 'operation-not-allowed'));
      expect(state.error?.kind, SignInErrorKind.notOffered);
      expect(state.error!.text(await AppLocalizations.load(const Locale('en'))),
          contains('Apple'));
    });

    test('closed by the artist is no error', () async {
      for (final code in ['ERROR_WEB_CONTEXT_CANCELED', 'canceled']) {
        final state = await fail(FirebaseAuthException(code: code));
        expect(state.busy, isFalse);
        expect(state.error, isNull, reason: code);
      }
    });
  });

  test('refused on the page of Apple or Google is no error', () async {
    final local = await seededStore();
    await local.savePendingRedirect(pending());
    final container = containerWith(local, _SlowAuth(),
        bridge:
            const BridgeResponse(nonce: 'n1', error: 'auth/user-cancelled'));
    final resume = await container
        .read(authControllerProvider.notifier)
        .consumePendingRedirect();
    expect(resume?.error, isNull);
    expect(container.read(authControllerProvider).error, isNull);
  });

  test('no error shows its own text, in any language', () async {
    const raw = 'RAW.text';
    final errors = {
      for (final error in <Object>[
        TimeoutException(raw, const Duration(seconds: 30)),
        ClientException(raw),
        const AuthUnavailableException(raw),
        AccountLimitException(5),
        StateError(raw),
        for (final code in [
          'network-request-failed',
          'account-exists-with-different-credential',
          'credential-already-in-use',
          'user-disabled',
          'method-off',
          'operation-not-allowed',
          'internal-error',
        ])
          FirebaseAuthException(code: code, message: raw),
      ])
        SignInError.of(error, provider: 'google'),
      SignInError.notAdded('google'),
    };
    expect({for (final e in errors) e.kind}, SignInErrorKind.values.toSet());

    for (final locale in kAppLocales) {
      final own = (jsonDecode(
              File('assets/i18n/${locale.code}.json').readAsStringSync()) as Map)
          .keys
          .where((key) => '$key'.startsWith('sign_in.error.'));
      expect(own, hasLength(SignInErrorKind.values.length),
          reason: locale.code);
      final s = await AppLocalizations.load(Locale(locale.code));
      final texts = {for (final error in errors) error.text(s)};
      expect(texts, hasLength(SignInErrorKind.values.length),
          reason: '${locale.code}: one for each, and no key');
      for (final text in texts) {
        expect(text, isNot(matches(r'RAW|[{}]|sign_in|exception|\d{2}')),
            reason: locale.code);
      }
    }
  });
}
