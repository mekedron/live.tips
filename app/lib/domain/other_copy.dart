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
    this.offer = const SongOffer(whole: false),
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

  /// What the account's copy sells.
  final SongOffer offer;

  /// Whether the account is known to sell song [id].
  bool sells(String id) =>
      songLinks.containsKey(id) || offer.prices.containsKey(id);

  /// Whether the account is known not to sell song [id].
  bool sellsNot(String id) => offer.whole && !sells(id);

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

/// What an account sells for a band, as far as this device knows: its songs with
/// their prices, in [currency] when that is known, and its ways to pay other than
/// a card.
class SongOffer {
  const SongOffer({
    this.prices = const {},
    this.methods = const {},
    this.currency,
    this.links = const {},
    this.whole = true,
  });

  final Map<String, int> prices;
  final Set<String> methods;
  final String? currency;

  /// The card links that another device gave the songs. Nobody here knows more of
  /// them than the address on the page.
  final Map<String, String> links;

  /// Whether that is all the account sells. An older version of the app noted
  /// only the links of its songs.
  final bool whole;

  /// What the account sells with [requests].
  static SongOffer of(SongRequestSettings? requests) {
    if (requests == null || !requests.enabled) return const SongOffer();
    final methods = {...requests.methods};
    final byCard = methods.remove('stripe');
    return SongOffer(
      prices: {
        for (final song in requests.songs)
          if (methods.isNotEmpty || byCard && song.stripe != null)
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
            links: (json['links'] as Map? ?? const {}).cast<String, String>(),
            whole: json['whole'] != false,
          ),
        _ => null,
      };

  Map<String, dynamic> toJson() => {
        'prices': prices,
        'methods': methods.toList(),
        'currency': ?currency,
        if (links.isNotEmpty) 'links': links,
        if (!whole) 'whole': false,
      };
}

/// What the profile without an account has put on a page that an account uses,
/// too: all its songs and ways to pay, also those that the account has.
class OwnSongs {
  const OwnSongs(
      {this.prices = const {},
      this.links = const {},
      this.methods = const {},
      this.pages = const {}});

  /// What each song costs there. While nobody knows whether a message has arrived,
  /// a song can have two prices.
  final Map<String, Set<int>> prices;

  /// The addresses of the card links that its songs have.
  final Set<String> links;
  final Set<String> methods;

  /// Marks the songs that this device has left on the page, those of both copies.
  /// With any others another device has written the page since, all of it for the
  /// account. While a message is on its way there are two: the page before it and
  /// after it. Empty when nobody knows.
  final Set<String> pages;

  OwnSongs left(Set<String> pages) => OwnSongs(
      prices: prices, links: links, methods: methods, pages: pages);

  /// Whether the profile can have put song [id] there for [price].
  bool has(String id, Object? price) => prices[id]?.contains(price) ?? false;

  /// These or those from [before]: a message is on its way.
  OwnSongs or(OwnSongs? before) => before == null
      ? this
      : OwnSongs(
          prices: {
            ...before.prices,
            for (final MapEntry(key: id, value: price) in prices.entries)
              id: {...?before.prices[id], ...price},
          },
          links: {...before.links, ...links},
          methods: {...before.methods, ...methods},
        );

  static OwnSongs? fromJson(Object? json) => switch (json) {
        {
          'prices': final Map prices,
          'links': final List links,
          'methods': final List methods
        } =>
          OwnSongs(
            prices: {
              for (final MapEntry(key: id, value: price) in prices.entries)
                id as String: {...(price as List).cast<int>()},
            },
            links: {...links.cast<String>()},
            methods: {...methods.cast<String>()},
            pages: {...(json['pages'] as List? ?? const []).cast<String>()},
          ),
        _ => null,
      };

  Map<String, dynamic> toJson() => {
        'prices': {
          for (final MapEntry(key: id, value: price) in prices.entries)
            id: price.toList(),
        },
        'links': links.toList(),
        'methods': methods.toList(),
        if (pages.isNotEmpty) 'pages': pages.toList(),
      };
}
