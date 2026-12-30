/// The band's song-request setup, persisted inside [BandSettings]: a
/// hand-typed song library, a default price, which payment methods fans may
/// request with, and the master toggle. The band doc is the source of truth
/// (it syncs with the profile and works for local accounts too); a copy is
/// published to the relay jar via the `setJarRequests` callable so the
/// server-rendered fan page can show it.
library;

import 'dart:math';

import 'suggested_amounts.dart';

/// The record of a Stripe payment link minted for one song — product, price
/// and link ids plus the public URL. Modelled now so the schema is stable;
/// the minting flow that fills it comes later. [priceMinor] and [title] are
/// what the link was created FOR, and so is [currency]: when the song's price
/// or title or the band's currency changes the link is stale and must be
/// re-minted, and this is how that is detected.
class StripeSongLink {
  const StripeSongLink({
    required this.productId,
    required this.priceId,
    required this.paymentLinkId,
    required this.url,
    required this.priceMinor,
    required this.title,
    this.currency,
  });

  final String productId;
  final String priceId;
  final String paymentLinkId;

  /// Public `https://buy.stripe.com/…` URL — the only part the fan page needs.
  final String url;

  /// The fixed price this link charges, in minor units of the jar currency.
  final int priceMinor;

  /// The song title the link's product was named after.
  final String title;

  /// What the link charges in, in lower case. Null in a record of an app that
  /// did not note it: only Stripe can say then.
  final String? currency;

  StripeSongLink inCurrency(String currency) => StripeSongLink(
        productId: productId,
        priceId: priceId,
        paymentLinkId: paymentLinkId,
        url: url,
        priceMinor: priceMinor,
        title: title,
        currency: currency.toLowerCase(),
      );

  Map<String, dynamic> toJson() => {
        'productId': productId,
        'priceId': priceId,
        'paymentLinkId': paymentLinkId,
        'url': url,
        'priceMinor': priceMinor,
        'title': title,
        if (currency != null) 'currency': currency,
      };

