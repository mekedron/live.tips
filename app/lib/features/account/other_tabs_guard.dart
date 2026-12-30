import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/app_account.dart';
import '../../domain/device_kind.dart';
import '../../state/auth_providers.dart';
import '../../state/live_session_controller.dart';
import '../../state/providers.dart';
import '../../state/route_depth.dart';
import '../../state/venue_providers.dart';

/// Invisible root widget that follows what another tab of this browser did with
/// the accounts here. This tab read the storage at its start, and Firebase ends
/// its sign-in without a word: it would go on showing a profile that is signed
/// out, with buttons that do nothing. So it starts anew, as after a reload by
/// hand:
///
///  - after a wipe, always;
///  - after a sign-out of the account that is open here, at once;
///  - after a sign-out of another one, when no set runs here, no page is open
///    on top and the first page is not the setup of the tip link: a form, or
///    the summary of a set, would be lost;
///  - after a sign-in to the account that is open here, at once: this tab has
///    its old session, or none;
///  - after any other sign-in, when this tab rests like that without an account.
class OtherTabsGuard extends ConsumerStatefulWidget {
  const OtherTabsGuard({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<OtherTabsGuard> createState() => _OtherTabsGuardState();
}

class _OtherTabsGuardState extends ConsumerState<OtherTabsGuard> {
  StreamSubscription<void>? _news;
  bool _waiting = false;

  @override
  void initState() {
    super.initState();
    _news = ref.read(otherTabsProvider).news.listen((_) => _look());
    // Something may have changed while the app was starting.
    WidgetsBinding.instance.addPostFrameCallback((_) => _look());
  }

  @override
  void dispose() {
    _news?.cancel();
    super.dispose();
  }

  bool get _outdated {
    if (!ref.read(otherTabsProvider).possible) return false;
    if (ref
        .read(localStoreProvider)
        .lostDeviceId(ref.read(deviceIdProvider))) {
      return true;
    }
    // The page is about to leave for the sign-in, or puts the answer away.
    if (ref.read(authControllerProvider).busy) return false;
    final sessions = ref.read(accountSessionsProvider);
    final open = ref.read(accountsDirectoryProvider).activeAccountId;
    if (sessions.endedElsewhere(open) || sessions.begunElsewhere(open)) {
      return true;
    }
    if (ref.read(liveSessionProvider) != null ||
        ref.read(routeDepthProvider) != 0 ||
        ref.read(appStateProvider).opensStripeSetup) {
      return false;
    }
    return sessions.anyEndedElsewhere ||
        sessions.anyBegunElsewhere &&
            open == kLocalAccountId &&
            ref.read(deviceKindProvider) != DeviceKind.demo;
  }

  Future<void> _look() async {
    if (!mounted || _waiting || !_outdated) return;
    _waiting = true;
    // In the middle of a sign-out the start would read half of it.
    final over = await ref.read(otherTabsProvider).leavingOver();
    _waiting = false;
    if (!over) return unawaited(_look());
    if (!mounted || !_outdated) return;
    final open = ref.read(accountsDirectoryProvider).activeAccountId;
    final sessions = ref.read(accountSessionsProvider);
    if (open != kLocalAccountId &&
        !sessions.endedElsewhere(open) &&
        !sessions.begunElsewhere(open)) {
      await ref.read(localStoreProvider).reopenAccount(open);
    }
    ref.read(pageReloaderProvider)();
  }

  @override
  Widget build(BuildContext context) {
    // What kept this tab from following is over, or the artist has opened the
    // account that is signed out.
    ref.listen(accountsDirectoryProvider.select((d) => d.activeAccountId),
        (_, _) => _look());
    ref.listen(authControllerProvider.select((s) => s.busy), (_, _) => _look());
    ref.listen(liveSessionProvider.select((s) => s == null), (_, _) => _look());
    ref.listen(routeDepthProvider, (_, _) => _look());
    ref.listen(appStateProvider.select((app) => app.opensStripeSetup),
        (_, _) => _look());
    return widget.child;
  }
}
