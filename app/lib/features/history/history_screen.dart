import 'dart:async';

import 'package:flutter/foundation.dart' show listEquals;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../core/external_link.dart';
import '../../l10n/app_localizations.dart';
import '../../l10n/enum_labels.dart';

import '../../core/money.dart';
import '../../core/theme.dart';
import '../../data/stripe/band_tip_reader.dart';
import '../../data/stripe/stripe_problem.dart';
import '../../domain/tip.dart';
import '../../domain/live_session.dart';
import '../../domain/tip_method.dart';
import '../../features/live/live_screen.dart' show formatDuration;
import '../../state/ended_account.dart';
import '../../state/live_session_controller.dart';
import '../../state/providers.dart';
import '../../state/root_world.dart';
import '../../state/stripe_key_controller.dart';
import '../../widgets/tip_tile.dart';
import '../../widgets/lt_ui.dart';
import '../../widgets/method_badges.dart';
import '../account/signed_out.dart';
import '../shell/app_shell.dart';
import '../stripe/offline_retry.dart';
import '../stripe/stripe_key_sheet.dart';
import '../stripe/stripe_tips_line.dart';
import 'session_detail_screen.dart';

// Session-first, then the relay methods artists lean on day to day, with
// Stripe last — it's the recommended path but the least-used tab in
// practice.
enum _HistoryTab { sessions, mobilepay, revolut, monzo, tips }

/// The relay method a tab lists, or null for the tabs that aren't per-method.
TipMethod? _tabMethod(_HistoryTab tab) => switch (tab) {
  _HistoryTab.mobilepay => TipMethod.mobilepay,
  _HistoryTab.revolut => TipMethod.revolut,
  _HistoryTab.monzo => TipMethod.monzo,
  _HistoryTab.sessions || _HistoryTab.tips => null,
};

/// The tab that lists a relay method, in the fixed left-to-right tab order.
const _relayTabs = [
  _HistoryTab.mobilepay,
  _HistoryTab.revolut,
  _HistoryTab.monzo,
];

/// Header note over the device-local tip-page lists — honesty first: these
/// rows are fan-declared, not settled payments.
String _relayHistoryNote(BuildContext context) =>
    context.s.t('history.relay_note');

String _relayHistoryEmpty(BuildContext context, TipMethod method) =>
    context.s.t('history.relay_empty', {'method': method.l10nLabel(context)});

/// Opens the tip's transaction in the artist's Stripe Dashboard (a new
/// browser tab on web). No-op for tips that have no link — demo tips, or
/// records archived before the PaymentIntent id was captured.
void _openTipInStripe(Tip tip) {
  final url = tip.stripeDashboardUrl;
  if (url == null) return;
  openExternal(url);
}

/// The tap handler for a tip row, or null when it has no Stripe link
/// (so the row stays non-interactive rather than looking tappable but dead).
VoidCallback? _stripeTap(Tip tip) =>
    tip.stripeDashboardUrl == null
    ? null
    : () => _openTipInStripe(tip);

/// A subtle link that opens the artist's whole Stripe payments list in the
/// Dashboard — the escape hatch to *every* transaction in the account,
/// including anything that didn't come in through live.tips.
class _ViewInStripeButton extends StatelessWidget {
  const _ViewInStripeButton(this.url);

  final String url;

  @override
  Widget build(BuildContext context) {
    final c = context.lt;
    return TextButton(
      onPressed: () => openExternal(url),
      style: TextButton.styleFrom(
        foregroundColor: c.textSecondary,
        textStyle: outfitStyle(12.5, c.textSecondary, weight: FontWeight.w600),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        minimumSize: Size.zero,
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Flexible(child: Text(context.s.t('history.view_all_stripe'))),
          SizedBox(width: 5),
          Icon(Icons.open_in_new_rounded, size: 14),
        ],
      ),
    );
  }
}

/// All-time tips (straight from the Stripe API, paginated) and the
/// locally recorded session archive.
class HistoryScreen extends ConsumerStatefulWidget {
  const HistoryScreen({super.key});

  @override
  ConsumerState<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends ConsumerState<HistoryScreen>
    with WidgetsBindingObserver, OfflineRetry {
  _HistoryTab _tab = _HistoryTab.sessions;

  /// The band for which the artist chose [_tab]. Null while the app does.
  String? _chosenIn;
  static const _pageSize = 25;

  final List<Tip> _tips = [];

  /// Gave [_tips], unless they are the stored ones.
  BandTipReader? _reader;

  /// The last answer of Stripe for this band and key. It outlives a failed
  /// attempt to read the list again.
  BandTipReader? _lastRead;

  /// Something new waits until the artist is back at the top: the list never
  /// changes above the place where they are reading.
  bool _due = false;

  bool get _atTop =>
      !_scrollController.hasClients || _scrollController.position.pixels < 1;

  bool get _canChange => _tips.isEmpty || _atTop;
  bool _hasMore = true;
  bool _loading = false;

  /// The list is being read without a sign of it, because nobody asked for it.
  bool _quiet = false;

  /// Why Stripe did not give the first page, so that [_stored] tips are shown.
  StripeProblem? _problem;

  /// Why a later page did not come. The list stands without it.
  StripeProblem? _moreProblem;
  bool get _moreFailed => _moreProblem != null;

  final _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(() {
      if (_tab == _HistoryTab.tips &&
          !_moreFailed &&
          _scrollController.position.extentAfter < 300) {
        _loadMore();
      }
      if (_due && _atTop) _catchUpAfterFrame();
    });
    _loadMore();
  }

