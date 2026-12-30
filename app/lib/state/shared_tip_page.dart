import 'package:flutter/foundation.dart';

import '../data/local_store.dart';
import '../data/relay/relay_client.dart';
import '../data/repository/account_data_repository.dart';
import '../data/stripe/stripe_requests.dart';
import '../domain/other_copy.dart';
import '../domain/profile_save.dart';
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

Map<String, dynamic> _withoutLink(Map<String, dynamic> song) =>
    {...song}..remove('stripeUrl');

/// The same as fans see them: each with its price, and with its card link only
/// when [config] sells by card. Another copy that does so must not bring it back.
List<Map<String, dynamic>> _pricedSongsOf(Map<dynamic, dynamic> config) {
  final byCard = (config['methods'] as List? ?? const []).contains('stripe');
  return [
    for (final song in _songsOf(config))
      {
        ...byCard ? song : _withoutLink(song),
        'priceMinor': song['priceMinor'] ?? config['defaultPriceMinor'],
      },
  ];
}

/// The same for the same songs, prices, card links and ways to pay.
String _markOf(Object? config) {
  final sells = config is Map && config['enabled'] == true;
  final songs = sells ? _pricedSongsOf(config) : const [];
  return SentProfile.mark([
    for (final song in songs)
      [song['id'], song['priceMinor'], song['stripeUrl']],
    if (songs.isNotEmpty)
      [...(config as Map)['methods'] as List].cast<String>()..sort(),
  ]);
}

