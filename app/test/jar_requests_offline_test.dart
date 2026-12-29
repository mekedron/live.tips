import 'dart:async';

import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:live_tips/data/relay/relay_client.dart';
import 'package:live_tips/domain/live_session.dart';
import 'package:live_tips/domain/relay_jar.dart';
import 'package:live_tips/domain/tip.dart';
import 'package:live_tips/state/jar_requests_publisher.dart';

import 'helpers.dart';

const _jar = RelayJar(
  jarId: 'jar_1',
  tipUrl: 'https://live.tips/t/jar_1',
  artistName: 'Foxy Live',
  currency: 'eur',
  createdAtMs: 1,
);

const _beat = Duration(milliseconds: 20);

LiveSession _set(String id, {bool open = true}) => LiveSession(
      id: id,
      startedAt: DateTime(2026, 7, 3, 20),
      currency: 'eur',
      goalMinor: 10000,
      requestsOpen: open,
    );

Tip _request(String id, int amount) => Tip(
      id: id,
      amountMinor: amount,
      currency: 'eur',
      createdAt: DateTime(2026, 7, 3, 21),
      songId: 'sng_1',
      songTitle: 'Wonderwall',
    );

/// The fan page as the server keeps it (`setJarRequestsHandler`), behind a
/// connection that can fail in every way a real one does.
class _FanPage {
  bool open = false;
  Map<String, dynamic> songs = {};
  String? resetBy;

  bool offline = false;

  /// The message arrives and only its answer does not.
  bool losesAnswers = false;

  /// A server from before `closeOf` closes whatever set runs.
  bool knowsCloseOf = true;

  /// The server's own refusal.
  String? refuses;

  /// While set, messages stay on their way until the test lets them arrive.
  bool holds = false;
  final held = <Completer<void>>[];

  final heard = <Map<String, dynamic>>[];
  int tries = 0;

  late final client = RelayClient(auth: FakeRelayAuth(), invoke: _call);

  static int _start(String set) => int.parse(set.substring(4), radix: 36);

  Future<Map<String, dynamic>> _call(
      String name, Map<String, dynamic> args) async {
    tries++;
    if (offline) throw const RelayNetworkException('offline');
    if (holds) {
      final way = Completer<void>();
      held.add(way);
      await way.future;
    }
    if (refuses case final code?) throw FakeFunctionsException(code);
    heard.add(args);
    final closeOf = args['closeOf'] as String?;
    if (knowsCloseOf &&
        closeOf != null &&
        resetBy != null &&
        _start(resetBy!) > _start(closeOf)) {
      return const {};
    }
    final queue = args['queue'] as Map<String, dynamic>?;
    final reset = args['resetBy'] as String?;
    if (queue != null && (reset == null || reset != resetBy)) {
      songs = {...queue};
      if (reset != null) resetBy = reset;
    }
    if (args['open'] case final bool said) open = said;
    if (losesAnswers) throw const RelayNetworkException('answer lost');
    return const {};
  }
}

JarRequestsPublisher _publisher(
  _FanPage page, {
  bool routed = true,
  Future<SetInAccount> Function(String)? whereIsSet,
  JarRequestsLine? line,
  RelayClient Function()? clientNow,
}) {
  final publisher = JarRequestsPublisher(
    client: page.client,
    clientNow: clientNow,
    jar: _jar,
    secret: 'sec_1',
    serverComputesTotals: routed,
    throttle: _beat,
    patience: _beat * 2,
    whereIsSet: whereIsSet,
    line: line,
  );
  addTearDown(publisher.dispose);
  return publisher;
}

