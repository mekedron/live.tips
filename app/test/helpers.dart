import 'dart:async';
import 'dart:convert';

import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_auth/firebase_auth.dart' show FirebaseAuthException, GoogleAuthProvider;
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart'
    show TestFailure, WidgetTester, find;
import 'package:live_tips/core/legal.dart';
import 'package:live_tips/data/firebase/auth_service.dart';
import 'package:live_tips/data/firebase/sign_in_methods.dart';
import 'package:live_tips/data/local_store.dart';
import 'package:live_tips/data/relay/relay_auth.dart';
import 'package:live_tips/data/relay/relay_client.dart';
import 'package:live_tips/data/secure_store.dart';
import 'package:live_tips/domain/app_account.dart';
import 'package:live_tips/domain/sign_in_method.dart';
import 'package:live_tips/domain/band_account.dart';
import 'package:live_tips/domain/news.dart';
import 'package:live_tips/domain/news_entries.g.dart';
import 'package:live_tips/domain/tip_jar.dart';
import 'package:live_tips/l10n/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Localization wiring for widget tests: the same delegates the real
/// MaterialApp uses, so `context.s` resolves instead of throwing. Pump a
/// MaterialApp with these and `locale: const Locale('en')`. English resolves
/// synchronously (see AppLocalizations), so no extra pump is needed.
const List<LocalizationsDelegate<Object?>> kTestL10nDelegates = [
  AppLocalizations.delegate,
  GlobalMaterialLocalizations.delegate,
  GlobalWidgetsLocalizations.delegate,
  GlobalCupertinoLocalizations.delegate,
];

/// In-memory [SecureStore] — the keychain plugin is a silent no-op in tests,
/// so anything that must READ a secret back (migration, band switching)
/// needs this instead.
class FakeSecureStore extends SecureStore {
  FakeSecureStore([Map<String, String>? seed]) : values = {...?seed};

  final Map<String, String> values;

  /// Every read/write throws when set — the keychain's transient-failure
  /// mode (locked device, denied prompt).
  bool failing = false;

  /// Runs before a key is written into a slot, named by its base: the place
  /// for a test to look around, to fail, or to end the app.
  Future<void> Function(String base)? beforeWrite;

  /// Runs before a key goes from its old slot.
  Future<void> Function()? beforeDeleteApiKey;

  /// Runs before the note about the last change is written: the place for a
  /// test to end the app between the key and the note.
  Future<void> Function()? beforeNote;

  /// Runs before a key that is not confirmed goes.
  Future<void> Function()? beforeDeletePendingKey;

  /// Holds back what was read of a band's key, as a slow keychain does.
  Future<void> Function()? afterRead;

  void _check() {
    if (failing) throw Exception('keychain unavailable');
  }

  @override
  Future<String?> readApiKey(String accountId) async {
    _check();
    return values['${SecureStore.kApiKeyBase}_$accountId'];
  }

  @override
  Future<void> writeApiKey(String accountId, String key) async {
    _check();
    await beforeWrite?.call(SecureStore.kApiKeyBase);
    values['${SecureStore.kApiKeyBase}_$accountId'] = key.trim();
  }

  @override
  Future<void> deleteApiKey(String accountId) async {
    _check();
    await beforeDeleteApiKey?.call();
    values.remove('${SecureStore.kApiKeyBase}_$accountId');
  }

  @override
  Future<LastKeyChange?> readLastKeyChange(String bandId) async {
    _check();
    return LastKeyChange.values
        .asNameMap()[values['${SecureStore.kLastKeyChangeBase}_$bandId']];
  }

  @override
  Future<void> writeLastKeyChange(String bandId, LastKeyChange change) async {
    _check();
    await beforeNote?.call();
    values['${SecureStore.kLastKeyChangeBase}_$bandId'] = change.name;
  }

  @override
  Future<void> deleteLastKeyChange(String bandId) async {
    _check();
    values.remove('${SecureStore.kLastKeyChangeBase}_$bandId');
  }

  /// Runs before a key is read.
  Future<void> Function(String bandId)? onReadDeviceKey;

