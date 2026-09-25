import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/common/widgets/keys/app_btn_bg_key.dart';
import 'package:lifelight/core/theme/app_gradients.dart';
import 'package:lifelight/core/theme/app_theme.dart';
import 'package:lifelight/domain/synastry/entities/enums/koota_factor_enum.dart';
import 'package:lifelight/domain/synastry/entities/synastry_turn.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/synastry/keys/synastry_key.dart';
import 'package:lifelight/presentation/synastry/widgets/synastry_reading_koota_card.dart';
import 'package:lifelight/presentation/synastry/widgets/synastry_reading_koota_row.dart';

/// F-07a/F-07b one Ashta Koota factor card (Figma `461:9391`): renders
/// straight off [SynastryKootaScore], framed with [AppBtnBg] rather than
/// the (removed) card surface.
void main() {
  testWidgets('renders the fixture\'s real factor/score and detail, not a '
      'hardcoded sample', (tester) async {
    await _pump(tester, _score);

    expect(
      tester
          .widget<Text>(find.byKey(SynastryKey.readingKootaLabel('Bhakoot')))
          .data,
      'Bhakoot: 5/7',
      reason: 'must render this fixture\'s factor/score, not a Figma sample',
    );
    expect(
      tester
          .widget<Text>(find.byKey(SynastryKey.readingKootaDetail('Bhakoot')))
          .data,
      'Compatible Bhakoot placement',
    );
  });

  testWidgets('is framed by AppBtnBg, the light parchment surface', (
    tester,
  ) async {
    await _pump(tester, _score);

    expect(find.byKey(AppBtnBgKey.background), findsOneWidget);
  });

  testWidgets('the label and detail text stay dark on the light BtnBg '
      'surface', (tester) async {
    await _pump(tester, _score);

    final label = tester.widget<Text>(
      find.byKey(SynastryKey.readingKootaLabel('Bhakoot')),
    );
    final detail = tester.widget<Text>(
      find.byKey(SynastryKey.readingKootaDetail('Bhakoot')),
    );

    // AppBtnBg paints a light parchment surface — measured (234,229,219) on
    // device — so text on it has to be dark, unlike text on the tab's dark
    // ground.
    expect(
      label.style!.color!.computeLuminance(),
      lessThan(0.3),
      reason: 'BtnBg is a light surface, so the label has to be dark',
    );
    expect(
      detail.style!.color!.computeLuminance(),
      lessThan(0.3),
      reason: 'BtnBg is a light surface, so the detail has to be dark',
    );
  });

  testWidgets('the factor/score line carries the gold gradient fill (Figma '
      'node 461:9388), not a solid color', (tester) async {
    await _pump(tester, _score);

    final shaderMask = tester.widget<ShaderMask>(
      find.ancestor(
        of: find.byKey(SynastryKey.readingKootaLabel('Bhakoot')),
        matching: find.byType(ShaderMask),
      ),
    );

    expect(shaderMask.blendMode, BlendMode.srcIn);
    expect(shaderMask.shaderCallback, AppGradients.primaryBorder.createShader);
  });

  testWidgets('a whole-number score decoded as a double renders without a '
      'trailing ".0", identically to SynastryReadingKootaRow', (tester) async {
    const wholeAsDouble = SynastryKootaScore(
      vedicFactor: KootaFactorEnum.yoni,
      score: 4.0,
      maxScore: 4.0,
      detail: 'Perfect Yoni match',
    );
    await _pump(tester, wholeAsDouble);

    expect(
      tester
          .widget<Text>(find.byKey(SynastryKey.readingKootaLabel('Yoni')))
          .data,
      'Yoni: 4/4',
      reason:
          'a backend value that decodes as 4.0 must render as "4", the '
          'same as SynastryReadingKootaRow',
    );

    await tester.pumpWidget(const SizedBox());
    await _pumpRow(tester, wholeAsDouble);

    expect(
      tester
          .widget<Text>(find.byKey(SynastryKey.readingKootaRowScore('Yoni')))
          .data,
      '4/4',
    );
  });

  testWidgets('a fractional score renders identically to '
      'SynastryReadingKootaRow', (tester) async {
    const fractional = SynastryKootaScore(
      vedicFactor: KootaFactorEnum.nadi,
      score: 0.5,
      maxScore: 2,
      detail: 'Partial Nadi match',
    );
    await _pump(tester, fractional);

    expect(
      tester
          .widget<Text>(find.byKey(SynastryKey.readingKootaLabel('Nadi')))
          .data,
      'Nadi: 0.5/2',
    );

    await tester.pumpWidget(const SizedBox());
    await _pumpRow(tester, fractional);

    expect(
      tester
          .widget<Text>(find.byKey(SynastryKey.readingKootaRowScore('Nadi')))
          .data,
      '0.5/2',
    );
  });

  testWidgets('a long detail string wraps within the card instead of '
      'overflowing the viewport', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    const longScore = SynastryKootaScore(
      vedicFactor: KootaFactorEnum.bhakoot,
      score: 5,
      maxScore: 7,
      detail:
          'This detail line repeats a long compatibility explanation well '
          'past the card\'s available width to check that it wraps instead '
          'of overflowing the parchment surface underneath it.',
    );
    await _pump(tester, longScore);

    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'fills the available row width (Figma 461:9369, 358 wide) instead of '
    'shrinking to its text, matching the sibling cards',
    (tester) async {
      // A short factor/detail so the card's intrinsic content width is far
      // narrower than the row it sits in — `SynastryReadingFull` mounts this
      // card inside a plain `Column` (default `CrossAxisAlignment.center`),
      // which gives loose width constraints the same way `Center` does here,
      // unlike the other tests above that pump inside a tight-width SizedBox.
      const shortScore = SynastryKootaScore(
        vedicFactor: KootaFactorEnum.tara,
        score: 3,
        maxScore: 3,
        detail: 'ok',
      );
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
            home: const Scaffold(
              body: SizedBox(
                width: 358,
                child: Center(
                  child: SynastryReadingKootaCard(score: shortScore),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final size = tester.getSize(
        find.byKey(SynastryKey.readingKootaCard('Tara')),
      );

      expect(
        size.width,
        358,
        reason:
            'the card must fill the row width like SynastryReadingTight'
            'ConjunctionsCard/SynastryReadingKootaPanel, not shrink to its '
            'text',
      );
    },
  );
}

const _score = SynastryKootaScore(
  vedicFactor: KootaFactorEnum.bhakoot,
  score: 5,
  maxScore: 7,
  detail: 'Compatible Bhakoot placement',
);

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
            width: 358,
            child: SynastryReadingKootaCard(score: score),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> _pumpRow(WidgetTester tester, SynastryKootaScore score) async {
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
