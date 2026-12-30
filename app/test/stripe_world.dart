import 'dart:async';
import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:live_tips/core/legal.dart';
import 'package:live_tips/data/firebase/account_service.dart';
import 'package:live_tips/data/firebase/account_sessions.dart';
import 'package:live_tips/data/firebase/auth_service.dart';
import 'package:live_tips/data/firebase/device_registry.dart';
import 'package:live_tips/data/local_store.dart';
import 'package:live_tips/data/repository/account_data_repository.dart';
import 'package:live_tips/data/stripe/stripe_client.dart';
import 'package:live_tips/data/stripe/stripe_requests.dart';
import 'package:live_tips/data/stripe/stripe_song_link_sync.dart';
import 'package:live_tips/domain/app_account.dart';
import 'package:live_tips/domain/song_request_settings.dart';
import 'package:live_tips/domain/tip_jar.dart';
import 'package:live_tips/domain/device_kind.dart';
import 'package:live_tips/state/auth_providers.dart';
import 'package:live_tips/state/device_providers.dart';
import 'package:live_tips/state/providers.dart';
import 'package:live_tips/state/stripe_key_controller.dart';

import 'helpers.dart';
import 'session_archive_durability_test.dart' show QueuedFirestore;

/// Never a whole key in the source: GitHub refuses a push with one.
String fakeKey(String tail, {bool live = false}) =>
    ['rk', live ? 'live' : 'test', 'fake${tail.padLeft(8, '0')}'].join('_');

/// Stripe as far as connecting a key needs it: accounts, restricted keys with
/// permissions, webhook endpoints and payment links.
class FakeStripe {
  final keys = <String, ({String account, Set<String> denied})>{};
  final endpoints = <String, Map<String, dynamic>>{};
  final links = <String, Map<String, dynamic>>{};
  final _prices = <String, String?>{};
  final _amounts = <String, int>{};
  final requests = <({String method, String path, String key})>[];

  /// How often the short list of Home was asked for.
  int homeLists = 0;
  final events = <Map<String, dynamic>>[];
  final sessions = <Map<String, dynamic>>[];
  final charges = <Map<String, dynamic>>[];

  bool offline = false;

  /// What was asked for, also when the request never arrived.
  final sent = <String>[];

  /// No request gets an answer, and none fails.
  bool silent = false;

  /// Stripe itself is down.
  bool outage = false;

  /// Stripe answers reads, and every change with this status.
  int? refusesChanges;

  /// Fixed prices below this one get no payment link.
  int lowestPrice = 0;

  /// Keys that ran out. Stripe says so with another code than for a deleted
  /// one.
  final expired = <String>{};

  /// Runs before the next change is made.
  Future<void> Function()? onWrite;

  /// Reads that Stripe answers with an error of its own, every time. [after] is
  /// the item a page of a list starts after.
  bool Function(String path, String? after)? fails;

  /// Holds an answer back until it completes. What Stripe says is decided
  /// after that.
  Future<void>? Function(String path, String key)? slow;

  /// Requests of this method that never arrive.
  String? lost;

  /// Called after a change that a webhook reports.
  void Function(String endpointId, String type)? onEvent;
  int _n = 0;

  void allow(String key, {String account = 'A', Set<String> denied = const {}}) =>
      keys[key] = (account: account, denied: denied);

  String addLink(
      {String account = 'A', bool active = true, String? currency = 'eur'}) {
    final id = 'plink_${++_n}';
    links[id] = {'account': account, 'active': active, 'currency': currency};
    return id;
  }

  List<({String method, String path, String key})> get writes =>
      [for (final r in requests) if (r.method != 'GET') r];

  /// Runs while a request is on its way, whatever it asks.
  Future<void> Function(String path)? onRequest;

