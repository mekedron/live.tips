import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/countries.dart';
import '../../core/device_time_zone.dart';
import '../../domain/relay_jar.dart';
import '../../domain/tip_method.dart';
import '../../l10n/app_localizations.dart';
import '../../state/onboarding_draft.dart';
import '../../state/providers.dart';
import '../onboarding/onboarding_flow.dart';
import 'choose_way_screen.dart';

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

/// Goes on with [way] alone.
void startWithWay(BuildContext context, WidgetRef ref, TipMethod way) {
  chooseWay(ref, way);
  pushOnboardingStep(context, ref);
}

/// What was typed for another way before is dropped, so that it does not end up
/// behind the QR code.
void chooseWay(WidgetRef ref, TipMethod way) {
  ref.read(onboardingDraftProvider.notifier).update((d) => OnboardingDraft(
        name: d.name,
        currency: d.currency,
        thankYouMessage: d.thankYouMessage,
        methods: {way},
        revolutUsername: way == TipMethod.revolut ? d.revolutUsername : null,
        mobilepayBoxId: way == TipMethod.mobilepay ? d.mobilepayBoxId : null,
        monzoUsername: way == TipMethod.monzo ? d.monzoUsername : null,
      ));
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

/// [valueOnPage] as the artist reads it. The number of a MobilePay Box is a
/// long one: enough of it to recognize.
String? wayValue(BuildContext context, AppState app, TipMethod way) {
  final value = valueOnPage(app.relayJar, way);
  if (value == null) return null;
  if (way != TipMethod.mobilepay) return '@$value';
  final short = value.length <= 12 ? value : '${value.substring(0, 8)}…';
  return context.s.t('settings.main.box', {'id': short});
}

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
