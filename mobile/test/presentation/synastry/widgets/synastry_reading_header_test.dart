import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/data/synastry/models/responses/synastry_result_response.dart';
import 'package:lifelight/core/bloc/auth/auth_bloc.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_theme.dart';
import 'package:lifelight/domain/astrology/entities/astrology_mode.dart';
import 'package:lifelight/domain/astrology/entities/zodiac_sign.dart';
import 'package:lifelight/domain/synastry/entities/enums/koota_factor_enum.dart';
import 'package:lifelight/domain/synastry/entities/synastry_turn.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/synastry/keys/synastry_key.dart';
import 'package:lifelight/presentation/synastry/widgets/synastry_reading_header.dart';
import 'package:lifelight/shared/extensions/datetime_extensions.dart';

import '../support/synastry_auth_bloc.dart';

/// F-07 header (Figma `454:8502` + `435:8310`): the Ashta Koota score badge
/// over the pair identity row, rendered directly on the tab's dark ground.
void main() {
  for (final (total, maxTotal, expected) in const [
    (19.5, 36, '19.5/36'),
    (15.0, 34.0, '15/34'),
  ]) {
    testWidgets('renders decoded score $expected without losing precision', (
      tester,
    ) async {
      final score = SynastryAshtaKootaResponse.fromJson({
        'scores': [],
        'total': total,
        'maxTotal': maxTotal,
      }).toEntity();
      final result = SynastryCompatibilityResult(
        mode: _result.mode,
        partnerA: _result.partnerA,
        partnerB: _result.partnerB,
        ashtaKoota: score,
        synastry: _result.synastry,
      );
      await _pump(tester, result);

      expect(
        tester
            .widget<Text>(find.byKey(SynastryKey.readingScore))
            .textSpan!
            .toPlainText(),
        expected,
      );
    });
  }

  testWidgets('renders the fixture\'s real score, not the Figma 15/36 '
      'sample', (tester) async {
    await _pump(tester, _result);

    expect(
      tester
          .widget<Text>(find.byKey(SynastryKey.readingScore))
          .textSpan!
          .toPlainText(),
      '15/34',
      reason: 'must render this fixture\'s real ashtaKoota total/maxTotal',
    );
  });

  testWidgets('the achieved score is emphasised in gold against the plain '
      'white remainder', (tester) async {
    await _pump(tester, _result);

    final colors = _colorsOf(tester);
    final spans =
        (tester.widget<Text>(find.byKey(SynastryKey.readingScore)).textSpan!
                as TextSpan)
            .children!
            .cast<TextSpan>();

    // Figma `454:8503` overrides the first run only: `15` gold semibold 20,
    // `/34` plain white 16.
    expect(spans.first.text, '15');
    expect(spans.first.style!.color, colors.text.yellow.primary);
    expect(spans.first.style!.fontWeight, FontWeight.w600);

    expect(spans.last.text, '/34');
    expect(spans.last.style!.color, colors.text.base.white);
    expect(
      spans.last.style!.fontSize,
      lessThan(spans.first.style!.fontSize!),
      reason: 'the remainder is a size down from the achieved score',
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
      tester.widget<Text>(find.byKey(SynastryKey.readingOwnBirthDate)).data,
      DateTime.parse('1992-04-18').toDDMMYYYY,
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
      tester.widget<Text>(find.byKey(SynastryKey.readingPartnerBirthDate)).data,
      DateTime.parse('1990-01-02').toDDMMYYYY,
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

    final ownName = tester.widget<Text>(find.byKey(SynastryKey.readingOwnName));
    final partnerName = tester.widget<Text>(
      find.byKey(SynastryKey.readingPartnerName),
    );
    final ownBirthDate = tester.widget<Text>(
      find.byKey(SynastryKey.readingOwnBirthDate),
    );
    final partnerBirthDate = tester.widget<Text>(
      find.byKey(SynastryKey.readingPartnerBirthDate),
    );

    for (final text in [ownName, partnerName, ownBirthDate, partnerBirthDate]) {
      expect(
        text.style!.color!.computeLuminance(),
        greaterThan(0.5),
        reason: 'this header sits directly on the dark tab ground',
      );
    }

    // The score badge carries its colours per-span rather than on the widget,
    // so it is checked through its spans instead of `style.color`.
    for (final span
        in (tester.widget<Text>(find.byKey(SynastryKey.readingScore)).textSpan!
                as TextSpan)
            .children!
            .cast<TextSpan>()) {
      expect(
        span.style!.color!.computeLuminance(),
        greaterThan(0.4),
        reason: 'the badge also sits on the dark tab ground',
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
      partnerName:
          'A very long partner name meant to stress the identity '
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
        vedicFactor: KootaFactorEnum.varna,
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
      signA: ZodiacSign.leo,
      signB: ZodiacSign.scorpio,
      sameSign: false,
      lordRelationship: SynastryLordRelationship.friend,
    ),
    houseOverlay: [],
    crossAspects: [],
    tightConjunctions: [],
  ),
);

AppColors _colorsOf(WidgetTester tester) =>
    AppTheme.western.extension<AppColors>()!;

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
      builder: (_, _) => BlocProvider<AuthBloc>(
        create: (_) => SynastryAuthBloc(),
        child: MaterialApp(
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
    ),
  );
  await tester.pumpAndSettle();
}
