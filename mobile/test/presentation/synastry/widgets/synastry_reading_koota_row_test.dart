import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_gradients.dart';
import 'package:lifelight/core/theme/app_theme.dart';
import 'package:lifelight/domain/synastry/entities/enums/koota_factor_enum.dart';
import 'package:lifelight/domain/synastry/entities/synastry_turn.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/synastry/keys/synastry_key.dart';
import 'package:lifelight/presentation/synastry/widgets/synastry_reading_koota_row.dart';

/// F-07b compact Ashta Koota row (Figma `461:9672`): one factor's
/// `name`/`score` line plus a 4pt progress bar, straight off
/// [SynastryKootaScore] — no Figma-sample values.
void main() {
  testWidgets('renders the factor name and score/maxScore, not a hardcoded '
      'sample', (tester) async {
    const score = SynastryKootaScore(
      vedicFactor: KootaFactorEnum.bhakoot,
      score: 5,
      maxScore: 7,
      detail: 'Compatible Bhakoot placement',
    );
    await _pump(tester, score);

    expect(
      tester
          .widget<Text>(find.byKey(SynastryKey.readingKootaRowName('Bhakoot')))
          .data,
      'Bhakoot',
    );
    expect(
      tester
          .widget<Text>(find.byKey(SynastryKey.readingKootaRowScore('Bhakoot')))
          .data,
      '5/7',
    );
  });

  testWidgets('a partial score uses the muted palette and a fractional bar '
      'fill', (tester) async {
    const score = SynastryKootaScore(
      vedicFactor: KootaFactorEnum.bhakoot,
      score: 5,
      maxScore: 7,
      detail: 'Compatible Bhakoot placement',
    );
    await _pump(tester, score);

    final colors = _colorsOf(tester);
    final name = tester.widget<Text>(
      find.byKey(SynastryKey.readingKootaRowName('Bhakoot')),
    );
    final bar = tester.widget<FractionallySizedBox>(
      find.byKey(SynastryKey.readingKootaRowBar('Bhakoot')),
    );

    expect(name.style!.color, colors.text.darkBlue.primary);
    expect(bar.widthFactor, closeTo(5 / 7, 0.0001));
    expect(_fillDecoration(bar).gradient, isNull);
    expect(_fillDecoration(bar).color, colors.border.secondary);
  });

  testWidgets('a full score uses the chip-selected name, gold gradient '
      'score, and gold gradient bar fill', (tester) async {
    const score = SynastryKootaScore(
      vedicFactor: KootaFactorEnum.yoni,
      score: 4,
      maxScore: 4,
      detail: 'Perfect Yoni match',
    );
    await _pump(tester, score);

    final colors = _colorsOf(tester);
    final name = tester.widget<Text>(
      find.byKey(SynastryKey.readingKootaRowName('Yoni')),
    );
    final bar = tester.widget<FractionallySizedBox>(
      find.byKey(SynastryKey.readingKootaRowBar('Yoni')),
    );

    expect(name.style!.color, colors.chip.selectedText);
    expect(bar.widthFactor, 1);
    expect(_fillDecoration(bar).gradient, AppGradients.primaryBorder);
    expect(
      find.ancestor(
        of: find.byKey(SynastryKey.readingKootaRowScore('Yoni')),
        matching: find.byType(ShaderMask),
      ),
      findsOneWidget,
    );
  });

  testWidgets('a fractional score like 0.5/2 renders without a trailing '
      '".0"', (tester) async {
    const score = SynastryKootaScore(
      vedicFactor: KootaFactorEnum.nadi,
      score: 0.5,
      maxScore: 2,
      detail: 'Partial Nadi match',
    );
    await _pump(tester, score);

    expect(
      tester
          .widget<Text>(find.byKey(SynastryKey.readingKootaRowScore('Nadi')))
          .data,
      '0.5/2',
    );
  });

  testWidgets('a whole-number score renders without a trailing ".0"', (
    tester,
  ) async {
    const score = SynastryKootaScore(
      vedicFactor: KootaFactorEnum.nadi,
      score: 8,
      maxScore: 8,
      detail: 'Full Nadi match',
    );
    await _pump(tester, score);

    expect(
      tester
          .widget<Text>(find.byKey(SynastryKey.readingKootaRowScore('Nadi')))
          .data,
      '8/8',
    );
  });

  testWidgets('maxScore == 0 does not throw and renders an empty bar', (
    tester,
  ) async {
    const score = SynastryKootaScore(
      vedicFactor: KootaFactorEnum.varna,
      score: 0,
      maxScore: 0,
      detail: 'No Varna data',
    );
    await _pump(tester, score);

    expect(tester.takeException(), isNull);
    expect(
      tester
          .widget<FractionallySizedBox>(
            find.byKey(SynastryKey.readingKootaRowBar('Varna')),
          )
          .widthFactor,
      0,
    );
  });
}

AppColors _colorsOf(WidgetTester tester) =>
    AppTheme.western.extension<AppColors>()!;

BoxDecoration _fillDecoration(FractionallySizedBox bar) =>
    (bar.child! as DecoratedBox).decoration as BoxDecoration;

Future<void> _pump(WidgetTester tester, SynastryKootaScore score) async {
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
          body: SizedBox(
            width: 326,
            child: SynastryReadingKootaRow(score: score),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}