  @override
  Future<String?> readDeviceKey(String bandId) async {
    _check();
    await onReadDeviceKey?.call(bandId);
    final key = values['${SecureStore.kDeviceKeyBase}_$bandId'];
    await afterRead?.call();
    return key;
  }

  @override
  Future<void> writeDeviceKey(String bandId, String key) async {
    _check();
    await beforeWrite?.call(SecureStore.kDeviceKeyBase);
    values['${SecureStore.kDeviceKeyBase}_$bandId'] = key.trim();
  }

  @override
  Future<void> deleteDeviceKey(String bandId) async {
    _check();
    values.remove('${SecureStore.kDeviceKeyBase}_$bandId');
  }

  @override
  Future<String?> readPendingKey(String bandId) async {
    _check();
    return values['${SecureStore.kPendingKeyBase}_$bandId'];
  }

  @override
  Future<void> writePendingKey(String bandId, String key) async {
    _check();
    values['${SecureStore.kPendingKeyBase}_$bandId'] = key.trim();
  }

  @override
  Future<void> deletePendingKey(String bandId) async {
    _check();
    await beforeDeletePendingKey?.call();
    values.remove('${SecureStore.kPendingKeyBase}_$bandId');
  }

  @override
  Future<String?> readRelaySecret(String accountId) async {
    _check();
    return values['${SecureStore.kRelaySecretBase}_$accountId'];
  }

  @override
  Future<void> writeRelaySecret(String accountId, String secret) async {
    _check();
    values['${SecureStore.kRelaySecretBase}_$accountId'] = secret.trim();
  }

  @override
  Future<void> deleteRelaySecret(String accountId) async {
    _check();
    values.remove('${SecureStore.kRelaySecretBase}_$accountId');
  }

  @override
  Future<void> wipeAccount(String accountId) async {
    // The real one: a secret it forgets must be missing here too.
    await super.wipeAccount(accountId);
  }

  @override
  Future<String?> readLocalCipherKey() async {
    _check();
    return values[SecureStore.kLocalCipherKey];
  }

  @override
  Future<void> writeLocalCipherKey(String keyBase64) async {
    _check();
    values[SecureStore.kLocalCipherKey] = keyBase64;
  }

  @override
  Future<void> deleteLocalCipherKey() async {
    _check();
    values.remove(SecureStore.kLocalCipherKey);
  }

  @override
  Future<String?> readLegacyApiKey() async {
    _check();
    return values[SecureStore.kApiKeyBase];
  }

  @override
  Future<String?> readLegacyRelaySecret() async {
    _check();
    return values[SecureStore.kRelaySecretBase];
  }

  @override
  Future<void> deleteLegacySlots() async {
    _check();
    values.remove(SecureStore.kApiKeyBase);
    values.remove(SecureStore.kRelaySecretBase);
  }

  @override
  Future<void> wipeAll() async {
    _check();
    values.clear();
  }
}

/// [AuthService] over no Firebase that still REPORTS available — widget
/// tests use it to surface the cloud-account UI without a Firebase app.
/// Every sign-in "succeeds" instantly with [nextUser].
/// The Google and the Apple account behind the sign-ins of these tests.
const kGoogleMethod = SignInMethod(
    kind: AccountKind.google, id: 'google-casey', email: 'casey@example.com');
const kAppleMethod = SignInMethod(
    kind: AccountKind.apple, id: 'apple-casey', email: 'casey@example.org');

/// A token for the account that is open, as [linkTokenMinterProvider] makes it.
const kOwnToken = 'token-for-the-open-account';

class FakeAuthService extends AuthService {
  FakeAuthService({
    this.user,
    this.nextUser = const AuthUser(
      uid: 'uid_test',
      kind: AccountKind.google,
      displayName: 'Casey',
      email: 'casey@example.com',
      methods: [kGoogleMethod],
    ),
  }) : super(null);

  /// The already-signed-in user, if any.
  AuthUser? user;

  /// What the next sign-in resolves to (and [user] becomes).
  AuthUser nextUser;