  http.Client client() => _ClosingClient(MockClient((request) async {
        sent.add(request.url.path);
        if (offline || request.method == lost) throw http.ClientException('offline');
        final key =
            request.headers['Authorization']!.replaceFirst('Bearer ', '');
        final path = request.url.path.replaceFirst('/v1/', '');
        requests.add((method: request.method, path: path, key: key));
        if (path == 'checkout/sessions' &&
            request.url.queryParameters['limit'] == '5') {
          homeLists++;
        }
        if (silent) await Completer<void>().future;
        await slow?.call(path, key);
        if (request.method != 'GET') await onWrite?.call();
        await onRequest?.call(path);
        final refusal = request.method == 'GET' ? null : refusesChanges;
        final (status, body) = refusal == null
            ? _answer(request, path, key)
            : _error(refusal, 'refused', 'Not now.');
        return http.Response(jsonEncode(body), status,
            headers: {'content-type': 'application/json'});
      }));

  static (int, Map<String, dynamic>) _error(int status, String code,
          [String message = 'no']) =>
      (status, {'error': {'code': code, 'message': message}});

  (int, Map<String, dynamic>) _answer(
      http.Request request, String path, String key) {
    if (outage ||
        request.method == 'GET' &&
            (fails?.call(path, request.url.queryParameters['starting_after']) ??
                false)) {
      return _error(500, 'api_error', 'Something went wrong for $key');
    }
    if (expired.contains(key)) {
      return _error(401, 'api_key_expired', 'Expired API Key provided: $key');
    }
    final known = keys[key];
    if (known == null) {
      return _error(401, 'invalid_api_key', 'Invalid API Key provided: $key');
    }
    final resource = path == 'checkout/sessions' ? path : path.split('/').first;
    final writes = request.method != 'GET';
    if (known.denied.contains(resource) ||
        writes && known.denied.contains('$resource:write')) {
      return _error(403, 'more_permissions_required',
          'The provided key $key does not have the required permissions on acct_1.');
    }
    final id = path.contains('/') && resource != path ? path.split('/').last : null;
    final body = Uri.splitQueryString(request.body);
    bool mine(Map<String, dynamic>? o) => o?['account'] == known.account;
    final from = int.parse(request.url.queryParameters['created[gte]'] ?? '0');
    bool listed(Map<String, dynamic> o) =>
        mine(o) && (o['created'] as int? ?? from) >= from;

    switch ((request.method, resource, id)) {
      case ('GET', 'webhook_endpoints', null):
        return (200, {
          'data': [
            for (final e in endpoints.values)
              if (mine(e)) e,
          ],
        });
      case (final method, 'webhook_endpoints', final String id):
        final endpoint = endpoints[id];
        if (!mine(endpoint)) return _error(404, 'resource_missing');
        if (method == 'DELETE') {
          endpoints.remove(id);
          return (200, {'id': id, 'deleted': true});
        }
        if (method == 'POST') endpoint!['enabled_events'] = _events(body);
        return (200, endpoint!);
      case ('POST', 'webhook_endpoints', null):
        final id = 'we_${++_n}';
        return (200, {
          ...endpoints[id] = {
            'id': id,
            'account': known.account,
            'url': body['url'],
            'status': 'enabled',
            'enabled_events': _events(body),
          },
          'secret': 'whsec-of-$id',
        });
      case ('GET', 'payment_links', null):
        return _linksPage([
          for (final MapEntry(key: id, value: link) in links.entries)
            if (mine(link)) {'id': id, 'active': link['active']},
        ].reversed.toList(), request.url.queryParameters);
      case ('GET', 'payment_links', final String id):
        return mine(links[id])
            ? (200, {
                'id': id,
                'active': links[id]!['active'],
                'currency': links[id]!['currency'],
              })
            : _error(404, 'resource_missing');
      case ('POST', 'payment_links', final String id):
        final link = links[id];
        if (!mine(link)) return _error(404, 'resource_missing');
        if (body['active'] case final active?) link!['active'] = active == 'true';
        for (final e in [...endpoints.values]) {
          if (mine(e) &&
              e['status'] == 'enabled' &&
              (e['enabled_events'] as List).contains('payment_link.updated')) {
            onEvent?.call(e['id'] as String, 'payment_link.updated');
          }
        }
        return (200, {'id': id});
      case ('POST', 'payment_links', null):
        final amount = _amounts[body['line_items[0][price]']];
        if (amount != null && amount < lowestPrice) {
          return _error(400, 'amount_too_small');
        }
        final id = addLink(
            account: known.account,
            currency: _prices[body['line_items[0][price]']]);
        if (amount != null) links[id]!['amount'] = amount;
        return (200, {
          'id': id,
          'url': 'https://buy.stripe.com/$id',
          'livemode': key.startsWith('rk_live_'),
        });
      case ('GET', 'events', null):
        return _page('event', [for (final e in events) if (listed(e)) e],
            request.url.queryParameters);
      case ('GET', 'checkout/sessions', null):
        return _page('checkout.session', [
          for (final s in sessions) if (listed(s)) s,
        ], request.url.queryParameters);
      case ('GET', 'charges', null):
        return (200, {
          'data': [for (final c in charges) if (listed(c)) c],
          'has_more': false,
        });
      case ('GET', _, null):
        return (200, {'data': <dynamic>[], 'has_more': false});
      case ('POST', 'prices', null):
        final id = 'price_${++_n}';
        _prices[id] = body['currency'];
        if (body['unit_amount'] case final amount?) {
          _amounts[id] = int.parse(amount);
        }
        return (200, {'id': id});
      default:
        return (200, {'id': '${resource}_${++_n}'});
    }
  }

