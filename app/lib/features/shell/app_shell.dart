import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme.dart';
import '../../l10n/app_localizations.dart';
import '../../widgets/profile_switcher.dart';
import '../../state/auth_providers.dart';
import '../../state/live_session_controller.dart';
import '../../state/new_flow.dart';
import '../../state/news.dart';
import '../../state/providers.dart';
import '../../state/set_settler.dart' show askFirestoreProvider;
import '../../widgets/live_session_banner.dart';
import '../../widgets/lt_ui.dart';
import '../account/terms_notice_gate.dart';
import '../first_start/start_widgets.dart';
import '../history/history_screen.dart';
import '../home/home_screen.dart';
import '../home/setup_home_screen.dart';
import '../news/news_gate.dart';
import '../notifications/notifications_bell.dart';
import '../poster/poster_screen.dart';
import '../requests/requests_screen.dart';
import '../settings/settings_screen.dart';
import '../stripe/stripe_added_notice.dart';
import '../stripe/stripe_key_sheet.dart';

/// Above this width the bottom tab bar becomes a 240px side rail.
const double kRailBreakpoint = 940;

/// Set from outside the shell (e.g. jar-setup success → Poster) to land on
/// a specific tab; the shell consumes and clears it.
final shellTabRequestProvider = NotifierProvider<ShellTabRequest, ShellTab?>(
  ShellTabRequest.new,
);

class ShellTabRequest extends Notifier<ShellTab?> {
  @override
  ShellTab? build() => null;

  void request(ShellTab tab) => state = tab;

  void clear() => state = null;
}

enum ShellTab {
  home('Home', Icons.home_rounded, Icons.home_outlined),
  history('History', Icons.receipt_long_rounded, Icons.receipt_long_outlined),
  // In nav only while the band's song-request feature is enabled — the
  // build() below filters it out otherwise (a dead queue tab teaches
  // nothing). Enum order is the IndexedStack index, so it sits here for
  // good whatever the filter says.
  requests('Requests', Icons.queue_music_rounded, Icons.queue_music_outlined),
  // Poster still lives in the shell (so the bottom nav / rail stay visible while
  // you design it), but it has no nav item of its own — it's reached only from
  // Home's tip-link "Poster" button. inNav: false keeps it out of the bars.
  poster('Poster', Icons.print_rounded, Icons.print_outlined, inNav: false),
  settings('Settings', Icons.settings_rounded, Icons.settings_outlined);

  const ShellTab(
    this.label,
    this.activeIcon,
    this.inactiveIcon, {
    this.inNav = true,
  });
  final String label;
  final IconData activeIcon;
  final IconData inactiveIcon;

  /// Whether this tab appears in the bottom bar / side rail.
  final bool inNav;

  /// The tabs that get a nav item (everything but the poster designer).
  static List<ShellTab> get navTabs => values.where((t) => t.inNav).toList();
}

/// Lets any tab switch tabs (Home's "View all" → History, …) and tells
/// screens whether the side rail (vs the bottom tab bar) is showing.
class AppShellScope extends InheritedWidget {
  const AppShellScope({
    super.key,
    required this.select,
    required this.isRail,
    required super.child,
  });

  final void Function(ShellTab) select;

  /// true → 240px side rail is visible; screens skip their own logo bar.
  final bool isRail;

  static AppShellScope? of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AppShellScope>();

  @override
  bool updateShouldNotify(AppShellScope oldWidget) =>
      oldWidget.isRail != isRail;
}

/// The signed-in shell: Home · History · Poster · Settings behind a bottom
/// tab bar (phones) or a side rail (tablets / desktop).
class AppShell extends ConsumerStatefulWidget {
  const AppShell({super.key});

  @override
  ConsumerState<AppShell> createState() => _AppShellState();
}

class _AppShellState extends ConsumerState<AppShell> {
  ShellTab _tab = ShellTab.home;

  /// Tabs are built on first visit and then kept alive in the stack —
  /// Poster's PDF preview shouldn't render before anyone asks for it.
  final _visited = <ShellTab>{ShellTab.home};

