import 'dart:math';

import '../core/money.dart';

/// The largest amount, in minor units, that the app takes over from a tip page.
/// It cuts a larger one, so no page may accept more.
const int kMaxRelayTipMinor = 100000000;

/// A usual small tip in [currency], in its smallest unit: about 5 euro.
int smallTip(String currency) {
  final major = switch (currency.toLowerCase()) {
    'huf' => 2000,
    'jpy' || 'inr' => 500,
    'czk' || 'mxn' || 'thb' => 100,
    'sek' || 'nok' || 'dkk' || 'hkd' => 50,
    'pln' || 'ron' || 'brl' || 'myr' || 'aed' || 'ils' => 20,
    _ => minorUnitsPerMajor(currency) == 1 ? 500 : 5,
  };
  return major * minorUnitsPerMajor(currency);
}

/// What [euros] are in [currency], in its smallest unit, when a [smallTip] is
/// the measure and not the exchange rate: 100 euros are 40,000 forint.
int likeEuros(int euros, String currency) => euros * smallTip(currency) ~/ 5;

/// The same for several amounts, but in whole units of [currency]: +50 and +100
/// next to a goal in euros are +20000 and +40000 in forint.
List<int> likeEachOf(List<int> euros, String currency) => [
      for (final amount in euros)
        likeEuros(amount, currency) ~/ minorUnitsPerMajor(currency),
    ];

/// The goal of a band whose artist chose none, and of the practice tip.
int usualGoal(String currency) => likeEuros(100, currency);

/// The goal the next set starts with, when the last one was [saved].
///
/// A saved 100 or 50 counts as none where one [smallTip] reaches it, as in
/// forint: older apps started a band with one of them, whatever the currency,
/// and saved it without the artist choosing it.
///
/// With [savedIn], the currency of [saved], it counts by [countsIn].
int nextGoal(int? saved, String currency, {String? savedIn}) {
  if (saved == null) return usualGoal(currency);
  final counts = savedIn == null
      ? (saved != 10000 && saved != 5000) || saved > smallTip(currency)
      : countsIn(savedIn, currency);
  return counts ? saved : usualGoal(currency);
}

/// Whether an amount chosen in [own] is as good in [currency]: €110 must not
/// become 110 forint. It is in every currency with the same [smallTip], so that
/// €110 are $110.
bool countsIn(String own, String currency) =>
    own.toLowerCase() == currency.toLowerCase() ||
    smallTip(own) == smallTip(currency);

/// The three amounts the artist chose for the buttons of the tip page.
///
/// They keep the currency they were chosen in: an amount in euros must never
/// show up as the same number of yen. The server checks the same limits and
/// shows them only for methods that collect in [currency] (functions
/// `validate.ts` and `tip-page.ts`).
class SuggestedAmounts {
  SuggestedAmounts({required this.currency, required List<int> amounts})
      : amounts = List.unmodifiable([...amounts]..sort());

  /// The buttons of a page whose artist chose nothing, around a [smallTip]: 2,
  /// 5 and 10 euro, but 800, 2000 and 4000 forint. The tip page has the same
  /// ones (functions `validate.ts`, `usualAmounts`).
  factory SuggestedAmounts.usual(String currency) {
    final tip = smallTip(currency);
    return SuggestedAmounts(
      currency: currency,
      amounts: minorUnitsPerMajor(currency) == 1
          ? const [500, 1000, 2000]
          : [tip * 2 ~/ 5, tip, tip * 2],
    );
  }

  final String currency;

  /// Minor units, from small to large.
  final List<int> amounts;

  /// What a tip in [currency] may be, in minor units: at most 2000 of the usual
  /// small tips, which is 10,000 euro. The server has the same limits (functions
  /// `validate.ts`, `amountBounds`).
  static ({int min, int max}) limits(String currency) => (
        min: minorUnitsPerMajor(currency) == 1 ? 1 : 100,
        max: min(smallTip(currency) * 2000, kMaxRelayTipMinor),
      );

  /// The largest goal of a set, and the largest vessel: many tips fit in.
  static int goalLimit(String currency) => limits(currency).max * 100;

  /// What the artist typed, in minor units. Null when it is no amount in
  /// [currency] or outside of [limits], whose upper one [most] replaces.
  /// "1,000" is refused, not read as 1.
  static int? parse(String input, String currency, {int? most}) {
    final decimals = minorUnitsPerMajor(currency) == 1 ? '' : r'([.,]\d{1,2})?';
    final text = input.replaceAll(RegExp(r'\s'), '');
    if (!RegExp('^\\d+$decimals\$').hasMatch(text)) return null;
    final minor = parseMajorToMinor(text, currency);
    final (:min, :max) = limits(currency);
    return minor == null || minor < min || minor > (most ?? max) ? null : minor;
  }

  Map<String, dynamic> toJson() => {'currency': currency, 'amounts': amounts};

  /// Null for anything the server would refuse: the band has the usual
  /// amounts then.
  static SuggestedAmounts? fromJson(Object? json) {
    if (json is! Map) return null;
    final currency = json['currency'];
    final amounts = json['amounts'];
    if (currency is! String || amounts is! List) return null;
    final (:min, :max) = limits(currency);
    final valid = {
      for (final a in amounts)
        if (a is num && a >= min && a <= max) a.toInt(),
    };
    if (amounts.length != 3 || valid.length != 3) return null;
    return SuggestedAmounts(currency: currency, amounts: [...valid]);
  }

  @override
  bool operator ==(Object other) =>
      other is SuggestedAmounts &&
      other.currency == currency &&
      other.amounts[0] == amounts[0] &&
      other.amounts[1] == amounts[1] &&
      other.amounts[2] == amounts[2];

  @override
  int get hashCode => Object.hash(currency, Object.hashAll(amounts));
}