  @override
  bool get available => true;

  @override
  Stream<AuthUser?> userChanges() => Stream<AuthUser?>.value(user);

  @override
  AuthUser? get currentUser => user;

  Future<AuthUser?> _signIn() async => user = nextUser;

  /// A LINK is an upgrade in place, and the fake must model that or the tests
  /// would prove nothing: the uid does not change, the account keeps everything
  /// it had, and it simply gains a permanent method.
  Future<AuthUser?> _link(AccountKind kind) async {
    if (user == null) return _signIn();
    _refuseRemembered(kind);
    _linkMethod(_picked(kind));
    onLink?.call();
    return user;
  }

  AuthUser _linkMethod(SignInMethod method) =>
      user = withMethods([...user!.methods, method]);

  /// The open account with other sign-ins linked, as the server left it.
  AuthUser withMethods(List<SignInMethod> methods) => AuthUser(
        uid: user!.uid,
        kind: methods.isEmpty ? AccountKind.anonymous : methods.last.kind,
        displayName: user!.displayName,
        email: user!.email,
        methods: methods,
      );

  /// Whom the artist picks on the page of Google or Apple. Null: they close it.
  SignInMethod? picks;

  SignInMethod _picked(AccountKind kind) =>
      picks ??
      (kind == AccountKind.apple ? kAppleMethod : kGoogleMethod);

  /// What was asked of this account and its server, in this order.
  final log = <String>[];

  /// Thrown by the next link.
  Object? linkError;

  /// The kinds that Firebase's library on the phone still remembers although the
  /// server has unlinked them. It refuses to link another one of these.
  final remembered = <AccountKind>{};

  void _refuseRemembered(AccountKind kind) {
    if (remembered.contains(kind)) {
      throw FirebaseAuthException(code: 'provider-already-linked');
    }
  }

  /// Right after a link, before anybody looks.
  void Function()? onLink;

  @override
  Future<PickedAccount?> pick(AccountKind kind) async {
    log.add('pick');
    final method = picks;
    return method == null
        ? null
        : PickedAccount(
            method: method,
            credential: GoogleAuthProvider.credential(idToken: 'fake'));
  }

  @override
  Future<AuthUser?> link(PickedAccount picked, {required String uid}) async {
    log.add('link');
    _refuseRemembered(picked.method.kind);
    if (linkError case final error?) throw error;
    _linkMethod(picked.method);
    onLink?.call();
    return user;
  }

  @override
  Future<AuthUser?> refresh() async {
    final wait = refreshing;
    refreshing = null;
    await wait?.future;
    remembered.clear();
    return user;
  }

  @override
  Future<AuthUser?> signInAnonymously() => _signIn();

  @override
  Future<AuthUser?> signInWithApple({bool link = false}) =>
      link ? _link(AccountKind.apple) : _signIn();

  @override
  Future<AuthUser?> signInWithGoogle({bool link = false}) =>
      link ? _link(AccountKind.google) : _signIn();

  /// The next sign-in with a token waits for this.
  Completer<void>? redeeming;

  /// The next look at the account waits for this.
  Completer<void>? refreshing;

  /// Right after the app got a token of its own.
  void Function()? onToken;

  /// Every custom token redeemed on this service — the bridge return leg
  /// (see AuthController.consumePendingRedirect) signs in with exactly one.
  final redeemedTokens = <String>[];

  @override
  Future<AuthUser?> signInWithCustomToken(String token) {
    redeemedTokens.add(token);
    final wait = redeeming;
    redeeming = null;
    if (wait != null) return wait.future.then((_) => _signIn());
    if (token == kOwnToken) {
      log.add('sign in again');
      return Future.value(user);
    }
    return _signIn();
  }

  @override
  Future<void> updateDisplayName(String name) async {
    final u = user;
    if (u != null) {
      user = AuthUser(
        uid: u.uid,
        kind: u.kind,
        displayName: name.trim(),
        email: u.email,
        methods: u.methods,
      );
    }
  }

