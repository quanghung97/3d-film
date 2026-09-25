import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/core/theme/app_theme.dart';
import 'package:lifelight/domain/synastry/entities/synastry_turn.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/synastry/keys/synastry_key.dart';
import 'package:lifelight/presentation/synastry/widgets/synastry_reading_tight_conjunctions_card.dart';

/// F-07a tight-conjunctions section (Figma `471:9967`): one row per
/// [SynastryTightConjunction], rendered on [AppDialogBg].
void main() {
  testWidgets('renders the heading and the fixture\'s real conjunction '
      'pair/sign/orb, not a hardcoded sample', (tester) async {
    await _pump(tester, [_venusSaturn]);

    expect(
      find.byKey(SynastryKey.readingTightConjunctionsHeading),
      findsOneWidget,
    );
    expect(
      tester
          .widget<Text>(
            find.byKey(SynastryKey.readingTightConjunctionPair('Venus-Saturn')),
          )
          .data,
      'Venus–Saturn',
    );
    expect(
      tester
          .widget<Text>(
            find.byKey(
              SynastryKey.readingTightConjunctionDetail('Venus-Saturn'),
            ),
          )
          .data,
      'Capricorn (2.6°)',
      reason: 'the orb degree must render as a one-decimal degree label',
    );
  });

  testWidgets('renders one row per conjunction in the list', (tester) async {
    await _pump(tester, [_venusSaturn, _marsMoon]);

    expect(
      find.byKey(SynastryKey.readingTightConjunctionPair('Venus-Saturn')),
      findsOneWidget,
    );
    expect(
      find.byKey(SynastryKey.readingTightConjunctionPair('Mars-Moon')),
      findsOneWidget,
    );
  });

  testWidgets('the heading, pair and detail text stay dark on the light '
      'DialogBg surface', (tester) async {
    await _pump(tester, [_venusSaturn]);

    final heading = tester.widget<Text>(
      find.byKey(SynastryKey.readingTightConjunctionsHeading),
    );
    final pair = tester.widget<Text>(
      find.byKey(SynastryKey.readingTightConjunctionPair('Venus-Saturn')),
    );
    final detail = tester.widget<Text>(
      find.byKey(SynastryKey.readingTightConjunctionDetail('Venus-Saturn')),
    );

    // AppDialogBg, like AppBtnBg, is a light card surface, so its text must
    // stay dark rather than the light text used directly on the tab ground.
    for (final text in [heading, pair, detail]) {
      expect(
        text.style!.color!.computeLuminance(),
        lessThan(0.3),
        reason: 'DialogBg is a light surface, so its text has to be dark',
      );
    }
  });

  testWidgets('a long sign name in a long list does not overflow', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final longList = [
      const SynastryTightConjunction(
        planetA: 'North Node',
        planetB: 'South Node',
        sign:
            'Sagittarius-Capricorn cusp, a very long descriptive sign '
            'label meant to stress the row\'s width',
        orbDegrees: 0.3,
      ),
      _venusSaturn,
      _marsMoon,
    ];
    await _pump(tester, longList);

    expect(tester.takeException(), isNull);
  });
}

const _venusSaturn = SynastryTightConjunction(
  planetA: 'Venus',
  planetB: 'Saturn',
  sign: 'Capricorn',
  orbDegrees: 2.56,
);

const _marsMoon = SynastryTightConjunction(
  planetA: 'Mars',
  planetB: 'Moon',
  sign: 'Aries',
  orbDegrees: 1.1,
);

Future<void> _pump(
  WidgetTester tester,
  List<SynastryTightConjunction> conjunctions,
) async {
  tester.view.physicalSize = const Size(1170, 2532);
  tester.view.devicePixelRatio = 3;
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
          body: SynastryReadingTightConjunctionsCard(
            conjunctions: conjunctions,
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}
