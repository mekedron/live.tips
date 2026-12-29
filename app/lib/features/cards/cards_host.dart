import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../state/cards_trip.dart';
import '../../state/live_session_controller.dart';
import '../../state/new_flow.dart';
import '../../state/profile_save.dart';
import '../../state/providers.dart';
import '../../state/route_depth.dart';
import '../../state/venue_providers.dart';
import 'cards_screen.dart';

/// Opens "Now paste the key" when the artist comes back from Stripe and the app
/// had to start again meanwhile. A phone closes a page it needs the memory of.
class CardsHost extends ConsumerStatefulWidget {
  const CardsHost({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<CardsHost> createState() => _CardsHostState();
}

class _CardsHostState extends ConsumerState<CardsHost>
    with WidgetsBindingObserver {
  final _heard = <ProviderSubscription<Object?>>[];
  bool _opening = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    // Not through [ref]: that one is deaf while a page covers Home.
    final container = ProviderScope.containerOf(context, listen: false);
    _heard.addAll([
      container.listen(routeDepthProvider, (_, _) => _look()),
      // An account names its profiles only some time after the start.
      container.listen(
          appStateProvider.select((app) => (
                app.accountId,
                app.accounts.length,
                app.switching,
              )),
          (_, _) => _look()),
      container.listen(newFlowProvider, (_, _) => _look()),
    ]);
    _look();
  }

  @override
  void dispose() {
    for (final subscription in _heard) {
      subscription.close();
    }
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _look();
  }

  void _look() => WidgetsBinding.instance
      .addPostFrameCallback((_) => unawaited(_open()));

  bool get _homeInSight =>
      mounted &&
      ref.read(newFlowProvider) &&
      !ref.read(venueModeActiveProvider) &&
      ref.read(routeDepthProvider) == 0 &&
      ref.read(liveSessionProvider) == null &&
      !ref.read(appStateProvider).switching &&
      !ref.read(appStateProvider).demo &&
      // That question comes first.
      ref.read(profileSaveProvider)?.phase != SavePhase.asking;

  Future<void> _open() async {
    if (_opening || !mounted) return;
    final bandId = ref.read(stripeTripProvider).bandId;
    if (bandId == null || !_homeInSight) return;
    final app = ref.read(appStateProvider);
    // Of another account, deleted, or not known yet.
    if (!app.accounts.any((band) => band.id == bandId)) return;
    _opening = true;
    try {
      // The app has the key already and is about to finish with it.
      if (await _hasKey(bandId) || !mounted) return;
      // The key is for the profile the artist went for.
      if (app.accountId != bandId) {
        await ref.read(appStateProvider.notifier).switchAccount(bandId);
        await WidgetsBinding.instance.endOfFrame;
      }
      if (!mounted ||
          !_homeInSight ||
          ref.read(appStateProvider).accountId != bandId) {
        return;
      }
      unawaited(Navigator.of(context).push(cardsRoute(paste: true)));
    } finally {
      _opening = false;
    }
  }

  Future<bool> _hasKey(String bandId) async {
    try {
      return await ref.read(secureStoreProvider).readPendingKey(bandId) != null;
    } catch (_) {
      return false;
    }
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