  @override
  Future<void> signOut() async => user = null;
}

/// The server's part about the sign-in methods, for the account of [auth].
class FakeSignInMethodService extends SignInMethodService {
  FakeSignInMethodService(this.auth, {this.list}) : super('fake');

  final FakeAuthService auth;

  /// The list. Null: the account has none.
  KeptMethods? list;

  /// Thrown by the next call of that name.
  final errors = <String, Object>{};

  /// [keep] never answers.
  bool silent = false;

  void _maybeThrow(String name) {
    if (errors.remove(name) case final error?) throw error;
  }

  /// The phone is not told.
  void _unlinked(AccountKind kind) {
    if (auth.user?.methodOf(kind) != null) auth.remembered.add(kind);
  }

  @override
  Future<KeptMethods?> kept() async {
    _maybeThrow('kept');
    return list;
  }

  @override
  Stream<KeptMethods?> watch() => Stream.value(list);

  @override
  Future<bool> keep(SignInMethod method) async {
    auth.log.add('keep ${method.id}');
    if (silent) return Completer<bool>().future;
    _maybeThrow('keep');
    if (list == null) return false;
    _unlinked(method.kind);
    list = {...list!, method.kind: method.id};
    auth.user = auth.withMethods([
      for (final m in auth.user!.methods)
        if (m.kind != method.kind || m == method) m,
    ]);
    return true;
  }

  @override
  Future<void> remove(AccountKind kind,
      {bool forReplacement = false, String? newId}) async {
    auth.log.add('remove ${kind.name}'
        '${forReplacement ? ' for ${newId ?? 'somebody'}' : ''}');
    _maybeThrow('remove');
    _unlinked(kind);
    list = list == null ? null : ({...list!}..remove(kind));
    auth.user = auth.withMethods([
      for (final m in auth.user!.methods)
        if (m.kind != kind) m,
    ]);
  }
}

/// The account id every seeded test store uses unless it asks for more.
const kTestAccountId = 'acc_test';

/// A fresh [LocalStore] over mocked prefs, pre-registered with one account
/// (`acc_test`) so band-scoped reads/writes have a home. Per-band values in
/// [values] should already be suffixed via [LocalStore.accountKey] — or use
/// [accountValues] to have plain base keys suffixed automatically.
Future<LocalStore> seededStore({
  Map<String, Object> values = const {},
  Map<String, Object> accountValues = const {},
  String accountId = kTestAccountId,
  String bandName = '',
  bool termsAccepted = true,
  bool newsRead = true,
}) async {
  final registry = AccountsRegistry(
    accounts: [BandAccount(id: accountId, name: bandName, createdAtMs: 0)],
    activeId: accountId,
  );
  SharedPreferences.setMockInitialValues({
    LocalStore.kAccounts:
        '{"activeId":"$accountId","accounts":[{"id":"$accountId",'
        '"name":"$bandName","createdAtMs":0}]}',
    ...values,
    for (final e in accountValues.entries)
      LocalStore.accountKey(e.key, accountId): e.value,
  });
  final store = LocalStore(await SharedPreferences.getInstance());
  // Round-trip through the typed writer so the registry JSON always matches
  // the current schema even if the literal above drifts.
  await store.saveAccountsRegistry(registry);
  if (termsAccepted) await acceptCurrentTerms(store);
  if (newsRead) await readAllNews(store);
  return store;
}

/// Marks the current terms as accepted on this device. A store that holds a
/// tip page without it gets the "terms changed" notice over the shell.
Future<void> acceptCurrentTerms(LocalStore store) => store.saveTermsAcceptance(
    version: kTermsVersion, language: 'en', acceptedAtMs: 0);

/// Marks every shipped news entry as read. A store that holds a profile without
/// it gets "What's new" over the shell.
Future<void> readAllNews(LocalStore store) =>
    store.saveNewsMarks({for (final e in kNews) e.id: NewsMark.read});