  /// Null for anything that isn't a complete link record — a half-written
  /// blob is a link we cannot trust, and dropping it just means the song
  /// gets a fresh one minted.
  static StripeSongLink? fromJson(Object? json) {
    if (json is! Map) return null;
    final productId = json['productId'];
    final priceId = json['priceId'];
    final paymentLinkId = json['paymentLinkId'];
    final url = json['url'];
    final priceMinor = json['priceMinor'];
    final title = json['title'];
    final currency = json['currency'];
    if (productId is! String ||
        priceId is! String ||
        paymentLinkId is! String ||
        url is! String ||
        priceMinor is! num ||
        title is! String) {
      return null;
    }
    return StripeSongLink(
      productId: productId,
      priceId: priceId,
      paymentLinkId: paymentLinkId,
      url: url,
      priceMinor: priceMinor.toInt(),
      title: title,
      currency: currency is String ? currency : null,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is StripeSongLink &&
      other.productId == productId &&
      other.priceId == priceId &&
      other.paymentLinkId == paymentLinkId &&
      other.url == url &&
      other.priceMinor == priceMinor &&
      other.title == title &&
      other.currency == currency;

  @override
  int get hashCode => Object.hash(
      productId, priceId, paymentLinkId, url, priceMinor, title, currency);
}

/// One song in the artist's request library.
class SongEntry {
  const SongEntry({
    required this.id,
    required this.title,
    this.artist,
    this.priceMinor,
    this.stripe,
  });

  /// App-minted stable id (see [mintId]) — what a request's Tip carries as
  /// `songId`. Pinned to [idPattern] on both sides of the wire.
  final String id;

  /// Required, at most [maxTitleCodePoints] code points (the editor enforces
  /// it; the relay rejects over-limit titles rather than truncating them).
  final String title;
  final String? artist;

  /// Per-song price override in minor units; null means the library's
  /// [SongRequestSettings.defaultPriceMinor] applies.
  final int? priceMinor;

  /// The Stripe payment link minted for this song, once one exists.
  final StripeSongLink? stripe;

  /// The shape a song id must have — shared with the pendingTips decoder,
  /// which drops any `songId` that doesn't match.
  static final RegExp idPattern = RegExp(r'^[A-Za-z0-9_-]{1,32}$');

  static const maxTitleCodePoints = 60;

  static final _rng = Random();
  static const _alphabet =
      'abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789';

  /// Mints a fresh id: `sng_` + creation time in base-36 + 4 random chars —
  /// unique enough for a 100-song library, and always [idPattern]-shaped.
  static String mintId({DateTime Function()? now, Random? random}) {
    final r = random ?? _rng;
    final ts = (now ?? DateTime.now)().millisecondsSinceEpoch.toRadixString(36);
    final tail = String.fromCharCodes([
      for (var i = 0; i < 4; i++)
        _alphabet.codeUnitAt(r.nextInt(_alphabet.length)),
    ]);
    return 'sng_$ts$tail';
  }

  static const _unset = Object();

  SongEntry copyWith({
    String? id,
    String? title,
    Object? artist = _unset,
    Object? priceMinor = _unset,
    Object? stripe = _unset,
  }) =>
      SongEntry(
        id: id ?? this.id,
        title: title ?? this.title,
        artist: artist == _unset ? this.artist : artist as String?,
        priceMinor:
            priceMinor == _unset ? this.priceMinor : priceMinor as int?,
        stripe: stripe == _unset ? this.stripe : stripe as StripeSongLink?,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        if (artist != null) 'artist': artist,
        if (priceMinor != null) 'priceMinor': priceMinor,
        if (stripe != null) 'stripe': stripe!.toJson(),
      };

  /// Null for an entry with no usable id or title — a song that can neither
  /// be requested nor shown is not a song. Optional fields degrade alone:
  /// a garbled price or link record is dropped, the song stays.
  static SongEntry? fromJson(Object? json) {
    if (json is! Map) return null;
    final id = json['id'];
    final title = json['title'];
    if (id is! String || !idPattern.hasMatch(id)) return null;
    if (title is! String || title.trim().isEmpty) return null;
    final artist = json['artist'];
    final priceMinor = json['priceMinor'];
    return SongEntry(
      id: id,
      title: title,
      artist: artist is String && artist.trim().isNotEmpty ? artist : null,
      priceMinor: priceMinor is num ? priceMinor.toInt() : null,
      stripe: StripeSongLink.fromJson(json['stripe']),
    );
  }

  @override
  bool operator ==(Object other) =>
      other is SongEntry &&
      other.id == id &&
      other.title == title &&
      other.artist == artist &&
      other.priceMinor == priceMinor &&
      other.stripe == stripe;

  @override
  int get hashCode => Object.hash(id, title, artist, priceMinor, stripe);
}

/// Whether fans may request with [methodWire] on a jar priced in
/// [jarCurrency]. Stripe and Revolut take any currency; MobilePay boxes are
/// EUR-only and Monzo links GBP-only, so a jar in any other currency cannot
/// honestly offer them for a fixed-price request. Mirrored by the server —
/// it filters the published config by the same rule.
bool requestMethodEligible(String methodWire, String jarCurrency) {
  final currency = jarCurrency.toLowerCase();
  return switch (methodWire) {
    'stripe' || 'revolut' => true,
    'mobilepay' => currency == 'eur',
    'monzo' => currency == 'gbp',
    _ => false,
  };
}

/// Per-band song-request preferences. Const-default (disabled, empty
/// library) so old stored [BandSettings] blobs load unchanged.
class SongRequestSettings {
  const SongRequestSettings({
    this.enabled = false,
    this.defaultPriceMinor = _untouchedPrice,
    this.defaultPriceCurrency,
    this.methods = const [],
    this.songs = const [],
    this.currency,
  });

  /// The default price of a band whose artist chose none, whatever its currency:
  /// 5 euros, and 5 forint. What the artist sees is in [startingIn].
  static const _untouchedPrice = 500;

  /// The relay caps the library at this; the editor refuses the 101st song.
  static const maxSongs = 100;

  /// Master toggle — the fan page shows no request UI while this is off.
  final bool enabled;

  /// What a request costs unless the song overrides it (minor units of the
  /// jar currency).
  final int defaultPriceMinor;

  /// The currency the artist chose [defaultPriceMinor] in, in lower case. Null
  /// when nobody did, or an older app saved it.
  final String? defaultPriceCurrency;

  /// [TipMethod] wire names fans may request with, as the artist ticked them.
  /// Stored unfiltered; the currency rule ([requestMethodEligible]) is
  /// applied when the config is published, so a currency change never
  /// silently rewrites the artist's choices.
  final List<String> methods;

  final List<SongEntry> songs;

  /// What all these prices are numbers in, in lower case. Only the artist moves
  /// them to another currency, by switching the requests on in it. Null in the
  /// settings of an app that did not note it: they are in the band's currency
  /// until that changes ([AppStateNotifier.noteSongCurrency]).
  final String? currency;

  /// Whether a fan who pays in [other] pays what the artist meant. When not, no
  /// song may be offered and no link made.
  bool pricedIn(String other) =>
      currency == null || currency == other.toLowerCase();

  /// Whether fans can have songs for these prices in [currency].
  bool offersIn(String currency) =>
      enabled && songs.isNotEmpty && pricedIn(currency);

  /// These settings, which come after [before]. Fans had the songs for the
  /// default price in [currency], and a pause does not make it a price that
  /// nobody chose ([startingIn]).
  SongRequestSettings pausedAfter(SongRequestSettings before, String currency) =>
      before.offersIn(currency) &&
              !offersIn(currency) &&
              defaultPriceMinor == before.defaultPriceMinor
          ? copyWith(defaultPriceCurrency: currency)
          : this;

  /// These settings with a [smallTip] as the default price when the artist chose
  /// none in [currency]: 2000 forint, not 5. Songs that are on offer keep their
  /// price, whatever it is.
  SongRequestSettings startingIn(String currency) {
    if (offersIn(currency) || defaultPriceCurrency == currency.toLowerCase()) {
      return this;
    }
    final before = defaultPriceCurrency ?? this.currency;
    final untouched = defaultPriceMinor == _untouchedPrice ||
        before != null && defaultPriceMinor == smallTip(before);
    return untouched
        ? copyWith(defaultPriceMinor: smallTip(currency))
        : this;
  }

  /// Whether the link of [song] charges what the song costs in [currency], as
  /// far as its record says. After a change of the price it does not, until the
  /// song has another link.
  bool linkChargesPriceOf(SongEntry song, String currency) {
    final link = song.stripe;
    return link != null &&
        link.priceMinor == (song.priceMinor ?? defaultPriceMinor) &&
        (link.currency == null || link.currency == currency.toLowerCase());
  }

  /// Payment-link id → the song its checkout sessions request, for every
  /// song holding a link record — what the Stripe poller matches request
  /// payments with (the device-side twin of the webhook's `requestLinks`
  /// map). The title is the RECORD's title — what the link was minted FOR —
  /// not the song's current one, so a renamed-but-not-reminted song still
  /// attributes exactly as it was sold.
  Map<String, ({String songId, String title})> get stripeLinkTargets => {
        for (final song in songs)
          if (song.stripe != null)
            song.stripe!.paymentLinkId: (
              songId: song.id,
              title: song.stripe!.title,
            ),
      };

  SongRequestSettings copyWith({
    bool? enabled,
    int? defaultPriceMinor,
    String? defaultPriceCurrency,
    List<String>? methods,
    List<SongEntry>? songs,
    String? currency,
  }) =>
      SongRequestSettings(
        enabled: enabled ?? this.enabled,
        defaultPriceMinor: defaultPriceMinor ?? this.defaultPriceMinor,
        defaultPriceCurrency:
            defaultPriceCurrency?.toLowerCase() ?? this.defaultPriceCurrency,
        methods: methods ?? this.methods,
        songs: songs ?? this.songs,
        currency: currency?.toLowerCase() ?? this.currency,
      );

  Map<String, dynamic> toJson() => {
        'enabled': enabled,
        'defaultPriceMinor': defaultPriceMinor,
        'methods': methods,
        'songs': [for (final song in songs) song.toJson()],
        // Left out when null: the account's database merges, and a device that
        // does not know it must not erase what another one noted.
        'currency': ?currency,
        'defaultPriceCurrency': ?defaultPriceCurrency,
      };

  /// Tolerant like the rest of the settings tree: garbage falls back to the
  /// default, malformed songs are dropped one by one, unknown keys ignored.
  factory SongRequestSettings.fromJson(Map<String, dynamic> json) {
    final enabled = json['enabled'];
    final price = json['defaultPriceMinor'];
    final methods = json['methods'];
    final songs = json['songs'];
    final currency = json['currency'];
    final priceCurrency = json['defaultPriceCurrency'];
    return SongRequestSettings(
      enabled: enabled is bool && enabled,
      defaultPriceMinor: price is num ? price.toInt() : _untouchedPrice,
      defaultPriceCurrency: priceCurrency is String ? priceCurrency : null,
      methods: methods is List
          ? [
              for (final m in methods)
                if (m is String) m,
            ]
          : const [],
      songs: songs is List
          ? [for (final s in songs) ?SongEntry.fromJson(s)]
          : const [],
      currency: currency is String ? currency : null,
    );
  }

  @override
  bool operator ==(Object other) {
    if (other is! SongRequestSettings) return false;
    if (other.enabled != enabled ||
        other.defaultPriceMinor != defaultPriceMinor ||
        other.defaultPriceCurrency != defaultPriceCurrency ||
        other.currency != currency ||
        other.methods.length != methods.length ||
        other.songs.length != songs.length) {
      return false;
    }
    for (var i = 0; i < methods.length; i++) {
      if (other.methods[i] != methods[i]) return false;
    }
    for (var i = 0; i < songs.length; i++) {
      if (other.songs[i] != songs[i]) return false;
    }
    return true;
  }

  @override
  int get hashCode => Object.hash(enabled, defaultPriceMinor, defaultPriceCurrency,
      Object.hashAll(methods), songs.length, currency);
}
