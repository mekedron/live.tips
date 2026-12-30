import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart'
    show DocumentSnapshot, FirebaseFirestore, GetOptions, Source;
import 'package:flutter/foundation.dart' show debugPrint, listEquals, setEquals;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;

import '../core/countries.dart';
import '../core/one_tab.dart';
import '../core/other_tabs.dart';
import '../data/tip_source.dart';
import '../data/firebase/callables.dart';
import '../data/firebase/firestore_redialer.dart';
import '../data/firebase/reconnect_now.dart';
import '../data/firebase/transact.dart';
import '../data/fx_source.dart';
import '../data/local_store.dart';
import '../data/relay/firestore_tip_channel.dart';
import '../data/relay/jar_claimer.dart';
import '../data/relay/relay_auth.dart';
import '../data/relay/relay_client.dart';
import '../data/tip_channel.dart';
import '../data/repository/account_data_repository.dart';
import '../data/repository/firestore_repository.dart';
import '../data/secure_store.dart';
import '../domain/app_account.dart';
import 'auth_providers.dart';
import '../data/stripe/band_tip_reader.dart';
import '../data/stripe/stripe_client.dart';
import '../data/stripe/stripe_hook_api.dart';
import '../data/stripe/stripe_problem.dart';
import '../data/stripe/stripe_requests.dart';
import '../domain/app_settings.dart';
import '../domain/band_account.dart';
import '../domain/band_settings.dart';
import '../domain/device_kind.dart';
import '../domain/tip.dart';
import '../domain/fx_rates.dart';
import '../domain/live_session.dart';
import '../domain/other_copy.dart';
import '../domain/relay_jar.dart';
import '../domain/song_request_settings.dart';
import '../domain/suggested_amounts.dart';
import '../domain/stripe_connection.dart';
import '../domain/tip_jar.dart';
import '../domain/tip_method.dart';
import 'cloud_session_coordinator.dart';
import 'device_providers.dart';
import 'jar_requests_publisher.dart';
import 'live_session_controller.dart';
import 'old_tip_pages.dart';
import 'onboarding_draft.dart';
import 'session_coordinator.dart';
import 'set_settler.dart';
import 'stripe_key_controller.dart';
import 'venue_providers.dart';

/// Overridden in main() with initialized instances.
final localStoreProvider =
    Provider<LocalStore>((ref) => throw UnimplementedError());
final secureStoreProvider =
    Provider<SecureStore>((ref) => throw UnimplementedError());

/// Bumped by the cloud repository on every remote snapshot that changed a
/// mirror — everything serving sync reads from those mirrors re-reads when
/// this moves. The local repository never bumps it.
class RepoRevisionNotifier extends Notifier<int> {
  @override
  int build() => 0;

  void bump() => state = state + 1;
}

final repoRevisionProvider =
    NotifierProvider<RepoRevisionNotifier, int>(RepoRevisionNotifier.new);

/// The bands whose tip page has to be told again now, although its daily
/// refresh may be done (`RelayKeepalive` does it).
class PagesToTell extends Notifier<Set<String>> {
  @override
  Set<String> build() => const {};

  void add(String bandId) => state = {...state, bandId};

  /// Whether [bandId] was among them. It is not any more.
  bool take(String bandId) {
    if (!state.contains(bandId)) return false;
    state = {...state}..remove(bandId);
    return true;
  }
}

final pagesToTellProvider =
    NotifierProvider<PagesToTell, Set<String>>(PagesToTell.new);

/// The active profile's data home: the local profile reads the prefs +
/// keychain stores; a signed-in profile reads its Firestore subtree —
/// but only while the signed-in Firebase user IS that profile (a signed-out
/// or mismatched session falls back to local rather than showing someone
/// else's cache). Device-wide plumbing that is local by design — the fx
/// cache, pending secret wipes, boot migrations — stays on
/// [localStoreProvider].
final accountDataRepositoryProvider = Provider<AccountDataRepository>((ref) {
  final local = ref.watch(localStoreProvider);
  final activeProfile = ref
      .watch(accountsDirectoryProvider.select((d) => d.activeAccountId));
  final db = ref.watch(firestoreProvider);
  final signedInUid =
      ref.watch(authControllerProvider.select((s) => s.user?.uid));
  if (activeProfile != kLocalAccountId &&
      db != null &&
      signedInUid == activeProfile) {
    final repo = FirestoreRepository(
      uid: activeProfile,
      invoke: (name, args) =>
          ref.read(accountCallablesProvider)(activeProfile)(name, args),
      db: db,
      local: local,
      resolveSecure: () => ref.read(secureStoreProvider),
      onChanged: () {
        // A write that was under way when the account went still echoes here.
        if (ref.mounted) ref.read(repoRevisionProvider.notifier).bump();
      },
    );
    ref.onDispose(repo.dispose);
    return repo;
  }
  return LocalStoreRepository(local, () => ref.read(secureStoreProvider));
});

/// The data home of the demo: this device, also while an account is open.
final _demoRepositoryProvider = Provider<AccountDataRepository>((ref) =>
    LocalStoreRepository(ref.watch(localStoreProvider),
        () => ref.read(secureStoreProvider)));

/// The callables, signed as one particular account rather than whichever is
/// active when the call goes out: a live set keeps reading its tips with the
/// account it started on, even if the switcher moves meanwhile.
final accountCallablesProvider =
    Provider<CallableInvoker Function(String uid)>((ref) => (uid) {
          final functions = ref
              .read(accountSessionsProvider)
              .sessionFor(uid)
              ?.functions(kFunctionsRegion);
          return (name, args) {
            if (functions == null) {
              throw const StripeNetworkException(
                  'live.tips is not available on this device.');
            }
            return callCallable(functions, name, args);
          };
        });

/// Active band's API key, read from secure storage before the first frame.
final initialApiKeyProvider = Provider<String?>((ref) => null);

/// Active band's relay jar secret, read from secure storage before the
/// first frame.
final initialRelaySecretProvider = Provider<String?>((ref) => null);

/// Who the open band belongs to, which decides what happens to its Stripe key.
enum ArtistKind {
  /// The local profile. No server is involved.
  noAccount,

  /// An account without a sign-in method: one device, no webhook.
  guest,

  /// An account on any number of devices.
  signedIn,
}

final artistKindProvider = Provider<ArtistKind>((ref) {
  final profile =
      ref.watch(accountsDirectoryProvider.select((d) => d.activeAccountId));
  if (profile == kLocalAccountId) return ArtistKind.noAccount;
  final user = ref.watch(authControllerProvider
      .select((s) => (uid: s.user?.uid, guest: s.user?.isGuest ?? false)));
  // Another user's session: the repository serves the local profile then.
  if (user.uid != profile) return ArtistKind.noAccount;
  return user.guest ? ArtistKind.guest : ArtistKind.signedIn;
});

/// Why the app does not use the Stripe key this device holds. It deletes the
/// key for neither reason.
enum StripeKeyTrouble {
  /// It belongs to another Stripe account or mode than the band's tip link.
  unfit,

  /// Stripe refused it.
  dead,
}

/// The key of a band on this device.
typedef StripeKeyInUse = ({String bandId, String key});

class AppState {
  const AppState({
    this.accountId = '',
    this.accounts = const [],
    this.artist = ArtistKind.noAccount,
    this.apiKey,
    this.stripeKeyTrouble,
    this.stripeConnection,
    this.stripeSetupLeft = false,
    this.tipJar,
    this.offTipLinks = const {},
    this.relayJar,
    this.relaySecret,
    required this.settings,
    this.band = const BandSettings(),
    this.demo = false,
    this.switching = false,
  });

  /// The active band — every jar/secret below belongs to it. Empty means
  /// there is no band: a cloud account with no profile yet, the picker's open
  /// question, a demo. It is NOT a storage key; [storageId] is (#52).
  final String accountId;

  /// All local bands, creation order (the switcher lists them as-is).
  final List<BandAccount> accounts;

  final ArtistKind artist;

  /// The Stripe key on this device, usable or not ([usableKey]). Null on a
  /// device without one, and while the server still holds the band's key.
  final String? apiKey;
  final StripeKeyTrouble? stripeKeyTrouble;

  /// What the band's account says about its connection to Stripe.
  final StripeConnection? stripeConnection;

  /// See [StripeDeviceState.setupLeft].
  final bool stripeSetupLeft;
  final TipJar? tipJar;

  /// Tip links that a disconnect on this device switched off before it stopped.
  /// They are those of any band.
  final Set<String> offTipLinks;

  /// Connected-mode jar on the live.tips relay (MobilePay/Revolut tips).
  /// Either account — Stripe key or relay jar — is enough to run the app.
  final RelayJar? relayJar;
  final String? relaySecret;

  /// Device-wide preferences (theme, stage look, poll cadence).
  final AppSettings settings;

  /// The active band's own preferences (QR mode, goal, poster).
  final BandSettings band;

  final bool demo;

  /// True while a band switch is loading its keychain secrets — sessions
  /// must not start and further switches are refused until it commits.
  final bool switching;

  /// WHERE this app state's per-band data is stored — the band's own slots,
  /// or demo's ([LocalStore.kDemoAccountId]) while demo is on.
  ///
  /// Demo renders the whole shell with no band of its own (#47), and it can
  /// go live: a demo set persists a snapshot, a goal, a QR mode, a poster and
  /// an archived session. Keyed by [accountId] those writes landed in the
  /// band that happened to be open — on a fresh install, the very band the
  /// artist is about to name as their first profile, which then showed a
  /// night that never happened in its History — or, with no band at all,
  /// under the empty suffix `<base>_`, a namespace owned by nobody (#52).
  ///
  /// Demo owns its data and [DeviceKindNotifier.clearDemo] wipes it, so a
  /// device that only tried the demo is left exactly as it was found. An
  /// empty id reaches storage from nowhere else: [LocalStore] refuses it.
  String get storageId => demo ? LocalStore.kDemoAccountId : accountId;

  bool get _hasAccount => artist != ArtistKind.noAccount;

  /// The band's key is on the artist's devices, though maybe not on this one.
  bool get stripeMoved => stripeConnection?.onDevices ?? false;

  /// The band was connected in an earlier version, which kept the key on the
  /// server, and has not moved. No device can do anything at Stripe for it
  /// until the artist creates a new key.
  bool get stripeUnmoved => stripeConnection != null && !stripeMoved;

  /// Stripe reports every card tip to the band's account, whatever becomes of
  /// the key. What is stored is then complete.
  bool get stripeReports => stripeMoved && stripeConnection!.verified;

  /// A key without a band to use it for: Stripe was disconnected on another
  /// device. It stays until the artist removes it here.
  bool get stripeKeyIdle =>
      artist == ArtistKind.signedIn &&
      apiKey != null &&
      stripeConnection == null &&
      tipJar == null;

  /// The key the app may use. A key Stripe refused once is still tried for
  /// reading tips: the refusal may have been a passing one.
  String? get usableKey => stripeUnmoved ||
          stripeKeyIdle ||
          stripeKeyTrouble == StripeKeyTrouble.unfit
      ? null
      : apiKey;

  /// Which key the app uses for the band, null without one. Whoever asks Stripe
  /// for something keeps it, to know later whose refusal has come back.
  StripeKeyInUse? get keyInUse => switch (usableKey) {
        final key? => (bandId: accountId, key: key),
        null => null,
      };

  /// Whether this device can change anything at Stripe for the band.
  bool get canChangeStripe =>
      usableKey != null && stripeKeyTrouble == null;

  /// The band takes card tips. True on every device of the account, with or
  /// without the key.
  bool get hasStripe =>
      stripeConnection != null ||
      (apiKey != null && !stripeKeyIdle) ||
      (_hasAccount && tipJar != null);

  /// The band's key is here but its tip link was never made.
  bool get stripeNeedsJar => !demo && tipJar == null && canChangeStripe;

  /// The app opens the setup of the tip link by itself.
  bool get opensStripeSetup => stripeNeedsJar && !stripeSetupLeft;

  /// What the settings screens show in place of the key.
  String get maskedStripeKey {
    if (stripeUnmoved || apiKey == null) {
      return stripeConnection?.keyHint ?? '—';
    }
    final key = apiKey!;
    if (key.length <= 12) return '••••';
    return '${key.substring(0, 8)}…${key.substring(key.length - 4)}';
  }

  bool get hasRelay => relayJar != null;

  /// The band takes tips from the tip page alone, without its cards.
  bool get _hasMethods => relayJar?.hasMethods ?? false;
  bool get connected => demo || hasStripe || _hasMethods;
  bool get isTestMode =>
      demo ||
      switch (stripeConnection) {
        final connection? => !connection.livemode,
        // Fans pay through the tip link, so its mode counts, whatever key
        // happens to be on this device.
        null when _hasAccount && tipJar != null => !tipJar!.livemode,
        null => apiKey != null && !stripeKeyIsLive(apiKey!),
      };
  TipJar? get effectiveTipJar => demo ? TipJar.demo : tipJar;

  /// The band still counts as connected, but fans cannot pay through its tip
  /// link: a disconnect is not finished.
  bool get tipLinkOff =>
      !demo && tipJar != null && offTipLinks.contains(tipJar!.paymentLinkId);
  TipJar? get _payableTipJar => tipLinkOff ? null : effectiveTipJar;
  RelayJar? get effectiveRelayJar => demo ? RelayJar.demo : relayJar;

  /// Whether fans can pay through the band's tip link.
  bool get takesCards => _payableTipJar != null;

  /// The tip page exists, and fans find a way to pay on it.
  bool get _pageWorks =>
      effectiveRelayJar?.offersWays(cards: takesCards) ?? false;

  /// The tip page is there for cards alone, or for nothing any more. It stays
  /// after its last way is gone, because its address is on printed QR codes.
  bool get hasCardOnlyPage => !demo && relayJar != null && !_hasMethods;

  BandAccount? get activeAccount {
    for (final a in accounts) {
      if (a.id == accountId) return a;
    }
    return null;
  }

  /// The name shown on home/stage/poster: the band's registry name when set,
  /// else the Stripe jar's display name, else the relay jar's artist name.
  String get displayName {
    if (demo) return TipJar.demo.displayName;
    final bandName = activeAccount?.name.trim() ?? '';
    if (bandName.isNotEmpty) return bandName;
    final jarName = effectiveTipJar?.displayName ?? '';
    if (jarName.isNotEmpty) return jarName;
    return effectiveRelayJar?.artistName ?? '';
  }

  /// Dollars for a profile that has none.
  String get currency => ownCurrency ?? 'usd';