/// Whether fans can pay with [method] on [page]. For cards each song has its link.
bool _takes(Map<String, dynamic> page, String method) {
  final profile = page['profile'];
  final methods = profile is Map ? profile['methods'] : null;
  return method == 'stripe' ||
      methods is Map &&
          methods[switch (method) {
                'revolut' => 'revolutUsername',
                'mobilepay' => 'mobilepayBoxId',
                'monzo' => 'monzoUsername',
                _ => '',
              }] !=
              null;
}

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
    if (turns) {
      await offer(kNoSongsWire);
      await _cleared(jar, now);
    }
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
    final back = {
      ...(config as Map).cast<String, dynamic>(),
      // Every song has its own. The old number may not even be allowed.
      'defaultPriceMinor': songs.first['priceMinor'],
      'songs': songs,
    };
    await _local.saveOwnPageSongs(_bandId, jar.jarId,
        OwnSongs(pages: {_markOf(null), _markOf(back)}));
    await offer(back);
    await _local.saveOwnPageSongs(
        _bandId, jar.jarId, OwnSongs(pages: {_markOf(back)}));
  }

  /// This device has taken all songs off the page, which was [before].
  Future<void> _cleared(RelayJar jar, Map<String, dynamic> before) =>
      _local.saveOwnPageSongs(
          _bandId, jar.jarId, OwnSongs(pages: {_markOf(null)}));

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

  /// What [page] offers once the account has [config]. A song that the profile on
  /// this device has put there and still sells stays, with all its ways to pay.
  Future<Map<String, dynamic>> _besideProfile(Map<String, dynamic> page,
      RelayJar jar, Map<String, dynamic> config) async {
    final mine = await _inCurrencyOf(page, jar, config);
    if (mine == null) return kNoSongsWire;
    final now = page['requestsConfig'];
    final own = _local.readRelayJar(_bandId);
    final put = _local.readOwnPageSongs(_bandId, jarId: jar.jarId);
    if (now is! Map ||
        now['enabled'] != true ||
        !_local.hasBand(_bandId) ||
        put == null ||
        own?.jarId != jar.jarId ||
        own!.currency.toLowerCase() != jar.currency.toLowerCase()) {
      return mine;
    }
    final offer = requestsConfigWire(
        _local.readBandSettings(_bandId).songRequests,
        page: own);
    if (offer['enabled'] != true) return mine;
    final methods = {
      for (final method in put.methods.intersection({
        ...offer['methods'] as List,
      }))
        if (_takes(page, method)) method,
    };
    final sold = mine['enabled'] == true ? _songsOf(mine) : const [];
    final ids = {for (final song in sold) song['id']};
    final shown = {for (final song in _songsOf(now)) song['id']: song};
    final profiles = <Map<String, dynamic>>[];
    for (final song in _pricedSongsOf(offer)) {
      final id = song['id'] as String;
      if (ids.contains(id) ||
          !shown.containsKey(id) ||
          !put.has(id, song['priceMinor'])) {
        continue;
      }
      final url = song['stripeUrl'] as String?;
      final byCard = url != null &&
          methods.contains('stripe') &&
          (url == shown[id]!['stripeUrl'] ||
              _local.readOwnPageLinks(_bandId).containsKey(url) ||
              await _profilesLinkIsOn(id));
      if (byCard || methods.any((method) => method != 'stripe')) {
        profiles.add(byCard ? song : _withoutLink(song));
      }
    }
    if (profiles.isEmpty) return mine;
    final byCard = (mine['methods'] as List).contains('stripe');
    return _joined(
      sold.isEmpty ? {...now.cast<String, dynamic>(), 'methods': []} : mine,
      [
        for (final song in sold) byCard ? song : _withoutLink(song),
        ...profiles,
      ],
      methods: methods,
    );
  }

  /// Whether Stripe says that the link of the profile's song [id] is on. It can
  /// be one that both copies had, and another device has switched it off.
  Future<bool> _profilesLinkIsOn(String id) async {
    final link = _local
        .readBandSettings(_bandId)
        .songRequests
        .songs
        .where((song) => song.id == id)
        .firstOrNull
        ?.stripe;
    return link != null &&
        await _askOnce((stripe) => stripe.linkActive(link.paymentLinkId)) ==
            true;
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
    final sells = _data.readBandSettings(_bandId).songRequests;
    final offer = config == null
        ? null
        : await _besideProfile(
            await readJar(jarId: jar.jarId, secret: secret ?? ''), jar, config);
    final put = offer == null
        ? null
        : _local.readOwnPageSongs(_bandId, jarId: jar.jarId);
    if (put != null) {
      // Nobody knows more than before of a page that nobody had noted.
      await _local.saveOwnPageSongs(_bandId, jar.jarId,
          put.left({...put.pages, if (put.pages.isNotEmpty) _markOf(offer)}));
    }
    await _client.setJarRequests(
      jar: jar,
      secret: secret,
      config: offer,
      open: open,
      queue: queue,
      resetBy: resetBy,
      closeOf: closeOf,
      statuses: statuses,
    );
    if (put != null) {
      await _local.saveOwnPageSongs(
          _bandId, jar.jarId, put.left({_markOf(offer)}));
    }
    if (offer == null) return;
    await _local.noteAccountSells(
        _bandId, SongOffer.of(sells), LocalStore.soldLinks(sells));
  }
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

  /// What the account sells is known from the page as it was.
  @override
  Future<void> _cleared(RelayJar jar, Map<String, dynamic> before) async {
    final own = _own();
    await _accountOn(before, _local.readOwnPageSongs(_bandId, jarId: jar.jarId),
        own: own, comesOff: await _comesOff(own));
    await super._cleared(jar, before);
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
    final put = _local.readOwnPageSongs(_bandId, jarId: jar.jarId);
    final account = await _accountOn(page, put, own: own, comesOff: comesOff);
    final offer = await _besideAccount(
      page,
      // Null when its prices are no numbers in the currency of the page.
      leaves ? null : await _inCurrencyOf(page, jar, config),
      jar: jar,
      own: own,
      comesOff: comesOff,
      account: account,
    );
    // Before the page gets them: when the message or its answer is lost, the page
    // can have the ones from before, too. What the account sells there has just
    // been noted.
    await _local.saveOwnPageSongs(
        _bandId,
        jar.jarId,
        offer.puts.or(put).left(
            {_markOf(page['requestsConfig']), _markOf(offer.config)}));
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
    await _local.saveOwnPageSongs(
        _bandId, jar.jarId, offer.puts.left({_markOf(offer.config)}));
  }

  /// What the account sells, once [page] has been asked, and which songs there are
  /// the [accounts]. What this device knows can be old: another one may have
  /// changed the account's songs since, and only the page shows it. That is noted,
  /// because a card link of the profile's own can cover the account's song next.
  /// The page as this device has left it tells nothing new.
  ///
  /// [put] is what this profile has put there. All else is the account's. What
  /// both can have put there is the account's when it is known to sell it.
  Future<({OtherCopy copy, Set<String> accounts})> _accountOn(
    Map<String, dynamic> page,
    OwnSongs? put, {
    required Map<String, String> own,
    required String? Function(String? url) comesOff,
  }) async {
    final known = _copy();
    final now = page['requestsConfig'];
    final sells = now is Map && now['enabled'] == true;
    final songs = {
      if (sells)
        for (final song in _pricedSongsOf(now)) song['id'] as String: song,
    };
    // Null when nobody knows.
    final leftByUs = put == null || put.pages.isEmpty
        ? null
        : put.pages.contains(_markOf(now));
    bool isProfiles(String id, Map<String, dynamic> song) {
      final url = song['stripeUrl'] as String?;
      if (own.containsKey(url) || comesOff(url) != null) return true;
      if (leftByUs == false) return false;
      if (url != null) {
        // A link that both copies have.
        return put != null &&
            put.links.contains(url) &&
            put.has(id, song['priceMinor']) &&
            known.sellsNot(id);
      }
      // Without a note of what the profile put there nobody can know, and what
      // the artist does last counts.
      return put == null ? !known.sells(id) : put.has(id, song['priceMinor']);
    }

    final accounts = {
      for (final MapEntry(key: id, value: song) in songs.entries)
        if (!isProfiles(id, song)) id,
    };
    if (leftByUs ?? false) return (copy: known, accounts: accounts);
    // Which of them tell what the account sells. Not one that it is known not to
    // sell, as long as nobody noted what the profile put there.
    final told = {
      for (final id in accounts)
        if (put != null || !known.sellsNot(id)) id,
    };
    // Another device has written all of the page.
    final whole = put != null && accounts.length == songs.length;
    final offer = known.offer;
    final others = {
      if (sells)
        for (final method in now['methods'] as List? ?? const [])
          if (method != 'stripe') method as String,
    };
    final withoutLink = accounts.any((id) => songs[id]!['stripeUrl'] == null);
    var methods = whole || put == null
        ? others
        : {
            ...accounts.isEmpty
                ? offer.methods
                : offer.methods.intersection(others),
            ...others.difference(put.methods),
          };
    if (methods.isEmpty && withoutLink) methods = others;

    final currency = _cardOf(page).currency?.toLowerCase();
    final sameCurrency = offer.currency == null || offer.currency == currency;
    final songLinks = {
      for (final MapEntry(key: id, value: link) in known.songLinks.entries)
        if (songs.containsKey(id) &&
            (!told.contains(id) || songs[id]!['stripeUrl'] == link.url))
          id: link,
    };
    final sold = SongOffer(
      prices: {
        for (final MapEntry(key: id, value: price) in offer.prices.entries)
          if (songs.containsKey(id) && (told.isEmpty || sameCurrency))
            id: price,
        for (final id in told) id: songs[id]!['priceMinor'] as int,
      },
      methods: methods,
      currency: told.isEmpty ? offer.currency : currency,
      links: {
        for (final MapEntry(key: id, value: url) in offer.links.entries)
          if (songs.containsKey(id) && !told.contains(id)) id: url,
        for (final id in told)
          if (songs[id]!['stripeUrl'] case final String url
              when songLinks[id] == null)
            id: url,
      },
      whole: whole || offer.whole,
    );
    await _local.noteAccountSells(_bandId, sold, songLinks);
    return (
      copy: OtherCopy(songLinks: songLinks, offer: sold),
      accounts: accounts
    );
  }

  /// [song] of the page as the [account] sells it. Null when it does not, or when
  /// nobody could pay for it.
  Future<Map<String, dynamic>?> _asAccountSells(
      Map<String, dynamic> song, OtherCopy account, RelayJar jar) async {
    final id = song['id'] as String;
    final currency = jar.currency.toLowerCase();
    if (await _accountsSong(song, currency) case final byCard?) return byCard;
    final SongOffer(:prices, :links, :methods) = account.offer;
    if (!prices.containsKey(id) ||
        account.offer.currency != null && account.offer.currency != currency ||
        links[id] == null && methods.isEmpty) {
      return null;
    }
    return {
      ..._withoutLink(song),
      'priceMinor': prices[id],
      'stripeUrl': ?links[id],
    };
  }

  /// What [page] offers after [next], the songs of this profile, and what this
  /// profile [puts] there. Without [next] it sells nothing.
  ///
  /// The one rule: each copy changes only its own songs and ways to pay. Before a
  /// song or a way to pay goes, the [account] is asked whether it needs it
  /// ([_accountOn]). A song that nobody could pay for does not stay.
  ///
  /// A page has one list of ways to pay for all songs. While both copies sell
  /// there, it has those of both.
  Future<({Map<String, dynamic> config, OwnSongs puts})> _besideAccount(
    Map<String, dynamic> page,
    Map<String, dynamic>? next, {
    required RelayJar jar,
    required Map<String, String> own,
    required String? Function(String? url) comesOff,
    required ({OtherCopy copy, Set<String> accounts}) account,
  }) async {
    final now = (page['requestsConfig'] as Map?)?.cast<String, dynamic>();
    final methodsNow = [...?(now?['methods'] as List?)?.cast<String>()];
    final sells = next != null && next['enabled'] == true;
    final nextMethods = {
      if (sells) ...(next['methods'] as List).cast<String>(),
    };
    final shown = {
      if (now != null && now['enabled'] == true)
        for (final song in _pricedSongsOf(now)) song['id'] as String: song,
    };
    final mine = <String, Map<String, dynamic>>{};
    for (final song in [if (sells) ..._pricedSongsOf(next)]) {
      final id = song['id'] as String;
      final url = song['stripeUrl'] as String?;
      final byCard = url != null &&
          nextMethods.contains('stripe') &&
          (own.containsKey(url) ||
              account.copy.sellsNot(id) &&
                  await _sharedLinkIsOn(id, shown[id]?['stripeUrl'] == url));
      if (byCard || nextMethods.any((method) => method != 'stripe')) {
        mine[id] = byCard ? song : _withoutLink(song);
      }
    }

    final others = <String, Map<String, dynamic>>{};
    for (final MapEntry(key: id, value: song) in shown.entries) {
      final url = song['stripeUrl'] as String?;
      // A card link of the profile's own takes the place of any other.
      if (mine[id]?['stripeUrl'] != null) continue;
      if (account.accounts.contains(id)) {
        others[id] = song;
        continue;
      }
      if (url == null && mine.containsKey(id)) continue;
      if (await _asAccountSells(song, account.copy, jar) case final back?) {
        others[id] = back;
      } else if (comesOff(url) case final link?
          when !leaves && own[url] == null && await _staysOn(link)) {
        others[id] = song;
      }
    }
    final methods = {
      if (others.values.any((song) => song['stripeUrl'] != null)) 'stripe',
      if (others.isNotEmpty)
        for (final method in account.copy.offer.methods)
          if (_takes(page, method) &&
              requestMethodEligible(method, jar.currency))
            method,
    };
    mine.removeWhere((id, _) => others.containsKey(id));
    final all = {...methods, if (mine.isNotEmpty) ...nextMethods};
    others.removeWhere((_, song) =>
        song['stripeUrl'] == null && all.every((method) => method == 'stripe'));

    final puts = OwnSongs(
      prices: {
        if (sells)
          for (final song in _pricedSongsOf(next))
            song['id'] as String: {song['priceMinor'] as int},
      },
      links: {
        if (sells)
          for (final song in _songsOf(next)) ?song['stripeUrl'] as String?,
      },
      methods: nextMethods,
    );
    if (others.isEmpty) {
      // Switched off by both, or this profile alone sells here.
      return (
        config: next == null
            ? kNoSongsWire
            : !sells
                ? (now != null && now['enabled'] != true ? now : next)
                : {
                    ...next,
                    'songs': [
                      for (final song in _songsOf(next))
                        if (mine[song['id']] case final sold?)
                          sold['stripeUrl'] != null
                              ? song
                              : _withoutLink(song),
                    ],
                  },
        puts: puts,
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
        puts: puts,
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
      puts: puts,
    );
  }

  /// Whether the link of song [id], which the account has, too, but does not sell
  /// with, is on: the page [shows] it, or Stripe says so.
  Future<bool> _sharedLinkIsOn(String id, bool shows) async {
    final link = _data
        .readBandSettings(_bandId)
        .songRequests
        .songs
        .where((song) => song.id == id)
        .firstOrNull
        ?.stripe;
    return link != null &&
        !_goes(link.paymentLinkId) &&
        (shows || await _isOn(link.paymentLinkId) == true);
  }
}
