import '../../domain/tip_method.dart';
import '../onboarding/relay_setup_screen.dart' show parseRelayMethodValue;

/// Why what stands in the field of [TipMethod] cannot be used.
enum WayProblem { notIt, phoneNumber, otherCountry }

/// What the artist typed or pasted, down to what a tip page needs, or why it
/// cannot be used.
({String? value, WayProblem? problem}) readWayValue(
    TipMethod way, String input) {
  var raw = input.trim();
  if (way == TipMethod.mobilepay) {
    if (_phoneNumber.hasMatch(raw)) {
      return (value: null, problem: WayProblem.phoneNumber);
    }
    if (isForeignBox(way, raw)) {
      return (value: null, problem: WayProblem.otherCountry);
    }
  }
  if (way == TipMethod.revolut) {
    raw = _revolutLink.firstMatch(raw)?.group(1) ?? raw;
  }
  final value = parseRelayMethodValue(way, raw);
  return (value: value, problem: value == null ? WayProblem.notIt : null);
}

/// Digits, with what people write between them. A Box link always has letters.
final _phoneNumber = RegExp(r'^\+?[\d\s()/.-]{5,}$');

/// Whether [input] is the link of a Box that no tip page can use. A tip page
/// builds a Finnish link for every Box, so one from Denmark or Norway would
/// lead fans nowhere. A bare code does not show its country.
///
/// Only the address of the Box itself counts, the first one as for its code:
/// the pasted text can name other pages, such as where to get the app.
bool isForeignBox(TipMethod way, String input) =>
    way == TipMethod.mobilepay &&
    const {'dk', 'no'}
        .contains(_boxCountry.firstMatch(input)?.group(1)?.toLowerCase());

final _boxCountry =
    RegExp(r'(?:mobilepay|vipps)\.([a-z]+)/box/', caseSensitive: false);

/// `revolut.me/name`, as Revolut shares it: with or without `https://`, with
/// an amount or a question mark after the name, or inside a sentence.
final _revolutLink = RegExp(
  r'(?:^|[\s/.])revolut\.me/@?([^/?#\s]+)',
  caseSensitive: false,
);