  /// Reads the list again, at once or when the artist is back at the top.
  void _refresh() {
    _due = true;
    _catchUp();
  }

  void _catchUp() {
    if (_due &&
        _canChange &&
        visible &&
        ref.read(liveSessionProvider) == null) {
      _loadMore(
          reset: true, keep: true, quiet: _problem == StripeProblem.offline);
    }
  }

  @override
  bool get lacksConnection =>
      (_problem ?? _moreProblem) == StripeProblem.offline &&
      _tab == _HistoryTab.tips;

  @override
  bool get asking => _loading;

  @override
  void retry() {
    if (_problem != null) {
      _refresh();
    } else {
      _loadMore(quiet: true);
    }
  }

  /// Once the top is laid out. A list that changes in the same frame keeps its
  /// place by counting days, and ends up away from the top.
  void _catchUpAfterFrame() =>
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _catchUp();
      });

  /// A shorter tab can move the screen to the top without a scroll.
  void _select(_HistoryTab tab) {
    setState(() {
      _tab = tab;
      _chosenIn = ref.read(appStateProvider).accountId;
    });
    planRetry();
    _catchUpAfterFrame();
  }

  /// The screen lives on behind the other tabs. Coming back asks Stripe again:
  /// the list has to say so when the connection is gone by now.
  @override
  void didChangeDependencies() {
    final hidden = !visible;
    super.didChangeDependencies();
    final returned = visible && hidden;
    if (!returned || ref.read(liveSessionProvider) != null) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _refresh();
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  /// Whatever the list says about Stripe may be over when the artist returns.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);
    if (state != AppLifecycleState.resumed ||
        ref.read(liveSessionProvider) != null) {
      return;
    }
    if (_moreFailed) {
      _loadMore();
    } else if (stripeListProblem(ref.read(appStateProvider), _problem) !=
        null) {
      _refresh();
    }
  }

  /// [reset] starts over. With [keep] the list stands until the answer is here,
  /// and with [quiet] nothing says that it is read.
  Future<void> _loadMore(
      {bool reset = false, bool keep = false, bool quiet = false}) async {
    if (_loading) {
      // The artist asks for what is already on its way.
      if (_quiet && !quiet) setState(() => _quiet = false);
      return;
    }
    final requests = ref.read(stripeRequestsProvider);
    final app = ref.read(appStateProvider);
    final jar = app.effectiveTipJar;
    if (jar == null || jar.isDemo) return;
    if (requests == null) return _showStored(null);

    setState(() {
      _loading = true;
      _quiet = quiet;
      if (!quiet) _moreProblem = null;
      if (reset && !keep) _clear();
    });
    // Another band or another key: nobody waits for the old answer.
    bool changed() => ref.read(stripeRequestsProvider) != requests;
    final reader = (reset ? null : _reader) ??
        BandTipReader(requests,
            repo: () => ref.read(accountDataRepositoryProvider),
            bandId: app.accountId,
            patience: kStripePatience,
            wanted: () => mounted && !changed());
    try {
      if (!reset && !_hasMore) return;
      await reader.readMore(_pageSize);
      if (!mounted || changed()) return;
      _moreProblem = null;
      ref.read(stripeKeyProvider.notifier).answered(requests, null);
      // The artist scrolled down while Stripe was asked.
      if (reset && !_canChange) {
        _due = true;
        return;
      }
      setState(() => _showRead(reader));
    } catch (e) {
      if (!mounted) return;
      final problem = stripeProblemOf(e);
      _moreProblem = null;
      ref.read(stripeKeyProvider.notifier).answered(requests, problem);
      if (reset && !_canChange) {
        _due = true;
      } else if (reader.tips.isEmpty && _canChange) {
        _showStored(problem);
      } else {
        setState(() {
          _showRead(reader);
          _moreProblem = problem;
        });
      }
    } finally {
      if (mounted) {
        setState(() => _loading = false);
        // Another key came while the old one was asked, whose answer goes.
        if (changed()) {
          unawaited(_loadMore(reset: true));
        } else {
          _catchUp();
          planRetry();
        }
      }
    }
  }

  void _showRead(BandTipReader reader) {
    _reader = _lastRead = reader;
    _stored = false;
    _problem = null;
    _hasMore = reader.hasMore;
    _show(reader.withStored(_storedTips()));
  }

  /// Further down only what is older than the last tip is added. The rest
  /// waits.
  void _show(List<Tip> tips) {
    if (_canChange) {
      _due = false;
      _tips
        ..clear()
        ..addAll(tips);
      return;
    }
    final shown = {for (final tip in _tips) tip.id};
    final end = _tips.last.createdAt;
    _tips.addAll([
      for (final tip in tips)
        if (!tip.createdAt.isAfter(end) && shown.add(tip.id)) tip,
    ]);
    List<String> ids(List<Tip> tips) => [for (final tip in tips) tip.id];
    if (!listEquals(ids(_tips), ids(tips))) _due = true;
  }

  void _clear() {
    _due = false;
    _reader = null;
    _stored = false;
    _tips.clear();
    _hasMore = true;
    _problem = null;
    _moreProblem = null;
  }

  /// Without an answer of Stripe, the list is what is stored for the band and
  /// what Stripe gave before.
  bool _stored = false;

  List<Tip> _storedTips() => storedCardTips(
      ref.read(accountDataRepositoryProvider),
      ref.read(appStateProvider).accountId);

  void _showStored(StripeProblem? problem) => setState(() {
        _reader = null;
        _stored = true;
        _hasMore = false;
        _problem = problem;
        _show(newestFirst([...?_lastRead?.tips, ..._storedTips()]));
      });

  /// The card tips to list. Without Stripe nobody is asked, and they are the
  /// stored ones of the open band.
  List<Tip> _cardTips(AppState app) =>
      app.demo || app.hasStripe ? _tips : _storedTips();

  bool get _showsLoading => _loading && !_quiet;

  /// What stands above the list when Stripe could not be asked.
  Widget? _line() {
    final app = ref.watch(appStateProvider);
    final problem = stripeListProblem(app, _problem);
    return problem == null
        ? null
        : StripeTipsLine(
            problem: problem,
            empty: _tips.isEmpty,
            onRetry: () => _loadMore(reset: true),
            onNewKey: () => openNewStripeKey(context, app.artist),
          );
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(repoRevisionProvider, (_, _) {
      if (_stored) _showStored(_problem);
      // What is stored for another band can arrive after Stripe's answer.
      if (_reader case final reader?) setState(() => _showRead(reader));
    });
    // Another key, or none: whatever was said about the old one is over.
    // At once, also while the old one is still being asked.
    ref.listen(stripeRequestsProvider, (_, _) {
      _lastRead = null;
      setState(_clear);
      _loadMore(reset: true);
    });
    // A session that just ended likely brought in tips this list hasn't seen —
    // reload from Stripe the moment live mode exits so History isn't stuck on a
    // pre-session snapshot. (History stays mounted in the shell's IndexedStack,
    // so this fires even while the artist is still on the summary screen.)
    ref.listen<LiveState?>(liveSessionProvider, (previous, next) {
      if (previous != null && next == null) _loadMore(reset: true);
    });
    final isRail = AppShellScope.of(context)?.isRail ?? false;
    if (ref.watch(endedAccountProvider) != null) return _buildEnded(isRail);
    final app = ref.watch(appStateProvider);
    final sessions = watchSavedSessions(ref, app.storageId).reversed.toList();
    final jar = app.effectiveTipJar;
    final stripeAllUrl = (jar == null || jar.isDemo)
        ? null
        : jar.stripePaymentsUrl;
    // Each relay-method tab exists for anyone whose jar offers it, and for
    // anyone whose device still remembers tips from it (jar deleted, tips
    // kept). Stripe-only installs keep the familiar two tabs untouched.
    final relayHistory = ref.watch(relayHistoryProvider);
    final relayJar = app.effectiveRelayJar;
    // A relay tab shows when the method is configured now, or when this device
    // still remembers tips from it (jar deleted, tips kept).
    final configured = {
      if (relayJar?.hasMobilePay ?? false) TipMethod.mobilepay,
      if (relayJar?.hasRevolut ?? false) TipMethod.revolut,
      if (relayJar?.hasMonzo ?? false) TipMethod.monzo,
    };
    final relayTabs = _relayTabs
        .where(
          (t) =>
              configured.contains(_tabMethod(t)) ||
              relayHistory.any((d) => d.method == _tabMethod(t)),
        )
        .toSet();
    // Demo mode has no real key but still previews the Stripe tab (with its
    // own explanatory empty state below). Without Stripe the tab lists what is
    // stored, and goes when that is nothing.
    final cardTips = _cardTips(app);
    final showTips = app.demo || app.hasStripe || cardTips.isNotEmpty;
    final tabs = _visibleTabs(relayTabs, showTips);
    // Without a payment method there is no set to start, and every tab after
    // the sets has tips. A band that is still loading may have a method.
    final noMethod =
        !app.connected && !app.switching && app.accountId.isNotEmpty;
    if (!tabs.contains(_tab) || (noMethod && _chosenIn != app.accountId)) {
      _chosenIn = null;
    }
    if (_chosenIn == null) {
      _tab = noMethod && sessions.isEmpty && tabs.length > 1
          ? tabs[1]
          : _HistoryTab.sessions;
    }
    return isRail
        ? _buildDesktop(
            sessions,
            stripeAllUrl,
            relayTabs,
            showTips,
            relayHistory,
          )
        : _buildMobile(
            sessions,
            stripeAllUrl,
            relayTabs,
            showTips,
            relayHistory,
          );
  }

  /// Tabs in fixed left-to-right order (Sessions, then relay methods, then
  /// Stripe last — it's recommended but the least-used tab in practice),
  /// filtered to the ones that currently apply.
  List<_HistoryTab> _visibleTabs(
    Set<_HistoryTab> relayTabs,
    bool showTips,
  ) => [
    _HistoryTab.sessions,
    ..._relayTabs.where(relayTabs.contains),
    if (showTips) _HistoryTab.tips,
  ];

  String _tabLabel(
    BuildContext context,
    _HistoryTab t,
    Set<_HistoryTab> relayTabs,
  ) {
    final method = _tabMethod(t);
    if (method != null) return method.label;
    return switch (t) {
      _HistoryTab.sessions => context.s.t('history.tab_sessions'),
      // 'Stripe' only makes sense next to a relay tab — alone it stays
      // 'Tips', so Stripe-only users see no churn.
      _ => relayTabs.isNotEmpty
          ? 'Stripe'
          : context.s.t('history.tab_tips'),
    };
  }

  // -------------------------------------------------------------- stats ---

  /// Counts sets only, as [_statsNote] says. Sets in several currencies are
  /// added up in the currency of the newest one.
  ({String allTime, String tips, String sessions, String avg}) _stats(
    List<LiveSession> sessions,
  ) {
    final currency = sessions.isNotEmpty
        ? sessions.first.currency
        : ref.read(appStateProvider).currency;
    final rates = ref.read(fxRatesProvider);
    var total = 0;
    var tips = 0;
    var converted = false;
    for (final s in sessions) {
      if (s.count == 0) continue;
      tips += s.count;
      final sameCurrency = s.currency.toLowerCase() == currency.toLowerCase();
      total += sameCurrency
          ? s.totalMinor
          : rates?.convertMinor(s.totalMinor, s.currency, currency) ?? 0;
      converted = converted || !sameCurrency || s.isMixedCurrency;
    }
    return (
      allTime: formatAmount(total, currency, approximate: converted),
      tips: '$tips',
      sessions: '${sessions.length}',
      avg: formatAmount(
        tips == 0 ? 0 : total ~/ tips,
        currency,
        approximate: converted,
      ),
    );
  }

  Widget _statsNote() => Text(
    context.s.t('history.stats_note'),
    style: TextStyle(
      fontFamily: kFontBody,
      fontSize: 12.5,
      height: 1.4,
      color: context.lt.textMuted,
    ),
  );

  // ------------------------------------------------------------- mobile ---

  /// The sets and tips of an account that needs a new sign-in cannot be read,
  /// and "0" would be wrong.
  Widget _buildEnded(bool isRail) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: isRail
                ? const EdgeInsets.fromLTRB(40, 36, 40, 0)
                : const EdgeInsets.fromLTRB(20, 14, 20, 0),
            child: Text(
              context.s.t('history.title'),
              style: outfitStyle(isRail ? 32 : 20, context.lt.text,
                  weight: isRail ? FontWeight.w800 : FontWeight.w700),
            ),
          ),
          const Expanded(child: SignedOutBody()),
        ],
      );

  Widget _buildMobile(
    List<LiveSession> sessions,
    String? stripeAllUrl,
    Set<_HistoryTab> relayTabs,
    bool showTips,
    List<Tip> relayHistory,
  ) {
    final c = context.lt;
    final stats = _stats(sessions);
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 640),
        child: RefreshIndicator(
          onRefresh: () => _loadMore(reset: true),
          child: ListView(
            controller: _scrollController,
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
            children: [
              // One entry of the list. After a jump to the top, Flutter moves
              // the screen once for each entry above that is not built, and
              // stops after ten.
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: 56),
                    // The link goes under the title where both do not fit.
                    child: Wrap(
                      alignment: WrapAlignment.spaceBetween,
                      runAlignment: WrapAlignment.center,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: 8,
                      children: [
                        Text(
                          context.s.t('history.title'),
                          style: outfitStyle(20, c.text, weight: FontWeight.w700),
                        ),
                        if (_tab == _HistoryTab.tips && stripeAllUrl != null)
                          _ViewInStripeButton(stripeAllUrl),
                      ],
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Expanded(
                        child: LtStatCard(
                          label: context.s.t('history.stat_all_time_short'),
                          value: stats.allTime,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: LtStatCard(
                          label: context.s.t('history.stat_tips'),
                          value: stats.tips,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: LtStatCard(
                          label: context.s.t('history.stat_sessions'),
                          value: stats.sessions,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  _statsNote(),
                  const SizedBox(height: 14),
                  LtSegmented<_HistoryTab>(
                    values: _visibleTabs(relayTabs, showTips),
                    selected: _tab,
                    onChanged: _select,
                    labelOf: (t) => _tabLabel(context, t, relayTabs),
                  ),
                  const SizedBox(height: 14),
                ],
              ),
              if (_tab == _HistoryTab.tips) ...[
                ..._tipGroups(),
              ] else if (_tabMethod(_tab) case final method?)
                ..._relayGroups(relayHistory, method)
              else
                ..._sessionCards(sessions),
            ],
          ),
        ),
      ),
    );
  }

  // ------------------------------------------------------------ desktop ---

  Widget _buildDesktop(
    List<LiveSession> sessions,
    String? stripeAllUrl,
    Set<_HistoryTab> relayTabs,
    bool showTips,
    List<Tip> relayHistory,
  ) {
    final c = context.lt;
    final app = ref.watch(appStateProvider);
    final stats = _stats(sessions);
    return SingleChildScrollView(
      controller: _scrollController,
      padding: const EdgeInsets.fromLTRB(40, 36, 40, 36),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1160),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Text(
                    context.s.t('history.title'),
                    style: outfitStyle(32, c.text, weight: FontWeight.w800),
                  ),
                  const Spacer(),
                  if (_tab == _HistoryTab.tips &&
                      !app.demo &&
                      stripeAllUrl != null)
                    _ViewInStripeButton(stripeAllUrl),
                ],
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: LtStatCard(
                      label: context.s.t('history.stat_all_time'),
                      value: stats.allTime,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: LtStatCard(
                      label: context.s.t('history.stat_tips'),
                      value: stats.tips,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: LtStatCard(
                      label: context.s.t('history.stat_sessions'),
                      value: stats.sessions,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: LtStatCard(
                      label: context.s.t('history.stat_avg'),
                      value: stats.avg,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              _statsNote(),
              const SizedBox(height: 24),
              LtSegmented<_HistoryTab>(
                values: _visibleTabs(relayTabs, showTips),
                selected: _tab,
                onChanged: _select,
                labelOf: (t) => _tabLabel(context, t, relayTabs),
              ),
              const SizedBox(height: 24),
              if (_tab == _HistoryTab.tips)
                _TipsTable(
                  title: relayTabs.isNotEmpty
                      ? 'Stripe'
                      : context.s.t('history.tab_tips'),
                  demo: app.demo,
                  tips: _cardTips(app),
                  loading: app.hasStripe && _showsLoading,
                  hasMore: app.hasStripe && _hasMore,
                  line: app.hasStripe ? _line() : null,
                  moreFailed: app.hasStripe && _moreFailed,
                  onLoadMore: _loadMore,
                )
              else if (_tabMethod(_tab) case final method?)
                _RelayTable(
                  title: method.label,
                  method: method,
                  tips: _byMethod(relayHistory, method),
                )
              else if (sessions.isEmpty)
                Text(
                  context.s.t('history.sessions_empty'),
                  style: TextStyle(
                    fontFamily: kFontBody,
                    fontSize: 13.5,
                    color: c.textSecondary,
                  ),
                )
              else
                Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (final s in sessions) ...[
                      _SessionCard(
                        session: s,
                        onTap: () => _openSessionDetail(context, s),
                      ),
                      const SizedBox(height: 12),
                    ],
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }

  // -------------------------------------------------- tips grouping ---

  List<Widget> _tipGroups() {
    final c = context.lt;
    final app = ref.watch(appStateProvider);

    if (app.demo) {
      return [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 24),
          child: Text(
            context.s.t('history.demo_no_stripe'),
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: kFontBody,
              fontSize: 13.5,
              height: 1.5,
              color: c.textSecondary,
            ),
          ),
        ),
      ];
    }
    if (!app.hasStripe) return _dayGroupedTiles(_cardTips(app));
    final line = _line();
    if (_tips.isEmpty && line != null) return [line];
    if (_tips.isEmpty && !_showsLoading && !_hasMore) {
      return [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 24),
          child: Text(
            context.s.t('history.tips_empty'),
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: kFontBody,
              fontSize: 13.5,
              color: c.textSecondary,
            ),
          ),
        ),
      ];
    }

    final widgets = [?line, ..._dayGroupedTiles(_tips)];

    if (_moreFailed && !_showsLoading) {
      widgets.add(_RetryMore(onTap: _loadMore));
    } else if (_showsLoading) {
      widgets.add(
        const Padding(
          padding: EdgeInsets.all(16),
          child: Center(child: CircularProgressIndicator(strokeWidth: 2.5)),
        ),
      );
    } else if (_hasMore) {
      widgets.add(_LoadMore(onTap: _loadMore));
    }
    return widgets;
  }

  /// [tips] (newest first) as day-labelled cards of [TipTile]s —
  /// the shared body of the Stripe and tip-page mobile lists.
  List<Widget> _dayGroupedTiles(List<Tip> tips) {
    final c = context.lt;
    final widgets = <Widget>[];
    List<Tip> group = [];
    String? groupLabel;

    void flush() {
      if (group.isEmpty) return;
      final rows = group;
      widgets
        ..add(
          Padding(
            padding: const EdgeInsets.fromLTRB(2, 8, 2, 8),
            child: LtSectionLabel(groupLabel!),
          ),
        )
        ..add(
          LtCard(
            radius: 16,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            child: Column(
              children: [
                for (var i = 0; i < rows.length; i++) ...[
                  if (i > 0) Divider(height: 1, color: c.divider),
                  TipTile(
                    tip: rows[i],
                    showTime: true,
                    // Null for tip-page tips (no Stripe transaction to open) —
                    // the row stays inert instead of tappable-but-dead.
                    onTap: _stripeTap(rows[i]),
                  ),
                ],
              ],
            ),
          ),
        );
      group = [];
    }

    for (final d in tips) {
      final label = _dayLabel(context, d.createdAt);
      if (label != groupLabel) {
        flush();
        groupLabel = label;
      }
      group.add(d);
    }
    flush();
    return widgets;
  }

  // --------------------------------------------------- tip-page history ---

  List<Tip> _byMethod(List<Tip> tips, TipMethod method) =>
      tips.where((d) => d.method == method).toList();

  List<Widget> _relayGroups(List<Tip> relayHistory, TipMethod method) {
    final c = context.lt;
    final tips = _byMethod(relayHistory, method);
    if (tips.isEmpty) {
      return [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 24),
          child: Text(
            _relayHistoryEmpty(context, method),
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: kFontBody,
              fontSize: 13.5,
              height: 1.5,
              color: c.textSecondary,
            ),
          ),
        ),
      ];
    }
    return [
      Padding(
        padding: const EdgeInsets.fromLTRB(2, 4, 2, 4),
        child: Text(
          _relayHistoryNote(context),
          style: TextStyle(
            fontFamily: kFontBody,
            fontSize: 12.5,
            height: 1.4,
            color: c.textMuted,
          ),
        ),
      ),
      ..._dayGroupedTiles(tips),
    ];
  }

  String _dayLabel(BuildContext context, DateTime time) {
    final now = DateTime.now();
    final day = DateTime(time.year, time.month, time.day);
    final today = DateTime(now.year, now.month, now.day);
    if (day == today) return context.s.t('history.tonight');
    if (day == today.subtract(const Duration(days: 1))) {
      return context.s.t('history.yesterday');
    }
    return DateFormat('EEEE, MMM d').format(time);
  }

  // ------------------------------------------------------------ sessions ---

  List<Widget> _sessionCards(List<LiveSession> sessions) {
    final c = context.lt;
    if (sessions.isEmpty) {
      return [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 24),
          child: Text(
            context.s.t('history.sessions_empty'),
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: kFontBody,
              fontSize: 13.5,
              color: c.textSecondary,
            ),
          ),
        ),
      ];
    }
    return [
      for (final s in sessions) ...[
        _SessionCard(session: s, onTap: () => _openSessionDetail(context, s)),
        const SizedBox(height: 12),
      ],
    ];
  }

  /// The dedicated session page (#67), where the bottom sheet used to be.
  /// Root-bound: the page describes THIS profile's history, so an
  /// account/profile switch pops it instead of leaving one band's night
  /// rendered over another's world (#48).
  void _openSessionDetail(BuildContext context, LiveSession session) {
    Navigator.of(context).push(
      RootBoundRoute<void>(
        builder: (_) => SessionDetailScreen(session: session),
      ),
    );
  }
}

