import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/relay/relay_client.dart';
import '../../domain/tip_method.dart';
import '../../state/providers.dart';

/// Built from the tip page itself (firebase/functions/scripts/build-fan-view.mjs).
const kFanViewAsset = 'assets/fan_view/index.html';

/// The file itself. In the web app it comes from the internet, so it is read
/// before the artist asks for it and then kept.
final fanPageProvider = FutureProvider<String>(
  (ref) => rootBundle.loadString(kFanViewAsset, cache: false),
  // The artist tries again.
  retry: (_, _) => null,
);

/// Where [kFanViewAsset] takes what it shows from.
const _slot = '<script type="application/json" id="data">null</script>';

/// What the tip page of the open band says to fans. Only which ways there are:
/// no address to pay at.
Map<String, dynamic> fanViewData(AppState app) {
  final page = app.effectiveRelayJar!;
  final card = app.hasBothQrModes;
  final amounts = app.band.suggestedAmounts;
  final songs = app.offersSongs
      ? requestsConfigWire(app.band.songRequests, page: page)
      : null;
  // No way to pay fits any song: fans get no songs either.
  final hasSongs = (songs?['songs'] as List?)?.isNotEmpty ?? false;
  return {
    'artistName': page.artistName,
    'message': page.message ?? '',
    'currency': page.currency,
    'methods': [
      if (card) 'card',
      if (page.hasRevolut) TipMethod.revolut.wire,
      if (page.hasMobilePay) TipMethod.mobilepay.wire,
      if (page.hasMonzo) TipMethod.monzo.wire,
    ],
    'cardCurrency': card ? app.effectiveTipJar!.currency : null,
    'routed': app.artist != ArtistKind.noAccount,
    'amounts': amounts == null
        ? null
        : {'currency': amounts.currency, 'amounts': amounts.amounts},
    'songs': !hasSongs
        ? null
        : {
            ...songs!,
            'songs': [
              for (final song in songs['songs'] as List)
                {
                  ...song as Map<String, dynamic>,
                  if (song.containsKey('stripeUrl')) 'stripeUrl': '#',
                },
            ],
          },
  };
}

/// [asset] with [data] in it. No text of the artist can end the element it
/// stands in.
String fanViewHtml(String asset, Map<String, dynamic> data) =>
    asset.replaceFirst(
      _slot,
      _slot.replaceFirst(
        'null',
        jsonEncode(data).replaceAll('<', r'\u003c'),
      ),
    );
