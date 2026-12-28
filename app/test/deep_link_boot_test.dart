import 'package:firebase_auth_mocks/firebase_auth_mocks.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:live_tips/core/deep_links.dart';
import 'package:live_tips/domain/app_account.dart';
import 'package:live_tips/state/auth_providers.dart';
import 'package:live_tips/state/device_providers.dart';
import 'package:live_tips/state/providers.dart';

import 'helpers.dart';

/// The web bug: `DeepLinks` read `Uri.base` lazily, long after Flutter's URL
/// strategy had normalized the address bar and dropped the `#c=…` fragment the
/// add-device code rides in. Every scanned QR opened the app and did nothing.
///
/// main() now captures the launch URL before anything can touch it and hands
/// it in — this is the seam that makes that testable.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('a boot URL with the code in the fragment yields the code', () async {
    const url = 'https://tip.live.tips/link#c=abcdefghijklmnopqrstuv';
    final codes =
        await DeepLinks(bootUrl: url).codes().take(1).toList();

    expect(codes, ['abcdefghijklmnopqrstuv']);
  });

  test('no boot URL yields nothing at all', () async {
    expect(await DeepLinks().codes().isEmpty, isTrue);
  });

  test('a boot URL that is not one of ours yields nothing', () async {
    final codes = await DeepLinks(
      bootUrl: 'https://example.com/link#c=abcdefghijklmnopqrstuv',
    ).codes().toList();

    expect(codes, isEmpty);
  });

  test('the link of the start is not used again when another account opens',
      () async {
    final auths = {kLocalAccountId: MockFirebaseAuth(), 'uid_a': MockFirebaseAuth()};
    final container = ProviderContainer(overrides: [
      localStoreProvider.overrideWithValue(await seededStore()),
      firebaseAuthProvider.overrideWith((ref) => auths[ref.watch(
          accountsDirectoryProvider.select((d) => d.activeAccountId))]),
      bootLinkUrlProvider.overrideWithValue(
          'https://tip.live.tips/link#c=abcdefghijklmnopqrstuv'),
    ]);
    addTearDown(container.dispose);
    final codes = <String>[];
    container.listen(deepLinkCodesProvider, (_, next) {
      if (next.value != null && !next.isLoading) codes.add(next.value!);
    });
    await pumpEventQueue();
    final directory = container.read(accountsDirectoryProvider.notifier);
    await directory.upsert(const AppAccount(
        id: 'uid_a', name: 'Ana', kind: AccountKind.google));
    await directory.setActive('uid_a');
    await pumpEventQueue();
    expect(codes, ['abcdefghijklmnopqrstuv']);
  });
}
