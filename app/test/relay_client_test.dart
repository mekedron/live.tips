import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart' show FirebaseException;
import 'package:flutter_test/flutter_test.dart';
import 'package:live_tips/data/relay/relay_client.dart';
import 'package:live_tips/domain/relay_jar.dart';
import 'package:live_tips/domain/song_request_settings.dart';

import 'helpers.dart';

const _jar = RelayJar(
  jarId: 'jar_abc',
  tipUrl: 'https://tip.live.tips/t/jar_abc',
  artistName: 'Maya',
  currency: 'eur',
  revolutUsername: 'mayamusic',
  createdAtMs: 0,
);

Map<String, dynamic> _created(Map<String, dynamic> _) => {
      'jarId': 'jar_abc',
      'secret': 's3cret',
      'tipUrl': 'https://tip.live.tips/t/jar_abc',
    };

void main() {
  test('createJar sends the profile and parses the jar + secret back',
      () async {
    final backend = FakeCallables({'createJar': _created});
    final client = fakeRelayClient(backend);

    final result = await client.createJar(
      artistName: 'Maya',
      message: 'Tips welcome!',
      currency: 'eur',
      stripeLink: tipLink('https://buy.stripe.com/x'),
      revolutUsername: 'mayamusic',
    );

    expect(backend.names, ['createJar']);
    final profile = backend.argsFor('createJar')['profile'] as Map;
    expect(profile['artistName'], 'Maya');
    expect(profile['message'], 'Tips welcome!');
    expect(profile['currency'], 'eur');
    final methods = profile['methods'] as Map;
    expect(methods['stripeUrl'], 'https://buy.stripe.com/x');
    expect(methods['revolutUsername'], 'mayamusic');
    expect(methods.containsKey('mobilepayBoxId'), isFalse);

    expect(result.jar.jarId, 'jar_abc');
    expect(result.jar.tipUrl, 'https://tip.live.tips/t/jar_abc');
    expect(result.jar.revolutUsername, 'mayamusic');
    expect(result.jar.createdAtMs, greaterThan(0));
    expect(result.secret, 's3cret');
  });

  test('only a real account owns its jar — a transport-anonymous uid does not',
      () async {
    final transport = FakeCallables({'createJar': _created});
    await fakeRelayClient(transport)
        .createJar(artistName: 'M', currency: 'eur');
    expect(transport.argsFor('createJar').containsKey('owned'), isFalse,
        reason: 'a throwaway transport uid must never be pinned as ownerUid');

    final account = FakeCallables({'createJar': _created});
    await fakeRelayClient(account, auth: FakeRelayAuth(owned: true))
        .createJar(artistName: 'M', currency: 'eur');
    expect(account.argsFor('createJar')['owned'], isTrue);
  });

  test('artistName is clamped to the relay limit (50 code points) so a long '
      'Stripe display name is never rejected', () async {
    final backend = FakeCallables({'createJar': _created});

    await fakeRelayClient(backend)
        .createJar(artistName: 'A' * 80, currency: 'eur', revolutUsername: 'x');

    final profile = backend.argsFor('createJar')['profile'] as Map;
    expect((profile['artistName'] as String).length, 50);
  });

  test('an emoji-heavy name is clamped in the SERVER\'s units — code points '
      'and UTF-8 bytes, not grapheme clusters', () async {
    final backend = FakeCallables({'createJar': _created});
    // 40 flags: 40 graphemes but 80 code points and 320 UTF-8 bytes. The old
    // grapheme clamp sent this out untouched, and production refused it with
    // `invalid-argument` — the artist could not onboard at all (issue #20).
    // The enforcing FakeCallables now models that refusal, so this createJar
    // completing IS the assertion that the clamped output passes validate.ts.
    final flags = '🇫🇮' * 40;

    await fakeRelayClient(backend)
        .createJar(artistName: flags, currency: 'eur', revolutUsername: 'x');

    final sent = (backend.argsFor('createJar')['profile'] as Map)['artistName']
        as String;
    expect(sent.runes.length, lessThanOrEqualTo(50));
    expect(utf8.encode(sent).length, lessThanOrEqualTo(200));
    // Whole graphemes only: 25 flags are exactly 50 code points — the clamp
    // must never ship half a flag.
    expect(sent, '🇫🇮' * 25);
  });

  test('the message is clamped the same way, ZWJ sequences kept whole',
      () async {
    final backend = FakeCallables({'createJar': _created});
    // A family emoji is ONE grapheme but SEVEN code points (four people,
    // three zero-width joiners): 60 of them are 420 code points against the
    // relay's 200-code-point message cap.
    final families = '👨‍👩‍👧‍👦' * 60;

    await fakeRelayClient(backend).createJar(
      artistName: 'Maya',
      message: families,
      currency: 'eur',
      revolutUsername: 'x',
    );

    final sent =
        (backend.argsFor('createJar')['profile'] as Map)['message'] as String;
    expect(sent.runes.length, lessThanOrEqualTo(200));
    expect(utf8.encode(sent).length, lessThanOrEqualTo(800));
    // 28 × 7 = 196 code points fit; a 29th family would not — and no family
    // is ever cut in the middle of a joiner.
    expect(sent, '👨‍👩‍👧‍👦' * 28);
  });

  test('FakeCallables itself refuses an over-limit profile like production '
      'does — the guard the suite was missing', () async {
    final backend = FakeCallables({'createJar': _created});
    // Bypass the client's clamp by calling the fake directly: 26 flags are
    // only 26 graphemes but 52 code points — over the relay's 50.
    expect(
      () => backend.call('createJar', {
        'profile': {'artistName': '🇫🇮' * 26},
      }),
      throwsA(isA<FakeFunctionsException>()
          .having((e) => e.code, 'code', 'invalid-argument')),
    );
  });

  group('the claim route (#71: owned + bandId travel together or not at all)',
      () {
    test('a REAL account\'s claim with a band installs the route', () async {
      final backend = FakeCallables();
      final client =
          fakeRelayClient(backend, auth: FakeRelayAuth(owned: true));

      await client.claimJar(
          jarId: 'jar_abc', secret: 'sec', bandId: 'acc_band1');

      // FakeCallables enforces the server's perimeter here too: a bandId
      // without owned, or a junk bandId, would have thrown.
      expect(backend.argsFor('claimJar'), {
        'jarId': 'jar_abc',
        'secret': 'sec',
        'owned': true,
        'bandId': 'acc_band1',
      });
    });

    test('a transport-anonymous uid (local profiles) never routes a jar — '
        'the claim stays a plain reader join', () async {
      final backend = FakeCallables();
      final client =
          fakeRelayClient(backend, auth: FakeRelayAuth(owned: false));

      await client.claimJar(
          jarId: 'jar_abc', secret: 'sec', bandId: 'acc_band1');

      expect(backend.argsFor('claimJar'), {
        'jarId': 'jar_abc',
        'secret': 'sec',
      });
    });

    test('an id the server\'s validator would refuse degrades to a reader '
        'claim — a refused claim writes NOTHING server-side, so the junk '
        'must never ride along and cost the reader join too', () async {
      final backend = FakeCallables();
      final client =
          fakeRelayClient(backend, auth: FakeRelayAuth(owned: true));

      await client.claimJar(
          jarId: 'jar_abc', secret: 'sec', bandId: 'acc/evil id');

      expect(backend.argsFor('claimJar'), {
        'jarId': 'jar_abc',
        'secret': 'sec',
      });
    });
  });

  test('the authenticated calls carry the jar id and the secret', () async {
    final backend = FakeCallables({
      'rotateJarSecret': (_) => {'secret': 'new_secret'},
    });
    final client = fakeRelayClient(backend);

    await client.updateJar(
      jar: _jar,
      secret: 'old_secret',
      artistName: 'Maya',
      stripeLink: tipLink('https://buy.stripe.com/y'),
    );
    await client.claimJar(jarId: 'jar_abc', secret: 'old_secret');
    await client.deleteJar(jarId: 'jar_abc', secret: 'old_secret');
    await client.markSeen(jarId: 'jar_abc', secret: 'old_secret');
    final rotated =
        await client.rotateSecret(jarId: 'jar_abc', secret: 'old_secret');

    expect(rotated, 'new_secret');
    expect(backend.names, [
      'updateJarProfile',
      'claimJar',
      'deleteJar',
      'jarSeen',
      'rotateJarSecret',
    ]);
    for (final call in backend.calls) {
      expect(call.args['jarId'], 'jar_abc', reason: call.name);
      expect(call.args['secret'], 'old_secret', reason: call.name);
    }
    // The update re-sends the jar's untouched methods alongside the new URL.
    final methods =
        (backend.argsFor('updateJarProfile')['profile'] as Map)['methods']
            as Map;
    expect(methods['revolutUsername'], 'mayamusic');
    expect(methods['stripeUrl'], 'https://buy.stripe.com/y');
  });

  // ------------------------------------------------- song requests (#64) ---

  test('setJarRequests sends jarId + secret and only the parts provided',
      () async {
    final backend = FakeCallables();
    final client = fakeRelayClient(backend);

    await client.setJarRequests(
      jar: _jar,
      secret: 's',
      config: const {'enabled': false, 'songs': []},
    );

    expect(backend.names, ['setJarRequests']);
    final args = backend.argsFor('setJarRequests');
    expect(args['jarId'], 'jar_abc');
    expect(args['secret'], 's');
    expect(args['config'], {'enabled': false, 'songs': []});
    // The open/queue parts belong to the session plumbing — absent here,
    // they must be absent on the wire, not null.
    expect(args.containsKey('open'), isFalse);
    expect(args.containsKey('queue'), isFalse);
  });

  test('setJarRequests carries open/queue when the session hands them in',
      () async {
    final backend = FakeCallables();
    // A wire-real queue entry — the fake holds it to the server's schema
    // (flat songId → {t, c, s}), so a placeholder shape can't pass here.
    await fakeRelayClient(backend).setJarRequests(
      jar: _jar,
      secret: 's',
      open: true,
      queue: const {
        'sng_a1': {'t': 700, 'c': 2, 's': 'q'},
      },
    );
    final args = backend.argsFor('setJarRequests');
    expect(args['open'], isTrue);
    expect(args['queue'], {
      'sng_a1': {'t': 700, 'c': 2, 's': 'q'},
    });
    expect(args.containsKey('config'), isFalse);
  });

  RelayJar page(String currency, {bool relay = true}) => RelayJar(
        jarId: 'jar_abc',
        tipUrl: 'https://tip.live.tips/t/jar_abc',
        artistName: 'The Midnight Foxes',
        currency: currency,
        revolutUsername: relay ? 'foxes' : null,
        mobilepayBoxId: 'box-1',
        monzoUsername: relay ? 'foxes' : null,
        createdAtMs: 1,
      );

  test('requestsConfigWire shapes the config: currency-filtered methods, '
      'stripe blob reduced to its url', () {
    const settings = SongRequestSettings(
      enabled: true,
      defaultPriceMinor: 700,
      // The artist's raw ticks — mobilepay stays stored even though a DKK
      // jar can't offer it, and monzo rides only on a GBP jar.
      methods: ['stripe', 'revolut', 'mobilepay', 'monzo'],
      songs: [
        SongEntry(id: 'sng_a1', title: 'Wonderwall', artist: 'Oasis'),
        SongEntry(
          id: 'sng_b2',
          title: 'Yesterday',
          priceMinor: 1000,
          stripe: StripeSongLink(
            productId: 'prod_1',
            priceId: 'price_1',
            paymentLinkId: 'plink_1',
            url: 'https://buy.stripe.com/song_b2',
            priceMinor: 1000,
            title: 'Yesterday',
          ),
        ),
      ],
    );

    expect(requestsConfigWire(settings, page: page('dkk')), {
      'enabled': true,
      'defaultPriceMinor': 700,
      'methods': ['stripe', 'revolut'],
      'songs': [
        {'id': 'sng_a1', 'title': 'Wonderwall', 'artist': 'Oasis'},
        {
          'id': 'sng_b2',
          'title': 'Yesterday',
          'priceMinor': 1000,
          // The link record stays app-side; the fan page needs the URL only.
          'stripeUrl': 'https://buy.stripe.com/song_b2',
        },
      ],
    });

    expect(
      requestsConfigWire(settings, page: page('eur'))['methods'],
      ['stripe', 'revolut', 'mobilepay'],
    );
    expect(
      requestsConfigWire(settings, page: page('gbp'))['methods'],
      ['stripe', 'revolut', 'monzo'],
    );
  });

  test('requestsConfigWire offers only songs that somebody can pay for', () {
    SongRequestSettings songs(List<String> methods) => SongRequestSettings(
          enabled: true,
          methods: methods,
          songs: const [
            SongEntry(id: 'sng_a1', title: 'Wonderwall'),
            SongEntry(
              id: 'sng_b2',
              title: 'Yesterday',
              stripe: StripeSongLink(
                productId: 'prod_1',
                priceId: 'price_1',
                paymentLinkId: 'plink_1',
                url: 'https://buy.stripe.com/song_b2',
                priceMinor: 500,
                title: 'Yesterday',
              ),
            ),
          ],
        );
    List<String> offered(List<String> methods, RelayJar page) => [
          for (final song in requestsConfigWire(songs(methods), page: page)[
              'songs'] as List)
            (song as Map)['id'] as String,
        ];

    // Nothing is ticked, not on the page, or not in this currency.
    expect(offered([], page('eur')), isEmpty);
    expect(offered(['revolut'], page('eur', relay: false)), isEmpty);
    expect(offered(['mobilepay'], page('nok')), isEmpty);
    // By card only the song that has a link.
    expect(offered(['stripe'], page('eur')), ['sng_b2']);
    expect(offered(['stripe', 'mobilepay'], page('nok')), ['sng_b2']);
    expect(offered(['stripe', 'revolut'], page('eur')), ['sng_a1', 'sng_b2']);
  });

  test('requests that are on without a song: the wire says so, and the server '
      'is told that there are none, because it refuses the other', () async {
    const settings = SongRequestSettings(enabled: true, methods: ['revolut']);
    final config = requestsConfigWire(settings, page: page('eur'));
    expect(config['enabled'], isTrue);
    expect(config['songs'], isEmpty);
    final backend = FakeCallables();
    await fakeRelayClient(backend)
        .setJarRequests(jar: _jar, secret: 's', config: config);
    expect(backend.argsFor('setJarRequests')['config'], kNoSongsWire);
  });

  test('the enforcing fake refuses a config the server would: over-long '
      'title, foreign id, 101 songs', () async {
    final client = fakeRelayClient(FakeCallables());
    Future<void> send(Map<String, dynamic> config) =>
        client.setJarRequests(jar: _jar, secret: 's', config: config);

    Map<String, dynamic> song(String id, [String title = 'ok']) =>
        {'id': id, 'title': title};

    await expectLater(
      () => send({
        'songs': [song('sng_a', 'X' * 61)],
      }),
      throwsA(isA<RelayApiException>()),
    );
    await expectLater(
      () => send({
        'songs': [song('not an id!')],
      }),
      throwsA(isA<RelayApiException>()),
    );
    await expectLater(
      () => send({
        'songs': [for (var i = 0; i < 101; i++) song('sng_$i')],
      }),
      throwsA(isA<RelayApiException>()),
    );
    // And exactly 100 valid songs pass.
    await send({
      'songs': [for (var i = 0; i < 100; i++) song('sng_$i')],
    });
  });

  test('unauthenticated and permission-denied are auth errors', () async {
    for (final code in ['unauthenticated', 'permission-denied']) {
      final client = fakeRelayClient(FakeCallables({
        'jarSeen': (_) => throw FakeFunctionsException(code, 'bad secret'),
      }));
      try {
        await client.markSeen(jarId: 'jar_abc', secret: 'stale');
        fail('expected RelayApiException for $code');
      } on RelayApiException catch (e) {
        expect(e.isAuthError, isTrue, reason: code);
        expect(e.isNotFound, isFalse, reason: code);
        expect(e.message, 'bad secret');
        expect(e.friendlyMessage, isNot('bad secret'),
            reason: 'auth errors get a human explanation');
      }
    }
  });

  test('not-found maps to RelayApiException.isNotFound', () async {
    final client = fakeRelayClient(FakeCallables({
      'deleteJar': (_) => throw FakeFunctionsException('not-found', 'gone'),
    }));
    expect(
      () => client.deleteJar(jarId: 'gone', secret: 's'),
      throwsA(isA<RelayApiException>()
          .having((e) => e.isNotFound, 'isNotFound', isTrue)
          .having((e) => e.isAuthError, 'isAuthError', isFalse)
          .having((e) => e.code, 'code', 'not-found')),
    );
  });

  test('a rate limit is neither an auth error nor a missing jar — it must '
      'never trigger a relink', () async {
    final client = fakeRelayClient(FakeCallables({
      'createJar': (_) => throw FakeFunctionsException('resource-exhausted'),
    }));
    expect(
      () => client.createJar(artistName: 'Maya', currency: 'eur'),
      throwsA(isA<RelayApiException>()
          .having((e) => e.isAuthError, 'isAuthError', isFalse)
          .having((e) => e.isNotFound, 'isNotFound', isFalse)
          .having((e) => e.friendlyMessage, 'friendlyMessage',
              contains('rate-limiting'))),
    );
  });

  test('a rejected profile surfaces the server sentence, unmapped', () async {
    final client = fakeRelayClient(FakeCallables({
      'updateJarProfile': (_) => throw FakeFunctionsException(
          'invalid-argument', 'artistName too long'),
    }));
    expect(
      () => client.updateJar(jar: _jar, secret: 's', artistName: 'Maya'),
      throwsA(isA<RelayApiException>()
          .having((e) => e.isAuthError, 'isAuthError', isFalse)
          .having((e) => e.isNotFound, 'isNotFound', isFalse)
          .having((e) => e.friendlyMessage, 'friendlyMessage',
              'artistName too long')),
    );
  });

  test('a call that never landed is a network failure, not a verdict',
      () async {
    for (final code in ['unavailable', 'deadline-exceeded']) {
      final client = fakeRelayClient(FakeCallables({
        'jarSeen': (_) => throw FakeFunctionsException(code),
      }));
      await expectLater(
        () => client.markSeen(jarId: 'jar_abc', secret: 's'),
        throwsA(isA<RelayNetworkException>()),
        reason: code,
      );
    }
  });

  test('any other failure is a network failure', () async {
    final client = fakeRelayClient(FakeCallables({
      'createJar': (_) => throw StateError('socket died'),
    }));
    expect(
      () => client.createJar(artistName: 'Maya', currency: 'eur'),
      throwsA(isA<RelayNetworkException>()),
    );
  });

  test('no transport identity → the call is never made, and it is NOT an auth '
      'error (a relay-less device must not churn its jar)', () async {
    final backend = FakeCallables({'jarSeen': _created});
    final client = fakeRelayClient(backend, auth: FakeRelayAuth(uid: null));

    await expectLater(
      () => client.markSeen(jarId: 'jar_abc', secret: 's'),
      throwsA(isA<RelayNetworkException>()),
    );
    expect(backend.calls, isEmpty);
  });

  group('readJar', () {
    FirebaseException refusal(String code) =>
        FirebaseException(plugin: 'cloud_firestore', code: code);

    test('a device that may not read the page yet claims it first', () async {
      final backend = FakeCallables();
      final client = fakeRelayClient(backend, read: (jarId) async {
        if (backend.calls.isEmpty) throw refusal('permission-denied');
        return {'jar': jarId};
      });
      expect(await client.readJar(jarId: 'jar_1', secret: 'sec_1'),
          {'jar': 'jar_1'});
      expect(backend.calls.single.name, 'claimJar');
      expect(backend.calls.single.args, {'jarId': 'jar_1', 'secret': 'sec_1'});
    });

    for (final (message, code) in [
      ('unauthorized', 'permission-denied'),
      ('sign-in required', 'unauthenticated'),
      ('HTTP 401', 'unauthenticated'),
    ]) {
      test('a claim refused with "$message" is $code', () async {
        final client = fakeRelayClient(
            FakeCallables({
              'claimJar': (_) =>
                  throw FakeFunctionsException('unauthenticated', message),
            }),
            read: (_) async => throw refusal('permission-denied'));
        await expectLater(
            client.readJar(jarId: 'jar_1', secret: 'sec_1'),
            throwsA(isA<RelayApiException>()
                .having((e) => e.code, 'code', code)));
      });
    }

    test('a page that is gone is not one that cannot be reached', () async {
      await expectLater(
          fakeRelayClient(FakeCallables(), read: (_) async => null)
              .readJar(jarId: 'jar_1', secret: 'sec_1'),
          throwsA(isA<RelayApiException>()
              .having((e) => e.isNotFound, 'isNotFound', isTrue)));
      await expectLater(
          fakeRelayClient(FakeCallables(),
                  read: (_) async => throw refusal('unavailable'))
              .readJar(jarId: 'jar_1', secret: 'sec_1'),
          throwsA(isA<RelayNetworkException>()));
    });
  });
}