/// A [RelayAuth] that is already "signed in", with no Firebase behind it —
/// the transport identity every relay call needs, minus the plugin. A null
/// [uid] models a device with no relay at all (no Firebase, or the anonymous
/// sign-in failed).
class FakeRelayAuth extends RelayAuth {
  FakeRelayAuth({this.uid = 'uid_relay', this.owned = false})
      : super(AuthService(null));

  final String? uid;
  final bool owned;

  @override
  Future<String?> ensureRelayUid() async => uid;

  @override
  bool get ownsJars => owned;
}

/// One recorded callable invocation.
typedef RelayCall = ({String name, Map<String, dynamic> args});

/// The largest tip the server accepts, in the smallest unit. The same table is in
/// functions/test/validate.test.ts.
const kLargestTips = {
  'eur': 1000000,
  'usd': 1000000,
  'gbp': 1000000,
  'cad': 1000000,
  'aud': 1000000,
  'nzd': 1000000,
  'chf': 1000000,
  'sgd': 1000000,
  'pln': 4000000,
  'ron': 4000000,
  'brl': 4000000,
  'myr': 4000000,
  'aed': 4000000,
  'ils': 4000000,
  'sek': 10000000,
  'nok': 10000000,
  'dkk': 10000000,
  'hkd': 10000000,
  'czk': 20000000,
  'mxn': 20000000,
  'thb': 20000000,
  'inr': 100000000,
  'huf': 100000000,
  'jpy': 1000000,
};

/// Stands in for the jar callables: records every call, answers each by name
/// from [routes] (a route may throw), and returns `{}` for anything unrouted.
///
/// Any `profile` sent through it is held to the relay's real text caps
/// (functions `validate.ts`): a fake that accepted anything is exactly how
/// the grapheme-vs-code-point clamp mismatch stayed invisible to this suite —
/// green tests, and a production relay refusing every emoji band name.
class FakeCallables {
  FakeCallables([this.routes = const {}]);

  final Map<String, Map<String, dynamic> Function(Map<String, dynamic>)> routes;
  final calls = <RelayCall>[];

  /// Clear only for a test that must reach the fake with a deliberately
  /// over-limit profile.
  bool enforceTextCaps = true;

  Future<Map<String, dynamic>> call(
      String name, Map<String, dynamic> args) async {
    calls.add((name: name, args: args));
    if (enforceTextCaps) {
      _checkProfile(args);
      if (name == 'setJarRequests') {
        _checkRequestsConfig(args);
        _checkRequestsQueue(args);
        _checkRequestsStatuses(args);
      }
      if (name == 'claimJar') _checkClaim(args);
      _checkSuggestedAmounts(name, args);
    }
    final route = routes[name];
    return route == null ? const {} : route(args);
  }

  /// `validateSuggestedAmounts` from `validate.ts`, and `PROFILE_KEYS`: the
  /// amounts travel beside the profile, inside it the server refuses them.
  static void _checkSuggestedAmounts(String name, Map<String, dynamic> args) {
    if (args['profile'] case final Map profile) {
      const known = {'artistName', 'message', 'currency', 'methods'};
      if (profile.keys.any((k) => !known.contains(k))) {
        throw FakeFunctionsException('invalid-argument', 'unknown field');
      }
    }
    final link = ((args['profile'] as Map?)?['methods'] as Map?)?['stripeUrl'];
    final takes = args['stripeLinkCurrency'];
    // The server cannot refuse this, because older apps do it. This app always
    // says what the link takes, or the card button shows no amount.
    if ((link != null) != (takes is String && _currency.hasMatch(takes))) {
      throw TestFailure('$name: link $link with currency $takes');
    }
    final raw = args['suggestedAmounts'];
    if (raw == null) return;
    if (name != 'createJar' && name != 'updateJarProfile') {
      throw FakeFunctionsException('invalid-argument', 'wrong callable');
    }
    final currency = (raw as Map)['currency'];
    final smallest = currency == 'jpy' ? 1 : 100;
    final largest = kLargestTips[currency]!;
    final amounts = (raw['amounts'] as List).cast<int>();
    if (raw.length != 2 ||
        amounts.length != 3 ||
        amounts.toSet().length != 3 ||
        amounts.any((a) => a < smallest || a > largest)) {
      throw FakeFunctionsException('invalid-argument', 'bad amounts');
    }
  }