  /// One page of [all], which is newest first. Without `active` in the query
  /// Stripe lists the links that are switched off, too.
  static (int, Map<String, dynamic>) _linksPage(
      List<Map<String, dynamic>> all, Map<String, String> query) {
    final limit = int.parse(query['limit'] ?? '10');
    if (limit < 1 || limit > 100) return _error(400, 'parameter_invalid_integer');
    final after = query['starting_after'];
    if (after != null && !all.any((l) => l['id'] == after)) {
      return _error(400, 'resource_missing', 'No such payment link: $after');
    }
    final left = after == null
        ? all
        : all.skipWhile((l) => l['id'] != after).skip(1).toList();
    return (200, {
      'data': left.take(limit).toList(),
      'has_more': left.length > limit,
    });
  }

  /// One page of [all], which is newest first, the way Stripe cuts it:
  /// `ending_before` gives the events right after that one, everything else
  /// starts at the newest.
  static (int, Map<String, dynamic>) _page(
      String what, List<Map<String, dynamic>> all, Map<String, String> query) {
    final from = int.parse(query['created[gte]'] ?? '0');
    var left = [
      for (final e in all)
        if ((e['created'] as int) >= from) e,
    ];
    final before = query['ending_before'];
    final after = query['starting_after'];
    for (final id in [?before, ?after]) {
      if (!all.any((e) => e['id'] == id)) {
        return _error(400, 'resource_missing', 'No such $what: $id');
      }
    }
    if (before != null) {
      left = left.takeWhile((e) => e['id'] != before).toList();
    }
    if (after != null) {
      left = left.skipWhile((e) => e['id'] != after).skip(1).toList();
    }
    final limit = int.parse(query['limit'] ?? '10');
    final more = left.length > limit;
    return (200, {
      'data': !more
          ? left
          : before != null
              ? left.sublist(left.length - limit)
              : left.sublist(0, limit),
      'has_more': more,
    });
  }

  static List<String> _events(Map<String, String> body) => [
        for (final e in body.entries)
          if (e.key.startsWith('enabled_events')) e.value,
      ];
}

/// A real client that is closed drops what it was asked for. [MockClient] goes
/// on answering.
class _ClosingClient extends http.BaseClient {
  _ClosingClient(this._inner);

  final http.Client _inner;
  bool _closed = false;

  void _check() {
    if (_closed) throw http.ClientException('the client is closed');
  }

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    _check();
    final answer = await _inner.send(request);
    _check();
    return answer;
  }

  @override
  void close() => _closed = true;
}

/// The live.tips functions a device-held key meets (functions
/// `stripe-hook.ts`), over the same Firestore the app reads.
class FakeLiveTips {
  FakeLiveTips(this.db, this.stripe) {
    stripe.onEvent = (endpointId, type) async {
      if (!hears) return;
      final active = connections.values
          .where((c) => c['endpointId'] == endpointId)
          .firstOrNull;
      if (active == null) return;
      final doc = db.doc(active['band'] as String);
      final band = (await doc.get()).data();
      // Gone, or disconnected.
      if (band?['stripeConnection'] == null) return;
      final connection = Map<String, dynamic>.of(
          band!['stripeConnection'] as Map<String, dynamic>);
      await doc.update({
        'stripeConnection': {...connection, 'verifiedAtMs': 1},
      });
    };
  }

