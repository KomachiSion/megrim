import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/testing.dart';
import 'package:megrim/app_features.dart';
import 'package:megrim/database/database.dart';
import 'package:megrim/enrichment/enrichment_service.dart';
import 'package:megrim/enrichment/open_meteo_client.dart';
import 'package:megrim/l10n/l10n.dart';
import 'package:megrim/l10n/shipped_locales.dart';
import 'package:megrim/repositories/megrim_repository.dart';
import 'package:megrim/screens/settings_screen.dart';

void main() {
  test(
    'ignores old weather consent without losing legacy stored data',
    () async {
      final db = MegrimDatabase.forTesting(NativeDatabase.memory());
      addTearDown(db.close);
      final repo = MegrimRepository(db: db);
      await repo.setWeatherEnrichmentEnabled(true);
      final date = DateTime.utc(2026, 1, 1);
      await db
          .into(db.migraineEvents)
          .insert(
            MigraineEventsCompanion.insert(
              id: 'local-event',
              startedAt: date,
              createdAt: date,
              updatedAt: date,
              geoLat: const Value(31.2),
              geoLon: const Value(121.5),
            ),
          );
      await db
          .into(db.derivedFactors)
          .insert(
            const DerivedFactorsCompanion(
              eventId: Value('local-event'),
              pressureHpa: Value(1020),
              pressureDelta24h: Value(10),
            ),
          );
      var requests = 0;
      final weather = OpenMeteoClient(
        httpClient: MockClient((_) async {
          requests++;
          throw StateError('unexpected weather HTTP');
        }),
        maxRetries: 1,
      );
      expect(await repo.weatherEnrichmentEnabled, isFalse);
      expect(
        await EnrichmentService(
          db: db,
          weatherClient: weather,
        ).enrichEvent('local-event'),
        isFalse,
      );
      expect(requests, 0);
      final row = await db.select(db.derivedFactors).getSingle();
      expect(row.pressureHpa, 1020);
      expect(row.season, isNotNull);
      expect(row.enrichedAt, isNotNull);
      expect(
        (await repo.dashboard()).pressureDelta.every(
          (bucket) => bucket.count == 0,
        ),
        isTrue,
      );
    },
    skip: kWeatherAvailable,
  );

  testWidgets(
    'renders Simplified Chinese and omits the weather switch',
    (tester) async {
      final db = MegrimDatabase.forTesting(NativeDatabase.memory());
      addTearDown(db.close);
      final l = lookupAppLocalizations(const Locale('zh'));
      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('zh', 'CN'),
          supportedLocales: kShippedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          home: SettingsScreen(repo: MegrimRepository(db: db)),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text(l.settingsHomeLocation), findsOneWidget);
      expect(find.text(l.settingsWeather), findsNothing);
    },
    skip: kWeatherAvailable,
  );
}
