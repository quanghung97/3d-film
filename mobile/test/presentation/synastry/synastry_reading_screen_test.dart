import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:lifelight/app/router/routes.dart';
import 'package:lifelight/common/widgets/keys/app_streaming_markdown_v2_key.dart';
import 'package:lifelight/common/widgets/markdown/app_streaming_markdown_v2.dart';
import 'package:lifelight/common/widgets/text_gradient.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_theme.dart';
import 'package:lifelight/core/bloc/auth/auth_bloc.dart';
import 'package:lifelight/domain/astrology/entities/astrology_mode.dart';
import 'package:lifelight/domain/astrology/entities/astrology_planet.dart';
import 'package:lifelight/domain/astrology/entities/zodiac_sign.dart';
import 'package:lifelight/domain/auth/entities/user_entity.dart';
import 'package:lifelight/domain/payment/entities/payment_state_snapshot_entity.dart';
import 'package:lifelight/domain/synastry/entities/enums/koota_factor_enum.dart';
import 'package:lifelight/domain/synastry/entities/synastry_stream_event.dart';
import 'package:lifelight/domain/synastry/entities/synastry_turn.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/common/widgets/app_btn_bg.dart';
import 'package:lifelight/common/widgets/keys/app_btn_bg_key.dart';
import 'package:lifelight/domain/synastry/i_synastry_repository.dart';
import 'package:lifelight/presentation/synastry/bloc/synastry_reading_flow_bloc.dart';
import 'package:lifelight/presentation/synastry/cubit/synastry_reading_tab_cubit.dart';
import 'package:lifelight/presentation/synastry/keys/synastry_key.dart';
import 'package:lifelight/presentation/synastry/synastry_reading_screen.dart';

import '../../support/markdown_contrast.dart';
import '../../visual/ui_evidence_capture.dart';
import 'support/synastry_auth_bloc.dart';
import 'support/synastry_markdown_fixture.dart';

