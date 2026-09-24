import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart';
import 'package:lifelight/core/theme/app_theme.dart';
import 'package:lifelight/domain/astrology/entities/astrology_mode.dart';
import 'package:lifelight/domain/synastry/entities/synastry_turn.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/synastry/keys/synastry_key.dart';
import 'package:lifelight/presentation/synastry/widgets/synastry_reading_header.dart';

/// F-07 header (Figma `454:8502` + `435:8310`): the Ashta Koota score badge
/// over the pair identity row, rendered directly on the tab's dark ground.
void main() {
  testWidgets('renders the fixture\'s real score, not the Figma 15/36 '
      'sample', (tester) async {
    await _pump(tester, _result);

    expect(
      tester.widget<Text>(find.byKey(SynastryKey.readingScore)).data,
      '15/34',
      reason: 'must render this fixture\'s real ashtaKoota total/maxTotal',
    );
  });

  testWidgets('the own chart column has no name source and renders its '
      'real birth date', (tester) async {
    await _pump(tester, _result);

    expect(
      tester.widget<Text>(find.byKey(SynastryKey.readingOwnName)).data,
      '',
    );
    expect(
      tester
          .widget<Text>(find.byKey(SynastryKey.readingOwnBirthDate))
          .data,
      DateFormat.yMMMMd('en').format(DateTime.parse('1992-04-18')),
      reason: 'must render partnerA\'s real resolved birth date',
    );
  });

  testWidgets('a resolved partner name renders in place of the fallback '
      'label', (tester) async {
    await _pump(tester, _result, partnerName: 'Hoang');

    expect(
      tester.widget<Text>(find.byKey(SynastryKey.readingPartnerName)).data,
      'Hoang',
    );
    expect(
      tester
          .widget<Text>(find.byKey(SynastryKey.readingPartnerBirthDate))
          .data,
      DateFormat.yMMMMd('en').format(DateTime.parse('1990-01-02')),
      reason: 'must render partnerB\'s real resolved birth date',
    );
  });

  testWidgets('a null partner name falls back to the generic label', (
    tester,
  ) async {
    await _pump(tester, _result);

    expect(
      tester.widget<Text>(find.byKey(SynastryKey.readingPartnerName)).data,
      'Their chart',
    );
  });

  testWidgets('the score and pair identity stay light on the dark tab '
      'ground', (tester) async {
    await _pump(tester, _result, partnerName: 'Hoang');

    final score = tester.widget<Text>(
      find.byKey(SynastryKey.readingScore),
    );
    final ownName = tester.widget<Text>(
      find.byKey(SynastryKey.readingOwnName),
    );
    final partnerName = tester.widget<Text>(
      find.byKey(SynastryKey.readingPartnerName),
    );
    final ownBirthDate = tester.widget<Text>(
      find.byKey(SynastryKey.readingOwnBirthDate),
    );
    final partnerBirthDate = tester.widget<Text>(
      find.byKey(SynastryKey.readingPartnerBirthDate),
    );

    for (final text in [score, ownName, partnerName, ownBirthDate, partnerBirthDate]) {
      expect(
        text.style!.color!.computeLuminance(),
        greaterThan(0.5),
        reason: 'this header sits directly on the dark tab ground',
      );
    }
  });

  testWidgets('a long partner name does not overflow the identity row', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await _pump(
      tester,
      _result,
      partnerName: 'A very long partner name meant to stress the identity '
          'row width available under the score badge',
    );

    expect(tester.takeException(), isNull);
  });
}

const _result = SynastryCompatibilityResult(
  mode: AstrologyMode.vedic,
  partnerA: SynastryPartnerInfo(
    birthInfo: SynastryBirthInfo(
      date: '1992-04-18',
      time: '07:30:00',
      place: 'Hanoi',
      latitude: 21.0285,
      longitude: 105.8542,
      timezone: 'Asia/Ho_Chi_Minh',
    ),
    ascSign: 'Leo',
  ),
  partnerB: SynastryPartnerInfo(
    birthInfo: SynastryBirthInfo(
      date: '1990-01-02',
      time: '08:00:00',
      place: 'Hanoi',
      latitude: 21.0285,
      longitude: 105.8542,
      timezone: 'Asia/Ho_Chi_Minh',
    ),
    ascSign: 'Scorpio',
  ),
  ashtaKoota: SynastryAshtaKoota(
    scores: [
      SynastryKootaScore(
        factor: 'Varna',
        score: 1,
        maxScore: 1,
        detail: 'Same varna',
      ),
    ],
    total: 15,
    maxTotal: 34,
  ),
  synastry: SynastryFacts(
    lagnaComparison: SynastryLagnaComparison(
      signA: 'Leo',
      signB: 'Scorpio',
      sameSign: false,
      lordRelationship: SynastryLordRelationship.friend,
    ),
    houseOverlay: [],
    crossAspects: [],
    tightConjunctions: [],
  ),
);

Future<void> _pump(
  WidgetTester tester,
  SynastryCompatibilityResult result, {
  String? partnerName,
}) async {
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
          body: SynastryReadingHeader(
            result: result,
            partnerName: partnerName,
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}
