import 'package:flutter_test/flutter_test.dart';
import 'package:live_tips/domain/app_settings.dart';
import 'package:live_tips/domain/band_settings.dart';
import 'package:live_tips/domain/poster.dart';
import 'package:live_tips/domain/song_request_settings.dart';

void main() {
  group('AppSettings', () {
    test('defaults', () {
      const settings = AppSettings();
      expect(settings.pollIntervalSec, 4);
      expect(settings.themeMode, AppThemeMode.system);
    });

    test('remaining fields survive a json round trip', () {
      final settings = const AppSettings().copyWith(
        pollIntervalSec: 6,
        themeMode: AppThemeMode.dark,
      );
      final restored = AppSettings.fromJson(settings.toJson());
      expect(restored.pollIntervalSec, 6);
      expect(restored.themeMode, AppThemeMode.dark);
    });

    test('legacy blob with band-scoped keys decodes, extras ignored', () {
      // Pre-refactor settings_v1 blobs carried qrMode/lastGoalMinor/poster.
      // Those now live in BandSettings; decoding must not choke on them.
      final restored = AppSettings.fromJson({
        'pollIntervalSec': 6,
        'qrMode': 'stripe',
        'lastGoalMinor': 5000,
        'poster': {'theme': 'ticket-stub'},
        'themeMode': 'dark',
      });
      expect(restored.pollIntervalSec, 6);
      expect(restored.themeMode, AppThemeMode.dark);
      // Re-serializing drops the legacy keys — they are ignored, not kept.
      final reserialized = restored.toJson();
      expect(reserialized, isNot(contains('qrMode')));
      expect(reserialized, isNot(contains('lastGoalMinor')));
      expect(reserialized, isNot(contains('poster')));
    });

    test('unknown qrMode wire value falls back', () {
      expect(QrMode.fromWire('holograms'), QrMode.connected);
      expect(QrMode.fromWire(null, fallback: QrMode.stripe), QrMode.stripe);
      for (final mode in QrMode.values) {
        expect(QrMode.fromWire(mode.wire), mode);
      }
    });
  });

  group('BandSettings', () {
    test('qrMode defaults to connected', () {
      expect(const BandSettings().qrMode, QrMode.connected);
    });

    test('a goal nobody chose stays apart from a chosen one of 10000', () {
      for (final goal in [null, 10000]) {
        final band = BandSettings(lastGoalMinor: goal);
        expect(band.toJson(), containsPair('lastGoalMinor', goal));
        expect(BandSettings.fromJson(band.toJson()).lastGoalMinor, goal);
      }
      expect(BandSettings.fromJson({'qrMode': 'stripe'}).lastGoalMinor, isNull);
      expect(const BandSettings().poster, const PosterSettings());
    });

    test('fields survive a json round trip', () {
      final band = const BandSettings().copyWith(
        qrMode: QrMode.stripe,
        lastGoalMinor: 5000,
        poster: const PosterSettings(theme: PosterTheme.goldOnBlack),
      );
      final restored = BandSettings.fromJson(band.toJson());
      expect(restored.qrMode, QrMode.stripe);
      expect(restored.lastGoalMinor, 5000);
      expect(restored.poster.theme, PosterTheme.goldOnBlack);
    });

    test('a goal keeps its currency, until an older app saves another number',
        () {
      final band = const BandSettings()
          .copyWith(lastGoalMinor: 4000000, lastGoalCurrency: 'HUF');
      final json = band.toJson();
      expect(BandSettings.fromJson(json).lastGoalCurrency, 'huf');
      expect(band.copyWith(qrMode: QrMode.stripe).lastGoalCurrency, 'huf');
      expect(band.copyWith(lastGoalMinor: 5000).lastGoalCurrency, isNull);

      final older = BandSettings.fromJson({...json, 'lastGoalMinor': 5000});
      expect((older.lastGoalMinor, older.lastGoalCurrency), (5000, null));
      // The number comes back, now in euros. The currency goes with it.
      final now =
          older.copyWith(lastGoalMinor: 4000000, lastGoalCurrency: 'eur');
      expect(BandSettings.fromJson(now.toJson()).lastGoalCurrency, 'eur');
      // Also when only the currency is new.
      expect(now.changesFrom(band), {
        'lastGoalMinor': 4000000,
        'lastGoalIn': {'amount': 4000000, 'currency': 'eur'},
      });
      for (final broken in ['huf', 3, {}, {'amount': 4000000}]) {
        expect(
            BandSettings.fromJson({...json, 'lastGoalIn': broken})
                .lastGoalCurrency,
            isNull);
      }
    });

    test('json without qrMode falls back to connected', () {
      final restored = BandSettings.fromJson({'lastGoalMinor': 5000});
      expect(restored.qrMode, QrMode.connected);
      expect(restored.lastGoalMinor, 5000);
    });

    test('songRequests defaults to disabled/empty and survives a round trip',
        () {
      expect(const BandSettings().songRequests, const SongRequestSettings());

      final band = const BandSettings().copyWith(
        songRequests: const SongRequestSettings(
          enabled: true,
          defaultPriceMinor: 700,
          methods: ['stripe', 'revolut'],
          songs: [SongEntry(id: 'sng_a1', title: 'Wonderwall')],
        ),
      );
      final restored = BandSettings.fromJson(band.toJson());
      expect(restored.songRequests, band.songRequests);
      expect(restored.songRequests.songs.single.title, 'Wonderwall');
    });

    test('old stored blobs (no songRequests key) load with the default', () {
      final restored = BandSettings.fromJson({
        'qrMode': 'stripe',
        'lastGoalMinor': 3000,
        'poster': {'theme': 'ticket-stub'},
      });
      expect(restored.songRequests, const SongRequestSettings());
      expect(restored.qrMode, QrMode.stripe);
      // And garbage under the key is the default too, not a crash.
      expect(
        BandSettings.fromJson({'songRequests': 'on'}).songRequests,
        const SongRequestSettings(),
      );
    });
  });
}
