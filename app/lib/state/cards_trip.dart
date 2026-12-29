import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/external_link.dart';
import '../core/install_prompt.dart';
import '../core/online.dart';
import 'providers.dart';

/// How the artist comes back from Stripe, which depends on where the app runs.
enum StripeReturn {
  /// A browser: Stripe opened in a tab of its own.
  tab,

  /// An iPhone or iPad with live.tips on the Home Screen: Stripe opened in
  /// Safari, and nothing there leads back.
  homeScreen,

  /// Android with live.tips installed: Stripe lies over the app.
  overlay,
}

/// Seams for tests, like the next one.
final stripeReturnProvider =
    Provider<StripeReturn>((ref) => !runsInstalled || !runsOnPhone
        ? StripeReturn.tab
        : installGuideIsApple
            ? StripeReturn.homeScreen
            : StripeReturn.overlay);

/// Opens a page of Stripe. It has to run right at the tap, before any wait.
final openPageProvider =
    Provider<void Function(String url)>((ref) => openExternal);

/// Tells when the internet is back.
final onlineNewsProvider = Provider((ref) => listenForOnline);

/// Whether the phone asks before the app may read what was copied, and which
/// button it shows then: Safari has "Paste", Chrome on Android has "Allow".
final asksToPasteProvider = Provider<bool?>((ref) =>
    !runsOnPhone ? null : installGuideIsApple);

/// Whether the page about cards is in front and only waits until the profile is
/// saved. The move may go on then, although a page covers Home.
class CardsWaitNotifier extends Notifier<bool> {
  @override
  bool build() => false;

  void set(bool waits) => state = waits;
}

final cardsWaitProvider =
    NotifierProvider<CardsWaitNotifier, bool>(CardsWaitNotifier.new);

/// The note that the artist went to Stripe for a key: when, and for which
/// profile. Nothing else may ever go in there.
class StripeTrip {
  StripeTrip(this._ref);

  final Ref _ref;

  /// After that the artist did something else.
  static const lasts = Duration(minutes: 30);

  Future<void> begin(String bandId) => _ref
      .read(localStoreProvider)
      .saveStripeTrip(bandId, DateTime.now().millisecondsSinceEpoch);

  /// The artist does something else now. A saved key ends it as well, see
  /// [LocalStore.endStripeTripOf].
  Future<void> end() => _ref.read(localStoreProvider).clearStripeTrip();

  /// The profile the artist is still at Stripe for, or null.
  String? get bandId {
    final trip = _ref.read(localStoreProvider).readStripeTrip();
    if (trip == null) return null;
    final ago = DateTime.now().millisecondsSinceEpoch - trip.atMs;
    return ago >= 0 && ago < lasts.inMilliseconds ? trip.bandId : null;
  }
}

final stripeTripProvider = Provider<StripeTrip>(StripeTrip.new);