  @override
  void initState() {
    super.initState();
    // A tab may have been requested before this shell mounted
    // (jar-setup success → Poster).
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final requested = ref.read(shellTabRequestProvider);
      if (requested != null) {
        _select(requested);
        ref.read(shellTabRequestProvider.notifier).clear();
      }
    });
  }

  void _select(ShellTab tab) {
    if (_tab != tab || !_visited.contains(tab)) {
      setState(() {
        _tab = tab;
        _visited.add(tab);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<ShellTab?>(shellTabRequestProvider, (previous, next) {
      if (next != null) {
        _select(next);
        ref.read(shellTabRequestProvider.notifier).clear();
      }
    });
    // A profile with no payment method still gets the shell — that is the
    // whole point (see SetupHomeScreen): the switcher, Settings and sign-out
    // must stay reachable from every "nothing set up yet" state. The poster
    // has nothing to show for such a profile, so it steps aside until there is
    // a jar to show, and History does until there is a tip.
    final connected = ref.watch(appStateProvider.select((s) => s.connected));
    // While the active profile is still resolving we do NOT yet know whether it
    // has a payment method, so we must not render SetupHomeScreen: that is the
    // ~1s flash of the empty-setup card on open / sign-in. Two AppState-visible
    // signals say "still resolving": a sign-in or profile switch is loading its
    // keychain secrets (`switching`), and a cold cloud mirror has not yet named
    // the active band (empty `accountId` — the holding-pattern shell RootGate
    // mounts until the first snapshot lands). `connected` starts false in both,
    // then flips true once the secrets/jars are in. Only a RESOLVED,
    // still-unconnected profile is genuinely "nothing set up yet".
    final resolving = ref.watch(
        appStateProvider.select((s) => s.switching || s.accountId.isEmpty));
    // The Requests tab exists only for bands that turned the feature on —
    // everyone else keeps yesterday's nav. Selection survives the filter:
    // `tab` falls back to Home when the current tab leaves the set.
    final newFlow = ref.watch(newFlowProvider);
    final takesRequests =
        ref.watch(appStateProvider.select((s) => s.takesSongRequests));
    // Fans may have paid for songs before the page went away in a set.
    final requestsInSet = newFlow &&
        ref.watch(liveSessionProvider.select((live) =>
            live != null &&
            (live.session.requestsOpen ||
                live.session.tips.any((tip) => tip.songId != null))));
    final requestsEnabled = requestsInSet ||
        (newFlow
            ? ref.watch(appStateProvider.select((s) => s.offersSongs))
            : takesRequests);
    // Show the full nav while resolving too: a resolving shell almost always
    // lands connected (you don't reach AppShell resolving a profile with no
    // bands — that routes to the picker), so keeping the full bar avoids
    // flashing the reduced Home+Settings pair before the rest snap in.
    final tabs = connected || resolving
        ? [
            for (final t in ShellTab.navTabs)
              if (t != ShellTab.requests || requestsEnabled) t,
          ]
        : [
            ShellTab.home,
            if (watchHasStoredTips(ref)) ShellTab.history,
            if (requestsInSet) ShellTab.requests,
            ShellTab.settings,
          ];
    final tab = tabs.contains(_tab) ? _tab : ShellTab.home;
    final stack = IndexedStack(
      index: tab.index,
      children: [
        for (final t in ShellTab.values)
          if (_visited.contains(t) && (connected || tabs.contains(t)))
            switch (t) {
              // Connected (a real payment method, or demo) always wins — demo
              // runs with an empty accountId, so it must be checked before
              // `resolving`. Otherwise, a still-resolving profile shows a
              // neutral loader, and only a resolved, unconnected one is the
              // genuine "nothing set up yet" that SetupHomeScreen answers.
              ShellTab.home => connected
                ? const HomeScreen()
                : resolving
                    ? const _HomeLoading()
                    : const SetupHomeScreen(),
              ShellTab.history => const HistoryScreen(),
              ShellTab.requests => const RequestsScreen(),
              ShellTab.poster => const PosterScreen(),
              ShellTab.settings => const SettingsScreen(),
            }
          else
            const SizedBox.shrink(),
      ],
    );
    // The account-is-live-elsewhere banner sits above every tab: whatever
    // the artist is doing here, the running session is one tap away.
    final quietHome = tab == ShellTab.home &&
        ref.watch(liveSessionProvider.select((live) => live == null));
    final body = Column(
      children: [
        const LiveSessionBanner(),
        StripeUnfitNotice(active: quietHome),
        StripeAddedNotice(active: quietHome),
        Expanded(child: stack),
      ],
    );

    // Important news nobody has opened yet waits behind Settings.
    final unreadNews = ref.watch(
        unreadImportantNewsProvider.select((news) => news.isNotEmpty));
    final dotted = {if (unreadNews) ShellTab.settings};

    return TermsNoticeGate(child: NewsGate(child: LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= kRailBreakpoint;
        if (wide) {
          return AppShellScope(
            select: _select,
            isRail: true,
            child: Scaffold(
              body: SafeArea(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _SideRail(
                        tab: tab,
                        tabs: tabs,
                        dotted: dotted,
                        onSelect: _select),
                    Expanded(child: body),
                  ],
                ),
              ),
            ),
          );
        }
        return AppShellScope(
          select: _select,
          isRail: false,
          child: Scaffold(
            body: SafeArea(bottom: false, child: body),
            bottomNavigationBar:
                _BottomTabBar(
                    tab: tab, tabs: tabs, dotted: dotted, onSelect: _select),
          ),
        );
      },
    )));
  }
}