  /// Without a tip link and a tip page it is the one the artist chose, else the
  /// one of the profile's country. Null for a profile that has neither.
  String? get ownCurrency =>
      effectiveTipJar?.currency ??
      effectiveRelayJar?.currency ??
      activeAccount?.currency ??
      switch (activeAccount?.country) {
        null => null,
        final country => currencyOfCountry(country),
      };

  /// The goal of the next set: the last one the band used, else the usual one.
  int get goalMinor => nextGoal(
      band.lastGoalMinor, currency,
      savedIn: band.lastGoalCurrency);

  /// What fans pay for the band's songs in: the tip page shows them.
  String get songCurrency => relayJar?.currency ?? currency;

  /// Whether fans can request songs. Not while the prices are numbers in another
  /// currency, whatever the switch was before that changed.
  bool get takesSongRequests =>
      band.songRequests.enabled && band.songRequests.pricedIn(songCurrency);

  /// [takesSongRequests] with a page to show the songs on. Stripe's own page
  /// has none.
  bool get offersSongs => takesSongRequests && effectiveRelayJar != null;

  /// What the prices of the songs are in. Null when nobody can say: an app that
  /// did not note it has forgotten the tip link and the tip page.
  String? get knownSongCurrency =>
      band.songRequests.currency ?? relayJar?.currency ?? ownCurrency;

  /// Whether the currency [to] switches song requests off that fans can make
  /// now. The artist is told before.
  bool songsGoOff(String to) =>
      !demo && takesSongRequests && knownSongCurrency != to;

  /// Whether these details change something at Stripe: what fans see on the
  /// payment page is written there.
  bool detailsAtStripeChange(
          String name, String currency, String thankYouMessage) =>
      switch (tipJar) {
        final jar? when !jar.isDemo => jar.currency != currency ||
            jar.displayName != name ||
            jar.thankYouMessage != thankYouMessage,
        _ => false,
      };

  /// [BandSettings.qrMode] clamped to what's actually configured: the
  /// setting may name a mode whose jar doesn't exist (defaults,
  /// half-configured bands), and every QR surface must still resolve to
  /// something real. A tip page on which nobody can pay is not.
  QrMode get effectiveQrMode {
    switch (band.qrMode) {
      case QrMode.connected:
        return _pageWorks ? QrMode.connected : QrMode.stripe;
      case QrMode.stripe:
        if (takesCards) return QrMode.stripe;
        return _pageWorks ? QrMode.connected : QrMode.stripe;
    }
  }

  /// The one URL every QR surface encodes — Stripe payment link or the
  /// connected-mode fan page, per [effectiveQrMode]. Null only when
  /// nothing is configured at all, or when the only link is off.
  String? get activeQrUrl => effectiveQrMode == QrMode.connected
      ? effectiveRelayJar?.tipUrl
      : _payableTipJar?.url;

  /// Whether the artist could actually toggle between the two QR modes.
  bool get hasBothQrModes => takesCards && effectiveRelayJar != null;

  /// Whether "Cards only" and "All methods" are offered. In the new flow a page
  /// for cards alone has its own switch instead.
  bool choosesQrMode({required bool newFlow}) =>
      hasBothQrModes && !(newFlow && hasCardOnlyPage);

  /// Whether the QR code becomes another one with the first way that is not a
  /// card. The new flow lets it open the tip page then.
  bool get firstWayChangesCode =>
      effectiveQrMode == QrMode.stripe && !_hasMethods;

  static const _unset = Object();

  AppState copyWith({
    String? accountId,
    List<BandAccount>? accounts,
    ArtistKind? artist,
    Object? apiKey = _unset,
    Object? stripeKeyTrouble = _unset,
    Object? stripeConnection = _unset,
    bool? stripeSetupLeft,
    Object? tipJar = _unset,
    Set<String>? offTipLinks,
    Object? relayJar = _unset,
    Object? relaySecret = _unset,
    AppSettings? settings,
    BandSettings? band,
    bool? demo,
    bool? switching,
  }) =>
      AppState(
        accountId: accountId ?? this.accountId,
        accounts: accounts ?? this.accounts,
        artist: artist ?? this.artist,
        apiKey: apiKey == _unset ? this.apiKey : apiKey as String?,
        stripeKeyTrouble: stripeKeyTrouble == _unset
            ? this.stripeKeyTrouble
            : stripeKeyTrouble as StripeKeyTrouble?,
        stripeConnection: stripeConnection == _unset
            ? this.stripeConnection
            : stripeConnection as StripeConnection?,
        stripeSetupLeft: stripeSetupLeft ?? this.stripeSetupLeft,
        tipJar: tipJar == _unset ? this.tipJar : tipJar as TipJar?,
        offTipLinks: offTipLinks ?? this.offTipLinks,
        relayJar:
            relayJar == _unset ? this.relayJar : relayJar as RelayJar?,
        relaySecret: relaySecret == _unset
            ? this.relaySecret
            : relaySecret as String?,
        settings: settings ?? this.settings,
        band: band ?? this.band,
        demo: demo ?? this.demo,
        switching: switching ?? this.switching,
      );
}

/// Why an add/switch/remove was refused. A refusal must always be able to say
/// why: a button that silently does nothing is indistinguishable from a broken
/// one, and that is exactly how a stale session used to read.
enum AccountActionBlock {
  /// A band switch is loading its keychain secrets right now.
  switching,

  /// A session is running on THIS device.
  localSession,

  /// The account is live on another device (a fresh leader lease says so).
  remoteSession,
}

/// Who gets to answer the active profile's open band question — the rule
/// that decides whether a boot lands in the shell or on the picker.
enum _BandAnswer {
  /// The local profile: the stored id, else the first band. The device is
  /// the profile; its registry has always carried the one band left open.
  rememberedOrFirst,

  /// A cloud account on the artist's own device: the band this device last
  /// had open stands — asking a question the artist already answered here,
  /// on every single open, made the picker a toll booth on the way to their
  /// own gig. A memory that names nothing leaves the question to the picker,
  /// never to "the first band" (#28's guess).
  remembered,

  /// A venue tablet: nobody answers, ever. The artist standing at the bar
  /// tonight is not necessarily the artist who stood there this morning, and
  /// a shared screen that guesses is guessing in public.
  ask,
}

class AppStateNotifier extends Notifier<AppState> {
  /// A profile flip landed while a session was live and its reload was held
  /// (see [_reloadForProfile]) — the session-end listener in [build] runs it.
  bool _reloadHeld = false;

  /// The next profile reload is the tail of an account EXIT — a sign-out or an
  /// account delete — that fell back to a DIFFERENT account the artist did not
  /// choose. That reload must NOT auto-open the fallback account's lone profile
  /// ([_pickActive] would): the artist tapped "sign out" and is owed the
  /// chooser, where the accounts are listed and "On this device" is visible,
  /// not a silent drop onto some other profile's home. Set by the exit paths
  /// ([holdPickerAfterAccountExit]) before they flip the active account; the
  /// reload the flip schedules holds its band question open ('' → the picker,
  /// [ProfilePickScreen] asRoot). One-shot — a cold boot still opens directly.
  bool _pickerAfterExit = false;

  /// See [_pickerAfterExit]. The sign-out / delete-account flows call this
  /// BEFORE changing the active account, so the reload that change triggers
  /// lands on the chooser instead of auto-entering the fallback's profile.
  void holdPickerAfterAccountExit() => _pickerAfterExit = true;

  /// The profile the next reload lands on, see [landOn].
  String? _landOn;

  /// "Save your profile" is about to open the account on [bandId]. The account
  /// may not have delivered its profiles yet, and what is on the screen stays
  /// there until it has: nobody gets to see an empty app. What was typed for the
  /// profile stays, too. The answer comes when the account is open.
  Future<void> landOn(String bandId) {
    _landOn = bandId;
    return (_landed ??= Completer<void>()).future;
  }

  Completer<void>? _landed;

  Future<void> _untilListed(AccountDataRepository repo, String bandId) async {
    bool listed() => repo.listBands().any((b) => b.id == bandId);
    if (listed()) return;
    final heard = Completer<void>();
    final sub = ref.listen(repoRevisionProvider, (_, _) {
      if (listed() && !heard.isCompleted) heard.complete();
    });
    await heard.future
        .timeout(const Duration(seconds: 15), onTimeout: () {});
    sub.close();
  }

  @override
  AppState build() {
    // Profile switches (directory) and remote snapshots (cloud revision)
    // arrive as listens, not watches: a watch would rebuild the notifier
    // and wipe in-flight switching state.
    ref.listen(
        accountsDirectoryProvider.select((d) => d.activeAccountId),
        (previous, next) {
      if (previous != null && previous != next) {
        // A microtask, not a straight call: the repository provider is a
        // DEPENDENT of the directory, and reading it from inside this
        // notification still hands back the old profile's repository — which
        // is how a switch used to leave the whole app rendering the account
        // it had just left, until a reload.
        unawaited(Future.microtask(_reloadForProfile));
      }
    });
    ref.listen(repoRevisionProvider, (previous, next) => _onRemoteChange());
    // A guest who adds a sign-in is another kind of artist from then on.
    ref.listen(artistKindProvider,
        (previous, next) => state = state.copyWith(artist: next));
    final repo = ref.read(accountDataRepositoryProvider);
    // Nothing is created here, ever: an account with no bands has no bands,
    // and RootGate routes that state to the artist's own create-a-profile
    // step (see [ProfileRender]). The old seeding conjured a band on every
    // warm, empty read — and synced it, which undid a deletion made on
    // another device.
    final isLocal = ref.read(accountsDirectoryProvider).active.isLocal;
    final accounts = _bandsOf(repo);
    final stored = repo.readActiveBandId();
    final accountId = _pickActive(accounts, stored, answer: _bandAnswer);
    // An auto-land IS the profile opening — remembered like a pick would
    // be, so the memory always names the band that was last actually open.
    if (accountId.isNotEmpty && accountId != stored) {
      unawaited(repo.saveActiveBandId(accountId));
    }
    // Booting straight into a cloud profile: main() read the keychain for
    // the LOCAL registry's band, not this one — fetch the right secrets as
    // soon as the first frame is out.
    if (accountId.isNotEmpty && !isLocal) {
      unawaited(_refreshSecrets(accountId));
    }
    // The return from a web sign-in, and a device that was signed in as a demo
    // by an older version. A microtask: no other provider may change in here.
    if (!isLocal && ref.read(deviceKindProvider) == DeviceKind.demo) {
      unawaited(Future.microtask(_endDemo));
    }
    // What main() read belongs to the band that was open at the start. A device
    // that was wiped since has no band, and must not get the wiped key back.
    final wiped = isLocal && accountId.isEmpty;
    return _stateOf(
      repo,
      accountId,
      accounts: accounts,
      apiKey: wiped ? null : ref.read(initialApiKeyProvider),
      relaySecret: wiped ? null : ref.read(initialRelaySecretProvider),
      settings: _withOwnRail(repo.readSettings()),
    );
  }

  AppState _stateOf(
    AccountDataRepository repo,
    String accountId, {
    required List<BandAccount> accounts,
    required String? apiKey,
    required String? relaySecret,
    required AppSettings settings,
  }) {
    final artist = ref.read(artistKindProvider);
    final tipJar = repo.readTipJar(accountId);
    return AppState(
      accountId: accountId,
      accounts: accounts,
      artist: artist,
      apiKey: apiKey,
      stripeKeyTrouble: _unfit(accountId, artist, apiKey, tipJar),
      stripeConnection: repo.readStripeConnection(accountId),
      stripeSetupLeft: ref
          .read(localStoreProvider)
          .readStripeDeviceState(accountId)
          .setupLeft,
      tipJar: tipJar,
      offTipLinks: ref.read(localStoreProvider).readOffTipLinks(),
      relayJar: repo.readRelayJar(accountId),
      relaySecret: relaySecret,
      settings: settings,
      band: repo.readBandSettings(accountId),
    );
  }

  /// Whether the key and the band's tip link are known not to belong together:
  /// by their mode, or from what Stripe answered this device before.
  StripeKeyTrouble? _unfit(
      String bandId, ArtistKind artist, String? key, TipJar? jar) {
    if (artist == ArtistKind.noAccount || key == null || jar == null) {
      return null;
    }
    final seen = ref.read(localStoreProvider).readStripeDeviceState(bandId);
    return stripeKeyIsLive(key) != jar.livemode ||
            seen.unfitFor == jar.paymentLinkId
        ? StripeKeyTrouble.unfit
        : null;
  }

  /// Trouble after a change of the key or the tip link. That Stripe refused a
  /// key is remembered only as long as it is this key, and never on disk.
  StripeKeyTrouble? _troubleNow(String? key, TipJar? jar) =>
      _unfit(state.accountId, state.artist, key, jar) ??
      (key != null &&
              key == state.apiKey &&
              state.stripeKeyTrouble == StripeKeyTrouble.dead
          ? StripeKeyTrouble.dead
          : null);

  /// Moves whenever this device gave the open band other keys. A read of the
  /// keychain that began before is then out of date ([_refreshSecrets]).
  int _stripeRefreshes = 0;

  /// Reads everything about the open band's Stripe connection again, after
  /// something about it changed on this device.
  Future<void> refreshStripe({bool keyWorks = false}) async {
    final accountId = state.accountId;
    final repo = ref.read(accountDataRepositoryProvider);
    String? key;
    try {
      key = await repo.readApiKey(accountId);
    } catch (_) {
      return; // Locked keychain: the state stands.
    }
    if (state.accountId != accountId) return;
    final jar = repo.readTipJar(accountId);
    final connection = repo.readStripeConnection(accountId);
    final trouble = _troubleNow(key, jar);
    _stripeRefreshes++;
    state = state.copyWith(
      apiKey: key,
      stripeKeyTrouble:
          keyWorks && trouble == StripeKeyTrouble.dead ? null : trouble,
      stripeConnection: connection,
      tipJar: jar,
      band: state.demo ? null : repo.readBandSettings(accountId),
    );
  }

  /// A disconnect stopped half-way, or came to its end.
  void refreshOffTipLinks() {
    final off = ref.read(localStoreProvider).readOffTipLinks();
    if (!setEquals(off, state.offTipLinks)) {
      state = state.copyWith(offTipLinks: off);
    }
  }

  /// Stripe refused [key]. An answer that comes after the band got another key,
  /// or about another band, says nothing about the one in use.
  void stripeKeyRefused(StripeKeyInUse? key) {
    if (key == null || key != state.keyInUse) return;
    state = state.copyWith(stripeKeyTrouble: StripeKeyTrouble.dead);
  }