/// Width of the trailing open-in-Stripe icon column — shared by the header
/// spacer and the rows so the money column stays aligned above and below.
const double _kStripeColWidth = 32;

/// FAN · MESSAGE · WHEN · AMOUNT (+ trailing ↗ spacer) — the header row the
/// Stripe and tip-page desktop tables share, so their columns line up.
class _TableHeader extends StatelessWidget {
  const _TableHeader();

  @override
  Widget build(BuildContext context) {
    final c = context.lt;

    Widget cell(String text, {int flex = 1, TextAlign? align}) => Expanded(
      flex: flex,
      child: Text(
        text.toUpperCase(),
        textAlign: align,
        style: outfitStyle(
          11,
          c.textMuted,
          weight: FontWeight.w700,
          letterSpacing: 1,
        ),
      ),
    );

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          cell(context.s.t('history.col_fan'), flex: 5),
          cell(context.s.t('history.col_message'), flex: 8),
          cell(context.s.t('history.col_when'), flex: 3),
          cell(
            context.s.t('history.col_amount'),
            flex: 2,
            align: TextAlign.right,
          ),
          const SizedBox(width: _kStripeColWidth),
        ],
      ),
    );
  }
}

/// The end of a list whose next page did not come.
class _RetryMore extends StatelessWidget {
  const _RetryMore({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(top: 8),
        child: Center(
          child: TextButton(
            onPressed: onTap,
            child: Text(context.s.t('stripe.late.retry')),
          ),
        ),
      );
}

/// There is more, and the list does not go on by itself.
class _LoadMore extends StatelessWidget {
  const _LoadMore({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(top: 8),
        child: Center(
          child: TextButton(
            onPressed: onTap,
            child: Text(context.s.t('history.load_more')),
          ),
        ),
      );
}

/// Desktop tips table: FAN · MESSAGE · WHEN · AMOUNT · ↗ (Stripe link).
class _TipsTable extends StatelessWidget {
  const _TipsTable({
    required this.title,
    required this.demo,
    required this.tips,
    required this.loading,
    required this.hasMore,
    required this.line,
    required this.moreFailed,
    required this.onLoadMore,
  });