  final FakeFirebaseFirestore db;
  final FakeStripe stripe;

  /// Whether Stripe's reports get through.
  bool hears = true;

  /// Name of a call that never lands, or lands without its answer arriving.
  String? unreachable;
  String? losesAnswerOf;

  /// Runs before a call is answered.
  Future<void> Function(String name)? before;

  /// Runs once a call has done its work, before the answer goes out.
  Future<void> Function(String name)? after;

  /// How many of the next catch-up calls the server is not ready for.
  int waiting = 0;

  /// The key the server holds for a band that has not moved.
  String? serverKey;

  /// Webhooks the server says it could not remove, of a key it held.
  List<String> stranded = const [];

  /// The tips the server has stored from a catch-up.
  final stored = <String>{};

  /// The server's MAX_REQUEST_LINKS.
  static const maxSongLinks = 200;

  /// Active connections by id.
  final connections = <String, Map<String, dynamic>>{};
  final calls = <({String name, Map<String, dynamic> args})>[];
  int _n = 0;

  /// Stripe reports a payment through [link] to the band's connection. Whether
  /// it is stored: one through a link the connection does not know is not.
  Future<bool> pay(String bandPath, String link) async {
    final band = db.doc(bandPath);
    final now = (await band.get()).data()?['stripeConnection'] as Map?;
    final known = connections[now?['connectionId']]?['links'] as Set<String>?;
    if (!(known?.contains(link) ?? false)) return false;
    await band.collection('relayTips').add({'link': link});
    return true;
  }

  Iterable<Map<String, dynamic>> argsOf(String name) =>
      [for (final c in calls) if (c.name == name) c.args];

  Future<Map<String, dynamic>> Function(String, Map<String, dynamic>) forUser(
          String uid) =>
      (name, args) async {
        if (unreachable == name) throw http.ClientException('offline');
        calls.add((name: name, args: args));
        await before?.call(name);
        final answer = await _run(uid, name, args);
        await after?.call(name);
        if (losesAnswerOf == name) {
          losesAnswerOf = null;
          throw http.ClientException('connection closed');
        }
        return answer;
      };

  /// stripe-proxy.ts, for the lists and for one change.
  Future<Map<String, dynamic>> _proxy(Map<String, dynamic> args) async {
    final client = StripeClient(serverKey!, httpClient: stripe.client());
    try {
      final params = args['params'] as Map;
      final query = {'limit': '${params['limit']}'};
      switch (args['op']) {
        case 'listTips':
          final page = await client.get('checkout/sessions', query: {
            ...query,
            'starting_after': ?params['startingAfter'],
          });
          final all = page['data'] as List;
          return {
            'sessions': [
              for (final s in all) if ((s as Map)['payment_status'] == 'paid') s,
            ],
            'hasMore': page['has_more'],
            'nextCursor': (all.lastOrNull as Map?)?['id'],
          };
        case 'listEvents':
          final page = await client.get('events', query: {
            ...query,
            'ending_before': ?params['endingBefore'],
            'starting_after': ?params['startingAfter'],
            if (params['createdGte'] case final from?) 'created[gte]': '$from',
          });
          return {
            'events': [
              for (final e in page['data'] as List)
                {
                  'id': (e as Map)['id'],
                  'type': e['type'],
                  'created': e['created'],
                  'object': (e['data'] as Map)['object'],
                },
            ],
            'hasMore': page['has_more'],
          };
        default:
          return await client.post('products/p', {});
      }
    } on StripeApiException catch (e) {
      throw _Passed(e);
    } on StripeNetworkException {
      throw FakeFunctionsException('unavailable', 'could not reach Stripe');
    }
  }