  /// Stripe accepted the band's key, so an earlier refusal was a passing one.
  void stripeKeyAccepted() {
    if (state.stripeKeyTrouble != StripeKeyTrouble.dead) return;
    state = state.copyWith(stripeKeyTrouble: null);
  }

  /// The artist removes the key of band [accountId] of [repo] from this device.
  /// Nothing else changes.
  Future<void> removeStripeKey(
      AccountDataRepository repo, String accountId) async {
    await repo.deleteApiKey(accountId);
    if (state.accountId == accountId) await refreshStripe();
  }

  /// The profiles [repo] can vouch for right now. A cold cloud mirror is
  /// SILENT, not empty — every caller sees no profiles and creates none,
  /// and [_onRemoteChange] adopts the real ones when the snapshot lands.
  static List<BandAccount> _bandsOf(AccountDataRepository repo) =>
      repo.isWarm ? repo.listBands() : const [];

  /// The band to open on — or NOTHING to open on, which is a real answer:
  /// empty means "nobody has said which band, and the app will not decide".
  ///
  /// One profile is not a choice, so it opens — except where nothing may
  /// open unasked at all. Several profiles are answered by what this DEVICE
  /// is ([_BandAnswer]): a venue tablet holds the question open every time,
  /// a cloud account on the artist's own device answers with this device's
  /// memory ([storedId], the band last open HERE), and the local profile
  /// keeps its oldest rule — the stored id, else the first band, because the
  /// device IS that profile and its registry has always carried the one band
  /// the artist left open. A cloud memory that names nothing (never picked,
  /// deleted elsewhere) does NOT fall through to "the first band": that
  /// guess opened the wrong QR, the wrong goal, and took tips into another
  /// band's history (#28) — the picker asks instead.
  ///
  /// Empty is also what a cold mirror honestly has, and what an account with
  /// no profile yet has — neither is repaired with an invented band.
  static String _pickActive(
    List<BandAccount> accounts,
    String? storedId, {
    required _BandAnswer answer,
  }) {
    if (answer == _BandAnswer.ask) return '';
    if (accounts.isEmpty) return '';
    if (accounts.length == 1) return accounts.first.id;
    if (accounts.any((a) => a.id == storedId)) return storedId!;
    return answer == _BandAnswer.rememberedOrFirst ? accounts.first.id : '';
  }

  /// Who answers the active profile's band question on this device — see
  /// [_BandAnswer]. The kind outranks the profile: a venue tablet asks
  /// whoever's account is on it.
  _BandAnswer get _bandAnswer {
    if (ref.read(deviceKindProvider) == DeviceKind.venue) {
      return _BandAnswer.ask;
    }
    return ref.read(accountsDirectoryProvider).active.isLocal
        ? _BandAnswer.rememberedOrFirst
        : _BandAnswer.remembered;
  }

  /// An account is open on a device that still plays the demo.
  bool get _demoInAccount =>
      !ref.read(accountsDirectoryProvider).active.isLocal &&
      (state.demo || ref.read(deviceKindProvider) == DeviceKind.demo);

  /// The demo is over because an account is open, whichever way in it took. A
  /// demo set that is running ends first, so that it writes nothing after its
  /// data is wiped. The caller drops [AppState.demo] after this, never before
  /// (see [DeviceKindNotifier.clearDemo]).
  Future<void> _endDemo() async {
    if (state.demo && ref.read(liveSessionProvider) != null) {
      try {
        await ref.read(liveSessionProvider.notifier).stop();
      } catch (e) {
        debugPrint('demo set: stop failed: $e');
      }
    }
    await ref.read(deviceKindProvider.notifier).clearDemo();
  }

  /// Reloads everything for the (already switched) active profile — the
  /// directory listener calls this after a sign-in or a profile switch.
  Future<void> _reloadForProfile() async {
    if (_demoInAccount) {
      // No new demo set may start while the demo ends.
      state = state.copyWith(switching: state.switching || state.demo);
      await _endDemo();
    }
    if (ref.read(liveSessionProvider) != null) {
      // Never yank a live set. But the flip is real and the directory
      // listener will not fire for it again — hold the reload, and the
      // session-end listener in build() runs it once the set is over.
      _reloadHeld = true;
      return;
    }
    _reloadHeld = false;
    state = state.copyWith(switching: true);
    final repo = ref.read(accountDataRepositoryProvider);
    final overtaken = _overtaken();
    if (_landOn case final bandId?) {
      await _untilListed(repo, bandId);
      if (bandId != state.accountId) {
        ref.read(onboardingDraftProvider.notifier).clear();
      }
      _landOn = null;
    } else {
      ref.read(onboardingDraftProvider.notifier).clear();
    }
    final answer = _bandAnswer;
    var accounts = _bandsOf(repo);
    // A profile with no bands has no bands — a fresh cloud account, or one
    // whose last profile was removed. Nothing is minted for it: RootGate
    // sends that state to the create-a-profile step. Several bands and no
    // stored answer is the OTHER open question — the picker asks it.
    var accountId =
        _pickActive(accounts, repo.readActiveBandId(), answer: answer);
    if (_pickerAfterExit) {
      // This reload is the tail of a sign-out / account delete that fell back
      // to an account the artist did not choose. Hold the band question open so
      // RootGate shows the chooser (accounts listed, "On this device" present),
      // never a silent drop onto the fallback account's lone profile. Consumed
      // here, so the next ordinary reload/boot resolves normally.
      _pickerAfterExit = false;
      accountId = '';
    }
    String? apiKey;
    String? relaySecret;
    if (accountId.isNotEmpty) {
      try {
        apiKey = await repo.readApiKey(accountId);
        relaySecret = await repo.readRelaySecret(accountId);
      } catch (_) {
        // Locked keychain — the profile opens signed-out this once.
      }
      if (overtaken()) return;
      // The keychain awaits are wide enough for the first cloud snapshot to
      // land: commit the band list as it is NOW, never the one read before.
      final fresh = _bandsOf(repo);
      if (fresh.isNotEmpty) {
        accounts = fresh;
        final landed = _pickActive(accounts, accountId, answer: answer);
        if (landed != accountId) {
          // Different band than the secrets above belong to — nobody must
          // ever see band A's key on band B; _refreshSecrets fetches B's.
          // Or no band at all: the snapshot brought several, the question is
          // the artist's, and a screen with no band holds no secrets either.
          accountId = landed;
          apiKey = null;
          relaySecret = null;
          if (landed.isNotEmpty) unawaited(_refreshSecrets(landed));
        }
      }
    }
    // The landing is the memory too — a reload that opened a band by any
    // rule above must leave "the last open profile" naming exactly it.
    if (accountId.isNotEmpty && accountId != repo.readActiveBandId()) {
      await repo.saveActiveBandId(accountId);
      if (overtaken()) return;
    }
    _stripeRefreshes++;
    state = _stateOf(
      repo,
      accountId,
      accounts: accounts,
      apiKey: apiKey,
      relaySecret: relaySecret,
      settings: _withOwnRail(repo.readSettings()),
    );
    _landed?.complete();
    _landed = null;
    // The history/stored-session notifiers watch the band id and the cloud
    // revision themselves — pushing refreshes at them from here would make
    // them depend on this notifier that already depends on them.
  }

  /// Reads the profiles on this phone again, after one of them has moved into an
  /// account that is not open.
  Future<void> profilesMoved() => _reloadForProfile();

  /// The session just ended on this device: run the reload a live set held
  /// back (see [_reloadForProfile]), if any. Called by the session
  /// controller from stop() and _onRemoteEnded — the same push it already
  /// gives the stored-session and recent-tips providers, and for the same
  /// reason: listening to the session from here would be a circular
  /// dependency (the controller reads this notifier). The directory
  /// listener fires exactly ONCE per flip, so without this a flip that
  /// landed mid-session left the skipped reload skipped forever, and the
  /// app rendered the departed account until a restart.
  ///
  /// Without a held reload it takes over what stayed as it was during the set:
  /// the settings, and the bands of the account.
  void onSessionEnded() {
    // A microtask: the controller's stop() is still mid-flight here.
    unawaited(
        Future.microtask(_reloadHeld ? _reloadForProfile : _afterSet));
  }

  void _afterSet() {
    if (!ref.mounted || ref.read(liveSessionProvider) != null) return;
    _refreshSettings();
    // The demo has its own band. On the way out of an account the reload to
    // come decides which one opens.
    if (state.demo ||
        _pickerAfterExit ||
        ref.read(accountDataRepositoryProvider) is! FirestoreRepository) {
      return;
    }
    _onRemoteChange();
  }

  void _refreshSettings() {
    final repo = ref.read(accountDataRepositoryProvider);
    final settings =
        repo is FirestoreRepository ? repo.accountSettings : null;
    if (settings != null) {
      state = state.copyWith(settings: _withOwnRail(settings));
    }
  }

  /// During a set the look of the stage follows the other devices.
  void _followLook() {
    final live = ref.read(liveSessionProvider.notifier);
    final repo = ref.read(accountDataRepositoryProvider);
    // After a change of account mid-set, [repo] is not the set's any more.
    if (!live.runsOn(repo)) return;
    final settings = (repo as FirestoreRepository).accountSettings;
    if (settings == null) return;
    final before = state.settings.stage;
    final stage = before.withLookOf(settings.stage);
    if (stage == before) return;
    state = state.copyWith(settings: state.settings.copyWith(stage: stage));
    // The device that picked the vessel may not be in the set, and then nobody
    // else sends its size. Only a new vessel is answered, never a size that
    // came from another device: two devices would answer each other for ever.
    if (!stage.hasVesselOf(before)) {
      live.followVessel();
    }
  }

  /// During a set the song requests follow, too: they decide about the
  /// "Requests" tab, and the set takes requests on all its devices or on none.
  /// They change nothing on the stage. The other settings of the band wait.
  void _followRequests() {
    final repo = ref.read(accountDataRepositoryProvider);
    if (!ref.read(liveSessionProvider.notifier).runsOn(repo) ||
        !hasBand(repo, state.accountId)) {
      return;
    }
    final requests = repo.readBandSettings(state.accountId).songRequests;
    if (requests == state.band.songRequests) return;
    state = state.copyWith(band: state.band.copyWith(songRequests: requests));
  }

  /// During a set the tip page follows, too, when another device has replaced
  /// it: the old one is gone, and with it the QR code on the stage.
  Future<void> _followPage() async {
    final live = ref.read(liveSessionProvider.notifier);
    final repo = ref.read(accountDataRepositoryProvider);
    final accountId = state.accountId;
    final page = repo.readRelayJar(accountId);
    bool replaced() =>
        live.runsOn(repo) &&
        state.accountId == accountId &&
        page != null &&
        state.relayJar != null &&
        page.jarId != state.relayJar!.jarId &&
        page.jarId == repo.readRelayJar(accountId)?.jarId;
    if (!replaced()) return;
    String? secret;
    try {
      secret = await repo.readRelaySecret(accountId);
    } catch (_) {
      // Locked keychain. The page knows its account without it.
    }
    if (!ref.mounted || !replaced()) return;
    state = state.copyWith(
        relayJar: page, relaySecret: secret ?? state.relaySecret);
    live.followPage();
  }

  /// A cloud snapshot moved a mirror: fold the fresh reads into state.
  void _onRemoteChange() {
    // [_untilListed] is waiting for this, and the reload reads everything.
    if (_landOn != null) return;
    // Mid-set the session owns the stage; the archives refresh on their own.
    if (ref.read(liveSessionProvider) != null) {
      _followLook();
      _followRequests();
      unawaited(_followPage());
      return;
    }
    final repo = ref.read(accountDataRepositoryProvider);
    if (!repo.isWarm) return; // silence — it says nothing about the bands
    final accounts = repo.listBands();
    final accountId = state.accountId;
    if (!accounts.any((a) => a.id == accountId)) {
      // The bands we were waiting for arrived (cold boot), the active one was
      // deleted on another device, or the account has none at all — reload
      // and land on whatever is really there, which may be nothing. Minting a
      // band here was the resurrection bug: the deletion the artist made on
      // their phone came straight back from the tablet's mirror.
      unawaited(_reloadForProfile());
      return;
    }
    final tipJar = repo.readTipJar(accountId);
    final connection = repo.readStripeConnection(accountId);
    state = state.copyWith(
      accounts: accounts,
      stripeKeyTrouble: _troubleNow(state.apiKey, tipJar),
      stripeConnection: connection,
      tipJar: tipJar,
      relayJar: repo.readRelayJar(accountId),
      band: repo.readBandSettings(accountId),
      settings: _withOwnRail(repo.readSettings()),
    );
    // A key synced from another device shows up without a re-entry.
    unawaited(_refreshSecrets(accountId));
  }

  /// An account was deleted, and the open band of the profile without an account
  /// let go of the link or the page that was the account's. Home shows that now,
  /// or once the set is over.
  void onLetGoOfAccount() {
    if (!ref.mounted || state.demo) return;
    final repo = ref.read(accountDataRepositoryProvider);
    final id = state.accountId;
    if (repo is FirestoreRepository ||
        !repo.listBands().any((band) => band.id == id) ||
        repo.readTipJar(id)?.paymentLinkId == state.tipJar?.paymentLinkId &&
            repo.readRelayJar(id)?.jarId == state.relayJar?.jarId) {
      return;
    }
    ref.read(liveSessionProvider) == null
        ? _onRemoteChange()
        : _reloadHeld = true;
  }

  /// A move took profiles off this device, maybe while they are listed here. The
  /// open one closes then: what is done to it would be lost. Returns whether it
  /// was the open one.
  bool onProfilesMoved() {
    if (!ref.mounted) return false;
    final repo = ref.read(accountDataRepositoryProvider);
    if (repo is FirestoreRepository) return false;
    final accounts = repo.listBands();
    if (state.accountId.isNotEmpty &&
        !accounts.any((band) => band.id == state.accountId)) {
      unawaited(_reloadForProfile());
      return true;
    }
    state = state.copyWith(accounts: accounts);
    return false;
  }

  Future<void> _refreshSecrets(String accountId) async {
    final repo = ref.read(accountDataRepositoryProvider);
    final before = _stripeRefreshes;
    try {
      final apiKey = await repo.readApiKey(accountId);
      final relaySecret = await repo.readRelaySecret(accountId);
      if (state.accountId != accountId) return;
      // The keys changed meanwhile: this answer is older.
      if (_stripeRefreshes != before) return _refreshSecrets(accountId);
      if (apiKey != state.apiKey || relaySecret != state.relaySecret) {
        state = state.copyWith(
          apiKey: apiKey,
          stripeKeyTrouble: _troubleNow(apiKey, state.tipJar),
          relaySecret: relaySecret,
        );
      }
    } catch (_) {
      // Locked keychain — the next remote change retries.
    }
  }

