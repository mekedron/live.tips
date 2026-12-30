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

({String? url, String? currency}) _cardOf(Map<String, dynamic> page) {
  final profile = page['profile'];
  if (profile is! Map) return (url: null, currency: null);
  final methods = profile['methods'];
  return (
    url: methods is Map ? methods['stripeUrl'] as String? : null,
    currency: profile['currency'] as String?,
  );
}

List<Map<String, dynamic>> _songsOf(Object? config) => [
      for (final song in config is Map
          ? config['songs'] as List? ?? const []
          : const [])
        (song as Map).cast<String, dynamic>(),
    ];

/// Tells the live.tips page of a band something that is in an account and in the
/// profile without one, which both use the page.
///
/// Prices on the page are numbers in its currency, and the two copies can have
/// different ones. The one rule: before the page gets another currency, all songs
/// come off it. Afterwards only those come back whose link and price are in the
/// new one. When a message is lost in between, songs are missing, but none has a
/// wrong price.
///
/// This one is for the account. The profile without one has more to look after
/// ([SharedTipPageClient]).
class SharedPageClient extends RelayClient {
  SharedPageClient(
    this._client, {
    required AccountDataRepository data,
    required LocalStore local,
    required String bandId,
    required OtherCopy Function() copy,
  })  : _data = data,
        _local = local,
        _copy = copy,
        _bandId = bandId,
        super.of(_client);

  final RelayClient _client;
  final AccountDataRepository _data;
  final LocalStore _local;
  final String _bandId;

  /// What the account uses for the band now.
  final OtherCopy Function() _copy;

  /// Whether link [id] is on. Null when nobody can say it.
  Future<bool?> _isOn(String id) async => null;

  @override
  Future<void> updateJar({
    required RelayJar jar,
    required String? secret,
    required String artistName,
    String? message,
    TipJar? stripeLink,
    ({String url, String? currency})? keepsCard,
    SuggestedAmounts? Function()? suggestedAmounts,
  }) async =>
      _change(
        await readJar(jarId: jar.jarId, secret: secret ?? ''),
        jar: jar,
        secret: secret,
        artistName: artistName,
        message: message,
        stripeLink: stripeLink,
        keepsCard: keepsCard,
        suggestedAmounts: suggestedAmounts,
      );

  /// The only place that changes the page, which is [now] so far, and the only
  /// one that can give it another currency.
  Future<void> _change(
    Map<String, dynamic> now, {
    required RelayJar jar,
    required String? secret,
    required String artistName,
    required String? message,
    required TipJar? stripeLink,
    required ({String url, String? currency})? keepsCard,
    required SuggestedAmounts? Function()? suggestedAmounts,
  }) async {
    final currency = jar.currency.toLowerCase();
    final config = now['requestsConfig'];
    final turns = _cardOf(now).currency?.toLowerCase() != currency &&
        _songsOf(config).isNotEmpty;
    final songs = [
      if (turns)
        for (final song in _songsOf(config))
          ?await _accountsSong(song, currency),
    ];
    Future<void> offer(Map<String, dynamic> config) => _client.setJarRequests(
        jar: jar, secret: secret, config: config);
    if (turns) await offer(kNoSongsWire);
    await _client.updateJar(
      jar: jar,
      secret: secret,
      artistName: artistName,
      message: message,
      stripeLink: stripeLink,
      keepsCard: keepsCard,
      suggestedAmounts: suggestedAmounts,
    );
    if (songs.isEmpty) return;
    await offer({
      ...(config as Map).cast<String, dynamic>(),
      // Every song has its own. The old number may not even be allowed.
      'defaultPriceMinor': songs.first['priceMinor'],
      'songs': songs,
    });
  }

  /// [song] of the page with the account's link and price. Null when it has none
  /// in [currency], or when that is off.
  Future<Map<String, dynamic>?> _accountsSong(
      Map<String, dynamic> song, String? currency) async {
    final link = _copy().songLinks[song['id']];
    return link != null &&
            link.currency == currency &&
            await _isOn(link.paymentLinkId) != false
        ? {...song, 'stripeUrl': link.url, 'priceMinor': link.priceMinor}
        : null;
  }

