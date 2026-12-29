import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:live_tips/data/secure_store.dart';
import 'package:live_tips/domain/band_settings.dart';
import 'package:live_tips/domain/live_session.dart';
import 'package:live_tips/domain/song_request_settings.dart';
import 'package:live_tips/domain/stopped_set.dart';
import 'package:live_tips/domain/tip.dart';
import 'package:live_tips/domain/tip_jar.dart';
import 'package:live_tips/state/auth_providers.dart';
import 'package:live_tips/state/set_settler.dart';

import 'offline_world.dart';
import 'stripe_world.dart' show FakeStripe;

const _key = 'sk_test_key';
const _link = 'plink_tips';
const _songLink = 'plink_song';
const _retry = Duration(seconds: 32);

/// A guest's band, whose card tips nobody but the app reports: paid while the
/// device had no internet, and the set was stopped before it was back.
void main() {
  late FakeStripe stripe;

  final start = DateTime.now().subtract(const Duration(hours: 1));
  DateTime after(int minutes) => start.add(Duration(minutes: minutes));

  Map<String, dynamic> bandDoc(String link) => {
        'name': 'The Sondheims',
        'createdAtMs': 1,
        'tipJar': TipJar(
          productId: 'prod_1',
          priceId: 'price_1',
          paymentLinkId: link,
          url: 'https://buy.stripe.com/$link',
          currency: 'usd',
          displayName: 'The Sondheims',
          livemode: false,
          thankYouMessage: 'Thanks',
        ).toJson(),
        'bandSettings': const BandSettings(
            songRequests: SongRequestSettings(songs: [
          SongEntry(
            id: 'sng_a',
            title: 'Wonderwall',
            stripe: StripeSongLink(
              productId: 'prod_2',
              priceId: 'price_2',
              paymentLinkId: _songLink,
              url: 'https://buy.stripe.com/song',
              priceMinor: 500,
              title: 'Wonderwall',
            ),
          ),
        ])).toJson(),
      };

  void event(String type, DateTime paid, Map<String, dynamic> object,
      {String account = 'A'}) {
    final events = stripe.events
      ..add({
        'account': account,
        'id': 'evt_${object['id']}',
        'type': type,
        'created': paid.millisecondsSinceEpoch ~/ 1000,
        'data': {'object': object},
      });
    // Newest first.
    events.sort((a, b) => (b['created'] as int).compareTo(a['created'] as int));
  }

  /// A fan pays, [opened] being when the checkout was opened.
  void pay(String id, {DateTime? at, DateTime? opened, String link = _link}) {
    final paid = at ?? DateTime.now();
    event('checkout.session.completed', paid, {
      'id': id,
      'payment_status': 'paid',
      'payment_link': link,
      'amount_total': 500,
      'currency': 'usd',
      'created': (opened ?? paid).millisecondsSinceEpoch ~/ 1000,
      'livemode': false,
    });
  }

  /// A fan taps a card on the reader.
  void tap(String id, {required DateTime at, String account = 'A'}) =>
      event('charge.succeeded', at, {
        'id': id,
        'amount': 500,
        'currency': 'usd',
        'created': at.millisecondsSinceEpoch ~/ 1000,
        'paid': true,
        'status': 'succeeded',
        'payment_method_details': {'type': 'card_present'},
      }, account: account);

  /// `settleSet` as far as it completes the list of an ended set.
  Future<Map<String, dynamic>> complete(
      FirebaseFirestore db, Map<String, dynamic> args,
      {String account = uid}) async {
    final doc = db
        .doc('users/$account/bands/${args['bandId']}/sessions/${args['sessionId']}');
    final data = (await doc.get()).data()!;
    if (data['endedAt'] == null) return {'more': false};
    final listed = data['tips'] as List;
    final late = [
      for (final tip in (await doc.collection('tips').get()).docs)
        if (!listed.any((t) => (t as Map)['id'] == tip.id) &&
            (tip.data()['createdAt'] as int) <= (data['endedAt'] as int))
          tip.data(),
    ];
    if (late.isNotEmpty) await doc.update({'tips': [...listed, ...late]});
    return {'more': false};
  }

  Future<Device> device(OfflineWorld w, {MemoryPrefs? prefs}) async {
    final a = await w.device('dev_a', prefs: prefs);
    a.onSettle = (args) => complete(w.db, args);
    return a;
  }

  void cardTest(String name, Future<void> Function(OfflineWorld w) body) =>
      offlineTest(name, (w) async {
        stripe = w.stripe = FakeStripe()..allow(_key);
        for (final link in [_link, _songLink]) {
          stripe.links[link] = {'account': 'A', 'active': true};
        }
        w.guest = true;
        await w.db.doc('users/$uid/bands/$band').set(bandDoc(_link));
        await body(w);
      });

  void offline(Device a) {
    a.firestore.offline();
    stripe.offline = true;
  }

  void online(Device a) {
    a.firestore.online();
    stripe.offline = false;
  }

  SetSettler settlerOf(Device d) => d.container.read(setSettlerProvider);

  /// A set that began an hour ago and was stopped here after [minutes].
  StoppedSet stopped(int minutes,
          {String id = 'ses_1',
          String account = uid,
          String bandId = band,
          String link = _link,
          bool serverKeepsCards = false,
          bool led = true,
          List<Tip> tips = const []}) =>
      StoppedSet(
        uid: account,
        bandId: bandId,
        led: led,
        serverKeepsCards: serverKeepsCards,
        links: (
          paymentLinkId: link,
          songs: {_songLink: (songId: 'sng_a', title: 'Wonderwall')},
        ),
        session: LiveSession(
          id: id,
          startedAt: start,
          endedAt: after(minutes),
          currency: 'usd',
          goalMinor: 1000,
          tips: tips,
        ),
      );

  Future<List<String>> collectionOf(OfflineWorld w, String id) async => [
        for (final tip in (await w.setDoc(id).collection('tips').get()).docs)
          tip.id,
      ];

  int eventReads() =>
      stripe.requests.where((request) => request.path == 'events').length;

  for (final restart in [false, true]) {
    cardTest(
        'a tip paid without internet is in the set that was stopped before the '
        'internet was back${restart ? ', also after a restart' : ''}',
        (w) async {
      var a = await device(w);
      await a.goLive();
      final id = a.stage!.session.id;
      pay('cs_seen');
      await w.wait(const Duration(seconds: 10));
      expect(a.stage!.session.tips.map((t) => t.id), ['cs_seen']);

      offline(a);
      pay('cs_unseen');
      pay('cs_song', link: _songLink);
      pay('cs_shop', link: 'plink_shop');
      final summary = await a.stop();
      expect(summary!.tips.map((t) => t.id), ['cs_seen']);
      if (restart) {
        a.close();
        stripe.offline = true;
        a = await device(w, prefs: a.prefs);
        a.firestore.offline();
        unawaited(settlerOf(a).run());
        await w.wait();
      }
      expect(a.store.readStoppedSets(), hasLength(1));

      online(a);
      await w.wait(_retry);
      expect(await w.listOf(id),
          unorderedEquals(['cs_seen', 'cs_unseen', 'cs_song']));
      final list = (await w.setData(id))!['tips'] as List;
      expect(list.singleWhere((t) => (t as Map)['id'] == 'cs_song'),
          containsPair('songTitle', 'Wonderwall'));
      expect((await w.setData(id))!['endedAt'],
          summary.endedAt!.millisecondsSinceEpoch);
      expect(a.store.readStoppedSets(), isEmpty);
    });
  }

  cardTest('a tip paid outside the set is not in it, by the time of payment',
      (w) async {
    final a = await device(w);
    pay('cs_before', at: start.subtract(const Duration(seconds: 30)));
    pay('cs_opened_before',
        at: after(1), opened: start.subtract(const Duration(minutes: 2)));
    pay('cs_paid_late', at: after(6), opened: after(4));
    await settlerOf(a).add(stopped(5));
    await w.wait();
    expect(await w.listOf('ses_1'), ['cs_opened_before']);
    expect(await collectionOf(w, 'ses_1'), ['cs_opened_before']);
  });

  cardTest(
      'a set that ends where the next one began gets no tip from after that',
      (w) async {
    final a = await device(w);
    await w.live.set({
      'active': true,
      'bandId': band,
      'sessionId': 'ses_2',
      'startedAtMs': after(6).millisecondsSinceEpoch,
      'leaderDeviceId': 'dev_b',
      'leaderLeaseUntilMs': DateTime.now().millisecondsSinceEpoch,
    });
    await w.setDoc('ses_2').set({
      'id': 'ses_2',
      'startedAt': after(6).millisecondsSinceEpoch,
      'tips': <Object>[],
    });
    pay('cs_first', at: after(2));
    // In the second the next set began in: that one's.
    pay('cs_same_second', at: after(6));
    pay('cs_second', at: after(7));
    await settlerOf(a).add(stopped(9));
    await w.wait();
    expect((await w.setData('ses_1'))!['endedAt'],
        after(6).millisecondsSinceEpoch);
    expect(await w.listOf('ses_1'), ['cs_first']);
    expect(await collectionOf(w, 'ses_1'), ['cs_first']);
  });

  cardTest('a tip that is somewhere else already stays there', (w) async {
    final a = await device(w);
    final bandRef = w.db.doc('users/$uid/bands/$band');
    final tips = {for (final id in ['a', 'b', 'c']) id: card('cs_$id', at: after(2))};
    for (final id in tips.keys) {
      pay('cs_$id', at: after(2));
    }
    // In the list of a set, in the collection of a running one, and in the
    // general list.
    await w.setDoc('ses_2').set({
      'startedAt': after(6).millisecondsSinceEpoch,
      'endedAt': after(7).millisecondsSinceEpoch,
      'tips': [tips['a']!.toJson()],
    });
    await w.setDoc('ses_3').set({
      'startedAt': after(8).millisecondsSinceEpoch,
      'tips': <Object>[],
    });
    await w.setDoc('ses_3').collection('tips').doc('cs_b').set(tips['b']!.toJson());
    await bandRef.collection('relayTips').doc('cs_c').set(tips['c']!.toJson());
    pay('cs_mine', at: after(3));
    await settlerOf(a).add(stopped(5));
    await w.wait();
    expect(await w.listOf('ses_1'), ['cs_mine']);
    expect(await collectionOf(w, 'ses_1'), ['cs_mine']);
    expect(a.store.readStoppedSets(), isEmpty);
  });

  cardTest('Stripe is not asked for a band whose card tips the server writes, '
      'also when that began after the set', (w) async {
    final a = await device(w);
    final asked = eventReads();
    pay('cs_1', at: after(2));
    await settlerOf(a).add(stopped(5, serverKeepsCards: true));
    await w.wait();
    expect(a.store.readStoppedSets(), isEmpty);

    await w.db.doc('users/$uid/bands/$band').update({
      'stripeConnection': {
        'custody': 'device',
        'livemode': false,
        'keyHint': 'rk_test_…abcd',
      },
    });
    await settlerOf(a).add(stopped(5));
    await w.wait();
    expect(a.store.readStoppedSets(), isEmpty);
    expect(eventReads(), asked);
    expect(await collectionOf(w, 'ses_1'), isEmpty);
  });

  cardTest(
      'Stripe out of reach: the set ends in the account all the same, "Go '
      'live" does not wait, and the tip comes later', (w) async {
    final a = await device(w);
    pay('cs_1', at: after(2));
    stripe.silent = true;
    await settlerOf(a).add(stopped(5));
    await w.wait();
    expect((await w.setData('ses_1'))!['endedAt'],
        after(5).millisecondsSinceEpoch);
    expect(a.settled, hasLength(1));
    var ran = false;
    unawaited(settlerOf(a).run().then((_) => ran = true));
    await w.wait();
    expect(ran, isTrue);

    stripe
      ..silent = false
      ..outage = true;
    await w.wait(const Duration(minutes: 2));
    expect(a.store.readStoppedSets(), hasLength(1));
    expect(a.settled, hasLength(1), reason: 'the account is done');

    stripe.outage = false;
    await w.wait(_retry);
    expect(await w.listOf('ses_1'), ['cs_1']);
    expect(a.store.readStoppedSets(), isEmpty);
  });

  cardTest('a key that Stripe refuses or that is gone: the set is finished '
      'without the tip', (w) async {
    final a = await device(w);
    pay('cs_1', at: after(2));
    stripe.expired.add(_key);
    await settlerOf(a).add(stopped(5));
    await w.wait();
    expect(a.store.readStoppedSets(), isEmpty);
    expect(await w.listOf('ses_1'), isEmpty);
    a.close();

    w.keys.clear();
    stripe.expired.clear();
    final b = await device(w);
    final asked = eventReads();
    await settlerOf(b).add(stopped(5, id: 'ses_2'));
    await w.wait();
    expect(eventReads(), asked);
    expect(b.store.readStoppedSets(), isEmpty);
    expect((await w.setData('ses_2'))!['endedAt'], isNotNull);
  });

  cardTest('a sign-out waits for the tip that no device saw', (w) async {
    final a = await device(w);
    await a.goLive();
    final id = a.stage!.session.id;
    offline(a);
    pay('cs_unseen');
    await a.stop();
    online(a);

    var done = false;
    unawaited(a.container.read(signOutProvider)().then((_) => done = true));
    await w.wait(const Duration(seconds: 2));
    expect(done, isTrue);
    expect(await w.listOf(id), ['cs_unseen']);
  });

  group('"Go live" again at once', () {
    /// A set stopped a moment ago, with a tip paid 20 s before its end.
    StoppedSet justStopped() {
      final set = stopped(5);
      return StoppedSet(
        uid: uid,
        bandId: band,
        led: true,
        serverKeepsCards: false,
        links: set.links,
        session: LiveSession(
          id: 'ses_1',
          startedAt: start,
          endedAt: DateTime.now().subtract(const Duration(seconds: 1)),
          currency: 'usd',
          goalMinor: 1000,
          tips: [],
        ),
      );
    }

    cardTest('the next set leaves the tip to the one it was paid in',
        (w) async {
      final a = await device(w);
      offline(a);
      pay('cs_1',
          at: DateTime.now().subtract(const Duration(seconds: 20)));
      await settlerOf(a).add(justStopped());
      // Started without the account, a set reads from a minute before it.
      await a.goLive();
      final next = a.stage!.session.id;
      // The next set's polls get their answers first.
      final slow = Completer<void>();
      a.onSettle = (args) async {
        if (args['sessionId'] == 'ses_1') await slow.future;
        return complete(w.db, args);
      };
      online(a);
      await w.wait(const Duration(seconds: 20));
      expect(eventReads(), greaterThan(0));
      expect(await collectionOf(w, next), isEmpty);

      slow.complete();
      await w.wait(_retry);
      expect(await w.listOf('ses_1'), ['cs_1']);
      expect(await collectionOf(w, next), isEmpty);
      expect(a.stage!.session.tips, isEmpty);
      expect(a.store.readStoppedSets(), isEmpty);
    });

    cardTest('the next set takes the tip when the stopped one has given up',
        (w) async {
      final a = await device(w);
      offline(a);
      pay('cs_1',
          at: DateTime.now().subtract(const Duration(seconds: 20)));
      await settlerOf(a).add(justStopped());
      await a.goLive();
      final next = a.stage!.session.id;
      final slow = Completer<void>();
      a.onSettle = (args) async {
        if (args['sessionId'] == 'ses_1') await slow.future;
        return complete(w.db, args);
      };
      online(a);
      final asked = eventReads();
      await w.wait(const Duration(seconds: 20));
      expect(eventReads(), greaterThan(asked));
      expect(await collectionOf(w, next), isEmpty);

      stripe.expired.add(_key);
      slow.complete();
      await w.wait(const Duration(seconds: 2));
      expect(a.store.readStoppedSets(), isEmpty);
      expect(await collectionOf(w, 'ses_1'), isEmpty);
      expect(await collectionOf(w, next), isEmpty);

      stripe.expired.clear();
      await w.wait(const Duration(seconds: 20));
      expect(await collectionOf(w, next), ['cs_1']);
      expect(a.stage!.session.tips.map((t) => t.id), ['cs_1']);
    });

    cardTest('a tip the next set has already stays in that one', (w) async {
      final a = await device(w);
      offline(a);
      final paid = DateTime.now().subtract(const Duration(seconds: 20));
      pay('cs_1', at: paid);
      await settlerOf(a).add(justStopped());
      // Another device went live meanwhile and took it.
      await w.setDoc('ses_2').set({
        'startedAt': DateTime.now().millisecondsSinceEpoch,
        'tips': <Object>[],
      });
      await w
          .setDoc('ses_2')
          .collection('tips')
          .doc('cs_1')
          .set(card('cs_1', at: paid).toJson());
      online(a);
      await w.wait(_retry);
      expect(await w.listOf('ses_1'), isEmpty);
      expect(await collectionOf(w, 'ses_1'), isEmpty);
      expect(a.store.readStoppedSets(), isEmpty);
    });
  });

  cardTest('with another profile open, the key and the links are those of the '
      "set's own band", (w) async {
    w.keys['${SecureStore.kDeviceKeyBase}_band_2'] = 'sk_test_two';
    stripe.allow('sk_test_two', account: 'B');
    await w.db.doc('users/$uid/bands/band_2').set(bandDoc('plink_two'));
    final a = await device(w);
    pay('cs_other_band', at: after(1));
    pay('cs_1', at: after(2), link: 'plink_two');
    stripe.events.first['account'] = 'B';
    await settlerOf(a).add(stopped(5, bandId: 'band_2', link: 'plink_two'));
    await w.wait();
    final doc =
        await w.db.doc('users/$uid/bands/band_2/sessions/ses_1').get();
    expect([for (final tip in doc['tips'] as List) (tip as Map)['id']],
        ['cs_1']);
    expect(stripe.requests.last.key, 'sk_test_two');
  });

  cardTest('with another account open, the set is read with the key of its own '
      'band and finished in its own account', (w) async {
    const other = 'uid_other';
    w.keys['${SecureStore.kDeviceKeyBase}_band_2'] = 'sk_test_two';
    stripe.allow('sk_test_two', account: 'B');
    final db = w.others[other] = FakeFirebaseFirestore();
    await db.doc('users/$other/bands/band_2').set(bandDoc('plink_two'));
    w.onSettleOther = (account, args) => complete(db, args, account: account);
    final a = await device(w);
    pay('cs_open_account', at: after(1));
    pay('cs_1', at: after(2), link: 'plink_two');
    stripe.events.first['account'] = 'B';
    await settlerOf(a)
        .add(stopped(5, account: other, bandId: 'band_2', link: 'plink_two'));
    await w.wait();
    final doc = await db.doc('users/$other/bands/band_2/sessions/ses_1').get();
    expect([for (final tip in doc['tips'] as List) (tip as Map)['id']],
        ['cs_1']);
    expect(stripe.requests.last.key, 'sk_test_two');
    expect(a.settled, isEmpty);
    expect((await w.db.collection('users/$uid/bands/$band/sessions').get()).docs,
        isEmpty);
    expect(a.store.readStoppedSets(), isEmpty);
  });

  cardTest('a key the server still holds reads through the server', (w) async {
    await w.db.doc('users/$uid/bands/$band').update({
      'stripeConnection': {'livemode': false, 'keyHint': 'rk_test_…abcd'},
    });
    final a = await device(w);
    pay('cs_1', at: after(2));
    final bands = <Object?>[];
    a.onCall = (name, args) async {
      if (name != 'stripeProxy' || args['op'] != 'listEvents') return const {};
      bands.add(args['bandId']);
      return {
        'events': [
          for (final e in stripe.events)
            {...e, 'object': (e['data'] as Map)['object']},
        ],
        'hasMore': false,
      };
    };
    await settlerOf(a).add(stopped(5));
    await w.wait();
    expect(await w.listOf('ses_1'), ['cs_1']);
    expect(bands, [band]);
    expect(a.store.readStoppedSets(), isEmpty);
  });

  cardTest('a card tapped in person: not from another Stripe account, and not '
      'when a set of another band has it', (w) async {
    final a = await device(w);
    tap('ch_1', at: after(2));
    tap('ch_2', at: after(3));
    await w.db.doc('users/$uid/bands/band_2').set(bandDoc('plink_two'));
    final other = w.db.doc('users/$uid/bands/band_2/sessions/ses_2');
    await other.set({
      'startedAt': after(6).millisecondsSinceEpoch,
      'tips': <Object>[],
    });
    await other
        .collection('tips')
        .doc('ch_2')
        .set(card('ch_2', at: after(3)).toJson());
    await settlerOf(a).add(stopped(5));
    await w.wait();
    expect(await w.listOf('ses_1'), ['ch_1']);

    // The band's link is not in the account of this key.
    stripe.links[_link]!['account'] = 'B';
    await settlerOf(a).add(stopped(5, id: 'ses_3'));
    await w.wait();
    expect(await w.listOf('ses_3'), isEmpty);
    expect(a.store.readStoppedSets(), isEmpty);
  });
}