  Future<Map<String, dynamic>> _run(
      String uid, String name, Map<String, dynamic> args) async {
    final band = db.doc('users/$uid/bands/${args['bandId']}');
    final now = (await band.get()).data()?['stripeConnection'] as Map?;
    switch (name) {
      case 'stripeHookReserve':
        final id = 'conn_${++_n}';
        return {
          'connectionId': id,
          'url': 'https://tip.live.tips/stripe/webhook/$id',
          'replaces': now?['connectionId'],
          'active': now?['custody'] == 'device'
              ? {
                  'connectionId': now!['connectionId'],
                  'endpointId': now['endpointId'],
                  'replacedEndpointId': connections[now['connectionId']]
                      ?['replacedEndpointId'],
                }
              : null,
        };
      case 'stripeHookActivate':
        // stripe-hook-input.ts: the mode has to match the hint.
        final mode = args['livemode'] as bool ? 'live' : 'test';
        if (!RegExp('^rk_${mode}_…[A-Za-z0-9]{4}\$')
            .hasMatch(args['keyHint'] as String)) {
          throw _Refused('invalid-argument');
        }
        final id = args['connectionId'] as String;
        final replaced = now?['connectionId'] == id
            ? connections[id]!['replacedEndpointId']
            : connections[now?['connectionId']]?['endpointId'];
        if (now?['connectionId'] != id && now?['connectionId'] != args['replaces']) {
          throw _Refused('replaced');
        }
        // A new connection knows the links it is told, and those of the one
        // before only when both have the same tip link.
        final before = connections[now?['connectionId']];
        final kept = before?['paymentLinkId'] == args['paymentLinkId']
            ? before
            : null;
        connections[id] = {
          'band': band.path,
          'endpointId': args['endpointId'],
          'replacedEndpointId': replaced,
          'paymentLinkId': args['paymentLinkId'],
          'links': <String>{
            args['paymentLinkId'] as String,
            ...(args['requestLinks'] as Map? ?? const {}).keys.cast(),
            ...?(kept?['links'] as Set<String>?),
          },
          'songs': <String>{
            ...(args['requestLinks'] as Map? ?? const {}).keys.cast(),
            ...?(kept?['songs'] as Set<String>?),
          },
        };
        await band.update({
          'stripeConnection': {
            'custody': 'device',
            'connectionId': id,
            'endpointId': args['endpointId'],
            'livemode': args['livemode'],
            'keyHint': args['keyHint'],
            'connectedAtMs': DateTime.now().millisecondsSinceEpoch,
          },
        });
        return {'replacedEndpointId': replaced};
      case 'stripeLinksSync':
        final connection = connections[now?['connectionId']];
        // A deleted band.
        if (now == null) return const {'ok': true};
        if (connection == null) throw _Refused('not-connected');
        final songs = {
          ...connection['songs'] as Set<String>,
          ...(args['requestLinks'] as Map? ?? const {}).keys.cast<String>(),
        };
        // All or nothing.
        if (songs.length > maxSongLinks) throw _Refused('song-link-cap');
        connection['songs'] = songs;
        final tipLink = args['paymentLinkId'] as String?;
        if (tipLink != null) connection['paymentLinkId'] = tipLink;
        (connection['links'] as Set<String>).addAll([?tipLink, ...songs]);
        return const {'ok': true};
      case 'stripeProxy' when serverKey != null:
        return _proxy(args);
      case 'stripeDisconnect':
        // stripe-connect.ts: a named connection that is not the current one.
        final named = args['connectionId'];
        if (named != null && now != null && now['connectionId'] != named) {
          throw _Refused('replaced');
        }
        await band.update({'stripeConnection': FieldValue.delete()});
        return {'ok': true, 'strandedEndpoints': stranded};
      case 'stripeCatchUp':
        final waits = waiting > 0;
        if (waits) waiting--;
        final known = connections[now?['connectionId']]?['links'] as Set?;
        if (known == null) throw _Refused('not-connected');
        String store(Map<dynamic, dynamic> tip) {
          final id = tip['id'] as String;
          if (!id.startsWith('ch_') && !known.contains(tip['paymentLinkId'])) {
            return 'ignored';
          }
          if (waits) return 'waiting';
          return stored.add(id) ? 'stored' : 'duplicate';
        }
        return {
          'results': [
            for (final tip in args['tips'] as List)
              {'id': (tip as Map)['id'], 'status': store(tip)},
          ],
        };
      default:
        return const {};
    }
  }
}

