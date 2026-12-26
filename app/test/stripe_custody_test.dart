import 'package:flutter_test/flutter_test.dart';
import 'package:live_tips/data/stripe/stripe_client.dart';
import 'package:live_tips/data/stripe/stripe_custody.dart';
import 'package:live_tips/domain/app_settings.dart';
import 'package:live_tips/domain/stripe_connection.dart';
import 'package:live_tips/state/providers.dart';

import 'helpers.dart';

void main() {
  test('refusals arrive as the errors the screens already handle', () async {
    Future<Object> errorOf(Object thrown) async {
      try {
        await callStripeCustody(
            FakeCallables({'stripeDisconnect': (_) => throw thrown}).call,
            'stripeDisconnect', {'bandId': 'acc_1'});
      } catch (e) {
        return e;
      }
      return 'no error';
    }

    expect(await errorOf(FakeFunctionsException('unavailable', 'x')),
        isA<StripeNetworkException>());
    expect(await errorOf(Exception('socket')), isA<StripeNetworkException>());
    final refused = await errorOf(FakeFunctionsException('not-found', 'x'));
    expect((refused as StripeApiException).statusCode, 400);
    final busy = await errorOf(FakeFunctionsException('resource-exhausted', 'x'));
    expect((busy as StripeApiException).statusCode, 429);
  });

  group('AppState of a band that has not moved', () {
    const settings = AppSettings();
    const live = StripeConnection(livemode: true, keyHint: 'rk_live_…0001');

    test('counts as connected, in the mode the server reported', () {
      const state = AppState(settings: settings, stripeConnection: live);
      expect(state.hasStripe, isTrue);
      expect(state.isTestMode, isFalse);
      expect(state.maskedStripeKey, 'rk_live_…0001');
    });

    test('outranks a leftover device key, which is not used', () {
      const state = AppState(
          settings: settings, apiKey: 'rk_test_0', stripeConnection: live);
      expect(state.isTestMode, isFalse);
      expect(state.usableKey, isNull);
      expect(state.canChangeStripe, isFalse);
    });
  });
}