/// Long enough for several repeats.
Future<void> _wait([int beats = 10]) => Future<void>.delayed(_beat * beats);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  for (final routed in [true, false]) {
    group(routed ? 'account' : 'no account', () {
      test('resumed offline: the page opens once the connection is back',
          () async {
        final page = _FanPage()..offline = true;
        final publisher = _publisher(page, routed: routed);

        publisher.onOpenChanged(_set('ses_1'));
        await _wait();
        expect(page.open, isFalse);

        page.offline = false;
        await _wait();
        expect(page.open, isTrue);
      });

      test('paused offline: the page closes once the connection is back',
          () async {
        final page = _FanPage()
          ..open = true
          ..offline = true;
        final publisher = _publisher(page, routed: routed);

        publisher.onOpenChanged(_set('ses_1', open: false));
        await _wait();
        page.offline = false;
        await _wait();
        expect(page.open, isFalse);
      });
    });
  }

  test('of several changes made offline the last one counts', () async {
    final page = _FanPage()..offline = true;
    final publisher = _publisher(page);
    final set = _set('ses_1');

    for (final open in [false, true, false, true]) {
      publisher.onOpenChanged(set..requestsOpen = open);
    }
    await _wait();
    page.offline = false;
    await _wait();
    expect(page.open, isTrue);
    expect(page.heard, hasLength(1));
  });

  test('a verdict lost offline is sent again', () async {
    final page = _FanPage();
    final publisher = _publisher(page);
    final set = _set('ses_1')..addTip(_request('a', 500));
    publisher.onOpenChanged(set);
    await _wait();

    page.offline = true;
    set.setSongStatus('sng_1', LiveSession.statusPlayed);
    publisher.onQueueChanged(set);
    await _wait();
    page.offline = false;
    await _wait();
    expect(page.heard.last['statuses'], {'sng_1': 'p'});
    expect(page.heard.last.containsKey('open'), isFalse);
  });

  group('the reset of a new set', () {
    test('is repeated with its name, so that it counts once', () async {
      final page = _FanPage()
        ..songs = {'old': 1}
        ..losesAnswers = true;
      final publisher = _publisher(page);

      publisher.onOpenChanged(_set('ses_1'), resetQueue: true);
      await Future<void>.delayed(_beat ~/ 2);
      expect(page.songs, isEmpty);
      page.songs = {'sng_1': 'paid since'};
      await _wait();
      page.losesAnswers = false;
      await _wait();

      expect(page.heard.length, greaterThan(2));
      expect(page.heard.map((m) => m['resetBy']).toSet(), {'ses_1'});
      expect(page.songs, {'sng_1': 'paid since'});
    });

    test('that never arrived still clears, and keeps what this set has got',
        () async {
      final page = _FanPage()
        ..songs = {'old': 1}
        ..offline = true;
      final publisher = _publisher(page);
      final set = _set('ses_1');

      publisher.onOpenChanged(set, resetQueue: true);
      set.addTip(_request('a', 500));
      publisher.onQueueChanged(set);
      await _wait();
      page.offline = false;
      await _wait();
      expect(page.songs, {
        'sng_1': {'t': 500, 'c': 1, 's': 'q'},
      });
    });
  });

  group('a message that arrives late', () {
    test('does not beat a newer one', () async {
      final page = _FanPage()..holds = true;
      final publisher = _publisher(page);
      final set = _set('ses_1');

      publisher.onOpenChanged(set);
      await _wait(1);
      page.holds = false;
      publisher.onOpenChanged(set..requestsOpen = false);
      await _wait();
      expect(page.heard.last['open'], isFalse);

      page.held.single.complete();
      await _wait();
      expect(page.heard.any((m) => m['open'] == true), isTrue);
      expect(page.open, isFalse);
    });

    test('does not open the requests after Stop', () async {
      final page = _FanPage()..holds = true;
      final publisher = _publisher(page);

      publisher.onOpenChanged(_set('ses_1'));
      await _wait(1);
      page.holds = false;
      publisher.onStop(_set('ses_1'));
      await _wait();
      expect(page.heard.single['open'], isFalse, reason: 'Stop does not wait');

      page.held.single.complete();
      await _wait();
      expect(page.open, isFalse);
    });

    test('nor after Stop and a sign-out: today\'s client says it', () async {
      final page = _FanPage()..holds = true;
      final publisher = _publisher(page,
          whereIsSet: (_) => throw StateError('signed out'),
          clientNow: () =>
              RelayClient(auth: FakeRelayAuth(), invoke: (name, args) {
                expect(args['open'], isFalse);
                page.open = false;
                return Future.value(const {});
              }));
      publisher.onOpenChanged(_set('ses_1'));
      await _wait(1);
      page.holds = false;
      publisher.onStop(_set('ses_1'));
      await _wait(1);
      page.held.single.complete();
      await _wait();
      expect(page.heard, hasLength(2), reason: 'the late one and Stop');
      expect(page.open, isFalse);
    });

    test('does not close the next set', () async {
      final page = _FanPage();
      final line = JarRequestsLine();
      final first = _publisher(page, line: line);
      first.onOpenChanged(_set('ses_1'));
      await _wait();
      page.holds = true;
      first.onStop(_set('ses_1'));
      await _wait(1);
      page.holds = false;

      _publisher(page, line: line)
          .onOpenChanged(_set('ses_2'), resetQueue: true);
      await _wait();
      page.held.single.complete();
      await _wait();
      expect(page.open, isTrue);
    });
  });

  test('Stop names its set, also on a device that only joined it', () async {
    final page = _FanPage()..open = true;
    expect(await _publisher(page).onStop(_set('ses_1')), isTrue);
    expect(page.heard.single['closeOf'], 'ses_1');
    expect(page.open, isFalse);
  });

  test('a Stop on its way does not close the next set of another device',
      () async {
    final page = _FanPage()..holds = true;
    unawaited(_publisher(page).onStop(_set('ses_1')));
    await _wait(1);
    page.holds = false;
    _publisher(page).onOpenChanged(_set('ses_2'), resetQueue: true);
    await _wait();
    page.held.single.complete();
    await _wait();
    expect(page.open, isTrue);
  });

  test('Stop says whether the page is closed', () async {
    final page = _FanPage()..offline = true;
    expect(await _publisher(page).onStop(_set('ses_1')), isFalse);
    page
      ..offline = false
      ..refuses = 'internal';
    expect(await _publisher(page).onStop(_set('ses_1')), isFalse);
    page.refuses = 'not-found';
    expect(await _publisher(page).onStop(_set('ses_1')), isTrue,
        reason: 'a page that is gone takes no requests');
  });

  test('nothing is repeated after Stop', () async {
    final page = _FanPage()..offline = true;
    final publisher = _publisher(page);
    publisher.onOpenChanged(_set('ses_1'));
    await _wait();
    publisher.onStop(_set('ses_1'));
    await _wait(1);
    page.offline = false;
    await _wait();
    expect(page.heard, isEmpty);
  });

  group('another device', () {
    for (final where in SetInAccount.values) {
      test('$where: ${where == SetInAccount.ledHere ? 'repeats' : 'is silent'}',
          () async {
        final page = _FanPage()..offline = true;
        final publisher = _publisher(page, whereIsSet: (id) async {
          expect(id, 'ses_1');
          return where;
        });
        publisher.onOpenChanged(_set('ses_1'));
        await _wait();
        page.offline = false;
        await _wait();
        expect(page.open, where == SetInAccount.ledHere);
        expect(page.heard, hasLength(where == SetInAccount.ledHere ? 1 : 0));
      });
    }

    test('is asked before the first word to a new page', () async {
      final page = _FanPage();
      var answer = Completer<SetInAccount>();
      final publisher = _publisher(page, whereIsSet: (_) => answer.future);
      final set = _set('ses_1')..addTip(_request('a', 500));
      publisher.onNewPage(set);
      await _wait();
      expect(page.tries, 0);
      answer.complete(SetInAccount.ledElsewhere);
      await _wait();
      expect(page.tries, 0);

      answer = Completer()..complete(SetInAccount.ledHere);
      publisher.onNewPage(set);
      await _wait();
      expect(page.open, isTrue);
      expect(page.resetBy, 'ses_1');
      expect(page.songs.keys, ['sng_1']);
      expect(page.heard, hasLength(1));
    });

    test('an account that does not answer is asked again', () async {
      final page = _FanPage()..offline = true;
      var reachable = false;
      final publisher = _publisher(page, whereIsSet: (_) async {
        if (!reachable) throw TimeoutException('offline');
        return SetInAccount.ledHere;
      });
      publisher.onOpenChanged(_set('ses_1'));
      await _wait();
      page.offline = false;
      await _wait();
      expect(page.heard, isEmpty);
      reachable = true;
      await _wait();
      expect(page.open, isTrue);
    });

    test('took over and went away: a press here still goes out, at once',
        () async {
      final page = _FanPage()..offline = true;
      final publisher =
          _publisher(page, whereIsSet: (_) async => SetInAccount.ledElsewhere);
      final set = _set('ses_1');
      publisher.onQueueChanged(set);
      await _wait();
      page
        ..offline = false
        ..open = true;
      await _wait();
      expect(page.heard, isEmpty);

      publisher.onOpenChanged(set..requestsOpen = false);
      await Future<void>.delayed(Duration.zero);
      expect(page.open, isFalse);
      publisher.onOpenChanged(set..requestsOpen = true);
      await Future<void>.delayed(Duration.zero);
      expect(page.open, isTrue);
    });

    test('an account that never answers does not hold a press back', () async {
      final page = _FanPage()..offline = true;
      final asked = <Completer<SetInAccount>>[];
      final publisher = _publisher(page, whereIsSet: (_) {
        asked.add(Completer());
        return asked.last.future;
      });
      final set = _set('ses_1');
      publisher.onOpenChanged(set);
      await _wait();
      expect(asked, hasLength(1));
      page
        ..offline = false
        ..open = true;

      publisher.onOpenChanged(set..requestsOpen = false);
      await Future<void>.delayed(Duration.zero);
      expect(page.open, isFalse);

      // The late answer repeats nothing.
      asked.single.complete(SetInAccount.ledHere);
      await _wait();
      expect(page.heard, hasLength(1));
    });

    test('a press that failed is repeated like anything else', () async {
      final page = _FanPage()..offline = true;
      var asked = 0;
      final publisher = _publisher(page, whereIsSet: (_) async {
        asked++;
        return SetInAccount.ledElsewhere;
      });
      publisher.onOpenChanged(_set('ses_1'));
      await _wait();
      page.offline = false;
      await _wait();
      expect(asked, 1);
      expect(page.heard, isEmpty);
    });

    for (final beats in [1, 6]) {
      test('a late press from here is corrected when another device has '
          'pressed since, after $beats beats', () async {
        final page = _FanPage()..holds = true;
        final publisher = _publisher(page,
            whereIsSet: (_) async => SetInAccount.ledElsewhere);
        final set = _set('ses_1')..requestsOpen = false;
        publisher.onOpenChanged(set);
        await _wait(beats);
        page.holds = false;
        // The leader has passed it on already.
        set.requestsOpen = true;
        page.open = true;

        page.held.single.complete();
        await _wait();
        expect([for (final message in page.heard) message['open']],
            [false, true]);
        expect(page.open, isTrue);
      });
    }

    test('a press during a message without an answer goes out right after it',
        () async {
      final page = _FanPage()..holds = true;
      final publisher = _publisher(page,
          whereIsSet: (_) => Completer<SetInAccount>().future);
      final set = _set('ses_1');
      publisher.onOpenChanged(set);
      await _wait(1);
      publisher.onOpenChanged(set..requestsOpen = false);
      page.holds = false;
      await _wait(2);
      expect(page.heard.single['open'], isFalse);
    });

    test('stopped the set while an opening message was on its way', () async {
      final page = _FanPage()..holds = true;
      final publisher =
          _publisher(page, whereIsSet: (_) async => SetInAccount.over);
      publisher.onOpenChanged(_set('ses_1'));
      await _wait(1);
      page.holds = false;
      publisher.dispose();
      page.held.single.complete();
      await _wait();
      expect(page.open, isFalse);
    });

    for (final knows in [true, false]) {
      test('starts a new set while the last close is on its way, with '
          '${knows ? 'this' : 'the old'} server', () async {
        final page = _FanPage()..knowsCloseOf = knows;
        final publisher =
            _publisher(page, whereIsSet: (_) async => SetInAccount.over);
        publisher.onOpenChanged(_set('ses_1'), resetQueue: true);
        await _wait();
        page.holds = true;
        publisher.dispose();
        await _wait(1);
        page.holds = false;

        _publisher(page).onOpenChanged(_set('ses_2'), resetQueue: true);
        await _wait();
        page.held.single.complete();
        await _wait();
        expect(page.heard.last['closeOf'], 'ses_1');
        expect(page.open, knows);
      });
    }

    test('stopped a set that took requests only later on, while an older one '
        'has left its name on the page', () async {
      final page = _FanPage()
        ..resetBy = 'ses_1'
        ..holds = true;
      final publisher =
          _publisher(page, whereIsSet: (_) async => SetInAccount.over);
      publisher.onOpenChanged(_set('ses_2'));
      await _wait(1);
      page.holds = false;
      publisher.onStop(_set('ses_2'));
      page.held.single.complete();
      await _wait();
      expect(page.heard.last['closeOf'], 'ses_2');
      expect(page.open, isFalse);
    });

    test('runs a new set: this one does not close it', () async {
      final page = _FanPage();
      final publisher =
          _publisher(page, whereIsSet: (_) async => SetInAccount.replaced);
      publisher.onOpenChanged(_set('ses_1'));
      await _wait();
      publisher.dispose();
      await _wait();
      expect(page.open, isTrue);
    });
  });

  group('the server says no', () {
    test('a refusal is not repeated, the next change tries again', () async {
      final page = _FanPage()..refuses = 'unauthenticated';
      final publisher = _publisher(page);
      final set = _set('ses_1');
      publisher.onOpenChanged(set);
      await _wait();
      expect(page.tries, 1);

      page.refuses = null;
      publisher.onQueueChanged(set);
      await _wait();
      expect(page.tries, 2);
      expect(page.open, isTrue);
    });

    test('a server in trouble is asked again', () async {
      final page = _FanPage()..refuses = 'internal';
      final publisher = _publisher(page);
      publisher.onOpenChanged(_set('ses_1'));
      await _wait();
      page.refuses = null;
      await _wait();
      expect(page.open, isTrue);
    });

    test('over the hourly limit it waits longer', () async {
      final page = _FanPage()..refuses = 'resource-exhausted';
      final publisher = _publisher(page);
      publisher.onOpenChanged(_set('ses_1'));
      await _wait(9);
      expect(page.tries, 1);
      page.refuses = null;
      await _wait(9);
      expect(page.open, isTrue);
    });
  });

  test('repeats and new requests together keep to the hourly limit', () {
    fakeAsync((time) {
      final page = _FanPage()..losesAnswers = true;
      final publisher = JarRequestsPublisher(
        client: page.client,
        jar: _jar,
        secret: 'sec_1',
        serverComputesTotals: true,
      );
      final set = _set('ses_1');
      publisher.onOpenChanged(set, resetQueue: true);
      for (var second = 0; second < 3600; second++) {
        publisher.onQueueChanged(set);
        time.elapse(const Duration(seconds: 1));
      }
      expect(page.tries, inInclusiveRange(200, 720));
      publisher.dispose();
    });
  });
}