  static final _currency = RegExp(r'^[a-z]{3}$');
  static final _bandId = RegExp(r'^[A-Za-z0-9_-]{1,64}$');

  /// The claimJar route contract (#71), as the server pins it: `bandId`
  /// must be a valid band id AND ride with `owned` — a refused claim writes
  /// NOTHING server-side (not even the reader join), so a client that ships
  /// a junk or orphaned bandId must fail HERE, not by silently locking a
  /// device out of its jar in production.
  static void _checkClaim(Map<String, dynamic> args) {
    final bandId = args['bandId'];
    if (bandId == null) return;
    if (bandId is! String || !_bandId.hasMatch(bandId)) {
      throw FakeFunctionsException('invalid-argument', 'bad bandId');
    }
    if (args['owned'] != true) {
      throw FakeFunctionsException('invalid-argument', 'bandId requires owned');
    }
  }

  /// The scrub `validate.ts` runs before counting (minus NFC normalization,
  /// which Dart lacks and which only matters for decomposed input no keyboard
  /// produces): strip invisibles, controls become spaces, trim.
  static final _invisibles =
      RegExp('[\u202A-\u202E\u2066-\u2069\u200B-\u200D\u2060\uFEFF]');
  static final _controls = RegExp('[\u0000-\u001F\u007F-\u009F]');

  /// `textField` from `validate.ts`, verbatim where it counts: the relay
  /// rejects (never truncates) when the scrubbed CODE POINT count or the
  /// UTF-8 BYTE length exceeds the field's cap. Only the caps the client
  /// promises to satisfy by clamping are enforced — structural validity
  /// (required fields, payment methods) stays each test's own business.
  static void _checkText(
      Object? raw, String field, int maxCodePoints, int maxBytes) {
    if (raw is! String) return;
    final clean =
        raw.replaceAll(_invisibles, '').replaceAll(_controls, ' ').trim();
    if (clean.runes.length > maxCodePoints) {
      throw FakeFunctionsException('invalid-argument',
          '$field is too long (max $maxCodePoints characters)');
    }
    if (utf8.encode(clean).length > maxBytes) {
      throw FakeFunctionsException('invalid-argument', '$field is too long');
    }
  }

  static void _checkProfile(Map<String, dynamic> args) {
    final profile = args['profile'];
    if (profile is! Map) return;
    _checkText(profile['artistName'], 'artistName', 50, 200);
    _checkText(profile['message'], 'message', 200, 800);
  }

  static final _setId = RegExp(r'^[A-Za-z0-9_-]{1,64}$');
  static final _songId = RegExp(r'^[A-Za-z0-9_-]{1,32}$');

  /// The `setJarRequests` contract, as the server pins it: at most 100
  /// songs, and one at least while they are on, app-minted ids, titles rejected (not truncated) over 60 code
  /// points. Like [_checkProfile], this exists so a client that ships an
  /// over-limit config fails HERE, in the suite, not only in production.
  static void _checkRequestsConfig(Map<String, dynamic> args) {
    final config = args['config'];
    if (config is! Map) return;
    final songs = config['songs'];
    if (songs is! List) return;
    if (songs.length > 100) {
      throw FakeFunctionsException(
          'invalid-argument', 'too many songs (max 100)');
    }
    if (config['enabled'] == true && songs.isEmpty) {
      throw FakeFunctionsException(
          'invalid-argument', 'an enabled config needs at least one song');
    }
    for (final song in songs) {
      if (song is! Map) continue;
      final id = song['id'];
      if (id is! String || !_songId.hasMatch(id)) {
        throw FakeFunctionsException('invalid-argument', 'bad song id');
      }
      _checkText(song['title'], 'title', 60, 240);
    }
  }

