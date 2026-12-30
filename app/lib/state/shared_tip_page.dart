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

/// The same, each with its price.
List<Map<String, dynamic>> _pricedSongsOf(Map<dynamic, dynamic> config) => [
      for (final song in _songsOf(config))
        {
          ...song,
          'priceMinor': song['priceMinor'] ?? config['defaultPriceMinor'],
        },
    ];

/// [config] with [songs], and with [methods] as well.
Map<String, dynamic> _joined(
        Map<String, dynamic> config, List<Map<String, dynamic>> songs,
        {required Iterable<String> methods}) =>
    {
      ...config,
      'methods': {...(config['methods'] as List).cast<String>(), ...methods}
          .toList(),
      'songs': songs.take(SongRequestSettings.maxSongs).toList(),
    };

/// Asks Stripe [question] about a link of a band, with one key of the band after
/// the other until one answers. Null when none can. Throws when Stripe cannot be
/// reached.
typedef AskStripe = Future<T?> Function<T>(
    Future<T?> Function(StripeRequests stripe) question);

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
    required AskStripe ask,
  })  : _data = data,
        _local = local,
        _copy = copy,
        _ask = ask,
        _bandId = bandId,
        super.of(_client);

  final RelayClient _client;
  final AccountDataRepository _data;
  final LocalStore _local;
  final String _bandId;

  /// What the account uses for the band now.
  final OtherCopy Function() _copy;

  final AskStripe _ask;

  /// Stripe is not asked again after it did not answer.
  bool _silent = false;

  Future<T?> _askOnce<T>(
      Future<T?> Function(StripeRequests stripe) question) async {
    if (_silent) return null;
    try {
      return await _ask(question);
    } catch (e) {
      debugPrint('stripe link on the page: ${e.runtimeType}');
      _silent = true;
      return null;
    }
  }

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
  /// different ones, a song goes without which has a link of another currency, or
  /// of one that nobody knows: Stripe is asked first.
  Future<Map<String, dynamic>?> _inCurrencyOf(Map<String, dynamic> page,
      RelayJar jar, Map<String, dynamic> config) async {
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
        if (song.stripe case final link? when link.currency == null)
          if (await _askOnce(
                  (stripe) => stripe.linkCurrency(link.paymentLinkId)) !=
              currency)
            song.id,
    };
    return {
      ...config,
      'songs': [
        for (final song in _songsOf(config))
          if (!unknown.contains(song['id'])) song,
      ],
    };
  }

  /// What [page] offers once the account has [config]. The songs that the profile
  /// on this device has put there stay, with the ways to pay that came with them.
  Future<Map<String, dynamic>> _besideProfile(Map<String, dynamic> page,
      RelayJar jar, Map<String, dynamic> config) async {
    final mine = await _inCurrencyOf(page, jar, config);
    if (mine == null) return kNoSongsWire;
    final now = page['requestsConfig'];
    if (now is! Map || now['enabled'] != true || !_local.hasBand(_bandId)) {
      return mine;
    }
    final noted = _local.readOwnPageSongs(_bandId);
    final links = _local.readOwnPageLinks(_bandId);
    final sold = mine['enabled'] == true ? _songsOf(mine) : const [];
    final ids = {for (final song in sold) song['id']};
    final profiles = [
      for (final song in _pricedSongsOf(now))
        if (noted.songs[song['id']] == song['priceMinor'] &&
            !ids.contains(song['id']) &&
            (song['stripeUrl'] == null || links.containsKey(song['stripeUrl'])))
          song,
    ];
    if (profiles.isEmpty) return mine;
    return _joined(
      sold.isEmpty ? {...now.cast<String, dynamic>(), 'methods': []} : mine,
      [...sold, ...profiles],
      methods: noted.methods
          .where((now['methods'] as List? ?? const []).contains),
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
  }) async =>
      _client.setJarRequests(
        jar: jar,
        secret: secret,
        config: config == null
            ? null
            : await _besideProfile(
                await readJar(jarId: jar.jarId, secret: secret ?? ''),
                jar,
                config),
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
    required super.ask,
    this.gone = const {},
    this.leaves = false,
    this.using,
  });

  /// Links that the band still has and is about to lose.
  final Set<String> gone;

  /// The profile is about to be deleted: all it has there comes off the page.
  final bool leaves;

  /// Switches the links in [gone] off next.
  final StripeRequests? using;

  /// What Stripe has said.
  final _answers = <String, bool?>{};

  bool _isOwn(String id) => !_copy().spares(id);

  /// The links of its own the band has now, by their addresses.
  Map<String, String> _own([TipJar? tip]) => {
        for (final MapEntry(key: url, value: id) in {
          for (final jar in [?_data.readTipJar(_bandId), ?tip])
            jar.url: jar.paymentLinkId,
          for (final song in _data.readBandSettings(_bandId).songRequests.songs)
            if (song.stripe case final link?) link.url: link.paymentLinkId,
        }.entries)
          if (_isOwn(id) && !_goes(id)) url: id,
      };

  bool _goes(String id) => leaves || gone.contains(id);

  /// Which addresses have to come off the page, as the ids of their links: this
  /// profile has put them there and has them no more. Noted before the page gets
  /// anything, so that a message that is lost is made up for by the next one.
  Future<String? Function(String? url)> _comesOff(Map<String, String> own) async {
    final goneNow = {
      for (final jar in [?_data.readTipJar(_bandId)])
        if (_goes(jar.paymentLinkId)) jar.url: jar.paymentLinkId,
      for (final song in _data.readBandSettings(_bandId).songRequests.songs)
        if (song.stripe case final link?
            when _goes(link.paymentLinkId))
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

  /// One that is off is remembered: the page can be out of reach now, and the key
  /// that knows it gone the next time.
  @override
  Future<bool?> _isOn(String id) async {
    if (_answers.containsKey(id)) return _answers[id];
    final on = await _askOnce((stripe) => stripe.linkActive(id));
    if (_silent) return null;
    if (on == false) await _local.noteLinkOff(_bandId, id);
    return _answers[id] = on;
  }

  /// Asks Stripe which links of the account are off that would take the place of
  /// one of this profile's. For when the page could not be told.
  Future<void> learnWhatIsOff() async {
    final account = _copy();
    final songs = {
      for (final song in _data.readBandSettings(_bandId).songRequests.songs)
        if (song.stripe != null) song.id,
    };
    for (final link in [
      ?account.tipJar?.paymentLinkId,
      for (final MapEntry(key: id, value: link) in account.songLinks.entries)
        if (songs.contains(id)) link.paymentLinkId,
    ]) {
      await _isOn(link);
    }
  }

  /// Whether fans can still pay through [id], a link of this profile's that it
  /// has no more, and will for now. While Stripe answers [using], whoever takes it
  /// off the page switches it off next. Otherwise it is on as long as a list names
  /// it to the artist and Stripe does not say that it is off. With another tip
  /// link of its own the profile is still at Stripe, and switches its old ones
  /// off itself.
  Future<bool> _staysOn(String id) async {
    final tip = _data.readTipJar(_bandId)?.paymentLinkId;
    if (tip != null && _isOwn(tip) && !gone.contains(tip)) return false;
    return _local.readStripeLeftovers().any(
            (kept) => kept.left.linkList.any((link) => link.id == id)) &&
        switch (await _isOn(id)) {
          null => true,
          final on => on && using == null,
        };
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
            !_goes(stripeLink.paymentLinkId)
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
    if (config == null) {
      return _client.setJarRequests(
        jar: jar,
        secret: secret,
        open: open,
        queue: queue,
        resetBy: resetBy,
        closeOf: closeOf,
        statuses: statuses,
      );
    }
    final own = _own();
    final comesOff = await _comesOff(own);
    final page = await readJar(jarId: jar.jarId, secret: secret ?? '');
    final offer = await _besideAccount(
      page,
      // Null when its prices are no numbers in the currency of the page.
      leaves ? null : await _inCurrencyOf(page, jar, config),
      jar: jar,
      own: own,
      comesOff: comesOff,
    );
    // Before the page gets them: when the message or its answer is lost, the page
    // can have the ones from before, too.
    final noted = _local.readOwnPageSongs(_bandId);
    await _local.saveOwnPageSongs(_bandId,
        songs: {...noted.songs, ...offer.songs},
        methods: {...noted.methods, ...offer.methods});
    await _client.setJarRequests(
      jar: jar,
      secret: secret,
      config: offer.config,
      open: open,
      queue: queue,
      resetBy: resetBy,
      closeOf: closeOf,
      statuses: statuses,
    );
    await _local.saveOwnPageSongs(_bandId,
        songs: offer.songs, methods: offer.methods);
  }

  /// What [page] offers after [next], the songs of this profile, and which of it
  /// is this profile's: its songs with their prices, and the ways to pay that
  /// nobody else has there. Without [next] the profile sells nothing.
  ///
  /// The one rule: each copy changes only its own songs and ways to pay. A song
  /// of the page is the account's when its card link is not this profile's, and
  /// the profile has none for it.
  /// Without a card link it is the profile's when the profile put it there, or
  /// when it has the song and the account is not known to sell it.
  ///
  /// A page has one list of ways to pay for all songs. While both copies sell
  /// there, it has those of both.
  Future<
      ({
        Map<String, dynamic> config,
        Map<String, int> songs,
        Set<String> methods
      })> _besideAccount(
    Map<String, dynamic> page,
    Map<String, dynamic>? next, {
    required RelayJar jar,
    required Map<String, String> own,
    required String? Function(String? url) comesOff,
  }) async {
    final account = _copy();
    final noted = _local.readOwnPageSongs(_bandId);
    final now = (page['requestsConfig'] as Map?)?.cast<String, dynamic>();
    final methodsNow = [...?(now?['methods'] as List?)?.cast<String>()];
    final has = {
      for (final song in _data.readBandSettings(_bandId).songRequests.songs)
        song.id,
    };
    final byCard = (next?['methods'] as List? ?? const []).contains('stripe');
    final mine = {
      if (next != null && next['enabled'] == true)
        for (final song in _pricedSongsOf(next))
          song['id'] as String:
              byCard && own.containsKey(song['stripeUrl'] as String? ?? '')
                  ? song
                  : ({...song}..remove('stripeUrl')),
    };

    final others = <String, Map<String, dynamic>>{};
    final methods = <String>{};
    for (final song in [
      if (now != null && now['enabled'] == true) ..._pricedSongsOf(now),
    ]) {
      final id = song['id'] as String;
      final url = song['stripeUrl'] as String?;
      final ownLink = comesOff(url) ?? own[url];
      // A card link of the profile's own takes the place of any other.
      if (mine[id]?['stripeUrl'] != null) continue;
      if (url == null
          ? noted.songs[id] != song['priceMinor'] &&
              (account.sells(id) || !has.contains(id))
          : ownLink == null) {
        others[id] = song;
        continue;
      }
      if (ownLink == null) continue;
      // Its own link goes, and what the account sells takes its place.
      if (await _accountsSong(song, jar.currency.toLowerCase())
          case final back?) {
        others[id] = back;
        methods.add('stripe');
      } else if (account.offer case SongOffer(:final prices, :final currency)
          when prices.containsKey(id) &&
              currency == jar.currency.toLowerCase()) {
        others[id] = {...song, 'priceMinor': prices[id]}..remove('stripeUrl');
        methods.addAll(account.offer!.methods.where((method) =>
            jar.takes(method) && requestMethodEligible(method, currency!)));
      } else if (!leaves && own[url] == null && await _staysOn(ownLink)) {
        others[id] = song;
        methods.add('stripe');
      }
    }
    if (others.isNotEmpty) {
      methods.addAll(methodsNow.where((method) =>
          !noted.methods.contains(method) ||
          (account.offer?.methods.contains(method) ?? false) ||
          method == 'stripe' &&
              others.values.any((song) => song['stripeUrl'] != null)));
    }

    mine.removeWhere((id, _) => others.containsKey(id));
    final ({Map<String, int> songs, Set<String> methods}) put = (
      songs: {
        for (final MapEntry(key: id, value: song) in mine.entries)
          id: song['priceMinor'] as int,
      },
      methods: {
        if (mine.isNotEmpty)
          for (final method in next!['methods'] as List)
            if (!methods.contains(method)) method as String,
      },
    );
    if (others.isEmpty) {
      // Switched off by both, or this profile alone sells here.
      return (
        config: next == null
            ? kNoSongsWire
            : next['enabled'] != true
                ? (now != null && now['enabled'] != true ? now : next)
                : {
                    ...next,
                    'songs': [
                      for (final song in _songsOf(next))
                        mine[song['id']]?['stripeUrl'] != null
                            ? song
                            : ({...song}..remove('stripeUrl')),
                    ],
                  },
        songs: put.songs,
        methods: put.methods,
      );
    }
    if (mine.isEmpty) {
      return (
        config: {
          ...now!,
          'methods': [
            ...methodsNow.where(methods.contains),
            ...methods.where((method) => !methodsNow.contains(method)),
          ],
          'songs': others.values.toList(),
        },
        songs: put.songs,
        methods: put.methods,
      );
    }
    // In the order of the profile. None of the account's is left out.
    final room = SongRequestSettings.maxSongs - others.length;
    final kept = mine.keys.take(room).toSet();
    return (
      config: _joined(
        next!,
        [
          for (final song in _songsOf(next))
            ?others.remove(song['id']) ??
                (kept.contains(song['id']) ? mine[song['id']] : null),
          ...others.values,
        ],
        methods: methods,
      ),
      songs: put.songs,
      methods: put.methods,
    );
  }
}