  AccountsRegistry get _registry =>
      AccountsRegistry(accounts: state.accounts, activeId: state.accountId);

  /// Whether [repo] still has band [accountId]: neither the band was deleted
  /// nor its account, nor has the account left this device. Writing to it
  /// otherwise would bring the band back.
  ///
  /// What is saved after a wait for Stripe or the server names its band with
  /// these two, taken before the wait: by then the artist can have another one
  /// open.
  bool hasBand(AccountDataRepository repo, String accountId) =>
      ref.mounted &&
      (repo is! FirestoreRepository ||
          ref.read(accountsDirectoryProvider).contains(repo.uid) &&
              !ref.read(goneAccountsProvider).contains(repo.uid)) &&
      repo.listBands().any((band) => band.id == accountId);

  /// Whether band [accountId] of [repo] is known to be deleted, alone or with
  /// its account, so that nobody uses its links any more. A sign-out, running or
  /// over, is no such thing: then [hasBand] may say no while the band stands.
  bool bandDeleted(AccountDataRepository repo, String accountId) {
    if (!ref.mounted) return false;
    if (repo is FirestoreRepository) {
      if (ref.read(goneAccountsProvider).contains(repo.uid)) return true;
      if (!ref.read(accountsDirectoryProvider).contains(repo.uid)) return false;
    }
    return !repo.listBands().any((band) => band.id == accountId);
  }

  /// Saves the key of a band without an account. The key of an account's band
  /// goes through [StripeKeyController.connect], which also tells the server
  /// where Stripe reports to.
  Future<void> connect(
      AccountDataRepository repo, String accountId, String apiKey) async {
    final trimmed = apiKey.trim();
    if (!hasBand(repo, accountId)) {
      // Its account was deleted a moment ago. Nobody would find the key again.
      throw const StripeNetworkException('Could not reach live.tips.');
    }
    await repo.writeApiKey(accountId, trimmed);
    if (!hasBand(repo, accountId)) return repo.deleteApiKey(accountId);
    _withoutLink = (bandId: accountId, key: trimmed);
    await _noteSetupLeft(accountId, false);
    await repo.purgeSimulatedData(accountId);
    if (state.accountId != accountId) return; // switched bands mid-await
    state = state.copyWith(
        apiKey: trimmed,
        stripeKeyTrouble: null,
        stripeSetupLeft: false,
        demo: false);
  }

  /// The key [connect] saved since the app started, until its band gets a tip
  /// link.
  ({String bandId, String key})? _withoutLink;

  /// Whether the open band's key is known to come from the setup that still has
  /// to make its tip link. Any other key may be old, and the only copy.
  bool get stripeKeyIsNew =>
      _withoutLink != null &&
      _withoutLink == (bandId: state.accountId, key: state.apiKey);

  /// The artist leaves the setup of the open band's tip link, or goes back to
  /// it. The key stays.
  Future<void> leaveStripeSetup({bool left = true}) {
    state = state.copyWith(stripeSetupLeft: left);
    return _noteSetupLeft(state.accountId, left);
  }

  Future<void> _noteSetupLeft(String bandId, bool left) {
    final local = ref.read(localStoreProvider);
    return local.saveStripeDeviceState(bandId,
        local.readStripeDeviceState(bandId).copyWith(setupLeft: left));
  }

  /// A newly connected account must not inherit demo/test tips from earlier
  /// play — otherwise its history shows tips that never happened.
  Future<void> purgeSimulatedData(String accountId) =>
      ref.read(accountDataRepositoryProvider).purgeSimulatedData(accountId);

  /// Demo play begins. The band settings come from demo's OWN namespace
  /// ([AppState.storageId]) — the goal and stage look a previous demo left,
  /// never the artist's band's (#52).
  void enterDemo() {
    final repo = ref.read(_demoRepositoryProvider);
    state = state.copyWith(
      demo: true,
      band: repo.readBandSettings(LocalStore.kDemoAccountId),
    );
  }

  /// Demo play ends. The band settings go back to the real band's — or to the
  /// defaults when there is no band, which is the honest answer for a device
  /// that has none. The demo's own data is wiped by [DeviceKindNotifier
  /// .clearDemo], which the exit path awaits BEFORE dropping this flag (#45).
  void exitDemo() {
    final repo = ref.read(accountDataRepositoryProvider);
    state = state.copyWith(
      demo: false,
      band: repo.readBandSettings(state.accountId),
    );
  }

  /// False, with nothing saved, when the band is gone ([hasBand]): the link of
  /// [jar] is then nobody's, and the caller has to switch it off.
  ///
  /// The app has the change at once. This waits for the database, which offline
  /// may take for ever.
  Future<bool> setTipJar(
      AccountDataRepository repo, String accountId, TipJar jar,
      {bool takesItsName = true}) async {
    if (!hasBand(repo, accountId)) return false;
    noteSongCurrency(repo, accountId);
    final saved = repo.saveTipJar(accountId, jar);
    if (_withoutLink?.bandId == accountId) _withoutLink = null;
    if (state.accountId == accountId) state = state.copyWith(tipJar: jar);
    // A jar names the band — adopt its display name as the registry name so
    // the switcher never shows "Unnamed band" for a configured one.
    await Future.wait([
      saved,
      if (takesItsName) _renameInRegistry(repo, accountId, jar.displayName),
    ]);
    return hasBand(repo, accountId);
  }

  /// Adopts a freshly created relay jar: the secret goes to the keychain,
  /// the jar itself to local prefs. Like [connect], a real account must not
  /// inherit demo/test tips from earlier play. False, with nothing saved, when
  /// the band is gone ([hasBand]).
  ///
  /// It does not wait for a database that does not answer: other changes of the
  /// band wait for this one ([StripeKeyController.changeTipPage]).
  Future<bool> setRelayJar(AccountDataRepository repo, String accountId,
          RelayJar jar, String secret) async =>
      await giveRelayJar(repo, accountId, jar, secret) != null;

  /// [setRelayJar], for a caller that has to know what became of it: `confirmed`
  /// is the database's answer, whenever it comes. Null when the band is gone.
  Future<({Future<void> confirmed})?> giveRelayJar(AccountDataRepository repo,
      String accountId, RelayJar jar, String secret) async {
    if (!hasBand(repo, accountId)) return null;
    final secretSaved = repo.writeRelaySecret(accountId, secret);
    await answeredSoon(secretSaved);
    noteSongCurrency(repo, accountId);
    final jarSaved = repo.saveRelayJar(accountId, jar);
    await answeredSoon(jarSaved);
    await answeredSoon(repo.purgeSimulatedData(accountId));
    if (repo.listBands().any((b) => b.id == accountId && b.name.isEmpty)) {
      await answeredSoon(_renameInRegistry(repo, accountId, jar.artistName));
    }
    if (state.accountId == accountId) {
      state = state.copyWith(relayJar: jar, relaySecret: secret, demo: false);
      ref.read(liveSessionProvider.notifier).followPage();
    }
    return (confirmed: Future.wait([secretSaved, jarSaved])..ignore());
  }

  /// The band has [jar] again, after the database refused the one that was to
  /// replace it. When it refuses this, too, it has [jar] still.
  Future<void> putRelayJarBack(AccountDataRepository repo, String accountId,
      RelayJar jar, String secret) async {
    for (final write in [
      () => repo.writeRelaySecret(accountId, secret),
      () => repo.saveRelayJar(accountId, jar),
    ]) {
      try {
        await answeredSoon(write());
      } catch (_) {}
    }
    if (state.accountId == accountId) {
      state = state.copyWith(relayJar: jar, relaySecret: secret);
      ref.read(liveSessionProvider.notifier).followPage();
    }
  }

  /// Saves an edited relay jar (rename etc.) locally — the secret is
  /// untouched and telling the relay itself is the caller's job. A jar the
  /// band no longer has stays gone.
  Future<void> updateRelayJarLocal(
      AccountDataRepository repo, String accountId, RelayJar jar) async {
    if (!hasBand(repo, accountId) ||
        repo.readRelayJar(accountId)?.jarId != jar.jarId) {
      return;
    }
    final saved = repo.saveRelayJar(accountId, jar);
    if (state.accountId == accountId) state = state.copyWith(relayJar: jar);
    await saved;
  }

  /// Forgets the relay jar on this device. Deleting it on the relay itself
  /// (network DELETE) is the caller's job. Like [setRelayJar], it does not wait
  /// for a database that does not answer.
  Future<void> clearRelayJar(
      AccountDataRepository repo, String accountId) async {
    if (!hasBand(repo, accountId)) return;
    keepCurrency(repo, accountId).ignore();
    await answeredSoon(repo.deleteRelaySecret(accountId));
    await answeredSoon(repo.clearRelayJar(accountId));
    await repo.clearRelayLinkReplaced(accountId);
    ref.read(_relayLinkWritesProvider.notifier).bump();
    if (state.accountId != accountId) return;
    state = state.copyWith(relayJar: null, relaySecret: null);
  }

  /// Band [accountId] of [repo] gets [jar], made by the keep-alive, in place of
  /// [gone], which is not there any more or refuses the band's secret. Records
  /// the old tip URL so the artist is told to reprint, and updates live state
  /// when it's the active band's jar.
  ///
  /// False, with nothing saved, when the band has another page by now or is
  /// gone itself: [jar] is then nobody's.
  Future<bool> adoptRelinkedJar(
    AccountDataRepository repo,
    String accountId,
    RelayJar jar,
    String secret, {
    required RelayJar gone,
    bool Function()? wanted,
  }) async {
    if (!hasBand(repo, accountId)) return false;
    if (repo is FirestoreRepository) {
      // Another device may have replaced it a moment ago, and that page is on
      // the artist's posters already.
      //
      // First of all a note: when the answer is lost, the account may have the
      // new page all the same ([settleRelinkedPages]).
      final local = ref.read(localStoreProvider);
      await local.writeRelayLinkPending(accountId,
          goneTipUrl: gone.tipUrl, madeJarId: jar.jarId);
      if (!await repo.replaceGonePage(accountId,
          gone: gone.jarId, page: jar, secret: secret, wanted: wanted)) {
        await local.clearRelayLinkPending(accountId);
        return false;
      }
    } else {
      await repo.writeRelaySecret(accountId, secret);
      await repo.saveRelayJar(accountId, jar);
    }
    await repo.writeRelayLinkReplaced(accountId, gone.tipUrl);
    if (!ref.mounted) return true;
    await ref.read(localStoreProvider).clearRelayLinkPending(accountId);
    ref.read(_relayLinkWritesProvider.notifier).bump();
    if (state.accountId == accountId) {
      state = state.copyWith(relayJar: jar, relaySecret: secret);
      ref.read(liveSessionProvider.notifier).followPage();
    }
    return true;
  }

  /// The bands of [repo] whose new page the account took without this device
  /// hearing of it ([adoptRelinkedJar]): the artist is told now.
  Future<void> settleRelinkedPages(AccountDataRepository repo) async {
    final local = ref.read(localStoreProvider);
    for (final band in repo.listBands()) {
      final pending = local.readRelayLinkPending(band.id);
      if (pending == null ||
          repo.readRelayJar(band.id)?.jarId != pending.madeJarId) {
        continue;
      }
      await repo.writeRelayLinkReplaced(band.id, pending.goneTipUrl);
      await local.clearRelayLinkPending(band.id);
      if (!ref.mounted) return;
      ref.read(_relayLinkWritesProvider.notifier).bump();
    }
  }

  /// Dismisses the notice about printed QR codes, whichever it is.
  Future<void> dismissRelayLinkNotice() async {
    final accountId = state.accountId;
    await ref
        .read(accountDataRepositoryProvider)
        .clearRelayLinkReplaced(accountId);
    final local = ref.read(localStoreProvider);
    final inAccount =
        ref.read(accountDataRepositoryProvider) is FirestoreRepository;
    if (local.readOldQr(accountId, inAccount: inAccount) != null) {
      await local.clearOldQr(accountId);
    }
    ref.read(_relayLinkWritesProvider.notifier).bump();
  }

  AppSettings _withOwnRail(AppSettings settings) => settings.copyWith(
      stage: settings.stage.copyWith(
          railWidth: ref.read(localStoreProvider).readRailWidth()));

  /// The artist dragged the QR panel to [width]. It is this device's own, so
  /// the settings that the account's devices share stay as they are.
  Future<void> setRailWidth(double width) {
    final settings = state.settings;
    final stage = settings.stage.copyWith(railWidth: width);
    state = state.copyWith(settings: settings.copyWith(stage: stage));
    return ref.read(localStoreProvider).saveRailWidth(stage.railWidth);
  }

  /// Applies [change] to the newest settings, not to the ones on the screen.
  /// During a set those can be old, and an open list keeps the ones it was
  /// opened with. The screen follows at once, before the save is confirmed.
  ///
  /// During a set the screen takes over the [change] and the newest look. What
  /// else another device changed waits for the end of the set.
  Future<void> updateSettings(AppSettings Function(AppSettings) change) async {
    final repo = ref.read(accountDataRepositoryProvider);
    final saved = repo.saveSettings(change(repo.readSettings()));
    // After a change of account mid-set the set still shows the old account's
    // settings, and [repo] is already the new one's.
    var shown = repo.readSettings();
    if (_reloadHeld) {
      shown = change(state.settings);
    } else if (ref.read(liveSessionProvider) != null) {
      final changed = change(state.settings);
      shown = changed.copyWith(stage: changed.stage.withLookOf(shown.stage));
    }
    state = state.copyWith(settings: _withOwnRail(shown));
    await saved;
  }

  /// The settings with everything other devices changed during a set. The
  /// screen takes over only the look before the set is over.
  AppSettings get newestSettings => _reloadHeld
      ? state.settings
      : ref.read(accountDataRepositoryProvider).readSettings();