  /// [config], the songs of this copy with prices in the currency of [jar], when
  /// [page] has that currency. Otherwise null. While the two copies have
  /// different ones, a song goes without which has a link of a currency that
  /// nobody knows.
  Map<String, dynamic>? _inCurrencyOf(
      Map<String, dynamic> page, RelayJar jar, Map<String, dynamic> config) {
    final currency = jar.currency.toLowerCase();
    if (_cardOf(page).currency?.toLowerCase() != currency) return null;
    final account = _copy();
    final currencies = {
      currency,
      ?_local.readRelayJar(_bandId)?.currency.toLowerCase(),
      ?account.tipJar?.currency.toLowerCase(),
      for (final link in account.songLinks.values) ?link.currency,
    };
    if (currencies.length < 2) return config;
    final unknown = {
      for (final song in _data.readBandSettings(_bandId).songRequests.songs)
        if (song.stripe case final link? when link.currency == null) song.id,
    };
    final songs = [
      for (final song in _songsOf(config))
        if (!unknown.contains(song['id'])) song,
    ];
    return songs.isEmpty ? kNoSongsWire : {...config, 'songs': songs};
  }

  @override
  Future<void> setJarRequests({
    required RelayJar jar,
    required String? secret,
    Map<String, dynamic>? config,
    bool? open,
    Map<String, dynamic>? queue,
    String? resetBy,
    String? closeOf,
    Map<String, dynamic>? statuses,
  }) async =>
      _client.setJarRequests(
        jar: jar,
        secret: secret,
        config: config == null
            ? null
            : _inCurrencyOf(
                    await readJar(jarId: jar.jarId, secret: secret ?? ''),
                    jar,
                    config) ??
                kNoSongsWire,
        open: open,
        queue: queue,
        resetBy: resetBy,
        closeOf: closeOf,
        statuses: statuses,
      );
}

/// Tells the live.tips page of a band in the profile without an account
/// something, while an account has the band and its page, too, or may have them
/// ([OtherCopy]).
///
/// The one rule: only a card link of this profile's own comes onto the page or
/// off it. Every other one stays as the page has it, because the account may
/// have changed it since this device last heard of it. So the page is asked
/// first, every time.
///
/// Where a link of this profile's leaves the page, the one the account is known
/// to have takes its place: while the page showed this profile's, no other
/// device has put a newer one there. Only when Stripe says that it is off, it
/// does not. When there is none to put there, this profile's stays until it is
/// off, so that no working button is lost.
class SharedTipPageClient extends SharedPageClient {
  SharedTipPageClient(
    super._client, {
    required super.data,
    required super.local,
    required super.bandId,
    required super.copy,
    this.gone = const {},
    this.using,
  });

  /// Links that the band still has and is about to lose.
  final Set<String> gone;

  /// To ask whether a link is still on.
  final StripeRequests? using;

  /// What Stripe has said. It is not asked again after it did not answer.
  final _answers = <String, bool?>{};
  bool _silent = false;

  bool _isOwn(String id) => !_copy().spares(id);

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

