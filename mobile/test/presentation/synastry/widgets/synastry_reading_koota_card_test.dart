import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/core/bloc/auth/auth_bloc.dart';
import 'package:lifelight/common/widgets/app_btn_bg.dart';
import 'package:lifelight/common/widgets/keys/app_btn_bg_key.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_theme.dart';
import 'package:lifelight/domain/synastry/entities/enums/koota_factor_enum.dart';
import 'package:lifelight/domain/astrology/entities/astrology_mode.dart';
import 'package:lifelight/domain/auth/entities/user_entity.dart';
import 'package:lifelight/domain/synastry/entities/synastry_turn.dart';
import 'package:lifelight/data/synastry/models/responses/synastry_result_response.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/synastry/keys/synastry_key.dart';
import 'package:lifelight/presentation/synastry/widgets/synastry_reading_koota_card.dart';
import 'package:lifelight/presentation/synastry/widgets/synastry_reading_koota_row.dart';

import '../support/synastry_auth_bloc.dart';

/// F-07a/F-07b one Ashta Koota factor card (Figma `461:9391`): renders
/// straight off [SynastryKootaScore], framed with [AppBtnBg] rather than
/// the (removed) card surface.
void main() {
  testWidgets(
    'renders localized API score detail with the Vietnamese factor label',
    (tester) async {
      final score = SynastryKootaScoreResponse.fromJson({
        'factor': 'Moon-Sign Harmony',
        'vedicFactor': 'Bhakoot',
        'score': 5,
        'maxScore': 7,
        'detail': 'Gemini / Cancer',
        'detailLabel': 'Song Tử / Cự Giải',
      }).toEntity();
      await _pump(tester, score, locale: const Locale('vi'));

      expect(
        tester
            .widget<Text>(find.byKey(SynastryKey.readingKootaLabel('bhakoot')))
            .data,
        'Hòa hợp cảm xúc: 5/7',
      );
      expect(
        tester
            .widget<Text>(find.byKey(SynastryKey.readingKootaDetail('bhakoot')))
            .data,
        'Song Tử / Cự Giải',
      );
    },
  );

  testWidgets(
    'real Vedic factor-only rows render their factor and localized detail',
    (tester) async {
      final score = SynastryKootaScoreResponse.fromJson({
        'factor': 'Bhakoot',
        'score': 0,
        'maxScore': 7,
        'detail': 'Gemini / Cancer',
        'detailLabel': 'Song Tử / Cự Giải',
      }).toEntity();
      await _pump(
        tester,
        score,
        locale: const Locale('vi'),
        user: const UserEntity(
          id: 'synastry-vedic-test-user',
          isNewUser: false,
          hasCompletedOnboarding: true,
          language: 'vi',
          mode: AstrologyMode.vedic,
        ),
      );

      expect(
        tester
            .widget<Text>(find.byKey(SynastryKey.readingKootaLabel('bhakoot')))
            .data,
        'Bhakoot: 0/7',
      );
      expect(
        tester
            .widget<Text>(find.byKey(SynastryKey.readingKootaDetail('bhakoot')))
            .data,
        'Song Tử / Cự Giải',
      );
    },
  );

  testWidgets('factor label follows locale while server prose stays verbatim', (
    tester,
  ) async {
    const score = SynastryKootaScore(
      vedicFactor: KootaFactorEnum.bhakoot,
      score: 5,
      maxScore: 7,
      detail: 'Hai bạn có thể giữ nhịp trao đổi và lắng nghe nhau.',
    );
    for (final locale in const [Locale('vi'), Locale('en'), Locale('vi')]) {
      await _pump(tester, score, locale: locale);
      final l10n = await AppLocalizations.delegate.load(locale);
      expect(
        tester
            .widget<Text>(find.byKey(SynastryKey.readingKootaLabel('bhakoot')))
            .data,
        '${l10n.synastryKootaMoonSignHarmony}: 5/7',
      );
      expect(
        tester
            .widget<Text>(find.byKey(SynastryKey.readingKootaDetail('bhakoot')))
            .data,
        score.detail,
      );
    }
  });

  testWidgets('renders the fixture\'s real factor/score and detail, not a '
      'hardcoded sample', (tester) async {
    await _pump(tester, _score);

    expect(
      tester
          .widget<Text>(find.byKey(SynastryKey.readingKootaLabel('bhakoot')))
          .data,
      'Moon-Sign Harmony: 5/7',
      reason: 'must render this fixture\'s factor/score, not a Figma sample',
    );
    expect(
      tester
          .widget<Text>(find.byKey(SynastryKey.readingKootaDetail('bhakoot')))
          .data,
      'Compatible Bhakoot placement',
    );
  });

  testWidgets(
    'is framed by AppBtnBg in its dark variant (Figma `2174:29720`)',
    (tester) async {
      await _pump(tester, _score);

      expect(find.byKey(AppBtnBgKey.background), findsOneWidget);
      expect(
        tester.widget<AppBtnBg>(find.byType(AppBtnBg)).isDark,
        isTrue,
        reason: 'the highlight card sits on the dark `#363636 -> #161616` fill',
      );
    },
  );

  testWidgets('the label and detail bind to the dark-surface tokens', (
    tester,
  ) async {
    await _pump(tester, _score);

    final colors = AppTheme.western.extension<AppColors>()!;
    final label = tester.widget<Text>(
      find.byKey(SynastryKey.readingKootaLabel('bhakoot')),
    );
    final detail = tester.widget<Text>(
      find.byKey(SynastryKey.readingKootaDetail('bhakoot')),
    );

    // Figma `2174:29718`/`2174:29719`: the dark BtnBg carries a yellow title
    // and a secondary-white detail, replacing the dark text the retired light
    // parchment surface needed.
    expect(label.style!.color, colors.text.yellow.primary);
    expect(detail.style!.color, colors.text.base.whiteSecondary);
  });

  testWidgets('the factor/score line is a flat token colour, not a gradient '
      'mask (Figma `2174:29718`)', (tester) async {
    await _pump(tester, _score);

    expect(
      find.ancestor(
        of: find.byKey(SynastryKey.readingKootaLabel('bhakoot')),
        matching: find.byType(ShaderMask),
      ),
      findsNothing,
    );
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
          .widget<Text>(find.byKey(SynastryKey.readingKootaLabel('yoni')))
          .data,
      'Instinctive Compatibility Type: 4/4',
      reason:
          'a backend value that decodes as 4.0 must render as "4", the '
          'same as SynastryReadingKootaRow',
    );

    await tester.pumpWidget(const SizedBox());
    await _pumpRow(tester, wholeAsDouble);

    expect(
      tester
          .widget<Text>(find.byKey(SynastryKey.readingKootaRowScore('yoni')))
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
          .widget<Text>(find.byKey(SynastryKey.readingKootaLabel('nadi')))
          .data,
      'Elemental Channel: 0.5/2',
    );

    await tester.pumpWidget(const SizedBox());
    await _pumpRow(tester, fractional);

    expect(
      tester
          .widget<Text>(find.byKey(SynastryKey.readingKootaRowScore('nadi')))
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
          builder: (_, _) => BlocProvider<AuthBloc>(
            create: (_) => SynastryAuthBloc(),
            child: MaterialApp(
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
        ),
      );
      await tester.pumpAndSettle();

      final size = tester.getSize(
        find.byKey(SynastryKey.readingKootaCard('tara')),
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

Future<void> _pump(
  WidgetTester tester,
  SynastryKootaScore score, {
  Locale locale = const Locale('en'),
  UserEntity? user,
}) async {
  tester.view.physicalSize = const Size(1170, 2532);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ScreenUtilPlusInit(
      designSize: const Size(390, 844),
      builder: (_, _) => BlocProvider<AuthBloc>(
        create: (_) =>
            user == null ? SynastryAuthBloc() : SynastryAuthBloc(user: user),
        child: MaterialApp(
          theme: AppTheme.western,
          locale: locale,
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
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> _pumpRow(WidgetTester tester, SynastryKootaScore score) async {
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
            body: SizedBox(
              width: 326,
              child: SynastryReadingKootaRow(score: score),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}
