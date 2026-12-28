import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/countries.dart';
import '../../core/device_time_zone.dart';
import '../../core/money.dart';
import '../../domain/band_settings.dart';
import '../../domain/relay_jar.dart';
import '../../domain/suggested_amounts.dart';
import '../../domain/tip_method.dart';
import '../../state/onboarding_draft.dart';
import '../../state/providers.dart';
import '../onboarding/onboarding_flow.dart';
import 'choose_way_screen.dart';
import 'practice_tip_screen.dart';

/// The time zone of the phone, replaceable in a test.
final timeZoneProvider = Provider<String?>((ref) => deviceTimeZone());

/// Whether the currency of the open profile is still the one of its country:
/// nothing holds one of its own yet, and the artist chose no other.
bool currencyFollowsCountry(AppState app) {
  final country = app.activeAccount?.country;
  return app.tipJar == null &&
      app.relayJar == null &&
      (country == null || app.currency == currencyOfCountry(country));
}

/// The amounts a profile paid in [currency] starts to suggest to fans, around a
/// usual small tip: 2, 5 and 10 euro, but 40, 100 and 200 baht. The app's usual
/// 2, 5 and 10 are next to nothing in some currencies, and too little for a
/// card.
SuggestedAmounts firstAmounts(String currency) {
  final usual = SuggestedAmounts.usual(currency);
  // Yen have usual amounts of their own size.
  if (minorUnitsPerMajor(currency) == 1) return usual;
  final tip = practiceAmount(currency);
  return SuggestedAmounts(
      currency: currency, amounts: [tip * 2 ~/ 5, tip, tip * 2]);
}

/// Starts the open profile with the goal of the practice tip and with
/// [firstAmounts], in the currency of [country]. What the artist set stays.
/// [before] is the country the profile had until now.
Future<void> setFirstAmounts(WidgetRef ref,
    {required String? before, required String country}) async {
  final app = ref.read(appStateProvider);
  if (!currencyFollowsCountry(app)) return;
  final from = before == null ? null : currencyOfCountry(before);
  final to = currencyOfCountry(country);
  final BandSettings(lastGoalMinor: goal, suggestedAmounts: amounts) = app.band;
  final newGoal = goal == const BandSettings().lastGoalMinor ||
      from != null && goal == practiceGoal(from);
  final newAmounts =
      amounts == null || from != null && amounts == firstAmounts(from);
  final first = firstAmounts(to);
  final band = app.band.copyWith(
    lastGoalMinor: newGoal ? practiceGoal(to) : goal,
    suggestedAmounts: !newAmounts
        ? amounts
        // None of its own means the usual ones.
        : first == SuggestedAmounts.usual(to)
            ? null
            : first,
  );
  if (band.lastGoalMinor == goal && band.suggestedAmounts == amounts) return;
  await ref.read(appStateProvider.notifier).updateBand(band);
}

/// The second question, or straight to the only way that works in [country].
void pushWayChoice(BuildContext context, WidgetRef ref, String country) {
  final ways = waysToGetTipped(country);
  if (ways.length == 1) {
    startWithWay(context, ref, ways.single);
  } else {
    Navigator.of(context).push(MaterialPageRoute<void>(
      builder: (_) => ChooseWayScreen(ways: ways),
    ));
  }
}

/// Goes on with [way] alone. What was typed for another one before is dropped,
/// so that it does not end up behind the QR code.
void startWithWay(BuildContext context, WidgetRef ref, TipMethod way) {
  ref.read(onboardingDraftProvider.notifier).update((d) => OnboardingDraft(
        name: d.name,
        currency: d.currency,
        thankYouMessage: d.thankYouMessage,
        methods: {way},
        revolutUsername: way == TipMethod.revolut ? d.revolutUsername : null,
        mobilepayBoxId: way == TipMethod.mobilepay ? d.mobilepayBoxId : null,
        monzoUsername: way == TipMethod.monzo ? d.monzoUsername : null,
      ));
  pushOnboardingStep(context, ref);
}

/// What the tip page holds for [way], or null when it is not on it.
String? valueOnPage(RelayJar? page, TipMethod way) => switch (way) {
      TipMethod.revolut =>
        (page?.hasRevolut ?? false) ? page!.revolutUsername : null,
      TipMethod.mobilepay =>
        (page?.hasMobilePay ?? false) ? page!.mobilepayBoxId : null,
      TipMethod.monzo => (page?.hasMonzo ?? false) ? page!.monzoUsername : null,
      TipMethod.stripe => null,
    };

bool hasWay(AppState app, TipMethod way) => way == TipMethod.stripe
    ? app.hasStripe
    : valueOnPage(app.relayJar, way) != null;

/// The ways the open profile has or could add in its country.
List<TipMethod> waysOf(AppState app) {
  final possible = waysToGetTipped(app.activeAccount?.country);
  return [
    for (final way in [...TipMethod.relayMethods, TipMethod.stripe])
      if (possible.contains(way) || hasWay(app, way)) way,
  ];
}