  /// Which addresses have to come off the page, as the ids of their links: this
  /// profile has put them there and has them no more. Noted before the page gets
  /// anything, so that a message that is lost is made up for by the next one.
  Future<String? Function(String? url)> _comesOff(Map<String, String> own) async {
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
          final id? when !own.containsKey(url) && _isOwn(id) => id,
          _ => null,
        };
  }

  Future<void> noteOwnLinks() => _comesOff(_own());

  /// Those of [links] that the page shows no more once it was told: only what
  /// this profile has put there itself.
  Set<String> offPage(Iterable<String> links) => {...links}
      .intersection(_local.readOwnPageLinks(_bandId).values.toSet());

  @override
  Future<bool?> _isOn(String id) async {
    if (using == null || _silent) return null;
    if (_answers.containsKey(id)) return _answers[id];
    try {
      return _answers[id] = await using!.linkActive(id);
    } catch (e) {
      debugPrint('stripe link on the page: ${e.runtimeType}');
      _silent = true;
      return null;
    }
  }

  /// Whether fans can still pay through [id], a link of this profile's that it
  /// has no more, and will for now. While Stripe answers, whoever takes it off
  /// the page switches it off next. Otherwise it is on as long as a list names
  /// it to the artist. With another tip link of its own the profile is still at
  /// Stripe, and switches its old ones off itself.
  Future<bool> _staysOn(String id) async {
    final tip = _data.readTipJar(_bandId)?.paymentLinkId;
    if (tip != null && _isOwn(tip) && !gone.contains(tip)) return false;
    return _local.readStripeLeftovers().any(
            (kept) => kept.left.linkList.any((link) => link.id == id)) &&
        await _isOn(id) == null;
  }

  /// The card button of [page] when this profile has none of its own for it: a
  /// link that stays there, or the [accounts] back in place of one that comes
  /// off. Neither when it gets none.
  Future<({({String url, String? currency})? stays, TipJar? accounts})>
      _cardOfOthers(Map<String, dynamic> page,
          String? Function(String? url) comesOff) async {
    final url = _cardOf(page).url;
    if (url == null) return (stays: null, accounts: null);
    final leaves = comesOff(url);
    if (leaves != null) {
      final link = _copy().tipJar;
      if (link != null && await _isOn(link.paymentLinkId) != false) {
        return (stays: null, accounts: link);
      }
      if (!await _staysOn(leaves)) return (stays: null, accounts: null);
    }
    final noted = page['stripeLink'];
    return (
      stays: (
        url: url,
        currency: noted is Map && noted['url'] == url
            ? noted['currency'] as String?
            : null,
      ),
      accounts: null,
    );
  }

  /// Whether [jar] keeps a card button that is not this profile's, and the
  /// currency with it.
  Future<bool> keepsCard(RelayJar jar, String secret) async {
    final tip = _data.readTipJar(_bandId);
    if (tip != null && _isOwn(tip.paymentLinkId)) return false;
    final comesOff = await _comesOff(_own());
    final page = await readJar(jarId: jar.jarId, secret: secret);
    final (:stays, :accounts) = await _cardOfOthers(page, comesOff);
    return stays != null || accounts != null;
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
    final now = await readJar(jarId: jar.jarId, secret: secret ?? '');
    final (:stays, :accounts) = own != null
        ? (stays: null, accounts: null)
        : await _cardOfOthers(now, comesOff);
    await _change(
      now,
      jar: jar.copyWith(
          currency: stays != null ? _cardOf(now).currency : accounts?.currency),
      secret: secret,
      artistName: artistName,
      message: message,
      stripeLink: own ?? accounts,
      keepsCard: stays,
      suggestedAmounts: suggestedAmounts,
    );
  }

  @override
  Future<void> setJarRequests({
    required RelayJar jar,
    required String? secret,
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
      final page = await readJar(jarId: jar.jarId, secret: secret ?? '');
      // Null when its prices are no numbers in the currency of the page.
      final next = _inCurrencyOf(page, jar, config);
      final now = page['requestsConfig'];
      if (now is Map) {
        final currency = _cardOf(page).currency;
        final before = now.cast<String, dynamic>();
        final after = [
          for (final song in _songsOf(before))
            switch (comesOff(song['stripeUrl'] as String?)) {
              null => song,
              final id => await _songWithout(id, song, currency),
            },
        ];
        songs = _songs(
          {...before, 'songs': after},
          next,
          own: own.containsKey,
          changed: _songsOf(before)
              .any((song) => comesOff(song['stripeUrl'] as String?) != null),
        );
      } else {
        songs = next == null
            ? kNoSongsWire
            : _withoutOthers(next, own.containsKey);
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

  /// [song] of the page without the link [id] of this profile's: with the
  /// account's back, when it has one in the [currency] of the page.
  Future<Map<String, dynamic>> _songWithout(
          String id, Map<String, dynamic> song, String? currency) async =>
      await _accountsSong(song, currency) ??
      (await _staysOn(id) ? song : ({...song}..remove('stripeUrl')));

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

  /// What the page offers after [next], when it offers [now], where the links
  /// that come off are gone already ([changed]): a song with a card link that is
  /// not this profile's stays as it is there. Without [next], or while that sells
  /// nothing, the page gets nothing else.
  static Map<String, dynamic> _songs(
    Map<String, dynamic> now,
    Map<String, dynamic>? next, {
    required bool Function(String url) own,
    required bool changed,
  }) {
    final stay = {
      for (final song in _songsOf(now))
        if (song['stripeUrl'] != null)
          song['id'] as String: {
            ...song,
            'priceMinor': song['priceMinor'] ?? now['defaultPriceMinor'],
          },
    };
    if (next == null ||
        next['enabled'] != true && (stay.isNotEmpty || changed)) {
      return now;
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
