import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:live_tips/domain/app_account.dart';
import 'package:live_tips/state/auth_providers.dart';
import 'package:live_tips/state/providers.dart';

import 'stripe_world.dart';

/// Every change from the server starts a read of the keychain. One that is
/// slow must not undo what happened to the key meanwhile.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final key = fakeKey('abcd');
  final newer = fakeKey('wxyz');
  const otherBand = 'acc_other';

  /// Starts such a read and holds it back until the returned completer.
  Future<Completer<void>> slowRead(StripeWorld w, StripeDevice phone) async {
    final held = Completer<void>();
    var reads = 0;
    phone.secure.afterRead =
        () => reads++ == 0 ? held.future : Future<void>.value();
    await w.bandDoc().update({'name': 'Neon Foxes!'});
    await pumpEventQueue();
    expect(reads, greaterThan(0));
    return held;
  }

  Future<(StripeWorld, StripeDevice)> band({required bool connected}) async {
    final w = StripeWorld()
      ..stripe.allow(key)
      ..stripe.allow(newer);
    await w.addBand();
    await w.addBand(id: otherBand, name: 'Quiet Owls');
    final phone = await w.device();
    await phone.container
        .read(appStateProvider.notifier)
        .switchAccount(StripeWorld.band);
    if (connected) {
      await phone.stripe.connect(key, draft: StripeDevice.draft);
      await pumpEventQueue();
      expect(phone.app.apiKey, key);
    }
    return (w, phone);
  }

  Future<void> release(Completer<void> held) async {
    held.complete();
    await pumpEventQueue();
  }

  test('a key saved meanwhile stays', () async {
    final (w, phone) = await band(connected: false);
    final held = await slowRead(w, phone);
    await phone.stripe.connect(key, draft: StripeDevice.draft);
    await pumpEventQueue();
    await release(held);
    expect(phone.app.apiKey, key);
    expect(phone.app.canChangeStripe, isTrue);
  });

  test('a key removed by a disconnect does not come back', () async {
    final (w, phone) = await band(connected: true);
    final held = await slowRead(w, phone);
    await phone.stripe.disconnect(StripeWorld.band);
    await pumpEventQueue();
    await release(held);
    expect(await phone.key, isNull);
    expect(phone.app.apiKey, isNull);
    expect(phone.app.stripeKeyIdle, isFalse);
  });

  test('another band and back: the newer key stays', () async {
    final (w, phone) = await band(connected: true);
    final app = phone.container.read(appStateProvider.notifier);
    final held = await slowRead(w, phone);
    expect(await app.switchAccount(otherBand), isTrue);
    await phone.secure.writeDeviceKey(StripeWorld.band, newer);
    expect(await app.switchAccount(StripeWorld.band), isTrue);
    await pumpEventQueue();
    expect(phone.app.apiKey, newer);
    await release(held);
    expect(phone.app.apiKey, newer);
  });

  test('another account and back: the newer key stays', () async {
    final (w, phone) = await band(connected: true);
    final accounts = phone.container.read(accountsDirectoryProvider.notifier);
    final held = await slowRead(w, phone);
    await accounts.setActive(kLocalAccountId);
    await pumpEventQueue();
    expect(phone.app.accountId, isNot(StripeWorld.band));
    await phone.secure.writeDeviceKey(StripeWorld.band, newer);
    await accounts.setActive(StripeWorld.uid);
    await pumpEventQueue();
    expect(phone.app.accountId, StripeWorld.band);
    expect(phone.app.apiKey, newer);
    await release(held);
    expect(phone.app.apiKey, newer);
  });
}