  /// The `queue` contract (validate.ts validateRequestsQueue), verbatim
  /// where it counts: a flat songId → {t, c, s} map, at most 150 entries,
  /// server-bounded totals, and NOTHING else per entry — an app that ships
  /// an over-cap or misshapen queue must fail in this suite, not on stage.
  static void _checkRequestsQueue(Map<String, dynamic> args) {
    final queue = args['queue'];
    final resetBy = args['resetBy'];
    if (resetBy != null &&
        (queue == null || resetBy is! String || !_setId.hasMatch(resetBy))) {
      throw FakeFunctionsException('invalid-argument', 'bad resetBy');
    }
    final closeOf = args['closeOf'];
    if (closeOf != null &&
        (args.length != 4 ||
            args['open'] != false ||
            closeOf is! String ||
            !_setId.hasMatch(closeOf))) {
      throw FakeFunctionsException('invalid-argument', 'bad closeOf');
    }
    if (queue is! Map) return;
    if (queue.length > 150) {
      throw FakeFunctionsException(
          'invalid-argument', 'queue must not exceed 150 entries');
    }
    for (final e in queue.entries) {
      if (e.key is! String || !_songId.hasMatch(e.key as String)) {
        throw FakeFunctionsException(
            'invalid-argument', 'queue song id is not valid');
      }
      final entry = e.value;
      if (entry is! Map) {
        throw FakeFunctionsException(
            'invalid-argument', 'each queue entry must be an object');
      }
      if (entry.keys.any((k) => k != 't' && k != 'c' && k != 's')) {
        throw FakeFunctionsException(
            'invalid-argument', 'queue entry has unknown keys');
      }
      final t = entry['t'];
      if (t is! int || t < 0 || t > 100000000) {
        throw FakeFunctionsException('invalid-argument',
            'queue entry t must be an integer between 0 and 100000000');
      }
      final c = entry['c'];
      if (c is! int || c < 0 || c > 10000) {
        throw FakeFunctionsException('invalid-argument',
            'queue entry c must be an integer between 0 and 10000');
      }
      final s = entry['s'];
      if (s != 'q' && s != 'p' && s != 'k') {
        throw FakeFunctionsException(
            'invalid-argument', 'queue entry s must be q, p or k');
      }
    }
  }

  /// The `statuses` contract (#71 Phase 3, validate.ts
  /// validateRequestsStatuses): a flat songId → "q"|"p"|"k" map, at most 150
  /// entries — and NEVER alongside `queue` (a wholesale set and a dot path
  /// under it cannot share one update; the server refuses the pair).
  static void _checkRequestsStatuses(Map<String, dynamic> args) {
    final statuses = args['statuses'];
    if (statuses is! Map) return;
    if (args['queue'] != null) {
      throw FakeFunctionsException(
          'invalid-argument', 'queue and statuses are mutually exclusive');
    }
    if (statuses.length > 150) {
      throw FakeFunctionsException(
          'invalid-argument', 'statuses must not exceed 150 entries');
    }
    for (final e in statuses.entries) {
      if (e.key is! String || !_songId.hasMatch(e.key as String)) {
        throw FakeFunctionsException(
            'invalid-argument', 'statuses song id is not valid');
      }
      if (e.value != 'q' && e.value != 'p' && e.value != 'k') {
        throw FakeFunctionsException(
            'invalid-argument', 'status must be q, p or k');
      }
    }
  }

  List<String> get names => [for (final call in calls) call.name];

  Map<String, dynamic> argsFor(String name) =>
      calls.firstWhere((call) => call.name == name).args;
}

RelayClient fakeRelayClient(FakeCallables backend,
        {RelayAuth? auth, JarReader? read}) =>
    RelayClient(
        auth: auth ?? FakeRelayAuth(), invoke: backend.call, read: read);

/// A live.tips page as the server keeps it. [routes] change it the way
/// `updateJarProfile` and `setJarRequests` do, and [read] is what the app gets of
/// it.
class FakeTipPage {
  FakeTipPage({this.jarId = 'jar_1', String? card, String currency = 'eur'})
      : profile = {
          'currency': currency,
          'methods': {'stripeUrl': ?card},
        } {
    if (card != null) stripeLink = {'url': card, 'currency': currency};
  }

