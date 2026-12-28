import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:live_tips/core/theme.dart';
import 'package:live_tips/data/local_store.dart';
import 'package:live_tips/data/repository/account_data_repository.dart';
import 'package:live_tips/domain/band_account.dart';
import 'package:live_tips/features/onboarding/method_select_screen.dart';
import 'package:live_tips/features/onboarding/onboarding_details_screen.dart';
import 'package:live_tips/state/providers.dart';
import 'package:live_tips/widgets/lt_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'helpers.dart';

/// Keeps every profile write waiting until [answer], as a slow connection does.
class _SlowRepository extends LocalStoreRepository {
  _SlowRepository(LocalStore local) : super(local, FakeSecureStore.new);

  Completer<void> _reply = Completer<void>();

  void answer() => _reply.complete();

  void refuse() {
    final refused = _reply;
    _reply = Completer<void>();
    refused.completeError(StateError('refused'));
  }

  @override
  Future<void> upsertBandEntry(BandAccount band) async {
    await _reply.future;
    await super.upsertBandEntry(band);
  }
}

void main() {
  late _SlowRepository repo;

  Future<void> open(WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    final local = LocalStore(await SharedPreferences.getInstance());
    repo = _SlowRepository(local);
    await tester.binding.setSurfaceSize(const Size(700, 1600));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(ProviderScope(
      overrides: [
        localStoreProvider.overrideWithValue(local),
        secureStoreProvider.overrideWithValue(FakeSecureStore()),
        initialApiKeyProvider.overrideWithValue(null),
        accountDataRepositoryProvider.overrideWithValue(repo),
      ],
      child: MaterialApp(
        localizationsDelegates: kTestL10nDelegates,
        theme: buildLightTheme(),
        home: const OnboardingDetailsScreen(createsProfile: true),
      ),
    ));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, 'The Foxes');
  }

  final button = find.byType(LtPrimaryButton);
  final spinner = find.descendant(
      of: button, matching: find.byType(CircularProgressIndicator));

  testWidgets('several taps on "Continue" create one profile', (tester) async {
    await open(tester);

    // Two before the next frame, two after it.
    await tester.tap(button);
    await tester.tap(button);
    await tester.pump();
    await tester.tap(button);
    await tester.tap(button);
    await tester.pump();

    repo.answer();
    await tester.pumpAndSettle();
    expect(repo.listBands().map((band) => band.name), ['The Foxes']);
    expect(find.byType(MethodSelectScreen), findsOneWidget);
  });

  testWidgets('"Continue" shows that the app is working', (tester) async {
    await open(tester);
    expect(spinner, findsNothing);

    await tester.tap(button);
    await tester.pump();
    expect(spinner, findsOneWidget);

    repo.answer();
    await tester.pumpAndSettle();
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(spinner, findsNothing);
  });

  testWidgets('after a failure "Continue" can be tapped again',
      (tester) async {
    await open(tester);

    await tester.tap(button);
    await tester.pump();
    repo.refuse();
    await tester.pumpAndSettle();
    expect(spinner, findsNothing);
    expect(find.textContaining('try again'), findsOneWidget);

    await tester.tap(button);
    repo.answer();
    await tester.pumpAndSettle();
    expect(repo.listBands().map((band) => band.name), ['The Foxes']);
    expect(find.byType(MethodSelectScreen), findsOneWidget);
  });
}
