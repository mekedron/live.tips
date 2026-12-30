import 'song_request_settings.dart';
import 'tip_jar.dart';

/// What the other copy of a band uses: the one in an account, or the one in the
/// profile without an account. A move that was cut off leaves the band with
/// both. A tip link, a song link and a live.tips page are named by their ids.
///
/// The one rule for everything that switches a link off or deletes a page: what
/// the other copy uses stays, and so does what it may use. Only then the artist
/// is told.
class OtherCopy {
  const OtherCopy({
    this.uses = const {},
    this.maybe = const {},
    this.exists = false,
    this.unknown = false,
    this.tipJar,
    this.songLinks = const {},
    this.offer,
  });

  final Set<String> uses;

  /// Nobody knows whether these arrived there.
  final Set<String> maybe;

  /// There is another copy, or there may be.
  final bool exists;

  /// There is another copy, and nobody knows what it uses.
  final bool unknown;

  /// The tip link of the account's copy.
  final TipJar? tipJar;

  /// The links its songs are sold with, by song. Each one has its currency.
  final Map<String, StripeSongLink> songLinks;

  /// What it sells its songs for without a card.
  final SongOffer? offer;

  /// Whether the account is known to sell song [id].
  bool sells(String id) =>
      songLinks.containsKey(id) || (offer?.prices.containsKey(id) ?? false);

  /// Whether [id] has to stay.
  bool spares(String id) => uses.contains(id) || inDoubt(id);

  /// Whether [id] stays only because nobody knows better.
  bool inDoubt(String id) =>
      !uses.contains(id) && (unknown || maybe.contains(id));

  /// The same copy when nobody can say whether it is still there. What it used
  /// stays, and the artist reads why.
  OtherCopy get unconfirmed => OtherCopy(
      maybe: {...uses, ...maybe},
      exists: exists,
      unknown: unknown,
      tipJar: tipJar,
      songLinks: songLinks,
      offer: offer);
}

/// Songs that are sold by [methods], none of which is a card: the price of each,
/// in [currency] when that is known.
class SongOffer {
  const SongOffer(
      {required this.prices, required this.methods, this.currency});

  final Map<String, int> prices;
  final Set<String> methods;
  final String? currency;

  /// Null when [requests] sell nothing without a card.
  static SongOffer? of(SongRequestSettings? requests) {
    if (requests == null || !requests.enabled) return null;
    final methods = {...requests.methods}..remove('stripe');
    if (methods.isEmpty || requests.songs.isEmpty) return null;
    return SongOffer(
      prices: {
        for (final song in requests.songs)
          song.id: song.priceMinor ?? requests.defaultPriceMinor,
      },
      methods: methods,
      currency: requests.currency,
    );
  }

  static SongOffer? fromJson(Object? json) => switch (json) {
        {'prices': final Map prices, 'methods': final List methods} =>
          SongOffer(
            prices: prices.cast<String, int>(),
            methods: {...methods.cast<String>()},
            currency: json['currency'] as String?,
          ),
        _ => null,
      };

  Map<String, dynamic> toJson() => {
        'prices': prices,
        'methods': methods.toList(),
        'currency': ?currency,
      };
}
