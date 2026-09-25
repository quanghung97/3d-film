import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:lifelight/app/router/routes.dart';
import 'package:lifelight/common/widgets/keys/app_streaming_markdown_key.dart';
import 'package:lifelight/core/theme/app_theme.dart';
import 'package:lifelight/domain/astrology/entities/astrology_mode.dart';
import 'package:lifelight/domain/synastry/entities/synastry_turn.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/common/widgets/markdown/app_streaming_markdown.dart';
import 'package:lifelight/common/widgets/keys/app_btn_bg_key.dart';
import 'package:lifelight/domain/synastry/i_synastry_repository.dart';
import 'package:lifelight/presentation/synastry/bloc/synastry_reading_flow_bloc.dart';
import 'package:lifelight/presentation/synastry/keys/synastry_key.dart';
import 'package:lifelight/presentation/synastry/synastry_reading_screen.dart';

/// F-07 (`431:8136`/`461:9427`): the opened Synastry reading. Renders from
/// [SynastryTurn.contentAccess] alone; the screen takes an already-opened
/// [SynastryTurn] and never re-fetches or re-opens it.
void main() {
  testWidgets('the Koota cards use the design system\'s button frame', (
    tester,
  ) async {
    await _mount(tester, _turn(access: SynastryContentAccess.full));
    await tester.tap(find.byKey(SynastryKey.readingKootaTab));
    await tester.pumpAndSettle();

    expect(
      find.descendant(
        of: find.byKey(SynastryKey.readingKootaCard('Varna')),
        matching: find.byKey(AppBtnBgKey.background),
      ),
      findsOneWidget,
      reason: 'Figma frames these cards with BtnBg, not the card surface',
    );

    final label = tester.widget<Text>(
      find.byKey(SynastryKey.readingKootaLabel('Varna')),
    );
    // `AppBtnBg` paints a light parchment surface — measured (234,229,219)
    // on device — so this card's text stays dark, unlike the narrative that
    // sits directly on the tab's dark ground.
    expect(
      label.style!.color!.computeLuminance(),
      lessThan(0.3),
      reason: 'BtnBg is a light surface, so its text has to be dark',
    );
  });

  testWidgets('the narrative is legible on the screen\'s dark ground', (
    tester,
  ) async {
    await _mount(tester, _turn(access: SynastryContentAccess.full));

    final markdown = tester.widget<AppStreamingMarkdown>(
      find.byKey(SynastryKey.readingNarrative),
    );
    final body = markdown.styleSheet?.p?.color;
    final heading = markdown.styleSheet?.h2?.color;

    expect(
      body,
      isNotNull,
      reason: 'the default sheet colours text for a light surface',
    );
    for (final colour in <Color?>[body, heading]) {
      expect(
        colour!.computeLuminance(),
        greaterThan(0.5),
        reason: 'dark text on this ground is unreadable',
      );
    }
  });

  testWidgets(
    'full renders the narrative, the real score, both tabs and the Koota '
    'detail',
    (tester) async {
      await _mount(tester, _turn(access: SynastryContentAccess.full));

      expect(find.byKey(SynastryKey.readingScreen), findsOneWidget);
      expect(
        find.byKey(AppStreamingMarkdownKey.body),
        findsOneWidget,
        reason: 'the full narrative must render',
      );
      expect(
        tester.widget<Text>(find.byKey(SynastryKey.readingScore)).data,
        '15/34',
        reason:
            'the real ashtaKoota total/maxTotal, not the Figma 15/36 '
            'sample',
      );
      expect(find.byKey(SynastryKey.readingOverviewTab), findsOneWidget);
      expect(find.byKey(SynastryKey.readingKootaTab), findsOneWidget);

      await tester.tap(find.byKey(SynastryKey.readingKootaTab));
      await tester.pumpAndSettle();

      expect(find.byKey(SynastryKey.readingKootaHeading), findsOneWidget);
      expect(find.byKey(SynastryKey.readingKootaCard('Varna')), findsOneWidget);
      expect(
        tester
            .widget<Text>(
              find
                  .descendant(
                    of: find.byKey(SynastryKey.readingKootaCard('Varna')),
                    matching: find.byType(Text),
                  )
                  .first,
            )
            .data,
        contains('1/1'),
      );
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
              planetA: 'Venus',
              planetB: 'Saturn',
              sign: 'Capricorn',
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
        'Capricorn (2.5°)',
        reason: 'the orb degree must render as a one-decimal degree label',
      );

      expect(find.byKey(SynastryKey.readingOverviewCard), findsOneWidget);
      final headline = tester
          .widget<Text>(find.byKey(SynastryKey.readingOverviewHeadline))
          .data;
      expect(headline, contains('Leo'));
      expect(headline, contains('Scorpio'));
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

  testWidgets('teaser renders neither the tight conjunctions nor the synastry '
      'overview section', (tester) async {
    await _mount(tester, _turn(access: SynastryContentAccess.teaser));

    expect(find.byKey(SynastryKey.readingTightConjunctionsCard), findsNothing);
    expect(find.byKey(SynastryKey.readingOverviewCard), findsNothing);
  });

  testWidgets('locked renders neither the tight conjunctions nor the synastry '
      'overview section', (tester) async {
    await _mount(tester, _turn(access: SynastryContentAccess.locked));

    expect(find.byKey(SynastryKey.readingTightConjunctionsCard), findsNothing);
    expect(find.byKey(SynastryKey.readingOverviewCard), findsNothing);
  });

  testWidgets(
    'teaser renders the truncated narrative and the locked remainder, with '
    'no score and no tabs',
    (tester) async {
      await _mount(tester, _turn(access: SynastryContentAccess.teaser));

      expect(find.byKey(AppStreamingMarkdownKey.body), findsOneWidget);
      expect(find.byKey(SynastryKey.lockedRemainder), findsOneWidget);
      expect(find.byKey(SynastryKey.readingScore), findsNothing);
      expect(find.byKey(SynastryKey.readingOverviewTab), findsNothing);
      expect(find.byKey(SynastryKey.readingKootaTab), findsNothing);
    },
  );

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
      expect(find.byKey(AppStreamingMarkdownKey.body), findsNothing);
      expect(find.byKey(SynastryKey.lockedRemainder), findsNothing);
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

  testWidgets('the upgrade action from the teaser opens the paywall route', (
    tester,
  ) async {
    await _mount(
      tester,
      _turn(access: SynastryContentAccess.teaser),
      useRouter: true,
    );

    await tester.tap(find.byKey(SynastryKey.lockedUnlockButton));
    await tester.pumpAndSettle();

    expect(find.byKey(_fakePaywallKey), findsOneWidget);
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

const _fakePaywallKey = ValueKey<String>('test.fakePaywall');

SynastryTurn _turn({
  required SynastryContentAccess access,
  String? resultText,
  List<SynastryTightConjunction> tightConjunctions = const [],
}) {
  final defaultResultText = switch (access) {
    SynastryContentAccess.full => 'The full narrative between you both.',
    SynastryContentAccess.teaser => 'The start of your reading...',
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
    result: access == SynastryContentAccess.full
        ? _result(tightConjunctions: tightConjunctions)
        : null,
  );
}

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
          factor: 'Varna',
          score: 1,
          maxScore: 1,
          detail: 'Same varna',
        ),
        SynastryKootaScore(
          factor: 'Vashya',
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
        signA: 'Leo',
        signB: 'Scorpio',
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
}) async {
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);

  // The screen reads the narrative off the flow bloc the reading ShellRoute
  // provides in the app; the harness supplies an idle one, so what renders is
  // the settled `turn.resultText` rather than a live stream.
  final bloc = SynastryReadingFlowBloc(_Repository());
  addTearDown(bloc.close);

  final screen = BlocProvider<SynastryReadingFlowBloc>.value(
    value: bloc,
    child: SynastryReadingScreen(turn: turn, partnerName: partnerName),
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

/// Inert repository: this harness never opens or streams — it renders a turn
/// that is already opened.
final class _Repository implements ISynastryRepository {
  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}
