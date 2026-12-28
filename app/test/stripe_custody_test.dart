import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:live_tips/data/stripe/stripe_client.dart';
import 'package:live_tips/data/stripe/stripe_custody.dart';
import 'package:live_tips/data/stripe/stripe_song_link_sync.dart';
import 'package:live_tips/data/tip_source.dart';
import 'package:live_tips/domain/app_settings.dart';
import 'package:live_tips/domain/stripe_connection.dart';
import 'package:live_tips/domain/tip_jar.dart';
import 'package:live_tips/state/providers.dart';

import 'helpers.dart';

ProxyStripeRequests _proxy(FakeCallables backend) =>
    ProxyStripeRequests(invoke: backend.call, bandId: 'acc_1');

/// A wire refusal WITH details, which FakeFunctionsException cannot carry.
class _Refusal extends FakeFunctionsException {
  _Refusal(super.code, super.message, this._details);
  final Map<String, dynamic> _details;
  @override
  Object? get details => _details;
}

void main() {
  test('the live poller runs unchanged over the proxy: a tip lands, a payment '
      'that is not a tip only moves the cursor', () async {
    var page = 0;
    final backend = FakeCallables({
      'stripeProxy': (args) => switch (page++) {
            0 => {
                'events': [
                  {'id': 'evt_0', 'type': 'charge.succeeded', 'created': 1, 'object': <String, dynamic>{}},
                ],
                'hasMore': false,
              },
            1 => {
                'events': [
                  {'id': 'evt_2', 'type': 'charge.succeeded', 'created': 3, 'object': <String, dynamic>{}},
                  {
                    'id': 'evt_1',
                    'type': 'checkout.session.completed',
                    'created': 2,
                    'object': {
                      'id': 'cs_1',
                      'payment_status': 'paid',
                      'payment_link': 'plink_1',
                      'amount_total': 500,
                      'currency': 'eur',
                      'created': 2,
                      'livemode': true,
                      'custom_fields': [
                        {'key': 'nickname', 'text': {'value': 'Ann'}},
                      ],
                      'customer_details': {'name': null},
                    },
                  },
                ],
                'hasMore': false,
              },
            _ => {'events': <dynamic>[], 'hasMore': false},
          },
    });
    final source =
        StripeTipSource(_proxy(backend), paymentLinkId: 'plink_1');

    await source.prime(DateTime.now());
    final tips = await source.pollNew();

    expect(tips.single.id, 'cs_1');
    expect(tips.single.name, 'Ann');
    source.accept();
    expect(source.cursor, 'evt_2');
    expect(backend.calls.last.args, {
      'bandId': 'acc_1',
      'op': 'listEvents',
      'params': {'endingBefore': 'evt_0', 'limit': 100},
    });
  });

  test('History steps over a page the server filtered down to nothing',
      () async {
    final backend = FakeCallables({
      'stripeProxy': (args) =>
          (args['params'] as Map)['startingAfter'] == null
              ? {'sessions': <dynamic>[], 'hasMore': true, 'nextCursor': 'cs_9'}
              : {
                  'sessions': [
                    {'id': 'cs_8', 'amount_total': 100, 'currency': 'eur', 'created': 1},
                  ],
                  'hasMore': false,
                  'nextCursor': 'cs_8',
                },
    });
    final page = await _proxy(backend).listTips();
    expect(page.tips.single.id, 'cs_8');
    expect(page.hasMore, isFalse);
  });

  test('over-long text is cut to what the server accepts, not refused',
      () async {
    final backend = FakeCallables();
    await _proxy(backend).updateTipJarDetails(
      productId: 'prod_1',
      paymentLinkId: 'plink_1',
      displayName: 'x' * 80,
      thankYouMessage: 'y' * 300,
    );
    final params = backend.calls.single.args['params'] as Map;
    expect(params['displayName'], hasLength(50));
    expect(params['thankYouMessage'], hasLength(200));
  });

  test('refusals arrive as the errors the screens already handle', () async {
    Future<Object> errorOf(Object thrown) async {
      try {
        await _proxy(FakeCallables({'stripeProxy': (_) => throw thrown}))
            .checkKeyPermissions();
      } catch (e) {
        return e;
      }
      return 'no error';
    }

    final revoked = await errorOf(
        _Refusal('failed-precondition', 'x', {'stripeStatus': 401}));
    expect((revoked as StripeApiException).isAuthError, isTrue);
    expect(await errorOf(FakeFunctionsException('unavailable', 'x')),
        isA<StripeNetworkException>());
    expect(await errorOf(Exception('socket')), isA<StripeNetworkException>());
    expect(
        StripeSongLinkSync.isCapError(await errorOf(_Refusal(
            'failed-precondition', 'x', {'reason': 'song-link-cap'}))),
        isTrue);
    expect(
        StripeSongLinkSync.isCapError(await errorOf(_Refusal(
            'failed-precondition', 'x', {'reason': 'not-connected'}))),
        isFalse);
  });

  group('AppState with a sealed key', () {
    const settings = AppSettings();
    const live = StripeConnection(livemode: true, keyHint: 'rk_live_…0001');

    test('counts as connected, in the mode the server reported', () {
      const state = AppState(settings: settings, stripeConnection: live);
      expect(state.hasStripe, isTrue);
      expect(state.isTestMode, isFalse);
      expect(state.maskedStripeKey, 'rk_live_…0001');
    });

    test('outranks a leftover device key', () {
      const state = AppState(
          settings: settings, apiKey: 'rk_test_0', stripeConnection: live);
      expect(state.isTestMode, isFalse);
    });

    test('a set polls through the server, never straight to Stripe', () async {
      final backend = FakeCallables(
          {'stripeProxy': (_) => {'events': <dynamic>[], 'hasMore': false}});
      final container = ProviderContainer(overrides: [
        localStoreProvider.overrideWithValue(await seededStore()),
        secureStoreProvider.overrideWithValue(FakeSecureStore()),
        appStateProvider.overrideWith(_SealedState.new),
        accountCallablesProvider.overrideWithValue((uid) => backend.call),
      ]);
      addTearDown(container.dispose);

      final source = container.read(tipSourceFactoryProvider)(
          demo: false, apiKey: null, jar: _jar);
      await source.prime(DateTime.now());
      expect(backend.names, ['stripeProxy']);
      source.dispose();
    });
  });
}

const _jar = TipJar(
  productId: 'prod_1',
  priceId: 'price_1',
  paymentLinkId: 'plink_1',
  url: 'https://buy.stripe.com/x',
  currency: 'eur',
  displayName: 'Foxes',
  livemode: true,
);

class _SealedState extends AppStateNotifier {
  @override
  AppState build() => const AppState(
        accountId: 'acc_1',
        settings: AppSettings(),
        tipJar: _jar,
        stripeConnection:
            StripeConnection(livemode: true, keyHint: 'rk_live_…0001'),
      );
}
