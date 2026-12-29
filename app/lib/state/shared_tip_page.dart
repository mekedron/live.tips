import 'package:flutter/foundation.dart';

import '../data/local_store.dart';
import '../data/relay/relay_client.dart';
import '../data/repository/account_data_repository.dart';
import '../data/stripe/stripe_requests.dart';
import '../domain/other_copy.dart';
import '../domain/relay_jar.dart';
import '../domain/song_request_settings.dart';
import '../domain/suggested_amounts.dart';
import '../domain/tip_jar.dart';

/// Tells the live.tips page of a band in the profile without an account
/// something, while an account has the band and its page, too, or may have them
/// ([OtherCopy]).
///
/// The one rule: only a card link of this profile's own comes onto the page or
/// off it. Every other one stays as the page has it, because the account may
/// have changed it since this device last heard of it. So the page is asked
/// first, every time.
class SharedTipPageClient extends RelayClient {
  SharedTipPageClient(
    this._client, {
    required AccountDataRepository data,
    required LocalStore local,
    required String bandId,
    this.gone = const {},
    this.using,
  })  : _data = data,
        _local = local,
        _bandId = bandId,
        super.of(_client);

  final RelayClient _client;
  final AccountDataRepository _data;
  final LocalStore _local;
  final String _bandId;

  /// Links that the band still has and is about to lose.
  final Set<String> gone;

  /// To ask whether a link of the account is still on.
  final StripeRequests? using;

  bool _isOwn(String id) => !_local.accountCopy(_bandId).spares(id);

  /// The links of its own the band has now, by their addresses.
  Map<String, String> _own([TipJar? tip]) => {
        for (final MapEntry(key: url, value: id) in {
          for (final jar in [?_data.readTipJar(_bandId), ?tip])
            jar.url: jar.paymentLinkId,
          for (final song in _data.readBandSettings(_bandId).songRequests.songs)
            if (song.stripe case final link?) link.url: link.paymentLinkId,
        }.entries)
          if (_isOwn(id) && !gone.contains(id)) url: id,
      };

  /// Which addresses have to come off the page: this profile has put them there
  /// and has them no more. Noted before the page gets anything, so that a
  /// message that is lost is made up for by the next one.
  Future<bool Function(String url)> _comesOff(Map<String, String> own) async {
    final goneNow = {
      for (final jar in [?_data.readTipJar(_bandId)])
        if (gone.contains(jar.paymentLinkId)) jar.url: jar.paymentLinkId,
      for (final song in _data.readBandSettings(_bandId).songRequests.songs)
        if (song.stripe case final link?
            when gone.contains(link.paymentLinkId))
          link.url: link.paymentLinkId,
    };
    final noted = {..._local.readOwnPageLinks(_bandId), ...goneNow, ...own};
    await _local.saveOwnPageLinks(_bandId, noted);
    return (url) => switch (noted[url]) {
          null => false,
          final id => !own.containsKey(url) && _isOwn(id),
        };
  }

  Future<void> noteOwnLinks() => _comesOff(_own());

  /// Those of [links] that the page shows no more once it was told: only what
  /// this profile has put there itself.
  Set<String> offPage(Iterable<String> links) => {...links}
      .intersection(_local.readOwnPageLinks(_bandId).values.toSet());

  /// The tip link of the account, when it is sure that fans can pay through it.
  Future<TipJar?> _accountsLink() async {
    final link = _local.accountCopy(_bandId).tipJar;
    try {
      return link != null && await using?.linkActive(link.paymentLinkId) == true
          ? link
          : null;
    } catch (e) {
      debugPrint('stripe link of the account: ${e.runtimeType}');
      return null;
    }
  }

  static ({String? url, String? currency}) _cardOf(Map<String, dynamic> page) {
    final profile = page['profile'];
    if (profile is! Map) return (url: null, currency: null);
    final methods = profile['methods'];
    return (
      url: methods is Map ? methods['stripeUrl'] as String? : null,
      currency: profile['currency'] as String?,
    );
  }

  /// Whether [jar] keeps a card button that is not this profile's, and the
  /// currency with it.
  Future<bool> keepsCard(RelayJar jar, String secret) async {
    final tip = _data.readTipJar(_bandId);
    if (tip != null && _isOwn(tip.paymentLinkId)) return false;
    final comesOff = await _comesOff(_own());
    final url = _cardOf(await readJar(jarId: jar.jarId, secret: secret)).url;
    return url != null && !comesOff(url);
  }

