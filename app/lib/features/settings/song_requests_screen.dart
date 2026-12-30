import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/money.dart';
import '../../core/theme.dart';
import '../../data/repository/account_data_repository.dart';
import '../../data/stripe/stripe_problem.dart';
import '../../data/stripe/stripe_requests.dart';
import '../../data/stripe/stripe_song_link_sync.dart';
import '../../domain/song_request_settings.dart';
import '../../domain/suggested_amounts.dart';
import '../../domain/tip_method.dart';
import '../../l10n/app_localizations.dart';
import '../../l10n/enum_labels.dart';
import '../../state/live_session_controller.dart';
import '../../state/providers.dart';
import '../../state/stripe_key_controller.dart';
import '../../state/venue_providers.dart';
import '../../widgets/goal_editor.dart';
import '../../widgets/lt_ui.dart';
import '../account/signed_out.dart';
import '../stripe/stripe_key_sheet.dart';
import 'suggested_amounts_screen.dart';

/// How many saves of song requests are under way, and may be making song links.
/// Not the screen's own: the artist can leave it and come back meanwhile.
class _SavesUnderWay extends Notifier<int> {
  /// The number of the latest save.
  int latest = 0;

  @override
  int build() => 0;

  int begin() {
    state++;
    return ++latest;
  }

  void end() {
    if (ref.mounted) state--;
  }
}

final _savesUnderWayProvider =
    NotifierProvider<_SavesUnderWay, int>(_SavesUnderWay.new);

/// Edits the band's song-request setup (issue #64): the master toggle, the
/// default price, which of the band's payment methods fans may request with,
/// and the hand-typed song library. Everything persists on [BandSettings]
/// through updateBand — the source of truth, synced with the profile — and
/// each save is then published to the relay jar best-effort so the fan page
/// follows; a failed publish warns but never blocks the local save.
class SongRequestsScreen extends StatelessWidget {
  const SongRequestsScreen({super.key});

  @override
  Widget build(BuildContext context) => SignedInOnly(
        title: context.s.t('settings.requests.title'),
        child: const _SongRequestsPage(),
      );
}

class _SongRequestsPage extends ConsumerStatefulWidget {
  const _SongRequestsPage();

  @override
  ConsumerState<_SongRequestsPage> createState() => _SongRequestsScreenState();
}

class _SongRequestsScreenState extends ConsumerState<_SongRequestsPage> {
  /// What a save uses instead of `ref`: it goes on after the artist has left
  /// the page, and a song link made at Stripe by then must still be kept.
  late final ProviderContainer _container =
      ProviderScope.containerOf(context, listen: false);

  @override
  void initState() {
    super.initState();
    _container;
  }

  /// Only what the band really offers appears here — a checkbox for a method
  /// the fan page can't show would be a promise nobody keeps.
  static List<TipMethod> _offered(AppState app) => [
        if (app.tipJar != null) TipMethod.stripe,
        for (final method in TipMethod.relayMethods)
          if (app.relayJar?.takes(method.wire) ?? false) method,
      ];

  /// What [now] has ticked, for an artist who switches requests on. With no
  /// tick among what the band offers, it is everything there that works for
  /// songs in [currency]: a page whose songs nobody can pay for helps nobody.
  List<String> _ticksFor(SongRequestSettings now, String currency) {
    final app = _container.read(appStateProvider);
    final card = !app.tipLinkOff &&
        canUseStripeKey(app, venue: _container.read(venueModeActiveProvider));
    final eligible = [
      for (final method in _offered(app))
        if (requestMethodEligible(method.wire, currency)) method,
    ];
    if (eligible.any((method) => now.methods.contains(method.wire))) {
      return now.methods;
    }
    return [
      ...now.methods,
      for (final method in eligible)
        if (method != TipMethod.stripe || card) method.wire,
    ];
  }