  final String jarId;
  Map<String, dynamic> profile;
  Map<String, dynamic>? stripeLink;
  Map<String, dynamic>? requestsConfig;
  bool offline = false;

  /// Called after every change, with the page as fans see it then.
  void Function()? changed;

  String? get card => (profile['methods'] as Map)['stripeUrl'] as String?;

  /// The tip link of the account, as another device puts it here.
  void show(String url, {String currency = 'eur'}) {
    profile = {
      ...profile,
      'currency': currency,
      'methods': {'stripeUrl': url},
    };
    stripeLink = {'url': url, 'currency': currency};
  }

  /// The card link of each song.
  Map<String, String?> get songs => {
        for (final song in requestsConfig?['songs'] as List? ?? const [])
          (song as Map)['id'] as String: song['stripeUrl'] as String?,
      };

  /// What each song costs, in the currency of the page.
  Map<String, int> get prices => {
        for (final song in requestsConfig?['songs'] as List? ?? const [])
          (song as Map)['id'] as String: (song['priceMinor'] ??
              requestsConfig!['defaultPriceMinor']) as int,
      };

  void _reach() {
    if (offline) throw const RelayNetworkException('offline');
  }

  late final Map<String, Map<String, dynamic> Function(Map<String, dynamic>)>
      routes = {
    'updateJarProfile': (args) {
      _reach();
      profile = (args['profile'] as Map).cast();
      if (args['stripeLinkCurrency'] case final String currency) {
        stripeLink = {'url': card, 'currency': currency};
      }
      changed?.call();
      return const {'ok': true};
    },
    'setJarRequests': (args) {
      _reach();
      if (args['config'] case final Map config) {
        // As `validateRequestsConfig` does.
        if (config['enabled'] == true && (config['songs'] as List).isEmpty) {
          throw FakeFunctionsException('invalid-argument');
        }
        requestsConfig = config.cast();
        changed?.call();
      }
      return const {'ok': true};
    },
  };

  Future<Map<String, dynamic>?> read(String id) async {
    _reach();
    return id != jarId
        ? null
        : {
            'profile': profile,
            'stripeLink': ?stripeLink,
            'requestsConfig': ?requestsConfig,
          };
  }
}

/// The only way to build a [FirebaseFunctionsException] outside the plugin:
/// its constructor is `@protected`, so a subclass is the sanctioned door.
class FakeFunctionsException extends FirebaseFunctionsException {
  FakeFunctionsException(String code, [String message = 'refused'])
      : super(code: code, message: message);
}

/// How `claimJar` refuses a call although the page and its secret are fine.
const passingRefusals = [
  ('unauthenticated', 'sign-in required'),
  ('unauthenticated', 'Unauthenticated'),
  ('permission-denied', 'HTTP 403'),
];

/// A tip link of an artist with this address.
TipJar tipLink(String url, {String currency = 'eur'}) => TipJar(
      productId: 'prod_1',
      priceId: 'price_1',
      paymentLinkId: 'plink_1',
      url: url,
      currency: currency,
      displayName: 'Maya',
      livemode: false,
    );

/// The app leaves the screen.
void leaveApp(WidgetTester tester) => const [
      AppLifecycleState.inactive,
      AppLifecycleState.hidden,
      AppLifecycleState.paused,
    ].forEach(tester.binding.handleAppLifecycleStateChanged);

/// The app is opened again.
void openApp(WidgetTester tester) => const [
      AppLifecycleState.hidden,
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ].forEach(tester.binding.handleAppLifecycleStateChanged);

/// From "Sign out everywhere else" to the question: past the page about the
/// sign-in methods, which a guest does not see. [settle] waits for the app.
Future<void> askToSignOutOthers(
    WidgetTester tester, Future<void> Function() settle) async {
  await tester.tap(find.text('Sign out everywhere else'));
  await settle();
  final next = find.text('Continue');
  if (next.evaluate().isEmpty) return;
  await tester.tap(next);
  await settle();
}
