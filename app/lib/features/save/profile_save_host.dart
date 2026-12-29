import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/online.dart';
import '../../state/add_phone_next.dart';
import '../../state/auth_providers.dart';
import '../../state/cards_trip.dart';
import '../../state/live_session_controller.dart';
import '../../state/new_flow.dart';
import '../../state/profile_save.dart';
import '../../state/providers.dart';
import '../../state/route_depth.dart';
import '../../state/venue_providers.dart';
import '../settings/add_device_screen.dart';
import 'home_screen_step.dart';
import 'saved_profiles_screen.dart';

/// Keeps "Save your profile" going, whatever screen is open: at the start, when
/// the app comes back to the front and when the internet is back. It also opens
/// the two pages that come by themselves, and only when Home is in sight and no
/// set runs.
class ProfileSaveHost extends ConsumerStatefulWidget {
  const ProfileSaveHost({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<ProfileSaveHost> createState() => _ProfileSaveHostState();
}

class _ProfileSaveHostState extends ConsumerState<ProfileSaveHost>
    with WidgetsBindingObserver {
  late final VoidCallback _deaf;
  final _heard = <ProviderSubscription<Object?>>[];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _deaf = listenForOnline(_goOn);
    // Not through [ref]: that one is deaf while a page covers Home, and the
    // profile is saved then, too.
    final container = ProviderScope.containerOf(context, listen: false);
    _heard.addAll([
      container.listen<ProfileSave?>(profileSaveProvider, (_, save) {
        // The artist went back, or it takes longer: nothing opens later on.
        if (switch (save?.phase) {
          null => ref.read(artistKindProvider) == ArtistKind.noAccount,
          SavePhase.offline || SavePhase.failed => true,
          _ => false,
        }) {
          ref.read(addPhoneNextProvider.notifier).set(false);
        }
        _openPage();
      }),
      container.listen(addPhoneNextProvider, (_, _) => _openPage()),
      container.listen(artistKindProvider, (_, _) => _openPage()),
      container.listen(homeScreenStepProvider, (_, _) => _openPage()),
      container.listen(routeDepthProvider, (_, _) => _openPage()),
      container.listen(liveSessionProvider.select((live) => live != null),
          (_, _) => _openPage()),
      container.listen(appStateProvider.select((app) => app.switching),
          (_, _) => _openPage()),
      container.listen(
          accountsDirectoryProvider.select((d) => d.activeAccountId),
          (_, _) => _goOn()),
    ]);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _goOn();
      _openPage();
    });
  }

  @override
  void dispose() {
    _deaf();
    for (final subscription in _heard) {
      subscription.close();
    }
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _goOn();
  }

  void _goOn() {
    if (!mounted) return;
    unawaited(ref.read(profileSaveProvider.notifier).goOn());
  }

  bool get _homeInSight =>
      ref.read(newFlowProvider) &&
      !ref.read(venueModeActiveProvider) &&
      ref.read(routeDepthProvider) == 0 &&
      ref.read(liveSessionProvider) == null &&
      !ref.read(appStateProvider).switching;

  /// In the next frame: a page that is just closing would take the new one with
  /// it.
  void _openPage() => WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted || !_homeInSight) return;
        if (ref.read(profileSaveProvider)?.phase == SavePhase.asking) {
          Navigator.of(context).push(savedProfilesRoute());
        } else if (ref.read(addPhoneNextProvider) &&
            ref.read(artistKindProvider) == ArtistKind.signedIn) {
          ref.read(addPhoneNextProvider.notifier).set(false);
          unawaited(openAddPhone(context, ref));
        } else if (ref.read(homeScreenStepProvider) &&
            // Back from Stripe, the key comes first ([CardsHost]). An account
            // names its profiles only some time after the start.
            ref.read(stripeTripProvider).bandId == null &&
            ref.read(artistKindProvider) == ArtistKind.signedIn) {
          unawaited(ref.read(homeScreenStepProvider.notifier).shown());
          openHomeScreenStep(context);
        }
      });

  @override
  Widget build(BuildContext context) => widget.child;
}
