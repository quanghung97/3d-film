import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:lifelight/common/widgets/keys/app_parchment_sheet_key.dart';
import 'package:lifelight/core/theme/app_theme.dart';
import 'package:lifelight/domain/astrology/entities/astrology_planet.dart';
import 'package:lifelight/domain/synastry/entities/synastry_turn.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/synastry/keys/synastry_key.dart';
import 'package:lifelight/presentation/synastry/widgets/synastry_dasha_timeline_card.dart';
import 'package:lifelight_markdown/lifelight_markdown.dart';

/// Covers the timeline-to-parchment journey on a device/emulator: a period
/// opens its detail state and a year opens every period in that year.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('opens period and year Mansions Path detail sheets', (
    tester,
  ) async {
    await tester.pumpWidget(
      ScreenUtilPlusInit(
        designSize: const Size(390, 844),
        builder: (_, _) => MaterialApp(
          theme: AppTheme.western,
          locale: const Locale('en'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const Scaffold(
            body: SynastryDashaTimelineCard(timeline: _timeline),
          ),
        ),
      ),
    );
    await tester.pump();

    await tester.tap(find.byKey(SynastryKey.readingDashaMarker('2027-01-01')));
    await tester.pumpAndSettle();

    expect(find.byKey(SynastryKey.readingDashaDetailSheet), findsOneWidget);
    expect(
      find.byKey(SynastryKey.readingDashaSheetPoint('2027-01-01')),
      findsOneWidget,
    );

    final meaning = find.byKey(
      SynastryKey.readingDashaSheetMeaningMarkdown('2027-01-01'),
    );
    expect(meaning, findsOneWidget);
    expect(
      tester.widget<LifelightMarkdown>(meaning).data,
      '**Understand each other** before responding.',
    );

    await tester.tap(find.byKey(AppParchmentSheetKey.closeButton));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(SynastryKey.readingDashaAxisTick(2026)));
    await tester.pumpAndSettle();

    expect(
      find.byKey(SynastryKey.readingDashaSheetPoint('2026-01-01')),
      findsOneWidget,
    );
    expect(
      find.byKey(SynastryKey.readingDashaSheetPoint('2026-06-01')),
      findsOneWidget,
    );
    expect(
      find.byKey(SynastryKey.readingDashaSheetPoint('2027-01-01')),
      findsNothing,
    );
    final plainMeaning = tester.widget<Text>(
      find.byKey(SynastryKey.readingDashaSheetMeaning('2026-01-01')),
    );
    expect(plainMeaning.data, 'Make time to listen to each other.');
    expect(
      find.byKey(SynastryKey.readingDashaSheetMeaning('2026-06-01')),
      findsNothing,
    );
    expect(
      find.byKey(SynastryKey.readingDashaSheetMeaningMarkdown('2026-06-01')),
      findsNothing,
    );
  });

  testWidgets('Vietnamese journey localizes rulers in marker and year sheets', (
    tester,
  ) async {
    const locale = Locale('vi');
    final l10n = await AppLocalizations.delegate.load(locale);
    await tester.pumpWidget(
      ScreenUtilPlusInit(
        designSize: const Size(390, 844),
        builder: (_, _) => MaterialApp(
          theme: AppTheme.western,
          locale: locale,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const Scaffold(
            body: SynastryDashaTimelineCard(timeline: _timeline),
          ),
        ),
      ),
    );
    await tester.pump();
    for (final target in [
      SynastryKey.readingDashaMarker('2027-01-01'),
      SynastryKey.readingDashaAxisTick(2027),
    ]) {
      await tester.tap(find.byKey(target));
      await tester.pumpAndSettle();
      expect(
        tester
            .widget<Text>(find.byKey(SynastryKey.readingDashaSheetTitle))
            .data,
        l10n.synastryDashaJourneyThisYear,
      );
      final rulers = tester.widget<Text>(
        find.byKey(SynastryKey.readingDashaSheetLords('2027-01-01')),
      );
      expect(
        rulers.textSpan!.toPlainText(),
        contains(l10n.astrologyPlanetJupiter),
      );
      expect(
        rulers.textSpan!.toPlainText(),
        contains(l10n.astrologyPlanetMoon),
      );
      expect(rulers.textSpan!.toPlainText(), isNot(contains('Jupiter')));
      await tester.tap(find.byKey(AppParchmentSheetKey.closeButton));
      await tester.pumpAndSettle();
    }
  });
}

const _timeline = SynastryDashaTimeline(
  windowPreset: SynastryWindowPreset.threeYears,
  granularity: SynastryDashaGranularity.year,
  anchorDate: '2027-01-01',
  from: '2026-01-01',
  to: '2028-01-01',
  points: [
    SynastryDashaPoint(
      startDate: '2026-01-01',
      endDate: '2026-03-31',
      representativeDate: '2026-01-01',
      mahaLordA: AstrologyPlanet.jupiter,
      antarLordA: AstrologyPlanet.venus,
      pratyantarLordA: AstrologyPlanet.mercury,
      mahaLordB: AstrologyPlanet.saturn,
      antarLordB: AstrologyPlanet.mars,
      pratyantarLordB: AstrologyPlanet.moon,
      tag: SynastryDashaTag.supportive,
      score: 5,
      meaning: 'Make time to listen to each other.',
      signals: SynastryDashaSignals(
        relationship: 'friend',
        strength: 'moderate',
        varga: 'D9',
      ),
    ),
    SynastryDashaPoint(
      startDate: '2026-06-01',
      endDate: '2026-08-31',
      representativeDate: '2026-06-01',
      mahaLordA: AstrologyPlanet.jupiter,
      antarLordA: AstrologyPlanet.venus,
      pratyantarLordA: AstrologyPlanet.mercury,
      mahaLordB: AstrologyPlanet.saturn,
      antarLordB: AstrologyPlanet.mars,
      pratyantarLordB: AstrologyPlanet.moon,
      tag: SynastryDashaTag.neutral,
      score: 3,
      signals: SynastryDashaSignals(
        relationship: 'neutral',
        strength: 'moderate',
        varga: 'D9',
      ),
    ),
    SynastryDashaPoint(
      startDate: '2027-01-01',
      endDate: '2027-03-31',
      representativeDate: '2027-01-01',
      mahaLordA: AstrologyPlanet.jupiter,
      antarLordA: AstrologyPlanet.venus,
      pratyantarLordA: AstrologyPlanet.mercury,
      mahaLordB: AstrologyPlanet.saturn,
      antarLordB: AstrologyPlanet.mars,
      pratyantarLordB: AstrologyPlanet.moon,
      tag: SynastryDashaTag.caution,
      score: 1,
      meaning: '**Understand each other** before responding.',
      signals: SynastryDashaSignals(
        relationship: 'enemy',
        strength: 'moderate',
        varga: 'D9',
      ),
      events: [
        SynastryDashaEvent(
          kind: SynastryDashaEventKind.ingress,
          planet: 'Jupiter',
          occursAtUtc: '2027-01-02T00:00:00Z',
          detail: 'Communication may feel challenging',
        ),
      ],
    ),
  ],
);