  /// Persists the active band's own preferences (QR mode, goal, poster) —
  /// under [AppState.storageId], so a demo's goal and stage look are the
  /// demo's, not the band the demo happens to be standing in front of (#52).
  /// The screen follows at once: without internet no save is confirmed.
  ///
  /// Only what differs in [band] from the open band is saved: during a set
  /// another device can have changed the rest, and the open band still has it
  /// as it was. The song requests stay as they are stored, whatever [band] says
  /// of them: [saveSongRequests] changes them. Only while the account is still
  /// loading nobody knows what is stored: then all of [band] is saved, with the
  /// songs of the open band, and to save none would erase them.
  Future<void> updateBand(BandSettings band) async {
    final repo = ref.read(
        state.demo ? _demoRepositoryProvider : accountDataRepositoryProvider);
    final storageId = state.storageId;
    BandSettings priced(BandSettings next) =>
        state.demo ? next : _priced(repo, storageId, next);

    final before = state.band;
    final next =
        priced(band.copyWith(songRequests: before.songRequests));
    final loaded = repo.listBands().any((known) => known.id == storageId);
    final saved = repo.saveBandSettings(
        storageId,
        loaded
            ? priced(repo
                .readBandSettings(storageId)
                .withChange(from: before, to: band))
            : next);
    state = state.copyWith(band: next);
    await saved;
  }

  /// Saves the song requests of the band, or the demo, that is stored under
  /// [storageId] of [repo], whichever is open by now.
  Future<void> saveSongRequests(AccountDataRepository repo, String storageId,
      SongRequestSettings requests) async {
    if (state.demo && storageId == LocalStore.kDemoAccountId) {
      repo = ref.read(_demoRepositoryProvider);
    } else if (!hasBand(repo, storageId)) {
      return;
    }
    final before = repo.readBandSettings(storageId);
    final currency = before.songRequests.currency ??
        (state.storageId == storageId
            ? state.songCurrency
            : songCurrencyOf(repo, storageId));
    var band = before.copyWith(
        songRequests: requests.pausedAfter(before.songRequests, currency));
    if (storageId != LocalStore.kDemoAccountId) {
      band = _priced(repo, storageId, band);
    }
    final saved = repo.saveBandSettings(storageId, band);
    if (state.storageId == storageId) {
      state = state.copyWith(
          band: state.band.copyWith(songRequests: band.songRequests));
    }
    await saved;
  }

  /// [band], about to be saved for band [accountId] of [repo], with a note of
  /// what currency its song prices are in, when an older app left that out. The
  /// two have to be sent together: without a network they arrive late, and the
  /// band can have another currency by then.
  ///
  /// During a set the open band keeps the currency it had, while [repo] can
  /// already have another one. Prices without a note are older than that, so
  /// the currency of the open band comes first.
  BandSettings _priced(
      AccountDataRepository repo, String accountId, BandSettings band) {
    final songs = band.songRequests;
    if (songs.currency != null || !songs.enabled && songs.songs.isEmpty) {
      return band;
    }
    final open = !state.demo && state.accountId == accountId;
    final currency = (open ? state.knownSongCurrency : null) ??
        _ownCurrencyOf(repo, accountId);
    return currency == null
        ? band
        : band.copyWith(songRequests: songs.copyWith(currency: currency));
  }

  /// What fans pay for the songs of band [accountId] of [repo] in
  /// ([AppState.songCurrency]).
  static String songCurrencyOf(AccountDataRepository repo, String accountId) =>
      _ownCurrencyOf(repo, accountId) ?? 'usd';

  /// [AppState.ownCurrency] of band [accountId] of [repo], its tip page first.
  static String? _ownCurrencyOf(AccountDataRepository repo, String accountId) {
    final page = repo.readRelayJar(accountId)?.currency ??
        repo.readTipJar(accountId)?.currency;
    if (page != null) return page;
    final entry =
        repo.listBands().where((band) => band.id == accountId).firstOrNull;
    final country = entry?.country;
    return entry?.currency ??
        (country == null ? null : currencyOfCountry(country));
  }

  /// Has to run before the currency of band [accountId] of [repo] can change:
  /// from then on nobody could say what prices without a currency are in. When
  /// nobody can say it now, the requests go off.
  void noteSongCurrency(AccountDataRepository repo, String accountId) {
    final songs = repo.readBandSettings(accountId).songRequests;
    if (songs.currency != null || !songs.enabled && songs.songs.isEmpty) return;
    final currency = _ownCurrencyOf(repo, accountId);
    if (currency == null && !songs.enabled) return;
    saveSongRequests(
            repo,
            accountId,
            currency == null
                ? songs.copyWith(enabled: false)
                : songs.copyWith(currency: currency))
        .ignore();
  }

  /// The profile of band [accountId] of [repo] gets the currency of its tip link
  /// or tip page, before the last of them goes.
  Future<void> keepCurrency(
      AccountDataRepository repo, String accountId) async {
    noteSongCurrency(repo, accountId);
    final kept = repo.readTipJar(accountId)?.currency ??
        repo.readRelayJar(accountId)?.currency;
    final entry =
        repo.listBands().where((band) => band.id == accountId).firstOrNull;
    if (kept == null || entry == null || kept == entry.currency) return;
    final saved = repo.upsertBandEntry(entry.copyWith(currency: kept));
    // No entry in there while another account is open.
    state = state.copyWith(
        accounts: _registry
            .withRenamed(accountId, entry.name, currency: kept)
            .accounts);
    await saved;
  }

  /// Saves the amounts band [accountId] of [repo] suggests to fans, null for
  /// the usual ones, whichever band is open by now.
  Future<void> saveSuggestedAmounts(AccountDataRepository repo,
      String accountId, SuggestedAmounts? amounts) async {
    if (!hasBand(repo, accountId)) return;
    final saved = repo.saveBandSettings(
        accountId,
        _priced(
            repo,
            accountId,
            repo
                .readBandSettings(accountId)
                .copyWith(suggestedAmounts: amounts)));
    if (state.storageId == accountId) {
      state =
          state.copyWith(band: state.band.copyWith(suggestedAmounts: amounts));
    }
    await saved;
  }

  /// Saves what the QR code of band [accountId] of [repo] opens, whichever band
  /// is open by now.
  Future<void> saveQrMode(
      AccountDataRepository repo, String accountId, QrMode mode) async {
    if (!hasBand(repo, accountId)) return;
    final settings = repo.readBandSettings(accountId);
    final saved = settings.qrMode == mode
        ? null
        : repo.saveBandSettings(accountId, settings.copyWith(qrMode: mode));
    if (state.storageId == accountId) {
      state = state.copyWith(band: state.band.copyWith(qrMode: mode));
    }
    await saved;
  }

  /// Renames band [accountId] of [repo] everywhere local: the registry (the
  /// switcher's label) and both jars' embedded names. Pushing the new name to
  /// the relay stays the caller's job (best effort, needs the network).
  /// [country], [currency] and [thankYouMessage] go with it when the artist was
  /// asked for them, and stay as they are when null. They reach the profile
  /// only, not its jars.
  Future<void> renameBand(
      AccountDataRepository repo, String accountId, String name,
      {String? country, String? currency, String? thankYouMessage}) async {
    if (!hasBand(repo, accountId)) return;
    if (currency != null) noteSongCurrency(repo, accountId);
    final tipJar = repo.readTipJar(accountId)?.copyWith(displayName: name);
    final relayJar = repo.readRelayJar(accountId)?.copyWith(artistName: name);
    final saved = [
      _renameInRegistry(repo, accountId, name,
          country: country,
          currency: currency,
          thankYouMessage: thankYouMessage),
      if (tipJar != null) repo.saveTipJar(accountId, tipJar),
      if (relayJar != null) repo.saveRelayJar(accountId, relayJar),
    ];
    if (state.accountId == accountId) {
      state = state.copyWith(tipJar: tipJar, relayJar: relayJar);
    }
    await Future.wait(saved);
  }

  Future<void> _renameInRegistry(
      AccountDataRepository repo, String accountId, String name,
      {String? country, String? currency, String? thankYouMessage}) async {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return;
    final entry =
        repo.listBands().where((band) => band.id == accountId).firstOrNull;
    if (entry == null) return;
    final saved = repo.upsertBandEntry(entry.copyWith(
        name: trimmed,
        country: country,
        currency: currency,
        thankYouMessage: thankYouMessage));
    // No entry in there while another account is open.
    state = state.copyWith(
        accounts: _registry
            .withRenamed(accountId, trimmed,
                country: country,
                currency: currency,
                thankYouMessage: thankYouMessage)
            .accounts);
    await saved;
  }

  /// Why the account's DATA can't be reshaped right now — add/remove a
  /// profile, sign out, delete, move — or null when it can. A running
  /// session is bound to its band's key, payment link, and relay socket —
  /// the app must never show band B around band A's live numbers. And on a
  /// cloud profile a session running on ANY device blocks these too: the
  /// account is live somewhere, and mutating the profiles under it (removing
  /// the live band, deleting the account) yanks the set out from under the
  /// device that runs it.
  ///
  /// Every refusal names its reason. SWITCHING is not in this list any more:
  /// which band this device shows is this device's own business
  /// ([profileSwitchBlock]) — keying the switch on the account-wide session
  /// is how a live set on the artist's phone locked every OTHER device out
  /// of the chooser (#66).
  AccountActionBlock? get accountActionBlock {
    if (state.switching) return AccountActionBlock.switching;
    return _sessionBlock;
  }

  /// [accountActionBlock] for signing out and for a new profile. A set that was
  /// stopped on this device counts as stopped there, as for the Join banner,
  /// also while the account has not heard of it. What deletes something waits.
  AccountActionBlock? get accountActionBlockAfterStop {
    final block = accountActionBlock;
    if (block != AccountActionBlock.remoteSession) return block;
    final running = ref.read(activeSessionProvider).value?.sessionId;
    return ref.read(stoppedSetsProvider).contains(running) ? null : block;
  }

  bool get accountActionsBlocked => accountActionBlock != null;

  /// Why the active profile can't be SWAPPED right now, or null when it can.
  ///
  /// A switch is a device-local act: the stored answer (activeBandId) never
  /// leaves this device, so the only session that refuses it is THIS
  /// device's own — a running/joined set holds the band's key, coordinator
  /// and relay socket, and must be stopped (or left) before the profile
  /// under it moves. The account being live on ANOTHER device refuses
  /// nothing here: a second device must be able to pick a profile and join
  /// the set, not be locked out by it (#66).
  AccountActionBlock? get profileSwitchBlock {
    if (state.switching) return AccountActionBlock.switching;
    if (ref.read(liveSessionProvider) != null) {
      return AccountActionBlock.localSession;
    }
    return null;
  }

  /// The session half of the guard, without the mid-switch flag — the only
  /// form usable from inside an action that has already set `switching`.
  AccountActionBlock? get _sessionBlock {
    if (ref.read(liveSessionProvider) != null) {
      return AccountActionBlock.localSession;
    }
    try {
      // Not [liveBandIdProvider]: it keeps its answer until the entry of the
      // set changes, and a set that died without a stop changes nothing.
      if (liveBandId(ref.read(activeSessionProvider).value) != null) {
        return AccountActionBlock.remoteSession;
      }
    } catch (_) {
      // Unwired in tests / provider errored — the local guards stand alone.
    }
    return null;
  }

  /// Whether a band switch may proceed: only THIS device's own running
  /// session refuses one (see [profileSwitchBlock] — a switch moves nothing
  /// on any other device). Checked again after the keychain awaits, which is
  /// why it cannot read [profileSwitchBlock] itself: the switch in flight
  /// has already set `switching`.
  bool get _switchAllowed => ref.read(liveSessionProvider) == null;

  /// Asks, after a wait, whether another account opened since this call. That
  /// one has a reload of its own, which also ends `switching`: whoever waited
  /// would bring back what the artist has left.
  bool Function() _overtaken() {
    String open() => ref.read(accountsDirectoryProvider).activeAccountId;
    final before = open();
    return () => open() != before;
  }

  /// Makes [id] the active band. Returns false when refused (unknown id,
  /// mid-switch, a live session on THIS device, or another account that opened
  /// meanwhile). Exits demo mode — switching is an explicit "work with this
  /// band now".
  Future<bool> switchAccount(String id) async {
    if (state.switching) return false;
    if (id == state.accountId) {
      // "Switch to the band I'm already on" while playing with demo mode
      // means "back to the real thing".
      if (state.demo) exitDemo();
      return true;
    }
    if (!_registry.contains(id)) return false;
    if (!_switchAllowed) return false;

    final previousId = state.accountId;
    final overtaken = _overtaken();
    state = state.copyWith(switching: true);
    // A stale onboarding draft must never leak across bands — it would
    // hijack the next band's setup flow with this band's method choices, and
    // with them its step count.
    ref.read(onboardingDraftProvider.notifier).clear();

    final repo = ref.read(accountDataRepositoryProvider);
    String? apiKey;
    String? relaySecret;
    var keychainOk = true;
    try {
      apiKey = await repo.readApiKey(id);
      relaySecret = await repo.readRelaySecret(id);
    } catch (_) {
      // Locked/prompting keychain: the band opens signed-out this once,
      // exactly like a failed boot read. Its data is untouched.
      keychainOk = false;
    }

    if (overtaken()) return false;

    // The guard ran before the awaits — re-check nothing slipped in.
    if (!_switchAllowed) {
      state = state.copyWith(switching: false);
      return false;
    }

    await repo.saveActiveBandId(id);
    if (overtaken()) return false;
    _stripeRefreshes++;
    state = _stateOf(
      repo,
      id,
      accounts: state.accounts,
      apiKey: apiKey,
      relaySecret: relaySecret,
      settings: state.settings,
    );
    if (keychainOk) {
      await _maybeCollectAbandoned(previousId);
    }
    return true;
  }

  /// Writes a fresh band and makes it active. The ONE place a band
  /// entry is born, and it has exactly ONE caller: [createFirstBand], the name
  /// the artist just typed into the first step (which is now every "Add a
  /// profile" / "Create a new profile" too). An empty band list is never
  /// "repaired" by calling this.
  ///
  /// Welcome used to be the other caller — it seeded the device's first local
  /// band as onboarding began, which on an empty registry (an artist who deleted
  /// their last profile) was the deletion undone by a tap (#47). There is no
  /// "mint a band without a name" entry point left, and that is the point: a
  /// name is the ask.
  Future<BandAccount> _mintBand(
      {required String name,
      String? country,
      String? currency,
      String? thankYouMessage}) async {
    final account = BandAccount(
      id: BandAccount.newId(),
      name: name,
      createdAtMs: DateTime.now().millisecondsSinceEpoch,
      country: country,
      currency: currency,
      thankYouMessage: thankYouMessage,
    );
    final repo = ref.read(accountDataRepositoryProvider);
    await answeredSoon(repo.upsertBandEntry(account));
    await repo.saveActiveBandId(account.id);
    return account;
  }