/// Stripe's no on its way through the server, stripe-connect.ts
/// `stripeToHttpsError`.
class _Passed extends FakeFunctionsException {
  _Passed(this.error)
      : super(error.isAuthError ? 'failed-precondition' : 'invalid-argument',
            'Stripe rejected the stored key');
  final StripeApiException error;

  @override
  Object? get details =>
      {'stripeStatus': error.statusCode, 'stripeCode': error.code};
}

/// The server's no, with its reason.
Exception hookRefusal(String reason) => _Refused(reason);

class _Refused extends FakeFunctionsException {
  _Refused(this.reason) : super('failed-precondition', 'no');
  final String reason;

  @override
  Object? get details => {'reason': reason};
}

/// One Stripe, one live.tips, one account, and as many devices as a test
/// wants.
class StripeWorld {
  StripeWorld() {
    liveTips = FakeLiveTips(db, stripe);
  }

  static const uid = 'uid_test';
  static const band = 'acc_band';

  final db = FakeFirebaseFirestore();
  final stripe = FakeStripe();

  /// How long devices watch a broken connection before they repair it.
  Duration repairDelay = Duration.zero;
  late final FakeLiveTips liveTips;

  /// What the server says about an account. Null is no answer at all.
  final exists = <String, bool>{};

  /// Holds back every answer about an account until it completes.
  Future<void>? answering;

  /// The server's `accountExists` for device [id] (account-exists.ts).
  Future<AccountStanding?> standing(String uid, String id) async {
    await answering;
    final there = exists[uid];
    if (there == null) return null;
    if (!there) return AccountStanding.gone;
    final entry = await db.doc('users/$uid/devices/$id').get();
    return entry.data()?['revoked'] == true
        ? AccountStanding.signedOut
        : AccountStanding.stands;
  }

  DocumentReference<Map<String, dynamic>> bandDoc([String id = band]) =>
      db.doc('users/$uid/bands/$id');

  Future<Map<String, dynamic>> bandData([String id = band]) async =>
      (await bandDoc(id).get()).data()!;

  TipJar jar(String link, {bool livemode = false}) => TipJar(
        productId: 'prod_1',
        priceId: 'price_1',
        paymentLinkId: link,
        url: 'https://buy.stripe.com/$link',
        currency: 'eur',
        displayName: 'Neon Foxes',
        livemode: livemode,
        thankYouMessage: 'Thanks',
      );

  Future<void> addBand({
    String id = band,
    String name = 'Neon Foxes',
    String? link,
    bool livemode = false,
    Map<String, dynamic>? connection,
    Map<String, dynamic>? settings,
  }) =>
      bandDoc(id).set({
        'name': name,
        'createdAtMs': 1,
        if (link != null) 'tipJar': jar(link, livemode: livemode).toJson(),
        'stripeConnection': ?connection,
        'bandSettings': ?settings,
      });

  /// A band whose key the server still holds.
  static Map<String, dynamic> onServer(String tail, {bool live = false}) =>
      {'livemode': live, 'keyHint': 'rk_${live ? 'live' : 'test'}_…$tail'};