  /// 'Tips' alone; 'Stripe' when the tip-page table sits below it.
  final String title;

  final bool demo;
  final List<Tip> tips;
  final bool loading;
  final bool hasMore;

  /// What stands above the list when Stripe could not be asked.
  final Widget? line;

  /// The next page did not come.
  final bool moreFailed;
  final VoidCallback onLoadMore;

  @override
  Widget build(BuildContext context) {
    final c = context.lt;

    return LtCard(
      radius: 24,
      padding: const EdgeInsets.fromLTRB(26, 22, 26, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(title, style: outfitStyle(17, c.text, weight: FontWeight.w700)),
          const SizedBox(height: 12),
          if (demo)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 16),
              child: Text(
                context.s.t('history.demo_no_stripe_inline'),
                style: TextStyle(
                  fontFamily: kFontBody,
                  fontSize: 13.5,
                  height: 1.5,
                  color: c.textSecondary,
                ),
              ),
            )
          else ...[
            const _TableHeader(),
            Divider(height: 1, color: c.border),
            ?line,
            if (tips.isEmpty && !loading && !hasMore && line == null)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 20),
                child: Text(
                  context.s.t('history.tips_empty'),
                  style: TextStyle(
                    fontFamily: kFontBody,
                    fontSize: 13.5,
                    color: c.textSecondary,
                  ),
                ),
              ),
            for (var i = 0; i < tips.length; i++) ...[
              if (i > 0) Divider(height: 1, color: c.divider),
              _TableRow(
                tip: tips[i],
                onTap: _stripeTap(tips[i]),
              ),
            ],
            if (loading)
              const Padding(
                padding: EdgeInsets.all(14),
                child: Center(
                  child: CircularProgressIndicator(strokeWidth: 2.5),
                ),
              )
            else if (moreFailed)
              _RetryMore(onTap: onLoadMore)
            else if (hasMore)
              _LoadMore(onTap: onLoadMore),
          ],
        ],
      ),
    );
  }
}