/// The neutral placeholder the Home tab shows while the active profile is
/// still resolving — a sign-in / switch loading its keychain secrets, or a
/// cold cloud mirror that has not yet named the active band. It stands in for
/// HomeScreen / SetupHomeScreen until we actually KNOW which of the two is
/// right, so the "no payment method yet" setup card never flashes on open.
/// A body widget, not a Scaffold: it renders inside the shell's own Scaffold,
/// exactly where SetupHomeScreen would.
///
/// The new flow says after a while what it waits for: without internet a
/// browser has no copy of the profiles and nothing else to show.
class _HomeLoading extends ConsumerStatefulWidget {
  const _HomeLoading();

  @override
  ConsumerState<_HomeLoading> createState() => _HomeLoadingState();
}

class _HomeLoadingState extends ConsumerState<_HomeLoading> {
  static const _again = Duration(seconds: 2);

  late Timer _patience;
  bool _long = false;

  /// How often our server gave no answer, one after the other. One is a slow
  /// connection, two are none.
  int _missed = 0;

  @override
  void initState() {
    super.initState();
    _patience = Timer(const Duration(seconds: 4), () {
      if (!mounted) return;
      setState(() => _long = true);
      unawaited(_ask());
    });
  }

  Future<void> _ask() async {
    final db = ref.read(firestoreProvider);
    if (db == null || !ref.read(newFlowProvider)) return;
    var missed = 0;
    try {
      await ref.read(askFirestoreProvider)(db);
    } catch (_) {
      missed = _missed + 1;
    }
    if (!mounted) return;
    if (missed != _missed) setState(() => _missed = missed);
    _patience = Timer(_again, () => unawaited(_ask()));
  }