  /// Whether the songs of [settings] have payment links to keep in step.
  bool _sellsThroughStripe(SongRequestSettings settings) {
    final app = _container.read(appStateProvider);
    return !app.demo &&
        app.hasStripe &&
        settings.enabled &&
        settings.pricedIn(app.songCurrency) &&
        settings.methods.contains(TipMethod.stripe.wire);
  }

  /// Songs whose link does not say what [settings] say.
  Set<String> _songsOutOfStep(SongRequestSettings settings) => {
        if (_sellsThroughStripe(settings))
          for (final song in settings.songs)
            if (!StripeSongLinkSync.fits(song, settings,
                _container.read(appStateProvider).songCurrency))
              song.id,
      };

  /// Whether going from [now] to [next] changes something at Stripe. A song
  /// that has been waiting for its link does not count against other changes.
  bool _needsStripe(SongRequestSettings now, SongRequestSettings next) {
    if (_songsOutOfStep(next).difference(_songsOutOfStep(now)).isNotEmpty) {
      return true;
    }
    final kept = {for (final song in next.songs) song.id};
    return _sellsThroughStripe(next) &&
        now.songs.any((song) => song.stripe != null && !kept.contains(song.id));
  }

  /// Asks for the key before an editor opens whose result could not be kept.
  Future<bool> _mayAddPrice(SongRequestSettings requests) async =>
      !_sellsThroughStripe(requests) || await ensureStripeKey(context, ref);

  /// Persists what [edit] makes of the settings, mints/retires Stripe song links
  /// to match when this device can, then pushes the fresh config to the jar — so
  /// the publish carries the new `stripeUrl`s in the same save.
  ///
  /// [edit] changes only what the artist changed, and is given the settings as
  /// they are when it is saved: they can have changed while an editor was open.
  /// [shownIn] is the currency a typed price was shown in. When the band has
  /// another one by then, no song may be sold for that number.
  ///
  /// All of it is about the band that is open now: the artist can open another
  /// one before Stripe or the server has answered.
  ///
  /// With [switchesOn] the app may tick Card by itself ([_ticksFor]).
  Future<void> _apply(
      SongRequestSettings Function(SongRequestSettings now) edit,
      {String? shownIn, bool switchesOn = false}) async {
    final storageId = _container.read(appStateProvider).storageId;
    SongRequestSettings edited() {
      final app = _container.read(appStateProvider);
      final stored = app.band.songRequests;
      final shown = stored.startingIn(app.songCurrency);
      var next = edit(shown);
      // The usual price is saved with the first song on offer. Before that the
      // band can still get another currency. A price of the artist's own is
      // saved at once.
      if (!next.offersIn(app.songCurrency) &&
          next.defaultPriceMinor == shown.defaultPriceMinor &&
          next.defaultPriceCurrency == stored.defaultPriceCurrency) {
        next = next.copyWith(defaultPriceMinor: stored.defaultPriceMinor);
      }
      return shownIn == null || shownIn == app.songCurrency
          ? next
          : next.copyWith(enabled: false);
    }

    if (_needsStripe(
            _container.read(appStateProvider).band.songRequests, edited()) &&
        !await ensureStripeKey(context, ref)) {
      return;
    }
    final app = _container.read(appStateProvider);
    if (app.storageId != storageId) return;
    final repo = _container.read(accountDataRepositoryProvider);
    final now = app.band.songRequests;
    final next = edited();
    final requests = _sellsThroughStripe(next)
        ? _container.read(stripeRequestsFactoryProvider)()
        : null;
    final saves = _container.read(_savesUnderWayProvider.notifier);
    final save = saves.begin();
    try {
      await _container
          .read(appStateProvider.notifier)
          .saveSongRequests(repo, app.storageId, next);
      // Flipping the MASTER switch while a set runs on this device must reach
      // tonight's session too: the config publish below tells the fan page
      // what's on the menu, but only an armed open window lets fans order —
      // and the session is what arms it. Without this, a set that went live
      // before the feature was enabled could never take a request until it
      // was stopped and restarted (the owner's night, issue #68). Only the
      // enabled TRANSITION speaks: library edits with the feature already on
      // must not overrule the artist's go-live choice or a mid-set pause.
      // (Profile switching is refused during a set, so a running session is
      // always the open band's.)
      final on = next.enabled && next.pricedIn(app.songCurrency);
      if (app.takesSongRequests != on && _isOpen(app)) {
        _container.read(liveSessionProvider.notifier).setRequestsOpen(on);
      }
      await _syncStripeLinks(requests, app, repo, now.songs, next,
          triesCard: switchesOn &&
              !now.methods.contains(TipMethod.stripe.wire) &&
              next.methods.contains(TipMethod.stripe.wire),
          isLatest: () => saves.latest == save);
    } finally {
      saves.end();
    }
    if (!app.demo) await _publish(app, repo);
  }