/// Desktop table for one relay method's (Revolut or MobilePay) device-local
/// archive. Same columns as the Stripe table; the trailing link column stays
/// empty — these tips have no Stripe transaction to open.
class _RelayTable extends StatelessWidget {
  const _RelayTable({
    required this.title,
    required this.method,
    required this.tips,
  });

  final String title;
  final TipMethod method;

  /// Newest first, already filtered to [method].
  final List<Tip> tips;

  @override
  Widget build(BuildContext context) {
    final c = context.lt;
    return LtCard(
      radius: 24,
      padding: const EdgeInsets.fromLTRB(26, 22, 26, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(title, style: outfitStyle(17, c.text, weight: FontWeight.w700)),
          const SizedBox(height: 4),
          Text(
            _relayHistoryNote(context),
            style: TextStyle(
              fontFamily: kFontBody,
              fontSize: 12.5,
              height: 1.4,
              color: c.textMuted,
            ),
          ),
          const SizedBox(height: 12),
          if (tips.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 16),
              child: Text(
                _relayHistoryEmpty(context, method),
                style: TextStyle(
                  fontFamily: kFontBody,
                  fontSize: 13.5,
                  height: 1.5,
                  color: c.textSecondary,
                ),
              ),
            )
          else ...[
            const _TableHeader(),
            Divider(height: 1, color: c.border),
            for (var i = 0; i < tips.length; i++) ...[
              if (i > 0) Divider(height: 1, color: c.divider),
              _TableRow(
                tip: tips[i],
                // Always null here (no dashboard link) — kept as the shared
                // helper so the row logic stays identical to the Stripe table.
                onTap: _stripeTap(tips[i]),
              ),
            ],
          ],
        ],
      ),
    );
  }
}