/// F-07 (`431:8136`/`461:9427`): the opened Synastry reading. Renders from
/// An opened turn always uses the full reading composition; the flow opens
/// the supplied turn once and the harness returns it without making a network
/// request.
void main() {
  setUpAll(() async {
    await loadUiEvidenceFonts();
    if (!const bool.fromEnvironment('CAPTURE_UI_EVIDENCE')) return;
    for (final (family, asset) in const [
      (
        'packages/lifelight_markdown/JetBrainsMono',
        'packages/lifelight_markdown/lib/fonts/JetBrainsMono-Regular.ttf',
      ),
      ('MaterialIcons', 'fonts/MaterialIcons-Regular.otf'),
    ]) {
      await (FontLoader(family)..addFont(rootBundle.load(asset))).load();
    }
  });
  synastryBlurUnlockJourneyTests();
  synastryMarkdownContrastJourneyTests();
  testWidgets('the Koota cards use the design system\'s button frame', (
    tester,
  ) async {
    // The per-factor cards render on the Overview tab (the default), not the
    // Score tab, which now shows the compact-row panel instead.
    await _mount(tester, _turn(access: SynastryContentAccess.full));

    expect(
      find.descendant(
        of: find.byKey(SynastryKey.readingKootaCard('varna')),
        matching: find.byKey(AppBtnBgKey.background),
      ),
      findsOneWidget,
      reason: 'Figma frames these cards with BtnBg, not the card surface',
    );

    // Figma `2174:29720` moves these cards onto the dark `#363636 ->
    // #161616` BtnBg fill, where `2174:29718` binds the label to the flat
    // `tx-yellow-primary` token instead of the gold gradient the light
    // parchment surface used.
    expect(
      tester.widget<AppBtnBg>(find.byType(AppBtnBg).first).isDark,
      isTrue,
      reason: 'the Koota cards sit on the dark BtnBg fill',
    );
    expect(
      find.ancestor(
        of: find.byKey(SynastryKey.readingKootaLabel('varna')),
        matching: find.byType(TextGradient),
      ),
      findsNothing,
      reason: 'the label is a flat token colour, not a gradient mask',
    );
  });

  testWidgets(
    'full renders the narrative once inside the overview card, the real '
    'score, both tabs, the Overview Koota cards and the Score panel',
    (tester) async {
      await _mount(tester, _turn(access: SynastryContentAccess.full));

      expect(find.byKey(SynastryKey.readingScreen), findsOneWidget);
      expect(
        find.byKey(AppStreamingMarkdownV2Key.body),
        findsOneWidget,
        reason: 'the full narrative must render exactly once',
      );
      expect(
        find.descendant(
          of: find.byKey(SynastryKey.readingOverviewCard),
          matching: find.byKey(AppStreamingMarkdownV2Key.body),
        ),
        findsOneWidget,
        reason:
            'the narrative now lives inside the overview card rather than '
            'as a standalone block',
      );
      expect(
        tester
            .widget<Text>(find.byKey(SynastryKey.readingScore))
            .textSpan!
            .toPlainText(),
        '15/34',
        reason:
            'the real ashtaKoota total/maxTotal, not the Figma 15/36 '
            'sample',
      );
      expect(find.byKey(SynastryKey.readingOverviewTab), findsOneWidget);
      expect(find.byKey(SynastryKey.readingKootaTab), findsOneWidget);

      // The Overview tab (the default) shows the per-factor cards and the
      // ornament, per Figma `431:8136`.
      expect(find.byKey(SynastryKey.readingHighlightsHeading), findsOneWidget);
      expect(find.byKey(SynastryKey.readingKootaCard('varna')), findsOneWidget);
      expect(find.byKey(SynastryKey.readingDividerOrnament), findsOneWidget);

      await tester.tap(find.byKey(SynastryKey.readingKootaTab));
      await tester.pumpAndSettle();

      // The Score tab shows the single compact-row panel, not the
      // per-factor cards, per Figma `461:9427`.
      expect(find.byKey(SynastryKey.readingKootaHeading), findsOneWidget);
      expect(find.byKey(SynastryKey.readingKootaPanel), findsOneWidget);
      expect(find.byKey(SynastryKey.readingKootaRow('varna')), findsOneWidget);
      expect(
        tester
            .widget<Text>(find.byKey(SynastryKey.readingKootaRowScore('varna')))
            .data,
        '1/1',
      );
      expect(find.byKey(SynastryKey.readingKootaCard('varna')), findsNothing);
    },
  );

  testWidgets('the section headings use the yellow accent color on both tabs', (
    tester,
  ) async {
    await _mount(tester, _turn(access: SynastryContentAccess.full));

    final colors = AppTheme.western.extension<AppColors>()!;
    expect(
      tester
          .widget<Text>(find.byKey(SynastryKey.readingHighlightsHeading))
          .style!
          .color,
      colors.text.yellow.primary,
    );

    await tester.tap(find.byKey(SynastryKey.readingKootaTab));
    await tester.pumpAndSettle();

    expect(
      tester
          .widget<Text>(find.byKey(SynastryKey.readingKootaHeading))
          .style!
          .color,
      colors.text.yellow.primary,
    );
  });

  testWidgets(
    'the Score tab shows the dasha timeline card only when the turn carries '
    'one',
    (tester) async {
      await _mount(
        tester,
        _turn(
          access: SynastryContentAccess.full,
          dashaTimeline: _dashaTimeline(),
        ),
      );
      await tester.tap(find.byKey(SynastryKey.readingKootaTab));
      await tester.pumpAndSettle();

      expect(find.byKey(SynastryKey.readingDashaTimelineCard), findsOneWidget);
    },
  );

  testWidgets(
    'the Score tab renders no dasha timeline card when the turn carries none',
    (tester) async {
      await _mount(tester, _turn(access: SynastryContentAccess.full));
      await tester.tap(find.byKey(SynastryKey.readingKootaTab));
      await tester.pumpAndSettle();

      expect(find.byKey(SynastryKey.readingDashaTimelineCard), findsNothing);
    },
  );

  testWidgets(
    'full renders the tight conjunctions and synastry overview sections, '
    'bound to the fixture\'s real values rather than the Figma sample',
    (tester) async {
      await _mount(
        tester,
        _turn(
          access: SynastryContentAccess.full,
          tightConjunctions: const [
            SynastryTightConjunction(
              planetA: AstrologyPlanet.venus,
              planetB: AstrologyPlanet.saturn,
              sign: ZodiacSign.capricorn,
              orbDegrees: 2.5,
            ),
          ],
        ),
        partnerName: 'Hoang',
      );

      expect(
        find.byKey(SynastryKey.readingTightConjunctionsHeading),
        findsOneWidget,
      );
      expect(
        tester
            .widget<Text>(
              find.byKey(
                SynastryKey.readingTightConjunctionPair('Venus-Saturn'),
              ),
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
        'Makara (2.5°)',
        reason:
            'the fixture is Vedic, so the Rashi name renders with the orb '
            'degree as a one-decimal label',
      );

      expect(find.byKey(SynastryKey.readingOverviewCard), findsOneWidget);
      final headline = tester
          .widget<Text>(find.byKey(SynastryKey.readingOverviewHeadline))
          .data;
      // The fixture is Vedic, so the headline carries the Rashi names.
      expect(headline, contains('Simha'));
      expect(headline, contains('Vrishchika'));
      expect(headline, contains('Hoang'));
      expect(
        headline,
        isNot(contains('Sư Tử')),
        reason: 'must never render the Figma sample sign',
      );

      final supportingLine = tester
          .widget<Text>(find.byKey(SynastryKey.readingOverviewSupportingLine))
          .data;
      expect(supportingLine, contains('Hoang'));
      expect(
        supportingLine,
        isNot(contains('Minh Anh')),
        reason: 'must never render the Figma sample partner name',
      );
    },
  );

  testWidgets(
    'an empty tightConjunctions list renders no tight-conjunctions card, but '
    'the synastry overview card still renders',
    (tester) async {
      await _mount(tester, _turn(access: SynastryContentAccess.full));

      expect(
        find.byKey(SynastryKey.readingTightConjunctionsCard),
        findsNothing,
      );
      expect(find.byKey(SynastryKey.readingOverviewCard), findsOneWidget);
    },
  );

  testWidgets('locked renders neither the tight conjunctions nor the synastry '
      'overview section', (tester) async {
    await _mount(tester, _turn(access: SynastryContentAccess.locked));

    expect(find.byKey(SynastryKey.readingTightConjunctionsCard), findsNothing);
    expect(find.byKey(SynastryKey.readingOverviewCard), findsNothing);
  });

  testWidgets(
    'locked renders no reading content at all, even when the fake supplies '
    'resultText',
    (tester) async {
      await _mount(
        tester,
        _turn(
          access: SynastryContentAccess.locked,
          resultText: 'SECRET REVEAL: 87% compatible',
        ),
      );

      expect(find.byKey(SynastryKey.readingLockedState), findsOneWidget);
      expect(find.byKey(AppStreamingMarkdownV2Key.body), findsNothing);
      expect(find.byKey(SynastryKey.readingScore), findsNothing);
      expect(find.text('SECRET REVEAL: 87% compatible'), findsNothing);
    },
  );

  testWidgets('switching tabs is local state, not a bloc command', (
    tester,
  ) async {
    // The flow bloc here is idle and is never commanded: switching tabs is
    // local state, so it must not reach for the bloc beyond reading the
    // narrative slice.
    await _mount(tester, _turn(access: SynastryContentAccess.full));

    await tester.tap(find.byKey(SynastryKey.readingKootaTab));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(SynastryKey.readingOverviewTab));
    await tester.pumpAndSettle();

    expect(find.byKey(SynastryKey.readingScreen), findsOneWidget);
  });

  testWidgets('the upgrade action from the locked state opens the paywall '
      'route', (tester) async {
    await _mount(
      tester,
      _turn(access: SynastryContentAccess.locked),
      useRouter: true,
    );

    await tester.tap(find.byKey(SynastryKey.readingLockedUnlockButton));
    await tester.pumpAndSettle();

    expect(find.byKey(_fakePaywallKey), findsOneWidget);
  });

  testWidgets('a full turn whose structured result is missing still shows the '
      'narrative', (tester) async {
    // `SynastryTurnResponse.toEntity` maps `result: full ? result?.toEntity()
    // : null`, so a `full` turn can legitimately arrive with `resultText`
    // but no structured `result`. Everything else on this screen is keyed
    // off `result`, so the narrative must not be lost with it — that is the
    // one piece of content this reader paid for.
    await _mount(
      tester,
      _turn(
        access: SynastryContentAccess.full,
        resultText: 'The narrative survived a missing result.',
        withResult: false,
      ),
    );

    expect(find.byKey(AppStreamingMarkdownV2Key.body), findsOneWidget);
    expect(
      find.byKey(SynastryKey.readingScore),
      findsNothing,
      reason: 'the score has no data source without a structured result',
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('a very long narrative scrolls rather than overflowing', (
    tester,
  ) async {
    final longText = List.generate(
      200,
      (i) => 'Paragraph $i repeats a long compatibility narrative sentence.',
    ).join('\n\n');
    await _mount(
      tester,
      _turn(access: SynastryContentAccess.full, resultText: longText),
    );

    expect(tester.takeException(), isNull);
    expect(find.byType(SingleChildScrollView), findsWidgets);

    await tester.drag(
      find.byKey(SynastryKey.readingScreen),
      const Offset(0, -2000),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
  });
}

void synastryMarkdownContrastJourneyTests({
  Future<void> Function(WidgetTester tester, String state)? capture,
}) {
  for (final isPro in [false, true]) {
    testWidgets(
      'Synastry ${isPro ? 'Pro' : 'free preview'} rendered Markdown contrast',
      (tester) async {
        await _mount(
          tester,
          _turn(
            access: SynastryContentAccess.full,
            resultText: synastryContrastMarkdown,
            withResult: false,
          ),
          isPro: isPro,
        );
        final state = '${isPro ? 'pro' : 'free-preview'}-nested-markdown';
        if (const bool.fromEnvironment('CAPTURE_UI_EVIDENCE') ||
            capture != null) {
          await tester.runAsync(() async {
            final pending = <Future<void>>[];
            void precache(Element element) {
              final widget = element.widget;
              if (widget is Image) {
                pending.add(precacheImage(widget.image, element));
              }
              element.visitChildren(precache);
            }

            precache(tester.element(find.byKey(_synastryMarkdownEvidence)));
            await Future.wait(pending);
          });
          await tester.pumpAndSettle();
        }
        if (tester.binding is! LiveTestWidgetsFlutterBinding) {
          await tester.runAsync(
            () => captureUiEvidence(
              tester,
              _synastryMarkdownEvidence,
              screen: 'synastry-reading',
              state: state,
              locale: 'en',
              theme: 'western',
            ),
          );
        }
        await capture?.call(tester, state);
        final root = find.byKey(SynastryKey.readingNarrative);
        expect(root, findsOneWidget);
        expect(
          tester.widget<AppStreamingMarkdownV2>(root).textAlign,
          TextAlign.start,
        );
        if (!isPro) {
          expect(
            tester
                .widget<AppStreamingMarkdownV2>(
                  find.byKey(SynastryKey.readingBlurredNarrative),
                )
                .textAlign,
            TextAlign.start,
          );
        }
        expect(
          find.byKey(SynastryKey.readingBlurredContent),
          isPro ? findsNothing : findsOneWidget,
        );
        final context = tester.element(root);
        expect(Theme.of(context).brightness, Brightness.light);
        expectMarkdownContrast(
          tester,
          SynastryKey.readingNarrative,
          background: context.appColors.bg.scaffold,
          expectedTokens: [
            ...synastryContrastVisibleText,
            if (isPro) synastryContrastPrivateText,
          ],
        );
        final text = markdownTextSamples(
          tester,
          SynastryKey.readingNarrative,
          background: context.appColors.bg.scaffold,
        ).map((sample) => sample.text).join();
        if (!isPro) expect(text, isNot(contains(synastryContrastPrivateText)));
        expect(tester.takeException(), isNull);
        await tester.pumpWidget(const SizedBox.shrink());
      },
    );
  }
}

const _synastryMarkdownEvidence = ValueKey<String>(
  'test.synastryMarkdownEvidence',
);

void synastryBlurUnlockJourneyTests({
  Future<void> Function(WidgetTester tester, String state)? capture,
}) {
  testWidgets('Synastry blur unlock is pinned only while blur is visible', (
    tester,
  ) async {
    final visible = List.filled(
      45,
      'A clear compatibility reading.',
    ).join('\n\n');
    final hidden = List.filled(
      65,
      'A hidden compatibility reading.',
    ).join('\n\n');
    await _mount(
      tester,
      _turn(
        access: SynastryContentAccess.full,
        withResult: false,
        resultText:
            '**First section**\n\n$visible\n\n**Second section**\n\n$hidden',
      ),
      useRouter: true,
    );
    final unlock = find.byKey(SynastryKey.readingUnlockButton);
    final scroll = find.byKey(SynastryKey.readingScroll);
    await capture?.call(tester, 'synastry-before-blur');
    expect(unlock, findsNothing);
    await tester.dragUntilVisible(
      find.byKey(SynastryKey.readingBlurredContent),
      scroll,
      const Offset(0, -300),
    );
    await tester.pumpAndSettle();
    expect(unlock.hitTestable(), findsOneWidget);
    final button = tester.getRect(unlock);
    final viewport = tester.getRect(find.byKey(SynastryKey.readingViewport));
    expect(viewport.bottom - button.bottom, closeTo(24.h, .5));
    await capture?.call(tester, 'synastry-at-blur');
    await tester.drag(scroll, const Offset(0, -300));
    await tester.pumpAndSettle();
    expect(tester.getRect(unlock).top, closeTo(button.top, .5));
    await capture?.call(tester, 'synastry-deeper-blur');
    await tester.drag(scroll, const Offset(0, 6000));
    await tester.pumpAndSettle();
    expect(unlock, findsNothing);
    await capture?.call(tester, 'synastry-back-to-clear');
    await tester.dragUntilVisible(
      find.byKey(SynastryKey.readingBlurredContent),
      scroll,
      const Offset(0, -300),
    );
    await tester.pumpAndSettle();
    await tester.tap(unlock);
    await tester.pumpAndSettle();
    expect(find.byKey(_fakePaywallKey), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}

const _fakePaywallKey = ValueKey<String>('test.fakePaywall');

SynastryTurn _turn({
  required SynastryContentAccess access,
  String? resultText,
  List<SynastryTightConjunction> tightConjunctions = const [],
  SynastryDashaTimeline? dashaTimeline,
  bool withResult = true,
}) {
  final defaultResultText = switch (access) {
    SynastryContentAccess.full => 'The full narrative between you both.',
    SynastryContentAccess.locked || SynastryContentAccess.sealed => null,
  };

  return SynastryTurn(
    id: 't1',
    profileId: 'p1',
    relationshipIntent: SynastryRelationshipIntent.love,
    astrologyMode: AstrologyMode.vedic,
    dashaWindowPreset: SynastryWindowPreset.threeYears,
    status: SynastryTurnStatus.answeredOpened,
    createdAt: DateTime.utc(2026, 9, 20),
    contentAccess: access,
    resultText: resultText ?? defaultResultText,
    result: access == SynastryContentAccess.full && withResult
        ? _result(tightConjunctions: tightConjunctions)
        : null,
    dashaTimeline: dashaTimeline,
  );
}

SynastryDashaTimeline _dashaTimeline() => const SynastryDashaTimeline(
  windowPreset: SynastryWindowPreset.threeYears,
  granularity: SynastryDashaGranularity.year,
  anchorDate: '2027-06-01',
  from: '2025-01-01',
  to: '2029-01-01',
  points: [],
);

SynastryCompatibilityResult _result({
  List<SynastryTightConjunction> tightConjunctions = const [],
}) {
  return SynastryCompatibilityResult(
    mode: AstrologyMode.vedic,
    partnerA: const SynastryPartnerInfo(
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
    partnerB: const SynastryPartnerInfo(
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
    ashtaKoota: const SynastryAshtaKoota(
      scores: [
        SynastryKootaScore(
          vedicFactor: KootaFactorEnum.varna,
          score: 1,
          maxScore: 1,
          detail: 'Same varna',
        ),
        SynastryKootaScore(
          vedicFactor: KootaFactorEnum.vashya,
          score: 2,
          maxScore: 2,
          detail: 'Compatible vashya',
        ),
      ],
      total: 15,
      maxTotal: 34,
    ),
    synastry: SynastryFacts(
      lagnaComparison: const SynastryLagnaComparison(
        signA: ZodiacSign.leo,
        signB: ZodiacSign.scorpio,
        sameSign: false,
        lordRelationship: SynastryLordRelationship.friend,
      ),
      houseOverlay: [],
      crossAspects: [],
      tightConjunctions: tightConjunctions,
    ),
  );
}

Future<void> _mount(
  WidgetTester tester,
  SynastryTurn turn, {
  String? partnerName,
  bool useRouter = false,
  bool isPro = false,
}) async {
  if (tester.binding is AutomatedTestWidgetsFlutterBinding) {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
  }

  // The screen asks the flow bloc to open the turn during initialization. The
  // The harness returns the supplied snapshot and emits a terminal done frame
  // so ordinary content assertions do not leave the shimmer animation alive.
  final bloc = SynastryReadingFlowBloc(_Repository(turn));
  addTearDown(bloc.close);

  // The app supplies the flow bloc from the reading ShellRoute and the tab
  // cubit from the route itself; the harness mirrors both so tab switching is
  // exercised the way it actually runs.
  final screen = MultiBlocProvider(
    providers: [
      BlocProvider<AuthBloc>(
        create: (_) => SynastryAuthBloc(
          user: UserEntity(
            id: 'synastry-test-user',
            isNewUser: false,
            hasCompletedOnboarding: true,
            language: 'en',
            plan: isPro ? PaymentPlan.pro : PaymentPlan.free,
          ),
        ),
      ),
      BlocProvider<SynastryReadingFlowBloc>.value(value: bloc),
      BlocProvider<SynastryReadingTabCubit>(
        create: (_) => SynastryReadingTabCubit(),
      ),
    ],
    child: RepaintBoundary(
      key: _synastryMarkdownEvidence,
      child: SynastryReadingScreen(turn: turn, partnerName: partnerName),
    ),
  );

  await tester.pumpWidget(
    ScreenUtilPlusInit(
      designSize: const Size(390, 844),
      builder: (_, _) => useRouter
          ? MaterialApp.router(
              theme: AppTheme.western,
              locale: const Locale('en'),
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              routerConfig: GoRouter(
                initialLocation: Routes.synastryReading,
                routes: [
                  GoRoute(
                    path: Routes.synastryReading,
                    builder: (context, state) => screen,
                  ),
                  GoRoute(
                    path: Routes.paywall,
                    builder: (context, state) =>
                        const Scaffold(key: _fakePaywallKey, body: SizedBox()),
                  ),
                ],
              ),
            )
          : MaterialApp(
              theme: AppTheme.western,
              locale: const Locale('en'),
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: screen,
            ),
    ),
  );
  await tester.pumpAndSettle();
}

/// In-memory repository for the screen harness. It mirrors the flow's open
/// and stream calls without making a network request.
final class _Repository implements ISynastryRepository {
  _Repository(this.turn);

  final SynastryTurn turn;

  @override
  Future<SynastryTurn> openTurn(String turnId) async => turn;

  @override
  Stream<SynastryStreamEvent> streamTurn(String turnId, {int after = 0}) {
    return Stream<SynastryStreamEvent>.value(
      SynastryDoneStreamEvent(sequence: 1, turnId: turn.id),
    );
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}