  /// [restarts] starts the app again on a device: what it had stored is still
  /// there, and nothing it was doing goes on. Without [signedIn] the session of
  /// the account has ended by itself. With [sessions] several accounts are
  /// signed in, each in its own. [terms] is the version the account accepted.
  /// [through] is the session of this device, when a test wants to end it.
  Future<StripeDevice> device({
    String id = 'phone',
    bool guest = false,
    DeviceKind kind = DeviceKind.performer,
    bool canScan = true,
    StripeDevice? restarts,
    bool signedIn = true,
    AccountSessions? sessions,
    DeviceRegistry? registry,
    String? terms = kTermsVersion,
    EndableSession? through,
    List<Override> also = const [],
  }) async {
    final local = restarts?.local ?? await seededStore();
    if (restarts == null) {
      await local.saveAccountsDirectory(AccountsDirectory(
        accounts: [
          const AppAccount(
              id: kLocalAccountId, name: '', kind: AccountKind.local),
          AppAccount(
              id: uid,
              name: 'Casey',
              kind: guest ? AccountKind.anonymous : AccountKind.google),
        ],
        activeAccountId: uid,
      ));
    } else {
      restarts.container.dispose();
    }
    final secure = FakeSecureStore(restarts?.secure.values);
    final container = ProviderContainer(overrides: [
      localStoreProvider.overrideWithValue(local),
      secureStoreProvider.overrideWithValue(secure),
      initialApiKeyProvider.overrideWithValue(null),
      if (sessions != null)
        accountSessionsProvider.overrideWithValue(sessions)
      else
        authServiceProvider.overrideWithValue(FakeAuthService(
          user: !signedIn
              ? null
              : AuthUser(
                  uid: uid,
                  kind: guest ? AccountKind.anonymous : AccountKind.google,
                  displayName: 'Casey',
                  providers: guest ? const [] : const [AccountKind.google]))),
      firestoreProvider.overrideWithValue(through ?? db),
      deviceIdProvider.overrideWithValue(id),
      accountStandingProvider.overrideWithValue((uid) => standing(uid, id)),
      stripeHttpClientProvider.overrideWithValue(stripe.client),
      stripeRepairDelayProvider.overrideWithValue(repairDelay),
      accountCallablesProvider.overrideWithValue(liveTips.forUser),
      deviceRegistryProvider.overrideWithValue(registry ??
          DeviceRegistry(
            db: through ?? db,
            deviceId: id,
            kind: kind.name,
            canScan: canScan,
            describe: () async => DeviceDescription(name: id, platform: 'ios'),
            accountExists: (uid) async => exists[uid],
          )),
      ...also,
    ]);
    addTearDown(container.dispose);
    // What a sign-in writes; a restart does not.
    if (restarts == null) {
      await db.doc('users/$uid').set({
        'authProvider': 'google',
        if (terms != null) 'termsAcceptance': {'version': terms},
      });
    }
    final entry = db.doc('users/$uid/devices/$id');
    await entry.set({
      'name': id,
      'platform': 'ios',
      // A device cannot lift its own mark (firestore.rules).
      'revoked':
          restarts != null && (await entry.get()).data()?['revoked'] == true,
      'kind': kind.name,
      'canScan': canScan,
    });
    container.listen(appStateProvider, (_, _) {});
    container.listen(stripeKeyProvider, (_, _) {});
    await pumpEventQueue();
    return StripeDevice(container, local, secure);
  }

  /// Everything the server was ever sent or holds.
  String get everythingOnTheServer =>
      jsonEncode([for (final c in liveTips.calls) c.args]) + db.dump();
}

/// The two ways in which the app leaves an account by itself, both done by [work].
List<Override> leavingBy(Future<bool> Function(Ref ref, String uid) work) => [
      leaveAccountProvider.overrideWith((ref) => (uid) => work(ref, uid)),
      leaveSignedOutProvider
          .overrideWith((ref) => (uid, _, _) => work(ref, uid)),
    ];

class StripeDevice {
  StripeDevice(this.container, this.local, this.secure);

  final ProviderContainer container;
  final LocalStore local;
  final FakeSecureStore secure;

  AppState get app => container.read(appStateProvider);
  StripeKeyController get stripe => container.read(stripeKeyProvider.notifier);
  Future<String?> get key => secure.readDeviceKey(StripeWorld.band);

  /// The app leaves the account: it was [deleted], or the artist signed this
  /// device out of it from another one, and the server has not let it stay.
  Future<void> leave({required bool deleted}) => deleted
      ? stripe.leaveAccount(StripeWorld.uid)
      : stripe.leaveSignedOut(StripeWorld.uid, const {}, const {});

  static const draft = (
    currency: 'eur',
    displayName: 'Neon Foxes',
    thankYouMessage: 'Thanks',
  );

