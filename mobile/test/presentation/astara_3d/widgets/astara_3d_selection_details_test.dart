import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:astara/core/theme/app_theme.dart';
import 'package:astara/domain/astrology/entities/astrology_mode.dart';
import 'package:astara/domain/astrology/entities/astrology_planet.dart';
import 'package:astara/domain/astrology/entities/chart_life_period.dart';
import 'package:astara/domain/astrology/entities/planet_transit_result.dart';
import 'package:astara/domain/astrology/entities/partner_chart_options.dart';
import 'package:astara/domain/astrology/entities/zodiac_sign.dart';
import 'package:astara/l10n/app_localizations.dart';
import 'package:astara/presentation/astara_3d/keys/astara_3d_key.dart';
import 'package:astara/presentation/astara_3d/model/astara_3d_chart.dart';
import 'package:astara/presentation/astara_3d/widgets/astara_3d_selection_details.dart';

void main() {
  testWidgets('shows active dasha and the selected planet conjunctions', (
    tester,
  ) async {
    final chart = Astara3dChart(
      mode: AstrologyMode.vedic,
      birthTimeVerified: true,
      bodies: const [
        Astara3dBody(
          planet: AstrologyPlanet.sun,
          sign: ZodiacSign.pisces,
          degree: '29°',
        ),
      ],
      lifePeriods: [
        ChartLifePeriod(
          planet: AstrologyPlanet.sun,
          start: DateTime.utc(2026),
          end: DateTime.utc(2027),
        ),
      ],
    );
    final transits = PlanetTransitResult(
      status: PlanetTransitResultStatus.approximate,
      evaluatedAtUtc: DateTime.utc(2026, 6),
      positions: const [
        PlanetTransitPosition(
          planet: AstrologyPlanet.moon,
          longitudeDegrees: 1,
        ),
      ],
    );
    await _pumpSelectionDetails(
      tester,
      chart: chart,
      targetId: 'planet-sun',
      transitResult: transits,
    );
    expect(_factText(tester, 'dasha'), contains('Mahadasha'));
    expect(_factText(tester, 'conjunctions'), contains('Moon'));
    expect(_factText(tester, 'conjunctions'), contains('2.00°'));

    await _pumpSelectionDetails(
      tester,
      chart: chart,
      targetId: 'transit-moon',
      transitResult: transits,
    );
    expect(find.byKey(Astara3dKey.selectionFact('dasha')), findsNothing);
    expect(_factText(tester, 'conjunctions'), contains('Sun'));
  });

  testWidgets('shows only reported planet facts with mode-aware labels', (
    tester,
  ) async {
    const chart = Astara3dChart(
      mode: AstrologyMode.vedic,
      birthTimeVerified: true,
      bodies: [
        Astara3dBody(
          planet: AstrologyPlanet.sun,
          sign: ZodiacSign.aries,
          degree: '12° 34′',
          houseNumber: 1,
          motion: PartnerChartPlanetMotion.retrograde,
          lunarMansion: 'Ashwini',
          lunarMansionQuarter: 2,
        ),
        Astara3dBody(
          planet: AstrologyPlanet.moon,
          lunarMansion: 'Unmapped Source Mansion',
        ),
      ],
    );

    await _pumpSelectionDetails(tester, chart: chart, targetId: 'planet-sun');

    expect(find.byKey(Astara3dKey.selectionDetails), findsOneWidget);
    expect(
      tester.widget<Text>(find.byKey(Astara3dKey.selectionTitle)).data,
      'Sun',
    );
    expect(_factText(tester, 'sign'), contains('Zodiac sign Mesha'));
    expect(_factText(tester, 'degree'), contains('Degree 12° 34′'));
    expect(_factText(tester, 'house'), contains('House 1'));
    expect(_factText(tester, 'motion'), contains('Status Retrograde'));
    expect(
      _factText(tester, 'mansion'),
      contains('Nakshatra Ashwini (Healing & Renewal)'),
    );
    expect(_factText(tester, 'quarter'), contains('Pada 2'));

    await _pumpSelectionDetails(tester, chart: chart, targetId: 'planet-moon');
    expect(
      _factText(tester, 'mansion'),
      contains('Nakshatra Unmapped Source Mansion'),
    );
  });

  testWidgets('omits unverified and absent planet facts', (tester) async {
    const chart = Astara3dChart(
      mode: AstrologyMode.western,
      birthTimeVerified: false,
      bodies: [Astara3dBody(planet: AstrologyPlanet.moon, houseNumber: 4)],
    );

    await _pumpSelectionDetails(tester, chart: chart, targetId: 'planet-moon');

    expect(find.byKey(Astara3dKey.selectionDetails), findsOneWidget);
    expect(find.byKey(Astara3dKey.selectionFact('house')), findsNothing);
    expect(find.byKey(Astara3dKey.selectionFact('sign')), findsNothing);
    expect(find.byKey(Astara3dKey.selectionFact('degree')), findsNothing);
    expect(find.byKey(Astara3dKey.selectionFact('motion')), findsNothing);
    expect(find.byKey(Astara3dKey.selectionFact('mansion')), findsNothing);
    expect(find.byKey(Astara3dKey.selectionFact('quarter')), findsNothing);
  });

  testWidgets('shows reported occupants for a house and sign selection', (
    tester,
  ) async {
    const chart = Astara3dChart(
      mode: AstrologyMode.western,
      birthTimeVerified: true,
      bodies: [
        Astara3dBody(planet: AstrologyPlanet.sun, sign: ZodiacSign.aries),
        Astara3dBody(planet: AstrologyPlanet.moon, sign: ZodiacSign.aries),
      ],
      houses: [
        Astara3dHouse(
          number: 1,
          sign: ZodiacSign.aries,
          planets: [AstrologyPlanet.sun, AstrologyPlanet.moon],
        ),
        Astara3dHouse(number: 2, sign: ZodiacSign.taurus),
      ],
    );

    await _pumpSelectionDetails(tester, chart: chart, targetId: 'house-1');

    expect(
      tester.widget<Text>(find.byKey(Astara3dKey.selectionTitle)).data,
      'House 1',
    );
    expect(
      _factText(tester, 'planets'),
      contains('Planets in this house Sun, Moon'),
    );

    await _pumpSelectionDetails(tester, chart: chart, targetId: 'sign-aries');

    expect(
      tester.widget<Text>(find.byKey(Astara3dKey.selectionTitle)).data,
      'Aries',
    );
    expect(
      _factText(tester, 'planets'),
      contains('Planets in this house Sun, Moon'),
    );
    expect(_factText(tester, 'houses'), contains('House 1'));

    await _pumpSelectionDetails(tester, chart: chart, targetId: 'house-2');

    expect(
      tester.widget<Text>(find.byKey(Astara3dKey.selectionTitle)).data,
      'House 2',
    );
    expect(find.byKey(Astara3dKey.selectionFact('planets')), findsNothing);
  });

  testWidgets('requires verified chart time for ascendant and aspect details', (
    tester,
  ) async {
    const chart = Astara3dChart(
      mode: AstrologyMode.western,
      birthTimeVerified: false,
      ascendantSign: ZodiacSign.aries,
      aspects: [
        Astara3dAspect(sourcePlanet: AstrologyPlanet.sun, targetHouseNumber: 7),
      ],
    );

    await _pumpSelectionDetails(tester, chart: chart, targetId: 'ascendant');
    expect(find.byKey(Astara3dKey.selectionDetails), findsNothing);

    await _pumpSelectionDetails(
      tester,
      chart: chart,
      targetId: 'aspect-sun-house-7',
    );
    expect(find.byKey(Astara3dKey.selectionDetails), findsNothing);
  });

  testWidgets('keeps source facts without repeating the selected caption', (
    tester,
  ) async {
    const chart = Astara3dChart(
      mode: AstrologyMode.western,
      birthTimeVerified: true,
      bodies: [
        Astara3dBody(planet: AstrologyPlanet.sun, sign: ZodiacSign.aries),
      ],
    );

    await _pumpSelectionDetails(
      tester,
      chart: chart,
      targetId: 'planet-sun',
      showTitle: false,
    );

    expect(find.byKey(Astara3dKey.selectionDetails), findsOneWidget);
    expect(find.byKey(Astara3dKey.selectionTitle), findsNothing);
    expect(find.byKey(Astara3dKey.selectionFact('sign')), findsOneWidget);
  });

  testWidgets('hides title-only selection when composing below a caption', (
    tester,
  ) async {
    const chart = Astara3dChart(
      mode: AstrologyMode.western,
      birthTimeVerified: false,
    );

    await _pumpSelectionDetails(
      tester,
      chart: chart,
      targetId: 'sign-pisces',
      showTitle: false,
    );

    expect(find.byKey(Astara3dKey.selectionDetails), findsNothing);
  });
}

String _factText(WidgetTester tester, String fieldId) => tester
    .widget<Text>(find.byKey(Astara3dKey.selectionFact(fieldId)))
    .textSpan!
    .toPlainText();

Future<void> _pumpSelectionDetails(
  WidgetTester tester, {
  required Astara3dChart chart,
  required String? targetId,
  PlanetTransitResult? transitResult,
  bool showTitle = true,
}) async {
  tester.view
    ..physicalSize = const Size(390, 844)
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);

  await tester.pumpWidget(
    ScreenUtilPlusInit(
      designSize: const Size(390, 844),
      builder: (_, _) => MaterialApp(
        theme: AppTheme.western,
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: Astara3dSelectionDetails(
            chart: chart,
            targetId: targetId,
            transitResult: transitResult,
            showTitle: showTitle,
          ),
        ),
      ),
    ),
  );
  await tester.pump();
}
