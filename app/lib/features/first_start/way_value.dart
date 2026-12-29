import 'package:flutter/widgets.dart';

import '../../domain/tip_method.dart';
import '../../l10n/app_localizations.dart';
import '../../l10n/enum_labels.dart';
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
    // A tip page builds a Finnish link for every Box, so one from Denmark
    // would lead fans nowhere.
    if (_danishBox.hasMatch(raw)) {
      return (value: null, problem: WayProblem.otherCountry);
    }
  }
  if (way == TipMethod.revolut) {
    raw = _revolutLink.firstMatch(raw)?.group(1) ?? raw;
  }
  final value = parseRelayMethodValue(way, raw);
  return (value: value, problem: value == null ? WayProblem.notIt : null);
}

/// What to do about [problem], or null without one.
String? wayProblemText(
    BuildContext context, TipMethod way, WayProblem? problem) {
  final key = switch (problem) {
    null => null,
    WayProblem.notIt => 'start.field.${way.wire}_error',
    WayProblem.phoneNumber => 'start.field.mobilepay_error_phone',
    WayProblem.otherCountry => 'start.field.mobilepay_error_country',
  };
  return key == null
      ? null
      : context.s.t(key, {'app': way.l10nLabel(context)});
}

/// Digits, with what people write between them. A Box link always has letters.
final _phoneNumber = RegExp(r'^\+?[\d\s()/.-]{5,}$');

final _danishBox = RegExp(r'mobilepay\.dk', caseSensitive: false);

/// `revolut.me/name`, as Revolut shares it: with or without `https://`, with
/// an amount or a question mark after the name, or inside a sentence.
final _revolutLink = RegExp(
  r'(?:^|[\s/.])revolut\.me/@?([^/?#\s]+)',
  caseSensitive: false,
);
