import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:live_tips/data/firebase/device_registry.dart';
import 'package:live_tips/features/stripe/stripe_key_guard.dart';
import 'package:live_tips/state/device_providers.dart';
import 'package:live_tips/state/providers.dart';
import 'package:live_tips/state/stripe_key_controller.dart';

import 'helpers.dart';

class _Keys extends StripeKeyController {
  int published = 0;

  @override
  Future<bool> check() async => true;

  @override
  Future<void> forgetDeletedBands() async {}

  @override
  Future<void> publishKeys({String? transfer}) async => published++;
}

DeviceInfo _device(String id, {bool isCurrent = false}) => DeviceInfo(
    id: id, name: id, platform: 'ios', isCurrent: isCurrent, lastSeenAtMs: 1);

void main() {
  // The server refuses the note about the keys while this device has no entry.
  testWidgets('the entry says which keys this device has as soon as there is '
      'one, also next to another phone', (tester) async {
    final devices = StreamController<List<DeviceInfo>>();
    addTearDown(devices.close);
    final keys = _Keys();
    final store = await seededStore();
    await tester.pumpWidget(ProviderScope(
      overrides: [
        localStoreProvider.overrideWithValue(store),
        secureStoreProvider.overrideWithValue(FakeSecureStore()),
        initialApiKeyProvider.overrideWithValue(null),
        stripeKeyProvider.overrideWith(() => keys),
        devicesProvider.overrideWith((ref) => devices.stream),
      ],
      child: const StripeKeyGuard(child: SizedBox()),
    ));
    devices.add([_device('other phone')]);
    await tester.pumpAndSettle();
    expect(keys.published, 0);
    devices.add([_device('this phone', isCurrent: true), _device('other phone')]);
    await tester.pumpAndSettle();
    expect(keys.published, 1);
  });
}