  @override
  Future<void> updateJar({
    required RelayJar jar,
    required String? secret,
    required String artistName,
    String? message,
    TipJar? stripeLink,
    ({String url, String? currency})? keepsCard,
    SuggestedAmounts? Function()? suggestedAmounts,
  }) async {
    final own = stripeLink != null &&
            _isOwn(stripeLink.paymentLinkId) &&
            !gone.contains(stripeLink.paymentLinkId)
        ? stripeLink
        : null;
    final comesOff = await _comesOff(_own(own));
    var link = own;
    var page = jar;
    ({String url, String? currency})? stays;
    if (own == null) {
      final now = await readJar(jarId: jar.jarId, secret: secret ?? '');
      final (:url, :currency) = _cardOf(now);
      if (url != null && comesOff(url)) {
        link = await _accountsLink();
        page = jar.copyWith(currency: link?.currency);
      } else if (url != null) {
        final noted = now['stripeLink'];
        stays = (
          url: url,
          currency: noted is Map && noted['url'] == url
              ? noted['currency'] as String?
              : null,
        );
        page = jar.copyWith(currency: currency);
      }
    }
    await _client.updateJar(
      jar: page,
      secret: secret,
      artistName: artistName,
      message: message,
      stripeLink: link,
      keepsCard: stays,
      suggestedAmounts: suggestedAmounts,
    );
  }

  @override
  Future<void> setJarRequests({
    required RelayJar jar,
    required String secret,
    Map<String, dynamic>? config,
    bool? open,
    Map<String, dynamic>? queue,
    String? resetBy,
    String? closeOf,
    Map<String, dynamic>? statuses,
  }) async {
    var songs = config;
    if (config != null) {
      final own = _own();
      final comesOff = await _comesOff(own);
      final page = await readJar(jarId: jar.jarId, secret: secret);
      final now = page['requestsConfig'];
      if (now is Map) {
        songs = _songs(
          now.cast(),
          // Its prices are numbers in the currency of the profile.
          _cardOf(page).currency == jar.currency.toLowerCase() ? config : null,
          own: own.containsKey,
          comesOff: comesOff,
        );
      } else {
        songs = _withoutOthers(config, own.containsKey);
      }
    }
    await _client.setJarRequests(
      jar: jar,
      secret: secret,
      config: songs,
      open: open,
      queue: queue,
      resetBy: resetBy,
      closeOf: closeOf,
      statuses: statuses,
    );
  }

  static List<Map<String, dynamic>> _songsOf(Map<String, dynamic> config) => [
        for (final song in config['songs'] as List? ?? const [])
          (song as Map).cast<String, dynamic>(),
      ];

  static Map<String, dynamic> _withoutOthers(
          Map<String, dynamic> config, bool Function(String url) own) =>
      {
        ...config,
        'songs': [
          for (final song in _songsOf(config))
            own(song['stripeUrl'] as String? ?? '')
                ? song
                : ({...song}..remove('stripeUrl')),
        ],
      };

  /// What the page offers after [next], when it offers [now]: a song with a card
  /// link that is not this profile's stays as it is there. Without [next], or
  /// while that sells nothing, the page only loses what [comesOff].
  static Map<String, dynamic> _songs(
    Map<String, dynamic> now,
    Map<String, dynamic>? next, {
    required bool Function(String url) own,
    required bool Function(String url) comesOff,
  }) {
    final before = _songsOf(now);
    bool leaves(Map<String, dynamic> song) =>
        comesOff(song['stripeUrl'] as String? ?? '');
    final stay = {
      for (final song in before)
        if (song['stripeUrl'] != null && !leaves(song))
          song['id'] as String: {
            ...song,
            'priceMinor': song['priceMinor'] ?? now['defaultPriceMinor'],
          },
    };
    if (next == null ||
        next['enabled'] != true && (stay.isNotEmpty || before.any(leaves))) {
      return {
        ...now,
        'songs': [
          for (final song in before)
            leaves(song) ? ({...song}..remove('stripeUrl')) : song,
        ],
      };
    }
    final songs = [
      for (final song in _songsOf(_withoutOthers(next, own)))
        if (song['stripeUrl'] != null)
          song
        else
          stay[song['id']] ?? song,
    ];
    final ids = {for (final song in songs) song['id']};
    final methods = [...(next['methods'] as List).cast<String>()];
    if (stay.isNotEmpty && !methods.contains('stripe')) {
      if ((now['methods'] as List? ?? const []).contains('stripe')) {
        methods.add('stripe');
      }
    }
    final others = [
      for (final MapEntry(key: id, value: song) in stay.entries)
        if (!ids.contains(id)) song,
    ];
    return {
      ...next,
      'methods': methods,
      'songs': [
        ...songs.take(SongRequestSettings.maxSongs - others.length),
        ...others,
      ],
    };
  }
}