class _TableRow extends StatelessWidget {
  const _TableRow({required this.tip, this.onTap});

  final Tip tip;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.lt;
    final anonymous = tip.name == null || tip.name!.trim().isEmpty;
    final row = Padding(
      padding: const EdgeInsets.symmetric(vertical: 11),
      child: Row(
        children: [
          Expanded(
            flex: 5,
            child: Row(
              children: [
                InitialAvatar(
                  name: tip.displayName,
                  anonymous: anonymous,
                  size: 32,
                ),
                const SizedBox(width: 10),
                Flexible(
                  child: Text(
                    tip.displayName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontFamily: kFontBody,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: c.text,
                    ),
                  ),
                ),
                if (tip.method != TipMethod.stripe) ...[
                  const SizedBox(width: 6),
                  MethodBadge(tip.method),
                ],
                if (tip.inPerson) ...[
                  const SizedBox(width: 6),
                  const InPersonTag(),
                ],
                if (!tip.verified) ...[
                  const SizedBox(width: 6),
                  const UnverifiedTag(),
                ],
                if (!tip.viaService) ...[
                  const SizedBox(width: 6),
                  const ExternalTag(),
                ],
              ],
            ),
          ),
          Expanded(
            flex: 8,
            child: Padding(
              padding: const EdgeInsets.only(right: 12),
              child: Text(
                tip.hasMessage ? tip.message!.trim() : '—',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontFamily: kFontBody,
                  fontSize: 13.5,
                  color: tip.hasMessage ? c.textSecondary : c.textFaint,
                ),
              ),
            ),
          ),
          Expanded(
            flex: 3,
            child: Text(
              _when(context, tip.createdAt),
              style: TextStyle(
                fontFamily: kFontBody,
                fontSize: 12.5,
                color: c.textMuted,
              ),
            ),
          ),
          Expanded(
            flex: 2,
            child: Text(
              formatAmount(tip.amountMinor, tip.currency),
              textAlign: TextAlign.right,
              style: outfitStyle(15, c.accent, weight: FontWeight.w700),
            ),
          ),
          SizedBox(
            width: _kStripeColWidth,
            child: onTap == null
                ? null
                : Center(
                    child: Icon(
                      Icons.open_in_new_rounded,
                      size: 16,
                      color: c.textMuted,
                    ),
                  ),
          ),
        ],
      ),
    );
    if (onTap == null) return row;
    return InkWell(onTap: onTap, child: row);
  }

  String _when(BuildContext context, DateTime time) {
    final now = DateTime.now();
    final sameDay =
        time.year == now.year && time.month == now.month && time.day == now.day;
    return sameDay
        ? context.s.t('history.today_at', {
            'time': DateFormat('HH:mm').format(time),
          })
        : DateFormat('MMM d').format(time);
  }
}