  /// Whether the band of [app] is still the open one.
  bool _isOpen(AppState app) =>
      _container.read(appStateProvider).storageId == app.storageId;

  /// Makes the band's Stripe payment links match the library — only when the
  /// feature is on, card is ticked, and Stripe is connected (without it the
  /// card checkbox row says so), which is when there are [requests]. The diff
  /// itself lives in [StripeSongLinkSync]; this is the glue: persist what
  /// landed, surface what didn't, once.
  ///
  /// [triesCard] when the app ticked Card, not the artist: without a single link
  /// the tick goes again, and nobody is bothered with it. Not when the artist
  /// has changed something since, which [isLatest] says: the tick can be the
  /// artist's own by then, and that save sees to the links itself.
  Future<void> _syncStripeLinks(
    StripeRequests? requests,
    AppState app,
    AccountDataRepository repo,
    List<SongEntry> previousSongs,
    SongRequestSettings next, {
    required bool triesCard,
    required bool Function() isLatest,
  }) async {
    // The save may find another key by its turn.
    var key = app.keyInUse;
    final kept = {for (final song in next.songs) song.id};
    final outcome = await _container
        .read(stripeKeyProvider.notifier)
        .syncSongLinks(requests, repo, app.accountId,
            removed: [
              for (final song in previousSongs)
                if (!kept.contains(song.id)) song,
            ],
            using: (now) => key = now);
    if (triesCard &&
        requests != null &&
        next.songs.isNotEmpty &&
        (outcome?.songs.every((song) => song.stripe == null) ?? true)) {
      if (isLatest()) {
        final now = repo.readBandSettings(app.accountId).songRequests;
        _container
            .read(appStateProvider.notifier)
            .saveSongRequests(
                repo,
                app.accountId,
                now.copyWith(methods: [
                  for (final method in now.methods)
                    if (method != TipMethod.stripe.wire) method,
                ]))
            .ignore();
      }
      if (outcome?.keyProblem == StripeProblem.dead &&
          _isOpen(app) &&
          _container.read(appStateProvider).keyInUse == key) {
        _container.read(appStateProvider.notifier).stripeKeyRefused(key);
      }
      return;
    }
    if (outcome == null) {
      if (requests != null && mounted && _isOpen(app)) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            content: Text(context.s.t('settings.requests.stripe_sync_failed'))));
      }
      return;
    }

    if (!_isOpen(app)) return;
    if (outcome.keyProblem case final problem?
        when _container.read(appStateProvider).canChangeStripe &&
            _container.read(appStateProvider).keyInUse == key) {
      if (problem == StripeProblem.dead) {
        _container.read(appStateProvider.notifier).stripeKeyRefused(key);
      }
      if (mounted) {
        await showStripeKeySheet(context, ref,
            noPermission: problem == StripeProblem.noPermission);
        return;
      }
    }
    if (mounted &&
        (outcome.capReached ||
            outcome.tooCheap.isNotEmpty ||
            outcome.failures > 0)) {
      final s = context.s;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(outcome.capReached
              ? s.t('settings.requests.stripe_limit_reached')
              : outcome.tooCheap.isNotEmpty
                  ? s.t('settings.requests.price_too_low', {
                      'songs': _someOf(outcome.tooCheap),
                    })
                  : s.t('settings.requests.stripe_sync_failed')),
        ),
      );
    }
  }

  /// The first of [titles]: a message has little room.
  static String _someOf(List<String> titles) =>
      titles.length > 3 ? '${titles.take(3).join(', ')} …' : titles.join(', ');

  /// Best-effort copy to the fan page of the band of [app] — only when a relay
  /// jar exists to carry it. The band doc already holds the truth, so a failure
  /// costs a stale fan page, not data; the next save retries with the full
  /// config.
  Future<void> _publish(AppState app, AccountDataRepository repo) async {
    try {
      await _container
          .read(stripeKeyProvider.notifier)
          .publishSongs(repo, app.accountId);
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.s.t('settings.requests.publish_failed'))),
      );
    }
  }

  Future<void> _editDefaultPrice(
    SongRequestSettings requests,
    String currency,
  ) async {
    if (requests.songs.any((song) => song.priceMinor == null) &&
        !await _mayAddPrice(requests)) {
      return;
    }
    if (!mounted) return;
    final picked = await showGoalEditorSheet(
      context,
      initialMinor: requests.defaultPriceMinor,
      currency: currency,
      title: context.s.t('settings.requests.default_price_sheet_title'),
      saveLabel: context.s.t('settings.requests.save_price'),
      bumps: const [1, 5, 10],
      problemOf: (text) => SuggestedAmounts.parse(text, currency) == null
          ? amountRangeError(context, currency)
          : null,
    );
    if (picked == null) return;
    await _apply(
        (now) => now.copyWith(
            defaultPriceMinor: picked, defaultPriceCurrency: currency),
        shownIn: currency);
  }

  Future<void> _toggleMethod(TipMethod method, bool ticked) =>
      _apply((now) => now.copyWith(methods: [
            for (final m in now.methods)
              if (m != method.wire) m,
            if (ticked) method.wire,
          ]));

  /// "Accept song requests". Switching them on is the artist's word that the
  /// prices are right in the band's currency.
  Future<void> _toggleRequests(bool on, String currency) => _apply(
      (now) => now.copyWith(
          enabled: on,
          methods: on ? _ticksFor(now, currency) : null,
          currency: on && !_container.read(appStateProvider).demo
              ? currency
              : null),
      shownIn: currency,
      switchesOn: on);

  Future<void> _addSong(SongRequestSettings requests, String currency) async {
    if (!await _mayAddPrice(requests) || !mounted) return;
    final entry = await showSongEditorSheet(
      context,
      currency: currency,
      defaultPriceMinor: requests.defaultPriceMinor,
    );
    if (entry == null) return;
    await _apply(
        // The sheet was open a while.
        (now) => now.songs.length >= SongRequestSettings.maxSongs
            ? now
            : now.copyWith(songs: [...now.songs, entry]),
        shownIn: currency);
  }

  Future<void> _editSong(
    SongRequestSettings requests,
    SongEntry song,
    String currency,
  ) async {
    final edited = await showSongEditorSheet(
      context,
      existing: song,
      currency: currency,
      defaultPriceMinor: requests.defaultPriceMinor,
    );
    if (edited == null) return;
    await _apply(
        (now) => now.copyWith(songs: [
              for (final s in now.songs)
                s.id == song.id
                    ? s.copyWith(
                        title: edited.title,
                        artist: edited.artist,
                        priceMinor: edited.priceMinor)
                    : s,
            ]),
        shownIn: currency);
  }

  Future<void> _deleteSong(SongEntry song) =>
      _apply((now) => now.copyWith(songs: [
            for (final s in now.songs)
              if (s.id != song.id) s,
          ]));

  @override
  Widget build(BuildContext context) {
    final c = context.lt;
    final s = context.s;
    final app = ref.watch(appStateProvider);
    final currency = app.songCurrency;
    final requests = app.band.songRequests.startingIn(currency);
    final offered = _offered(app);
    // Ticked, offered, currency-eligible relay methods — the set the fan
    // page will really show, and the trigger for the unverified warning.
    final tickedRelay = [
      for (final m in offered)
        if (m != TipMethod.stripe &&
            requests.methods.contains(m.wire) &&
            requestMethodEligible(m.wire, currency))
          m,
    ];
    final saving = ref.watch(_savesUnderWayProvider) > 0;
    // While they may be getting their links, the songs count as if they had one.
    final cardTicked = offered.contains(TipMethod.stripe) &&
        requests.methods.contains(TipMethod.stripe.wire);
    final byCard = cardTicked &&
        (requests.songs.isEmpty ||
            saving ||
            requests.songs
                .any((song) => requests.linkChargesPriceOf(song, currency)));
    // Without any method the first row says what to do.
    final nobodyCanPay = app.takesSongRequests &&
        !app.demo &&
        offered.isNotEmpty &&
        tickedRelay.isEmpty &&
        !byCard;

    return Scaffold(
      appBar: AppBar(title: Text(s.t('settings.requests.title'))),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
            children: [
              Text(
                s.t('settings.requests.intro'),
                style: TextStyle(
                  fontFamily: kFontBody,
                  fontSize: 14,
                  height: 1.5,
                  color: c.textSecondary,
                ),
              ),
              const SizedBox(height: 20),
              LtRowGroup(
                children: [
                  LtRow(
                    icon: Icons.queue_music_rounded,
                    title: s.t('settings.requests.enable'),
                    subtitle: s.t('settings.requests.enable_subtitle'),
                    trailing: Switch(
                      value: app.takesSongRequests,
                      onChanged: (v) => _toggleRequests(v, currency),
                    ),
                  ),
                  LtRow(
                    icon: Icons.sell_rounded,
                    title: s.t('settings.requests.default_price'),
                    trailing: _ValueText(
                      formatAmount(requests.defaultPriceMinor, currency),
                    ),
                    chevron: true,
                    onTap: () => _editDefaultPrice(requests, currency),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              LtRowGroup(
                header: s.t('settings.requests.methods_header'),
                children: [
                  if (offered.isEmpty)
                    LtRow(
                      icon: Icons.info_outline_rounded,
                      title: s.t('settings.requests.methods_empty'),
                    )
                  else
                    for (final method in offered)
                      _methodRow(requests, method, currency),
                ],
              ),
              if (nobodyCanPay)
                _Note(
                  icon: Icons.info_outline_rounded,
                  // Without Stripe here another try would not help: the row of
                  // Card says what is missing.
                  text: cardTicked && app.hasStripe
                      ? s.t('settings.requests.card_failed', {
                          'card': TipMethod.stripe.l10nLabel(context),
                        })
                      : s.t('settings.requests.no_method', {
                          'settings': s.t('settings.main.title'),
                        }),
                ),
              // Plain words, on purpose: the app cannot see the
              // MobilePay/Revolut/Monzo ledgers, so a request paid through
              // them is the fan's claim, not a receipt.
              if (tickedRelay.isNotEmpty)
                _Note(
                  icon: Icons.visibility_outlined,
                  text: s.t('settings.requests.unverified_warning'),
                ),
              const SizedBox(height: 14),
              LtRowGroup(
                header: s.t('settings.requests.songs_header'),
                children: [
                  for (final song in requests.songs)
                    LtRow(
                      icon: Icons.music_note_rounded,
                      title: song.title,
                      subtitle: _songSubtitle(song, currency),
                      trailing: IconButton(
                        tooltip: s.t('settings.requests.delete_song'),
                        icon: Icon(Icons.delete_outline_rounded,
                            size: 20, color: c.danger),
                        onPressed: () => _deleteSong(song),
                      ),
                      onTap: () => _editSong(requests, song, currency),
                    ),
                  if (requests.songs.length < SongRequestSettings.maxSongs)
                    LtRow(
                      icon: Icons.add_rounded,
                      iconColor: c.accent,
                      title: s.t('settings.requests.add_song'),
                      titleColor: c.accent,
                      onTap: () => _addSong(requests, currency),
                    )
                  else
                    LtRow(
                      icon: Icons.block_rounded,
                      title: s.t('settings.requests.limit_reached'),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// "Artist · €7.50" — only what the song overrides; nothing for a plain
  /// title-only entry.
  String? _songSubtitle(SongEntry song, String currency) {
    final parts = [
      if (song.artist != null) song.artist!,
      if (song.priceMinor != null) formatAmount(song.priceMinor!, currency),
    ];
    return parts.isEmpty ? null : parts.join(' · ');
  }

  Widget _methodRow(
    SongRequestSettings requests,
    TipMethod method,
    String currency,
  ) {
    final eligible = requestMethodEligible(method.wire, currency);
    // Card request links are made with the artist's key. Without Stripe
    // connected the box can be ticked but no link created, and it must say so.
    final needsKey = method == TipMethod.stripe &&
        !ref.read(appStateProvider).hasStripe;
    return LtRow(
      icon: method.icon,
      title: method.l10nLabel(context),
      // Say WHY a method the band offers can't take requests: fixed-price
      // request links only exist for the currency these services settle in.
      subtitle: !eligible
          ? context.s.t(
              'settings.requests.currency_excluded_${method.wire}',
            )
          : needsKey
              ? context.s.t('settings.requests.stripe_hint_no_key')
              : null,
      trailing: Checkbox(
        value: eligible && requests.methods.contains(method.wire),
        onChanged: eligible
            ? (v) => _toggleMethod(method, v ?? false)
            : null,
      ),
    );
  }
}

/// Bottom-sheet editor for one library song — title (required, ≤60 code
/// points: the relay rejects longer rather than truncating), optional artist
/// and optional per-song price. Returns the resulting [SongEntry] (a fresh
/// id for a new song, [existing]'s id — and its Stripe link record — kept on
/// an edit), or null when dismissed.
Future<SongEntry?> showSongEditorSheet(
  BuildContext context, {
  SongEntry? existing,
  required String currency,
  required int defaultPriceMinor,
}) {
  final titleController = TextEditingController(text: existing?.title ?? '');
  final artistController = TextEditingController(text: existing?.artist ?? '');
  final priceController = TextEditingController(
    text: existing?.priceMinor == null
        ? ''
        : formatMajorPlain(existing!.priceMinor!, currency),
  );
  return showModalBottomSheet<SongEntry>(
    context: context,
    isScrollControlled: true,
    builder: (context) => _SongEditor(
      existing: existing,
      currency: currency,
      defaultPriceMinor: defaultPriceMinor,
      titleController: titleController,
      artistController: artistController,
      priceController: priceController,
    ),
  ).whenComplete(() {
    // Dispose after the sheet's exit animation is fully done.
    Future.delayed(const Duration(seconds: 1), () {
      titleController.dispose();
      artistController.dispose();
      priceController.dispose();
    });
  });
}

class _SongEditor extends StatefulWidget {
  const _SongEditor({
    required this.existing,
    required this.currency,
    required this.defaultPriceMinor,
    required this.titleController,
    required this.artistController,
    required this.priceController,
  });

  final SongEntry? existing;
  final String currency;
  final int defaultPriceMinor;
  final TextEditingController titleController;
  final TextEditingController artistController;
  final TextEditingController priceController;

  @override
  State<_SongEditor> createState() => _SongEditorState();
}

class _SongEditorState extends State<_SongEditor> {
  String? _titleError;
  String? _priceError;

  void _save() {
    final s = context.s;
    final title = widget.titleController.text.trim();
    if (title.isEmpty) {
      setState(
          () => _titleError = s.t('settings.requests.error_title_required'));
      return;
    }
    // Code points, not graphemes — the relay's unit (see RelayClient's
    // clamp notes); an over-limit title would be refused, never shortened.
    if (title.runes.length > SongEntry.maxTitleCodePoints) {
      setState(() => _titleError = s.t('settings.requests.error_title_long'));
      return;
    }
    final rawPrice = widget.priceController.text.trim();
    int? priceMinor;
    if (rawPrice.isNotEmpty) {
      priceMinor = SuggestedAmounts.parse(rawPrice, widget.currency);
      // The tip page refuses such a price, and all songs with it.
      if (priceMinor == null) {
        setState(
            () => _priceError = amountRangeError(context, widget.currency));
        return;
      }
    }
    final artist = widget.artistController.text.trim();
    Navigator.of(context).pop(SongEntry(
      id: widget.existing?.id ?? SongEntry.mintId(),
      title: title,
      artist: artist.isEmpty ? null : artist,
      priceMinor: priceMinor,
      // The link record survives an edit untouched; whether it still matches
      // the song (title/price drift) is the minting flow's question.
      stripe: widget.existing?.stripe,
    ));
  }

  @override
  Widget build(BuildContext context) {
    final c = context.lt;
    final s = context.s;
    return Padding(
      padding: EdgeInsets.only(
        left: 24,
        right: 24,
        bottom: MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            s.t(widget.existing == null
                ? 'settings.requests.add_song'
                : 'settings.requests.edit_song'),
            style: outfitStyle(18, c.text, weight: FontWeight.w700),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: widget.titleController,
            // Never autofocus inside a bottom sheet: on iPhone the keyboard
            // summoned mid-animation breaks the sheet. The artist taps it.
            decoration: InputDecoration(
              labelText: s.t('settings.requests.song_title'),
              errorText: _titleError,
              errorMaxLines: 2,
            ),
            onChanged: (_) {
              if (_titleError != null) setState(() => _titleError = null);
            },
          ),
          const SizedBox(height: 12),
          TextField(
            controller: widget.artistController,
            decoration: InputDecoration(
              labelText: s.t('settings.requests.song_artist'),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: widget.priceController,
            keyboardType:
                const TextInputType.numberWithOptions(decimal: true),
            decoration: InputDecoration(
              labelText: s.t('settings.requests.song_price'),
              hintText: s.t('settings.requests.song_price_hint', {
                'amount':
                    formatAmount(widget.defaultPriceMinor, widget.currency),
              }),
              suffixText: widget.currency.toUpperCase(),
              errorText: _priceError,
              errorMaxLines: 3,
            ),
            onChanged: (_) {
              if (_priceError != null) setState(() => _priceError = null);
            },
            onSubmitted: (_) => _save(),
          ),
          const SizedBox(height: 20),
          LtPrimaryButton(
            label: s.t('settings.requests.save_song'),
            onPressed: _save,
          ),
        ],
      ),
    );
  }
}

/// What the artist should know about the payment methods above it.
class _Note extends StatelessWidget {
  const _Note({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final c = context.lt;
    return Padding(
      padding: const EdgeInsets.only(top: 14),
      child: LtCard(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, size: 20, color: c.onWarningContainer),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                text,
                style: TextStyle(
                  fontFamily: kFontBody,
                  fontSize: 13,
                  height: 1.45,
                  color: c.textSecondary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ValueText extends StatelessWidget {
  const _ValueText(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: TextStyle(
        fontFamily: kFontBody,
        fontSize: 13.5,
        color: context.lt.textSecondary,
      ),
    );
  }
}