  /// A band, created as the artist NAMES it (onboarding's details step) and at
  /// no other moment — the account's first, or another one they asked for on
  /// "Add a profile". The app used to mint the first the instant a warm account
  /// read back empty, which invented a nameless profile nobody asked for and
  /// synced it over a deletion made on another device (#26); and it used to mint
  /// the others on the tap that opened the form, which left a phantom behind on
  /// every device whenever the form was abandoned (#44); and Welcome used to
  /// seed one on "Get started" before a character was typed, which undid the
  /// deletion of the last local profile (#47). All the same rule: a name is the
  /// ask. This is now the only way a band is ever born.
  ///
  /// It leaves the onboarding draft and the step counter alone: this is the run
  /// already in progress, not a new one. Returns null when refused (a live
  /// session), or when the account was deleted at that moment. Throws when the
  /// account's database says no. Without internet it says nothing, and the band
  /// opens after a moment.
  Future<BandAccount?> createFirstBand(
      {String name = '',
      String? country,
      String? currency,
      String? thankYouMessage}) async {
    if (accountActionBlockAfterStop != null) return null;
    String active() => ref.read(accountsDirectoryProvider).activeAccountId;
    final owner = active();
    final account = await _mintBand(
        name: name,
        country: country,
        currency: currency,
        thankYouMessage: thankYouMessage);
    // The account went meanwhile, and the band with it.
    if (active() != owner) return null;
    // A whole new AppState, never copyWith: the band that was open may have had
    // a Stripe key, a jar and a relay secret, and carrying those over onto a
    // profile that owns none of them is another band's gig on this one's screen.
    state = AppState(
      accountId: account.id,
      // A snapshot can have brought the new band in already.
      accounts: [
        for (final other in state.accounts)
          if (other.id != account.id) other,
        account,
      ],
      artist: state.artist,
      settings: state.settings,
    );
    return account;
  }

  /// DELETES [id] — from the account, on every device, for good: its data,
  /// its secrets, its band entry, and (best effort) its relay jar on the
  /// server, so the public fan page dies with it. On a CLOUD profile this
  /// reaches the whole account; the local profile has nowhere else to reach.
  /// The ONLY removal a profile has (#37): a cloud account's profile set is
  /// identical on every device, so there is no such thing as taking a profile
  /// off one of them. Every surface that calls this must say *delete*, and say
  /// *account*.
  ///
  /// Then activates the first remaining band. Removing the LAST band leaves
  /// the registry honestly empty — no replacement is minted. That used to be
  /// the trap: removal always produced a fresh empty profile and the router
  /// always had somewhere to put it, so the last profile could never actually
  /// be deleted. "No profile" is a routable state now: RootGate lands it on
  /// the create-a-profile step (when the device still knows an account of any
  /// kind) or back on Welcome (when nothing at all remains). Refused during a
  /// live session, and
  /// when a cloud band's server-side wipe is unreachable (offline) — a refusal
  /// deletes nothing and returns false.
  Future<bool> removeAccount(String id) async {
    if (accountActionsBlocked) return false;
    if (!_registry.contains(id)) return false;
    final overtaken = _overtaken();
    state = state.copyWith(switching: true);
    ref.read(onboardingDraftProvider.notifier).clear();

    final repo = ref.read(accountDataRepositoryProvider);

    // What was done to the key in a profile that goes says nothing about the
    // account that has the band, too. The note must be gone before the band's
    // entry is, or the next start takes this for a finished upload and may
    // delete the account's key. First of all, because a locked keychain refuses
    // the removal here, and then nothing may be gone.
    if (repo is! FirestoreRepository &&
        ref.read(localStoreProvider).accountHasToo(id)) {
      try {
        await _forgetKeyChange(id);
      } catch (_) {
        state = state.copyWith(switching: false);
        return false;
      }
    }

    // Retire the band's connected-mode jar on the relay so the public fan page
    // dies with the band. Not when the account's copy uses it, or may use it
    // (OtherCopy). It must never block the removal: a page that cannot be
    // deleted now goes later.
    final jar = repo.readRelayJar(id);
    String? secret;
    if (id == state.accountId) {
      secret = state.relaySecret;
    } else {
      try {
        secret = await repo.readRelaySecret(id);
      } catch (_) {}
    }
    final oldPages = ref.read(oldTipPagesProvider);
    final pagesLeft =
        await oldPages.dropBand(id, jarId: jar?.jarId, secret: secret);

    // Subtree first, band entry second: the cloud repository enumerates a
    // band's session/tip/secret docs by its collections, and deleting the
    // band doc first would leave the wipe nothing to hang the query on.
    // The cloud wipe lists those docs on the SERVER and throws offline — a
    // cache-backed listing would miss docs this device never synced and
    // strand them under a deleted band. A refusal deletes nothing, so put
    // the switch flag back and report failure; the user retries online.
    // (The local profile's wipe is all-prefs and never throws.)
    try {
      await repo.wipeAccountData(id);
    } catch (_) {
      state = state.copyWith(switching: false);
      return false;
    }
    final registry = _registry.withoutAccount(id);
    await repo.removeBandEntry(id);
    await oldPages.deleteLater(id, pagesLeft);
    if (!overtaken()) await _landAfterRemoval(repo, id, registry, overtaken);
    await _dropSecrets(repo, id);
    return true;
  }

  Future<void> _forgetKeyChange(String id) {
    final secure = ref.read(secureStoreProvider);
    return secure.inTurn(id, () => secure.deleteLastKeyChange(id));
  }

  /// Lands the app on a band that survives the removal of [id]. Split out from
  /// [removeAccount] because the landing rule is worth stating once, away from
  /// the wipe that precedes it.
  Future<void> _landAfterRemoval(AccountDataRepository repo, String id,
      AccountsRegistry registry, bool Function() overtaken) async {
    // Load the successor BEFORE wiping, so the UI lands on coherent state.
    // Which successor is not this method's to invent: it answers with
    // [_pickActive], the same rule every other landing obeys — the last
    // surviving band opens, several of them ask (RootGate shows the picker),
    // and none leaves '' behind. Naming a successor here instead would only
    // be overruled by the next rebuild, which asks; and picking a profile
    // for the artist is the very thing that opened the wrong gig.
    final successorId = id == state.accountId
        ? _pickActive(registry.accounts, repo.readActiveBandId(),
            answer: _bandAnswer)
        : state.accountId;
    String? apiKey;
    String? relaySecret;
    if (successorId == state.accountId) {
      apiKey = state.apiKey;
      relaySecret = state.relaySecret;
    } else if (successorId.isNotEmpty) {
      try {
        apiKey = await repo.readApiKey(successorId);
        relaySecret = await repo.readRelaySecret(successorId);
      } catch (_) {}
      if (overtaken()) return;
    }
    if (successorId.isNotEmpty) await repo.saveActiveBandId(successorId);
    if (overtaken()) return;
    state = _stateOf(
      repo,
      successorId,
      accounts: registry.accounts,
      apiKey: apiKey,
      relaySecret: relaySecret,
      settings: state.settings,
    );
  }

  /// The tail of a removal: drops the keychain secrets that [repo] had of band
  /// [id].
  Future<void> _dropSecrets(AccountDataRepository repo, String id) async {
    final local = ref.read(localStoreProvider);
    final from = repo is FirestoreRepository ? repo.uid : kLocalAccountId;
    if (repo is FirestoreRepository) await local.letGoInAccount(from, id);
    if (local.bandsBesides(from).contains(id)) {
      try {
        await returnKey(ref, id, from: from);
      } catch (_) {
        // Locked keychain: [StripeKeyController.forgetDeletedBands] tries
        // again.
      }
      return;
    }
    try {
      await repo.wipeAccountSecrets(id);
    } catch (_) {
      // A locked keychain leaves the secrets behind — tombstone them so
      // the boot-time retry deletes them once the keychain cooperates.
      await local.addPendingSecretWipe(id);
    }
    // Nothing to push at the archives: RelayHistoryNotifier watches the band
    // id and the cloud revision, so it rebuilds itself. Invalidating it from
    // here made the removal complete with a CircularDependencyError instead —
    // it already watches THIS notifier.
  }

  /// Backs out of Stripe setup for the active band: removes the key and the
  /// connection, leaving jars, history, and other bands untouched. RootGate
  /// then falls back to the shell (relay-only band) or welcome.
  Future<void> cancelStripeSetup() async {
    final accountId = state.accountId;
    await _forgetStripe(ref.read(accountDataRepositoryProvider), accountId);
    if (state.accountId != accountId) return;
    state = state.copyWith(
        apiKey: null, stripeKeyTrouble: null, stripeConnection: null);
  }

  /// Disconnects Stripe from band [accountId] of [repo]: the connection, the
  /// tip jar and the key on this device go. Both are named by the caller, since
  /// the artist can open another band while Stripe and the server are asked.
  /// Relay methods, history, and other bands stay, and so do the keys on the
  /// artist's other devices. What is left at Stripe is the caller's job
  /// ([StripeKeyController.disconnect]). Throws, with nothing changed, when the
  /// band has another connection than [connectionId] by now.
  Future<void> disconnectStripe(
      AccountDataRepository repo, String accountId,
      {String? connectionId}) async {
    // First: the server's answer can be lost, and the link is gone then.
    keepCurrency(repo, accountId).ignore();
    await _forgetStripe(repo, accountId, connectionId: connectionId);
    await answeredSoon(repo.clearTipJar(accountId));
    if (state.accountId != accountId) return;
    state = state.copyWith(
        apiKey: null,
        stripeKeyTrouble: null,
        stripeConnection: null,
        tipJar: null);
  }

  /// Throws the app's Stripe exceptions, with nothing changed, when the server
  /// did not take the disconnect.
  Future<void> _forgetStripe(
      AccountDataRepository repo, String accountId,
      {String? connectionId}) async {
    if (repo is FirestoreRepository) {
      await repo.disconnectStripe(accountId, connectionId: connectionId);
    }
    try {
      await repo.deleteApiKey(accountId);
    } catch (_) {
      // Locked keychain: the in-memory key still goes away this session; the
      // next boot re-reads the entry and the user can disconnect again.
    }
    _stripeRefreshes++;
  }

  /// Drops a band the user walked away from without ever configuring:
  /// no name, no data, no secrets — each CONFIRMED, not just unloaded.
  /// Any doubt — an unsettled cloud mirror, a keychain error, one leftover
  /// key — keeps the band.
  Future<void> _maybeCollectAbandoned(String id) async {
    final registry = _registry;
    if (!registry.contains(id) || registry.accounts.length < 2) return;
    if (registry.accounts
        .firstWhere((a) => a.id == id)
        .name
        .trim()
        .isNotEmpty) {
      return;
    }
    final repo = ref.read(accountDataRepositoryProvider);
    // `!= false`, not `!`: a cloud repository whose history mirrors have not
    // heard from the server answers null — "nobody can say yet" — and
    // history synced from another device but never opened here must not be
    // collected as if it were nothing.
    if (repo.accountHasData(id) != false) return;
    if (repo.readStripeConnection(id) != null) return;
    try {
      if (await repo.readApiKey(id) != null) return;
      if (await repo.readRelaySecret(id) != null) return;
      if (repo is! FirestoreRepository) await _forgetKeyChange(id);
    } catch (_) {
      return;
    }
    // Prune from the registry as it is NOW — the keychain awaits above are
    // wide enough for another add/switch to have changed it, and saving a
    // stale snapshot would clobber their entries.
    final current = _registry;
    if (!current.contains(id) ||
        current.activeId == id ||
        current.accounts.length < 2) {
      return;
    }
    final pruned = current.withoutAccount(id);
    await repo.removeBandEntry(id);
    state = state.copyWith(accounts: pruned.accounts);
  }

  /// Removes the active band and every local trace of it. Kept as the
  /// last-band form of [removeAccount] for the settings screen.
  Future<void> disconnect() => removeAccount(state.accountId);
}

final appStateProvider =
    NotifierProvider<AppStateNotifier, AppState>(AppStateNotifier.new);

/// Whether this device has anything set up at all — the question that
/// decides whether the first-run pitch (WelcomeScreen) shows.
///
/// True as soon as SOME band of the active profile has a name or holds data
/// ([AccountDataRepository.accountHasData]), or a cloud account is signed in, or
/// the device knows a cloud account it could sign back into. Only a device where
/// none of that holds is genuinely on its first run; everywhere else the artist
/// has something to come back to, and must land in the shell where the switcher,
/// Settings and sign-out live — never on a marketing page with no chrome. A name is enough: the artist typed
/// it, and may have left the payment method for later. So is data without a
/// name: a band that was in use stays when its last payment method goes.
///
/// Deliberately NOT "what there is to put on screen" — that is
/// [activeProfileRenderProvider]'s question. Conflating the two is how
/// removing the last local profile used to render AppShell around a band
/// that didn't exist, just because a cloud account was in the directory.
///
/// Bands of OTHER profiles aren't consulted: their jars sit in a repository
/// this profile can't read. The directory entry stands in for them, which is
/// what "a cloud account exists on this device" means anyway.
final deviceIsSetUpProvider = Provider<bool>((ref) {
  final app = ref.watch(appStateProvider);
  if (app.connected) return true;
  if (ref.watch(authControllerProvider.select((s) => s.user != null))) {
    return true;
  }
  final directory = ref.watch(accountsDirectoryProvider);
  if (!directory.active.isLocal) return true;
  if (directory.accounts.any((a) => !a.isLocal)) return true;
  // A cloud snapshot can bring bands in after the first frame.
  ref.watch(repoRevisionProvider);
  final repo = ref.watch(accountDataRepositoryProvider);
  // "Nobody can say yet" (null) counts as data: it does not prove a new device.
  return app.accounts.any(
      (a) => a.name.trim().isNotEmpty || repo.accountHasData(a.id) != false);
});

/// What the ACTIVE profile has to put on screen — the other half of the
/// question [deviceIsSetUpProvider] used to answer alone: "this device has an
/// account somewhere" and "this profile has a band to render" are two
/// different questions, and they get two answers.
enum ProfileRender {
  /// A band is active — the shell (or jar setup) builds around it. A cloud
  /// mirror that has not spoken yet counts too: its silence is not "no
  /// bands", and the empty-state home it lands on has all the doors.
  band,

  /// The account has several profiles and nobody has said which one is
  /// tonight's. The app used to answer for the artist — the stored id, else
  /// the first band — and opened the wrong gig: wrong QR on the merch table,
  /// wrong goal on the stage, tips against another band's history. It asks.
  pick,

  /// A profile set that is warm and has nothing in it — a fresh cloud account,
  /// or the local profile after its last band was removed. Not a hole to be
  /// plugged with a fabricated band: that band was written back to the cloud
  /// and undid deletions made on other devices. The artist creates the first
  /// profile, and nothing is written until they do.
  ///
  /// The empty LOCAL profile used to answer with the account list instead, and
  /// that was a dead end: the list is the screen the artist tapped the local
  /// row ON, it re-rendered as the root under the pushed copy, and there was no
  /// door to a profile from it (#38). An empty profile set is an empty profile
  /// set, whoever owns it, and the way out of one is to make a profile.
  create,
}