  @override
  void dispose() {
    _patience.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.lt;
    final s = context.s;
    final circle = SizedBox(
      width: 28,
      height: 28,
      child: CircularProgressIndicator(strokeWidth: 2.5, color: c.accent),
    );
    // Only the account can be out of reach, not a profile of this phone.
    final waits = _long &&
        ref.watch(newFlowProvider) &&
        ref.watch(appStateProvider.select((app) => app.accountId.isEmpty));
    if (!waits) return Center(child: circle);
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(28),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Column(
            children: [
              circle,
              const SizedBox(height: 20),
              if (_missed < 2)
                StartHeading(s.t('start.waiting.slow'), centered: true)
              else ...[
                StartHeading(s.t('start.waiting.title'), centered: true),
                StartLead(s.t('start.waiting.body'), centered: true),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _BottomTabBar extends StatelessWidget {
  const _BottomTabBar({
    required this.tab,
    required this.tabs,
    required this.dotted,
    required this.onSelect,
  });

  final ShellTab tab;

  /// The nav items to show — the full set, or Home + Settings while this
  /// profile has no payment method, with History when it has tips.
  final List<ShellTab> tabs;

  /// The tabs with something unread behind them.
  final Set<ShellTab> dotted;
  final ValueChanged<ShellTab> onSelect;

  static const _fontSize = 11.0;
  static const _wordGap = 2.0;

  static TextStyle _style(Color color, {bool active = true}) => outfitStyle(
        _fontSize,
        color,
        weight: active ? FontWeight.w600 : FontWeight.w500,
      );

  /// The words follow the text size of the phone, as far as the longest one
  /// fits a tab that is [width] wide. Normal text is never changed.
  TextScaler _wordScaler(BuildContext context, double width) {
    final scaler = MediaQuery.textScalerOf(context);
    final wanted = scaler.scale(_fontSize);
    if (wanted <= _fontSize) return scaler;
    var widest = 0.0;
    for (final t in tabs) {
      final word = measureText(
          context, context.s.t('shell.tab_${t.name}'), _style(context.lt.text));
      widest = math.max(widest, word.width);
      word.dispose();
    }
    final room = width - 2 * _wordGap;
    if (widest <= room) return scaler;
    return TextScaler.linear(wanted / _fontSize * room / widest);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.lt;
    return Container(
      decoration: BoxDecoration(
        color: c.card,
        border: Border(top: BorderSide(color: c.border)),
      ),
      child: SafeArea(
        top: false,
        child: LayoutBuilder(builder: (context, box) {
          final scaler = _wordScaler(context, box.maxWidth / tabs.length);
          return ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 68),
            child: IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final t in tabs)
                    Expanded(
                      child: InkWell(
                        onTap: () => onSelect(t),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 3),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 3,
                                ),
                                decoration: BoxDecoration(
                                  color: t == tab
                                      ? c.accentSoft
                                      : Colors.transparent,
                                  borderRadius: BorderRadius.circular(999),
                                ),
                                child: LtUnreadDot(
                                  unread: dotted.contains(t),
                                  semanticLabel: context.s.t('news.title'),
                                  child: Icon(
                                    t == tab ? t.activeIcon : t.inactiveIcon,
                                    size: 22,
                                    color: t == tab ? c.accent : c.textMuted,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                context.s.t('shell.tab_${t.name}'),
                                textScaler: scaler,
                                style: _style(t == tab ? c.accent : c.textMuted,
                                    active: t == tab),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          );
        }),
      ),
    );
  }
}

class _SideRail extends ConsumerWidget {
  const _SideRail({
    required this.tab,
    required this.tabs,
    required this.dotted,
    required this.onSelect,
  });

  final ShellTab tab;
  final List<ShellTab> tabs;

  /// The tabs with something unread behind them.
  final Set<ShellTab> dotted;
  final ValueChanged<ShellTab> onSelect;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.lt;

    return Container(
      width: 240,
      decoration: BoxDecoration(
        color: c.card,
        border: Border(right: BorderSide(color: c.border)),
      ),
      padding: const EdgeInsets.fromLTRB(16, 24, 16, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Row(
              children: [
                const LtLogoMark(size: 34),
                const SizedBox(width: 10),
                Text(
                  'live.tips',
                  style: outfitStyle(18, c.text, weight: FontWeight.w700),
                ),
                const Spacer(),
                const NotificationsBell(),
              ],
            ),
          ),
          const SizedBox(height: 16),
          const Align(alignment: Alignment.centerLeft, child: BandChip()),
          const SizedBox(height: 16),
          for (final t in tabs)
            Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Material(
                color: t == tab ? c.accentSoft : Colors.transparent,
                borderRadius: BorderRadius.circular(12),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: () => onSelect(t),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 11,
                    ),
                    child: Row(
                      children: [
                        LtUnreadDot(
                          unread: dotted.contains(t),
                          semanticLabel: context.s.t('news.title'),
                          child: Icon(
                            t == tab ? t.activeIcon : t.inactiveIcon,
                            size: 21,
                            color: t == tab ? c.accent : c.textSecondary,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Text(
                          context.s.t('shell.tab_${t.name}'),
                          style: outfitStyle(
                            14,
                            t == tab ? c.onAccentSoft : c.textSecondary,
                            weight: t == tab
                                ? FontWeight.w700
                                : FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// The coral rounded-square app mark with the giving-hand icon.
class LtLogoMark extends StatelessWidget {
  const LtLogoMark({super.key, this.size = 30});

  final double size;

  @override
  Widget build(BuildContext context) {
    final c = context.lt;
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: c.accent,
        borderRadius: BorderRadius.circular(size / 3),
      ),
      child: Icon(
        Icons.volunteer_activism,
        size: size * 0.57,
        color: c.onAccent,
      ),
    );
  }
}