class _SessionCard extends StatelessWidget {
  const _SessionCard({required this.session, required this.onTap});

  final LiveSession session;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.lt;
    final pct = session.goalMinor <= 0
        ? 0
        : (session.totalMinor / session.goalMinor * 100).round();
    final reached = session.goalReached;
    final now = DateTime.now();
    final started = session.startedAt;
    final sameDay =
        started.year == now.year &&
        started.month == now.month &&
        started.day == now.day;
    final dayLabel = sameDay
        ? context.s.t('history.tonight')
        : DateFormat('MMM d').format(started);

    return LtCard(
      radius: 18,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      onTap: onTap,
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Flexible(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          formatAmount(
                      session.totalMinor,
                      session.currency,
                      approximate: session.isMixedCurrency,
                    ),
                          style: moneyStyle(22, c.text, height: 1.1),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    if (session.goalMinor > 0)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: reached ? c.successContainer : c.chip,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          session.bankedJars > 0
                              ? context.s.t('history.session_pct_jars', {
                                  'pct': pct,
                                  'jars': session.bankedJars,
                                })
                              : '$pct%',
                          style: outfitStyle(
                            11,
                            reached ? c.onSuccessContainer : c.textSecondary,
                            weight: FontWeight.w700,
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  context.s.t(sessionMetaKey(session.count), {
                    'date': dayLabel,
                    'count': session.count,
                    'duration': formatDuration(
                      session.elapsed(session.endedAt),
                    ),
                  }),
                  style: TextStyle(
                    fontFamily: kFontBody,
                    fontSize: 12.5,
                    color: c.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          Icon(Icons.chevron_right_rounded, size: 22, color: c.textMuted),
        ],
      ),
    );
  }
}