final activeProfileRenderProvider = Provider<ProfileRender>((ref) {
  final app = ref.watch(appStateProvider);
  // Demo always has something to show, whatever the profile set holds: the jar
  // is TipJar.demo, the relay jar is RelayJar.demo, the feed is scripted and
  // the name on screen is the demo jar's — none of it is read off the active
  // band ([AppState.effectiveTipJar], [AppState.displayName]). Welcome's demo
  // button used to seed a nameless profile purely so this check would say
  // "band", which wrote a profile the artist never asked for onto a device that
  // had just deleted its last one (#47). Demo is not the artist's profile: it
  // renders on its own, and a device that plays with it and leaves is exactly
  // as it was.
  if (app.demo) return ProfileRender.band;
  if (app.accountId.isNotEmpty) return ProfileRender.band;
  if (app.accounts.isNotEmpty) return ProfileRender.pick;
  // The profiles have arrived and the one to open waits for its keys: neither
  // [AppState.accountId] nor [AppState.accounts] names it yet.
  if (app.switching) return ProfileRender.band;
  // No bands and no answer yet — but "no bands" only means something once the
  // mirror has spoken. A cold snapshot can bring them in after the first
  // frame, so watch the revision and keep the shell until it does. The local
  // store has never had a cold moment (LocalStoreRepository.isWarm), so the
  // local profile's emptiness is an answer the instant it is read: the removal
  // of its last band, and the create step is where that lands.
  ref.watch(repoRevisionProvider);
  return ref.watch(accountDataRepositoryProvider).isWarm
      ? ProfileRender.create
      : ProfileRender.band;
});

/// Builds the tip feed for a session — a seam so controller tests can
/// inject a scripted source instead of the demo/Stripe pollers. The Stripe
/// source constructs and OWNS its HTTP client (closed in dispose): sharing
/// [stripeRequestsProvider]'s client killed every session — any AppState
/// change rebuilt the provider and closed the client mid-poll.
typedef TipSourceFactory = TipSource Function({
  required bool demo,
  required String? apiKey,
  required TipJar? jar,
});

final tipSourceFactoryProvider = Provider<TipSourceFactory>(
  (ref) => ({required demo, required apiKey, required jar}) {
    if (demo) return DemoTipSource();
    // No Stripe key or no real payment link (relay-only installs): a live
    // session must NEVER pour fake tips, so poll a silent no-op source.
    // Relay tips arrive over their own channel, wired in a later step.
    final requests = ref.read(stripeRequestsFactoryProvider)();
    if (requests == null || jar == null || jar.isDemo) {
      requests?.close();
      return NullTipSource();
    }
    return StripeTipSource(
      requests,
      paymentLinkId: jar.paymentLinkId,
      // The band's minted song links (#64), so a payment through one lands
      // as a request tip with its song attached. Read at session start,
      // like the jar — the poller keeps snapshot semantics throughout.
      songLinks: ref.read(appStateProvider).band.songRequests.stripeLinkTargets,
      onDispose: requests.close,
    );
  },
);

/// The relay's transport identity. Anonymous sign-in happens HERE, out of
/// band from [AuthController] — a local-profile artist gets a uid to talk to
/// the relay with, and nothing else: no directory entry, no switcher row, no
/// change of active profile.
final relayAuthProvider = Provider<RelayAuth>((ref) => RelayAuth(
      ref.watch(authServiceProvider),
      // The local profile's pages are nobody's, even where an old install
      // keeps a guest signed in on the app the relay uses.
      isAccount: (uid) {
        final directory = ref.read(accountsDirectoryProvider);
        return !directory.active.isLocal && directory.contains(uid);
      },
    ));

/// The jar callables. Long-lived: it holds no socket and no connection, so
/// there is nothing to close.
final relayClientProvider = Provider<RelayClient>(
  (ref) {
    final db = ref.watch(firestoreProvider);
    return RelayClient(
      auth: ref.watch(relayAuthProvider),
      functions: ref.watch(functionsProvider),
      read: db == null
          ? null
          : (jarId) async => (await db
                  .doc('jars/$jarId')
                  .get(const GetOptions(source: Source.server))
                  .timeout(const Duration(seconds: 15)))
              .data(),
    );
  },
);

/// Builds what brings Firestore back quickly after an outage, one per set. A
/// seam: a test has no server to ask.
final firestoreRedialerFactoryProvider =
    Provider<FirestoreRedialer Function(FirebaseFirestore db)>(
        (ref) => (db) => FirestoreRedialer(db: db));

/// Builds what a tap on "Try again" uses. A seam for the same reason.
final reconnectNowFactoryProvider =
    Provider<ReconnectNow Function(FirebaseFirestore db)>(
        (ref) => (db) => ReconnectNow(db: db));

/// Builds the relay push tip feed for a session — a seam mirroring
/// [tipSourceFactoryProvider] so controller tests can hand in a fake
/// channel. Null means "this session has no relay feed": demo sessions
/// synthesize their tips, and without a jar + secret (or without Firebase)
/// there is nothing to listen to.
typedef RelayChannelFactory = TipChannel? Function({
  required bool demo,
  required RelayJar? jar,
  required String? secret,
});

final relayChannelFactoryProvider = Provider<RelayChannelFactory>(
  (ref) => ({required demo, required jar, required secret}) {
    if (demo || jar == null || secret == null) return null;
    // No Firestore, no feed — the app runs relay-less, as it does on the
    // platforms without Firebase.
    final db = ref.read(firestoreProvider);
    if (db == null) return null;
    return FirestoreTipChannel(
      db: db,
      auth: ref.read(relayAuthProvider),
      client: ref.read(relayClientProvider),
      jarId: jar.jarId,
      secret: secret,
      redialer: ref.read(firestoreRedialerFactoryProvider)(db),
      listenersEnded: ref.read(accountSessionsProvider).defaultCleared,
    );
  },
);

/// Builds the claim-on-attach for a CLOUD session — a seam mirroring
/// [relayChannelFactoryProvider] so coordinator tests can record (or omit)
/// the claim. Cloud sessions attach no tip channel at all (#71: the server
/// writes fan tips straight into the account), but the claim survives it:
/// it installs the jar's route (`bandId` rides the call, `owned` under the
/// same real-account gate as createJar) and keeps the account uid in
/// `readerUids`. Null means "nothing to claim": demo (whose jar is pretend
/// and must never reach the relay) or no jar/secret.
typedef JarClaimerFactory = JarClaimer? Function({
  required bool demo,
  required RelayJar? jar,
  required String? secret,
  required String bandId,
});

final jarClaimerFactoryProvider = Provider<JarClaimerFactory>(
  (ref) => ({required demo, required jar, required secret, required bandId}) {
    if (demo || jar == null || secret == null || bandId.isEmpty) return null;
    return JarClaimer(
      client: ref.read(relayClientProvider),
      jarId: jar.jarId,
      secret: secret,
      bandId: bandId,
    );
  },
);

/// Builds the fan-page request publisher for one session — a seam mirroring
/// [relayChannelFactoryProvider] so controller tests can hand in a recorder.
/// A null jar/secret (Stripe-only installs, demo — whose jar is pretend and
/// must never reach the relay) makes the publisher a silent no-op.
/// [serverComputesTotals] is the coordinator's
/// [SessionCoordinator.serverComputesRequestTotals]: on a routed (cloud)
/// jar the publisher speaks verdicts only (#71 Phase 3).
typedef JarRequestsPublisherFactory = JarRequestsPublisher Function(
    {required bool serverComputesTotals});

/// What is on its way to each tip page, by the id of the page.
final jarRequestsLinesProvider =
    Provider<JarRequestsLine Function(String jarId)>((ref) {
  final lines = <String, JarRequestsLine>{};
  return (jarId) => lines[jarId] ??= JarRequestsLine();
});

final jarRequestsPublisherFactoryProvider =
    Provider<JarRequestsPublisherFactory>((ref) {
  return ({required serverComputesTotals}) {
    final app = ref.read(appStateProvider);
    final client = ref.read(relayClientProvider);
    final uid = ref.read(authControllerProvider).user?.uid;
    // Only a cloud set has its totals counted by the server, and only such a
    // set can have other devices in it. Asked for only then: a device gets its
    // id when it is first needed.
    final deviceId = serverComputesTotals ? ref.read(deviceIdProvider) : null;
    final settler = serverComputesTotals ? ref.read(setSettlerProvider) : null;
    return JarRequestsPublisher(
      client: client,
      clientNow: () => ref.mounted ? ref.read(relayClientProvider) : client,
      jar: app.demo ? null : app.relayJar,
      secret: app.demo ? null : app.relaySecret,
      serverComputesTotals: serverComputesTotals,
      whereIsSet: deviceId != null && settler != null && uid != null
          ? (id) async {
              // Looked up right before the question: the set may be over and
              // the account signed out by now.
              final db = settler.databaseOf(uid);
              if (db == null) throw StateError('signed out');
              return whereSetIs(db, uid, id, deviceId: deviceId);
            }
          : null,
      onWindow: () {
        if (!app.demo && ref.mounted) {
          ref.read(setSettlerProvider).forgetPage(
              serverComputesTotals ? uid ?? '' : kLocalAccountId, app.accountId);
        }
      },
      line: ref.read(jarRequestsLinesProvider)(app.relayJar?.jarId ?? ''),
    );
  };
});

/// Where the account says the set [sessionId] stands. Throws when the server
/// does not answer: this device's copy can be older than a stop elsewhere.
///
/// In a transaction, because the set listens to the same document. A plain read
/// with `Source.server` is answered with what the listener heard last, also
/// over a connection that is dead without anybody knowing.
Future<SetInAccount> whereSetIs(
    FirebaseFirestore db, String uid, String sessionId,
    {required String deviceId}) {
  return transact(db, [db.doc('users/$uid/live/current')], (tx, docs) {
    final data = docs.single.data();
    if (data?['active'] != true) return SetInAccount.over;
    if (data?['sessionId'] != sessionId) return SetInAccount.replaced;
    return data?['leaderDeviceId'] == deviceId
        ? SetInAccount.ledHere
        : SetInAccount.ledElsewhere;
  });
}

/// Stable per-device id for multi-device session coordination (who leads,
/// whose lease it is). A provider so two "devices" in one test process can
/// disagree; the default persists once in prefs.
final deviceIdProvider =
    Provider<String>((ref) => ref.watch(localStoreProvider).deviceId());

/// Tells the tabs of a browser apart, which [deviceIdProvider] cannot. A seam: a
/// test has no browser.
final oneTabProvider = Provider<OneTab Function(String name)>((ref) => oneTab);

/// The other tabs of this browser. A seam, too.
final otherTabsProvider = Provider<OtherTabs>((ref) => otherTabs);

/// Builds the coordination/transport layer for one session — a seam
/// mirroring [tipSourceFactoryProvider] so tests can hand in a fake. The
/// default picks the cloud coordinator when the active profile is a
/// signed-in cloud account with Firestore wired, else the local one —
/// exactly today's single-device behavior.
typedef SessionCoordinatorFactory = SessionCoordinator Function(
    SessionEvents events);

final sessionCoordinatorFactoryProvider =
    Provider<SessionCoordinatorFactory>((ref) => (events) {
      final app = ref.read(appStateProvider);
      final repo = ref.read(accountDataRepositoryProvider);
      // No tip jar is fine (relay-only): the factory returns a silent
      // source. Null relay means "this session has no push feed".
      final source = ref.read(tipSourceFactoryProvider)(
          demo: app.demo, apiKey: app.apiKey, jar: app.effectiveTipJar);
      final profile = ref.read(accountsDirectoryProvider).active;
      final db = ref.read(firestoreProvider);
      final uid = ref.read(authControllerProvider).user?.uid;
      // A demo set stays on this device, also while an account is open.
      if (!app.demo && !profile.isLocal && db != null && uid == profile.id) {
        // No relay channel here, by design (#71): the SESSION KIND decides.
        // A cloud jar's fan tips are server-written into the account — the
        // tips subcollection is the one live-ingestion path — and an old
        // jar not yet routed keeps feeding pendingTips, which nothing on a
        // cloud session may drain (delivery-is-deletion is the local mode's
        // privacy promise, not this one's). The claim survives as its own
        // attach: it is what routes the jar.
        return CloudSessionCoordinator(
          db: db,
          uid: uid!,
          bandId: app.accountId,
          deviceId: ref.read(deviceIdProvider),
          repository: repo,
          source: source,
          claimer: ref.read(jarClaimerFactoryProvider)(
              demo: false,
              jar: app.relayJar,
              secret: app.relaySecret,
              bandId: app.accountId),
          pollIntervalSec: app.settings.pollIntervalSec,
          events: events,
          settler: ref.read(setSettlerProvider),
          redialer: ref.read(firestoreRedialerFactoryProvider)(db),
          openTab: ref.read(oneTabProvider),
          handOver: app.stripeMoved
              ? (tips) => StripeHookApi(ref.read(accountCallablesProvider)(uid))
                  .catchUp(app.accountId, tips)
              : null,
        );
      }
      final relay = ref.read(relayChannelFactoryProvider)(
          demo: app.demo, jar: app.effectiveRelayJar, secret: app.relaySecret);
      return LocalSessionCoordinator(
        // storageId: the snapshot and the archive this coordinator writes
        // belong to demo when the set is a demo's, and to the band otherwise.
        // A demo night written under the active band is a night that never
        // happened in the artist's own History (#52).
        accountId: app.storageId,
        repository: app.demo ? ref.read(_demoRepositoryProvider) : repo,
        source: source,
        relay: relay,
        pollIntervalSec: app.settings.pollIntervalSec,
        events: events,
      );
    });

/// The account's `users/{uid}/live/current` coordination doc, live — what
/// the Join banner and the account-action guards watch. Null in local mode
/// (no Firestore snapshots are ever requested for the local profile), when
/// signed out, or while the doc doesn't exist.
final activeSessionProvider = StreamProvider<ActiveSessionInfo?>((ref) {
  final profileId = ref
      .watch(accountsDirectoryProvider.select((d) => d.activeAccountId));
  final db = ref.watch(firestoreProvider);
  final uid = ref.watch(authControllerProvider.select((s) => s.user?.uid));
  if (profileId == kLocalAccountId || db == null || uid != profileId) {
    return Stream<ActiveSessionInfo?>.value(null);
  }
  return db
      .doc('users/$profileId/live/current')
      .snapshots()
      .map((snap) => ActiveSessionInfo.fromData(snap.data()));
});