  /// What the page "Song requests" does with [next] at Stripe and in the app,
  /// for band [bandId] of [data], or the open one.
  Future<SongLinkSyncOutcome?> saveSongs(SongRequestSettings next,
      {AccountDataRepository? data,
      String? bandId,
      StripeRequests? requests}) =>
      _saveSongs(
          next,
          data ?? container.read(accountDataRepositoryProvider),
          bandId ?? app.accountId,
          requests);

  Future<SongLinkSyncOutcome?> _saveSongs(
      SongRequestSettings next,
      AccountDataRepository data,
      String bandId,
      StripeRequests? requests) async {
    requests ??= container.read(stripeRequestsFactoryProvider)();
    final before = data.readBandSettings(bandId).songRequests.songs;
    final kept = {for (final song in next.songs) song.id};
    container
        .read(appStateProvider.notifier)
        .saveSongRequests(data, bandId, next)
        .ignore();
    return stripe.syncSongLinks(requests, data, bandId, removed: [
      for (final song in before)
        if (!kept.contains(song.id)) song,
    ]);
  }
}

/// The database as a device gets to see it whose session can end: from then on
/// the server refuses its reads and writes, and ends its watch of its own
/// entry with permission-denied (firestore.rules, `notRevoked`).
class EndableSession extends QueuedFirestore {
  EndableSession(super.inner);

  final _end = StreamController<void>.broadcast(sync: true);

  static final refused = FirebaseException(
      plugin: 'cloud_firestore', code: 'permission-denied');

  /// "Sign out everywhere else" on another device, or this device's own session
  /// while it is being replaced: [resume] is the new one.
  void end() {
    failing = true;
    _end.add(null);
  }

  void resume() => failing = false;

  /// The server does not answer a transaction before [answered]
  /// completes.
  bool silent = false;

  /// What changes meanwhile in the entry of a device reaches it only with the
  /// next change.
  bool deaf = false;
  final answered = Completer<void>();

  @override
  Future<T> runTransaction<T>(TransactionHandler<T> handler,
          {Duration timeout = const Duration(seconds: 30),
          int maxAttempts = 5}) =>
      (silent ? answered.future : Future<void>.value()).then((_) =>
          super.runTransaction(handler,
              timeout: timeout, maxAttempts: maxAttempts));

  @override
  DocumentReference<Map<String, dynamic>> doc(String path) =>
      path.contains('/devices/')
          ? _EndableEntry(inner.doc(path), super.doc(path), this)
          : super.doc(path);
}

// ignore: subtype_of_sealed_class
class _EndableEntry extends Fake
    implements DocumentReference<Map<String, dynamic>> {
  _EndableEntry(this.inner, this.queued, this.session);

  final DocumentReference<Map<String, dynamic>> inner;
  final DocumentReference<Map<String, dynamic>> queued;
  final EndableSession session;

  @override
  Future<void> set(Map<String, dynamic> data, [SetOptions? options]) =>
      queued.set(data, options);

  @override
  Future<void> update(Map<Object, Object?> data) => queued.update(data);

  @override
  Future<void> delete() => queued.delete();

  @override
  Future<DocumentSnapshot<Map<String, dynamic>>> get([GetOptions? options]) =>
      session.failing
          ? Future.error(EndableSession.refused)
          : inner.get(options);

  @override
  Stream<DocumentSnapshot<Map<String, dynamic>>> snapshots({
    bool includeMetadataChanges = false,
    ListenSource source = ListenSource.defaultSource,
  }) {
    late StreamController<DocumentSnapshot<Map<String, dynamic>>> out;
    final subs = <StreamSubscription<Object?>>[];
    void refuse(Object? _) {
      for (final sub in subs) {
        unawaited(sub.cancel());
      }
      if (out.isClosed) return;
      out.addError(EndableSession.refused);
      unawaited(out.close());
    }

    out = StreamController(
      onListen: () {
        if (session.failing) return refuse(null);
        subs
          ..add(session._end.stream.listen(refuse))
          ..add(inner.snapshots().listen((entry) {
            if (!session.deaf) out.add(entry);
          }));
      },
      onCancel: () {
        for (final sub in subs) {
          unawaited(sub.cancel());
        }
      },
    );
    return out.stream;
  }
}
