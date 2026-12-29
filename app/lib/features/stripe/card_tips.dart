import '../../state/providers.dart';

/// What the new flow says about card tips on this device, in the list of
/// Settings and on the Stripe page behind it.
enum CardTips {
  arrive('start.key.works'),

  /// Stripe refuses the key, but it told live.tips about tips before. Whether it
  /// still does, nobody knows until the next one.
  maybe('start.trouble.maybe_title'),

  /// The key works here. Stripe has not told live.tips about a tip yet.
  late('stripe.late.title'),
  missing('start.trouble.title');

  const CardTips(this.title);

  /// The key of its text.
  final String title;

  /// For a band that takes cards ([AppState.hasStripe]).
  static CardTips of(AppState app) {
    if (app.stripeUnmoved) return missing;
    if (app.canChangeStripe) {
      return app.stripeMoved &&
              !app.stripeReports &&
              app.artist != ArtistKind.guest
          ? late
          : arrive;
    }
    if (!app.stripeReports) return missing;
    return app.stripeKeyTrouble == StripeKeyTrouble.dead ? maybe : arrive;
  }
}