/// What the account's copy of a band of the profile without one uses, by the id
/// of the band. The one rule for everything that switches a link off or deletes a
/// page ([OtherCopy]).
///
/// While "Save your profile" brings the band into an account that is signed in
/// here, that one does not count: whatever is done to the band here is done there
/// as well. Nor do the accounts [gone]
/// ([ProfileSaveNotifier.copyOfEarlierMove]).
final accountCopyProvider =
    Provider<OtherCopy Function(String bandId, {Set<String> gone})>(
        (ref) => (bandId, {gone = const {}}) {
          final local = ref.read(localStoreProvider);
          final into = local.readSentProfile(bandId)?.uid;
          final follows = into != null &&
              ref.read(authControllerProvider.notifier).signedInAs(into) !=
                  null;
          return local.accountCopy(bandId,
              besides: {if (follows) into, ...gone});
        });

/// How long the deletion of an account waits for [setOnServerProvider].
/// Every deletion asks, also over a slow connection.
const kSetOnServerPatience = Duration(seconds: 30);

/// What the server says about the running set of account [uid] right now. This
/// device may have been cut off, and never have heard of a set that runs on
/// another one, or of its end. Throws without an answer. In a transaction, for
/// the reason that [whereSetIs] has.
final setOnServerProvider =
    Provider<Future<ActiveSessionInfo?> Function(String uid)>(
        (ref) => (uid) async {
              // The account's own: another one can be open by now.
              final db =
                  ref.read(accountSessionsProvider).sessionFor(uid)?.firestore ??
                      ref.read(firestoreProvider);
              if (db == null) throw StateError('no database');
              return transact(
                  db,
                  [db.doc('users/$uid/live/current')],
                  (_, docs) => ActiveSessionInfo.fromData(docs.single.data()),
                  patience: kSetOnServerPatience);
            });

/// The band the signed-in account is LIVE on right now — on any device — or
/// null when it isn't. ONE definition of "the account is live", shared by
/// the remote half of the account-action guard and by every surface that
/// marks the live profile (the switcher's and the chooser's LIVE badge).
///
/// `active` never gets cleared by a crashed tab — only the lease decays.
/// Trusting the flag alone left the account blocked forever; the lease is
/// what CloudSessionCoordinator itself believes (it takes a stale one over),
/// so everything reading this must believe the same thing.
final liveBandIdProvider = Provider<String?>(
    (ref) => liveBandId(ref.watch(activeSessionProvider).value));

/// [liveBandIdProvider]'s rule, for a caller that watches
/// [activeSessionProvider] itself.
String? liveBandId(ActiveSessionInfo? info) {
  if (info == null || !info.active) return null;
  if (!CloudSessionCoordinator.leaseAlive(info.leaderLeaseUntilMs)) {
    return null;
  }
  return info.bandId;
}

/// Opens the connections to Stripe. A seam for tests.
final stripeHttpClientProvider =
    Provider<http.Client Function()>((ref) => http.Client.new);

/// Builds a Stripe surface for the active band that the CALLER owns and must
/// close, or null when this device has no key it may use (or in demo).
final stripeRequestsFactoryProvider =
    Provider<StripeRequests? Function()>((ref) => () {
          final app = ref.read(appStateProvider);
          if (app.demo) return null;
          final key = app.usableKey;
          return key == null
              ? null
              : StripeRequests(StripeClient(key,
                  httpClient: ref.read(stripeHttpClientProvider)()));
        });

/// Reads the card tips of a stopped set from Stripe. The set's band need not be
/// the open one, nor its account the open account, so everything comes from the
/// set, the band's own document and the key store.
final stoppedSetCardsProvider = Provider<StoppedSetCards>((ref) =>
    (set, band) async {
      final links = set.links;
      final raw = band.data()?['stripeConnection'];
      final connection = raw is Map
          ? StripeConnection.fromJson(Map<String, dynamic>.from(raw))
          : null;
      // The band has moved to a webhook since: the server stores its card tips,
      // those from before the move included. For one that has not moved nobody
      // can ask Stripe.
      if (links == null || connection != null) return null;
      final key = await _keyOfBand(ref, band);
      if (key == null || !ref.mounted) return null;
      final requests = StripeRequests(
          StripeClient(key, httpClient: ref.read(stripeHttpClientProvider)()));
      final source = StripeTipSource(requests,
          paymentLinkId: links.paymentLinkId,
          songLinks: links.songs,
          onDispose: requests.close);
      try {
        await source.prime(set.session.startedAt, backfill: true);
        await source.pollNew();
        final reports = source.lastPoll?.reports ?? const [];
        // A card tapped in person names no link. With a key of another Stripe
        // account it is not this band's.
        if (reports.any((report) => report.tip.inPerson) &&
            !await requests.linkVisible(links.paymentLinkId)) {
          return null;
        }
        return reports;
      } finally {
        source.dispose();
      }
    });

/// The key this device has for the band of [band], as
/// [FirestoreRepository.readApiKey] finds it for the open account. A key store
/// that cannot be read throws: that is not a missing key.
Future<String?> _keyOfBand(
    Ref ref, DocumentSnapshot<Map<String, dynamic>> band) async {
  final secure = ref.read(secureStoreProvider);
  // A key whose removal is not finished is gone already.
  if (!ref
      .read(localStoreProvider)
      .readPendingSecretWipes()
      .contains(band.id)) {
    final own =
        await secure.readDeviceKey(band.id) ?? await secure.readApiKey(band.id);
    if (own != null) return own;
  }
  final secrets = await band.reference
      .collection('secrets')
      .doc('v1')
      .get(const GetOptions(source: Source.server))
      .timeout(kTransactionPatience);
  return secrets.data()?['stripeKey'] as String?;
}

/// Live Stripe API surface for one-off calls (recent tips, jar setup), or
/// null when in demo mode / signed out. Depends ONLY on the key — settings
/// or jar changes must not tear down a client somebody may be awaiting.
final stripeRequestsProvider = Provider<StripeRequests?>((ref) {
  ref.watch(
      appStateProvider.select((s) => (s.demo, s.usableKey, s.accountId)));
  final requests = ref.watch(stripeRequestsFactoryProvider)();
  if (requests != null) ref.onDispose(requests.close);
  return requests;
});

/// How long a list waits for Stripe before it says that there is no
/// connection.
const kStripePatience = Duration(seconds: 8);

/// What Stripe answered about the latest card tips. Without [tips] it could not
/// be asked, for the reason [problem] when there is one. With both, Stripe
/// stopped answering on the way, and older tips may be missing.
typedef LatestCardTips = ({List<Tip>? tips, StripeProblem? problem});

/// Asks Stripe for the latest card tips of the open band, for Home. The same
/// answer tells whether the key still works, so Home needs no other request.
///
/// It never fails: a provider that does is asked again by Riverpod, up to ten
/// times in 38 seconds, and shows nothing until then.
final recentTipsProvider =
    FutureProvider.autoDispose<LatestCardTips>((ref) async {
  final requests = ref.watch(stripeRequestsProvider);
  final link = ref.watch(appStateProvider.select((s) {
    final jar = s.effectiveTipJar;
    return s.demo || (jar?.isDemo ?? true) ? null : jar!.paymentLinkId;
  }));
  if (requests == null || link == null) return (tips: null, problem: null);
  final reader = BandTipReader(requests,
      repo: () => ref.read(accountDataRepositoryProvider),
      bandId: ref.read(appStateProvider).accountId,
      patience: kStripePatience,
      wanted: () => ref.mounted);
  LatestCardTips answer;
  try {
    await reader.readMore(5);
    answer = (tips: reader.tips.take(5).toList(), problem: null);
  } catch (e) {
    final read = ref.mounted ? reader.tips : const <Tip>[];
    answer = (tips: read.isEmpty ? null : read, problem: stripeProblemOf(e));
  }
  if (ref.mounted) {
    ref.read(stripeKeyProvider.notifier).answered(requests, answer.problem);
  }
  if (ref.mounted && answer.tips != null) {
    List<String> ids(Iterable<Tip> tips) => [for (final t in tips) t.id];
    final shown = ids(answer.tips!);
    // What is stored for another band can arrive after Stripe's answer.
    ref.listen(repoRevisionProvider, (_, _) {
      if (!listEquals(ids(reader.tips.take(5)), shown)) ref.invalidateSelf();
    });
  }
  return answer;
});

/// The card tips stored for a band, in its sets and between them, newest
/// first and each one once.
List<Tip> storedCardTips(AccountDataRepository repo, String bandId) =>
    newestFirst([
      for (final tip in [
        ...repo.readRelayHistory(bandId),
        for (final session in repo.readSessionHistory(bandId)) ...session.tips,
      ])
        if (tip.method == TipMethod.stripe) tip,
    ]);

/// The device-local archive of tip-page (Revolut/MobilePay) tips for the
/// ACTIVE band, newest first. This device is the only witness to these tips
/// — the Stripe API never sees them — so every list that mixes them in
/// reads this. Mirrors StoredSessionNotifier: SharedPreferences can't
/// notify, so the session controller refreshes this explicitly after each
/// write; watching the account id rebuilds it on every band switch.
class RelayHistoryNotifier extends Notifier<List<Tip>> {
  @override
  List<Tip> build() {
    final storageId =
        ref.watch(appStateProvider.select((s) => s.storageId));
    // A cloud snapshot (another device's tip) lands as a revision bump.
    ref.watch(repoRevisionProvider);
    return ref.read(accountDataRepositoryProvider).readRelayHistory(storageId);
  }

  void refresh() => state = ref
      .read(accountDataRepositoryProvider)
      .readRelayHistory(ref.read(appStateProvider).storageId);
}

final relayHistoryProvider =
    NotifierProvider<RelayHistoryNotifier, List<Tip>>(
        RelayHistoryNotifier.new);

/// Exchange rates for totalling a set that mixed currencies (a £5 Monzo tip
/// alongside €10 Revolut ones). Serves the cached table immediately — the
/// stage must never block on the network — and refreshes it in the background
/// when it's missing or stale. A failed refresh is a no-op: the last good table
/// stands, and with none at all the session declines to count foreign tips
/// rather than guess. See [FxRates].
class FxRatesNotifier extends Notifier<FxRates?> {
  @override
  FxRates? build() {
    final cached = ref.read(localStoreProvider).readFxRates();
    if (cached == null || cached.isStaleAt(DateTime.now())) {
      unawaited(refresh());
    }
    // Never leave the stage with no table at all: a first run with no network
    // still gets the compiled-in rates, so a foreign tip counts (approximately)
    // instead of being dropped from the night's total. A real cached table
    // always wins over them.
    return cached ?? FxRates.builtin();
  }

  /// Walks the provider chain. A total failure is not an error state — the
  /// cached (or built-in) table simply stands until the next attempt.
  Future<void> refresh() async {
    final source = FxSource();
    try {
      final fresh = await source.fetch();
      // Only a fetched table is ever written back; the built-in one must never
      // be cached over a real one, or it would look like a successful fetch.
      await ref.read(localStoreProvider).saveFxRates(fresh);
      state = fresh;
    } catch (_) {
      // Every provider is down, or we're offline. Keep what we have.
    } finally {
      source.close();
    }
  }
}

final fxRatesProvider =
    NotifierProvider<FxRatesNotifier, FxRates?>(FxRatesNotifier.new);

/// The saved sets of [bandId], oldest first, with today's rates so that tips in
/// another currency count. For a widget's build: it rebuilds when a cloud
/// snapshot lands or the rates change.
List<LiveSession> watchSavedSessions(WidgetRef ref, String bandId) {
  ref.watch(repoRevisionProvider);
  final rates = ref.watch(fxRatesProvider);
  final sessions =
      ref.watch(accountDataRepositoryProvider).readSessionHistory(bandId);
  for (final session in sessions) {
    session.fx = rates;
  }
  return sessions;
}

/// Whether a tip is stored for the open band, in a set or outside one. For a
/// widget's build, like [watchSavedSessions], but without the rates: counting
/// needs none, and watching them can ask the network.
bool watchHasStoredTips(WidgetRef ref) {
  if (ref.watch(relayHistoryProvider).isNotEmpty) return true;
  ref.watch(repoRevisionProvider);
  final bandId = ref.watch(appStateProvider.select((s) => s.storageId));
  return ref
      .watch(accountDataRepositoryProvider)
      .readSessionHistory(bandId)
      .any((session) => session.count > 0);
}

/// Bumped by [AppStateNotifier] after each write of what
/// [relayLinkNoticeProvider] reads. The notice watches the app's state, so the
/// state must not touch the notice itself: Riverpod refuses the circle in
/// debug builds. Not [repoRevisionProvider], which reloads the state.
final _relayLinkWritesProvider =
    NotifierProvider<RepoRevisionNotifier, int>(RepoRevisionNotifier.new);

/// The old tip URL of the active band's auto-replaced tip page, or null
/// when there's nothing to warn about. Home shows a "please reprint" card
/// while this is set; [AppStateNotifier.dismissRelayLinkNotice] clears it.
class RelayLinkNoticeNotifier extends Notifier<String?> {
  @override
  String? build() {
    ref.watch(_relayLinkWritesProvider);
    final accountId =
        ref.watch(appStateProvider.select((s) => s.accountId));
    return ref
        .read(accountDataRepositoryProvider)
        .readRelayLinkReplaced(accountId);
  }
}

/// Whether the printed QR codes of the active band are out of date because it
/// let go of its link or its page ([LocalStore.readOldQr]). Nobody knows whether
/// they still work: there may be no key to switch the link off, or no answer.
final oldQrNoticeProvider = Provider<bool>((ref) {
  ref.watch(_relayLinkWritesProvider);
  // The open account can have the band already when a move of it comes through.
  final bands = ref.watch(localStoreProvider).accountsRegistryChanges;
  void moved() => ref.invalidateSelf();
  bands.addListener(moved);
  ref.onDispose(() => bands.removeListener(moved));
  final (accountId, url) = ref
      .watch(appStateProvider.select((s) => (s.accountId, s.activeQrUrl)));
  final old = ref.watch(localStoreProvider).readOldQr(accountId,
      inAccount:
          ref.watch(accountDataRepositoryProvider) is FirestoreRepository);
  return old != null && old != url;
});

final relayLinkNoticeProvider =
    NotifierProvider<RelayLinkNoticeNotifier, String?>(
        RelayLinkNoticeNotifier.new);
