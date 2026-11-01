import 'dart:async';

import 'package:astara/common/widgets/keys/app_parchment_sheet_key.dart';

import 'package:astara/domain/core/failures/app_failure.dart';
import 'package:astara/domain/core/failures/app_failure_reason.dart';
import 'package:astara/domain/astrology/entities/astrology_mode.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:astara/app/router/app_router.dart';
import 'package:astara/core/bloc/app_bloc_status.dart';
import 'package:astara/core/theme/app_theme.dart';
import 'package:astara/core/theme/app_typography.dart';
import 'package:astara/domain/astrology/entities/astrology_planet.dart';
import 'package:astara/domain/astrology/entities/zodiac_sign.dart';
import 'package:astara/domain/transit/entities/transit_aspect.dart';
import 'package:astara/domain/transit/entities/transit_event.dart';
import 'package:astara/domain/transit/i_transit_repository.dart';
import 'package:astara/l10n/app_localizations.dart';
import 'package:astara_markdown/astara_markdown.dart';
import 'package:astara/presentation/nav_home/bloc/home_transit_bloc/home_transit_bloc.dart';
import 'package:astara/presentation/nav_home/keys/home_key.dart';
import 'package:astara/presentation/nav_home/widgets/home_transit_overview.dart';
import 'package:astara/presentation/nav_home/widgets/transit_detail_bottom_sheet.dart';

import '../../support/fake_transit_repository.dart';
import '../../support/markdown_contrast.dart';
import '../../visual/ui_evidence_capture.dart';

const _captureBoundary = ValueKey<String>('homeTransitOverview.capture');

void main() {
  setUpAll(loadUiEvidenceFonts);

  testWidgets('shows placeholder rows while the feed is in flight, rather '
      'than an empty gap under the heading', (tester) async {
    _setViewport(tester);
    final gate = Completer<void>();
    final repository = FakeTransitRepository()..pendingLoad = gate.future;

    await tester.pumpWidget(_harness(repository));
    await tester.pump();

    expect(find.byKey(HomeKey.transitOverviewBanner), findsOneWidget);
    expect(find.byKey(HomeKey.transitCardPlaceholder(0)), findsOneWidget);
    expect(find.byKey(HomeKey.transitCard('evt-moon')), findsNothing);

    gate.complete();
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('replaces the placeholders with the loaded feed', (tester) async {
    _setViewport(tester);

    await tester.pumpWidget(_harness(FakeTransitRepository()));
    await tester.pumpAndSettle();

    expect(find.byKey(HomeKey.transitCardPlaceholder(0)), findsNothing);
    expect(find.byKey(HomeKey.transitCard('evt-moon')), findsOneWidget);
    expect(find.byKey(HomeKey.transitCard('evt-sun')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('keeps cached cards visible while the feed refreshes', (
    tester,
  ) async {
    _setViewport(tester);
    final repository = FakeTransitRepository();
    await tester.pumpWidget(_harness(repository));
    await tester.pumpAndSettle();

    final bloc = tester
        .element(find.byKey(HomeKey.transitOverviewBanner))
        .read<HomeTransitBloc>();
    final gate = Completer<void>();
    repository
      ..events = [
        FakeTransitRepository.defaultEvents.first.copyWith(id: 'evt-new'),
      ]
      ..aspects = const []
      ..pendingLoad = gate.future;

    final refreshing = bloc.stream.firstWhere(
      (state) => state.status == AppBlocStatus.refreshing,
    );
    bloc.add(const HomeTransitEvent.refreshed(AstrologyMode.western));
    await refreshing;
    await tester.pump();

    expect(find.byKey(HomeKey.transitCardPlaceholder(0)), findsNothing);
    expect(find.byKey(HomeKey.transitCard('evt-moon')), findsOneWidget);
    expect(find.byKey(HomeKey.transitCard('evt-new')), findsNothing);

    gate.complete();
    await tester.pumpAndSettle();

    expect(find.byKey(HomeKey.transitCard('evt-moon')), findsNothing);
    expect(find.byKey(HomeKey.transitCard('evt-new')), findsOneWidget);
  });

  testWidgets('opens and dismisses the selected event detail sheet', (
    tester,
  ) async {
    _setViewport(tester);
    await tester.pumpWidget(
      _harness(FakeTransitRepository(), theme: AppTheme.western),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(HomeKey.transitCard('evt-moon')));
    await tester.pumpAndSettle();

    expect(find.byKey(HomeKey.transitDetailSheet), findsOneWidget);
    expect(
      tester.widget<Text>(find.byKey(HomeKey.transitDetailTitle)).data,
      'Moon in Taurus',
    );
    expect(find.byKey(HomeKey.transitDetailDescription), findsNothing);
    await tester.tap(find.byKey(AppParchmentSheetKey.closeButton));
    await tester.pumpAndSettle();
    expect(find.byKey(HomeKey.transitDetailSheet), findsNothing);
    expect(find.byKey(HomeKey.transitCard('evt-moon')), findsOneWidget);
  });

  testWidgets(
    'renders the Saturn-Moon Markdown on a full-width parchment sheet',
    (tester) async {
      _setViewport(tester);
      tester.view.physicalSize = const Size(1024, 844);
      final aspect = FakeTransitRepository.saturnMoonAspect;
      await tester.pumpWidget(
        _harness(
          FakeTransitRepository(events: const [], aspects: [aspect]),
          theme: AppTheme.vedic,
          locale: const Locale('vi'),
        ),
      );
      await tester.pumpAndSettle();

      await tester.ensureVisible(
        find.byKey(HomeKey.transitAspectCard(aspect.identityKey)),
      );
      await tester.tap(
        find.byKey(HomeKey.transitAspectCard(aspect.identityKey)),
      );
      await tester.pumpAndSettle();

      final expectedWidth =
          tester.view.physicalSize.width / tester.view.devicePixelRatio;
      expect(
        tester.getSize(find.byKey(HomeKey.transitDetailSheet)).width,
        expectedWidth,
      );
      expect(
        tester
            .widget<AstaraMarkdown>(
              find.byKey(HomeKey.transitDetailDescription),
            )
            .data,
        FakeTransitRepository.saturnMoonAspectDescription,
      );
      expect(
        tester.getSize(find.byKey(AppParchmentSheetKey.parchment)).width,
        expectedWidth,
      );
      expect(find.byKey(AppParchmentSheetKey.scrollable), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('parchment Markdown preserves uniform heading typography', (
    tester,
  ) async {
    _setViewport(tester);
    await tester.pumpWidget(
      ScreenUtilPlusInit(
        designSize: const Size(390, 844),
        builder: (context, _) => MaterialApp(
          theme: AppTheme.western,
          home: RepaintBoundary(
            key: _captureBoundary,
            child: Scaffold(
              body: TransitDetailBottomSheet(
                title: 'A steady rhythm',
                timing: 'Today',
                onClose: () {},
                aspect: const TransitAspect(
                  description: '# Firstheading\n\n#### Fourthheading',
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final root = tester.element(find.byKey(HomeKey.transitDetailDescription));
    final headings = markdownTextSamples(
      tester,
      HomeKey.transitDetailDescription,
      background: const Color(0xFFF5E9D6),
    ).where((sample) => sample.text.contains('heading'));
    expect(headings, hasLength(2));
    for (final sample in headings) {
      expect(
        sample.style.fontSize,
        root.textTheme.body.text3.semibold.fontSize,
      );
    }
    final heading = (root.widget as AstaraMarkdown).styleSheet!.heading!;
    for (var level = 1; level <= 6; level++) {
      expect(
        heading.levelPaddings?[level] ?? heading.padding ?? EdgeInsets.zero,
        EdgeInsets.zero,
      );
    }
    await tester.runAsync(
      () => captureUiEvidence(
        tester,
        _captureBoundary,
        screen: 'home-transit-parchment',
        state: 'preserved-heading-metrics',
        locale: 'en',
        theme: 'western',
      ),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('names the planet and its position from the feed, not from '
      'placeholder copy', (tester) async {
    _setViewport(tester);

    await tester.pumpWidget(_harness(FakeTransitRepository()));
    await tester.pumpAndSettle();

    expect(
      tester
          .widget<Text>(find.byKey(HomeKey.transitCardTitle('evt-moon')))
          .data,
      'Moon in Rohini (Growth & Fertility)',
      reason: 'a nakshatra change is placed by its nakshatra',
    );
    expect(
      tester.widget<Text>(find.byKey(HomeKey.transitCardTitle('evt-sun'))).data,
      'Sun in Kanya',
      reason: 'a sign change is placed by its sign',
    );
    expect(
      tester
          .widget<Text>(find.byKey(HomeKey.transitCardSubtitle('evt-moon')))
          .data,
      'Entering a new nakshatra',
    );
  });

  testWidgets('reads a nakshatra move in vedic terms, which is where the '
      'concept comes from', (tester) async {
    _setViewport(tester);

    await tester.pumpWidget(
      _harness(FakeTransitRepository(), theme: AppTheme.vedic),
    );
    await tester.pumpAndSettle();

    expect(
      tester
          .widget<Text>(find.byKey(HomeKey.transitCardTitle('evt-moon')))
          .data,
      'Moon in Rohini (Growth & Fertility)',
    );
    expect(
      tester
          .widget<Text>(find.byKey(HomeKey.transitCardSubtitle('evt-moon')))
          .data,
      'Entering a new nakshatra',
    );
  });

  testWidgets('places a nakshatra move by its sign in western mode, which '
      'has no nakshatra to name', (tester) async {
    _setViewport(tester);

    await tester.pumpWidget(
      _harness(FakeTransitRepository(), theme: AppTheme.western),
    );
    await tester.pumpAndSettle();

    expect(
      tester
          .widget<Text>(find.byKey(HomeKey.transitCardTitle('evt-moon')))
          .data,
      'Moon in Taurus',
    );
    expect(
      tester
          .widget<Text>(find.byKey(HomeKey.transitCardSubtitle('evt-moon')))
          .data,
      'Moving through Taurus',
    );
  });

  testWidgets('reports the event occurrence time', (tester) async {
    _setViewport(tester);
    final repository = FakeTransitRepository(
      events: [
        TransitEvent(
          id: 'evt-soon',
          planet: AstrologyPlanet.mercury,
          type: TransitEventType.direct,
          sign: ZodiacSign.leo,
          nakshatra: 'Magha',
          occursAt: DateTime(2026, 9, 21, 13, 42),
        ),
      ],
    );

    await tester.pumpWidget(_harness(repository));
    await tester.pumpAndSettle();

    expect(
      tester
          .widget<Text>(find.byKey(HomeKey.transitCardTiming('evt-soon')))
          .data,
      '01:42 PM',
    );
  });

  testWidgets('renders AM/PM for Vietnamese occurrence time', (tester) async {
    _setViewport(tester);
    final repository = FakeTransitRepository(
      events: [
        TransitEvent(
          id: 'evt-vietnamese-time',
          planet: AstrologyPlanet.mercury,
          type: TransitEventType.direct,
          sign: ZodiacSign.leo,
          nakshatra: 'Magha',
          occursAt: DateTime(2026, 9, 21, 13, 42),
        ),
      ],
    );

    await tester.pumpWidget(_harness(repository, locale: const Locale('vi')));
    await tester.pumpAndSettle();

    expect(
      tester
          .widget<Text>(
            find.byKey(HomeKey.transitCardTiming('evt-vietnamese-time')),
          )
          .data,
      '01:42 PM',
    );
    await captureUiEvidence(
      tester,
      _captureBoundary,
      screen: 'home-transit-overview',
      state: 'vietnamese-time',
      locale: 'vi',
      theme: 'vedic',
    );
  });

  testWidgets('shows shimmer on the first frame before the request starts', (
    tester,
  ) async {
    _setViewport(tester);
    final gate = Completer<void>();
    final repository = FakeTransitRepository()..pendingLoad = gate.future;

    await tester.pumpWidget(_harness(repository));
    expect(find.byKey(HomeKey.transitOverviewBanner), findsOneWidget);
    expect(find.byKey(HomeKey.transitCardPlaceholder(0)), findsOneWidget);

    gate.complete();
    await tester.pump();
  }, timeout: const Timeout(Duration(seconds: 10)));

  testWidgets('empty feed shows a localized message and retry loads rows', (
    tester,
  ) async {
    _setViewport(tester);
    final repository = FakeTransitRepository(events: [], aspects: []);

    await tester.pumpWidget(_harness(repository, locale: const Locale('vi')));
    await tester.pumpAndSettle();

    expect(find.byKey(HomeKey.transitOverviewBanner), findsOneWidget);
    expect(find.byKey(HomeKey.transitCardPlaceholder(0)), findsNothing);
    expect(
      tester.widget<Text>(find.byKey(HomeKey.transitStatusMessage)).data,
      'Hiện chưa có vận trình nào. Hãy thử tải lại sau.',
    );
    expect(find.byKey(HomeKey.transitRetryButton), findsOneWidget);

    repository.events = FakeTransitRepository.defaultEvents;
    final gate = Completer<void>();
    repository.pendingLoad = gate.future;
    await tester.tap(find.byKey(HomeKey.transitRetryButton));
    await tester.pump();
    expect(find.byKey(HomeKey.transitCardPlaceholder(0)), findsOneWidget);
    gate.complete();
    await tester.pumpAndSettle();

    expect(repository.loadCallCount, 2);
    expect(find.byKey(HomeKey.transitStatusMessage), findsNothing);
    expect(find.byKey(HomeKey.transitRetryButton), findsNothing);
    expect(find.byKey(HomeKey.transitCard('evt-moon')), findsOneWidget);
    expect(tester.takeException(), isNull);
  }, timeout: const Timeout(Duration(seconds: 10)));

  testWidgets('retry uses the current Vedic mode and fits a narrow Vietnamese '
      'screen at large text scale', (tester) async {
    _setViewport(tester);
    tester.view.physicalSize = const Size(320, 600);
    final repository = FakeTransitRepository(events: [], aspects: []);

    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(
          size: Size(320, 600),
          textScaler: TextScaler.linear(1.6),
        ),
        child: _harness(
          repository,
          theme: AppTheme.vedic,
          locale: const Locale('vi'),
          requestMode: AstrologyMode.vedic,
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byKey(HomeKey.transitStatusMessage), findsOneWidget);

    await tester.tap(find.byKey(HomeKey.transitRetryButton));
    await tester.pumpAndSettle();

    expect(repository.lastRequestedMode, AstrologyMode.vedic);
    expect(repository.loadCallCount, 2);
    expect(tester.takeException(), isNull);
  }, timeout: const Timeout(Duration(seconds: 10)));

  testWidgets('failure shows a message and retry replaces it with cards', (
    tester,
  ) async {
    _setViewport(tester);
    final repository = FakeTransitRepository()
      ..failure = const AppFailure(AppFailureReason.network);

    await tester.pumpWidget(_harness(repository));
    for (var attempt = 0; attempt < 20; attempt++) {
      await tester.pump(const Duration(milliseconds: 50));
      if (find.byKey(HomeKey.transitRetryButton).evaluate().isNotEmpty) break;
    }

    expect(find.byKey(HomeKey.transitOverviewBanner), findsOneWidget);
    expect(find.byKey(HomeKey.transitCardPlaceholder(0)), findsNothing);
    expect(
      tester.widget<Text>(find.byKey(HomeKey.transitStatusMessage)).data,
      "We couldn't load the transit overview. Please try again.",
    );
    expect(find.byKey(HomeKey.transitRetryButton), findsOneWidget);

    repository.failure = null;
    final gate = Completer<void>();
    repository.pendingLoad = gate.future;
    await tester.tap(find.byKey(HomeKey.transitRetryButton));
    await tester.pump();
    expect(find.byKey(HomeKey.transitCardPlaceholder(0)), findsOneWidget);
    gate.complete();
    await tester.pumpAndSettle();

    expect(repository.loadCallCount, 2);
    expect(find.byKey(HomeKey.transitStatusMessage), findsNothing);
    expect(find.byKey(HomeKey.transitRetryButton), findsNothing);
    expect(find.byKey(HomeKey.transitCard('evt-moon')), findsOneWidget);
    expect(tester.takeException(), isNull);
  }, timeout: const Timeout(Duration(seconds: 10)));

  group('aspect rows', () {
    // The pair plus its exact moment, matching TransitAspect.identityKey —
    // pairKey alone would collide two windows of the same pair.
    const oppositionId = 'Moon:Mercury:7th House:2026-09-21T02:50:00.000Z';
    const sextileId = 'Mars:Venus:3rd House:2026-09-21T06:42:00.000Z';

    testWidgets('qualifies Western card and detail labels as Drishti-derived', (
      tester,
    ) async {
      _setViewport(tester);
      await tester.pumpWidget(
        _harness(FakeTransitRepository(), theme: AppTheme.western),
      );
      await tester.pumpAndSettle();

      final title = tester
          .widget<Text>(
            find.byKey(HomeKey.transitAspectCardTitle(oppositionId)),
          )
          .data!;
      expect(title.toLowerCase(), contains('drishti'));
      expect(title.indexOf('Moon'), lessThan(title.indexOf('Mercury')));
      expect(
        tester
            .widget<Text>(
              find.byKey(HomeKey.transitAspectCardSubtitle(oppositionId)),
            )
            .data,
        'Aries → Libra',
      );
      final timing = tester
          .widget<Text>(
            find.byKey(HomeKey.transitAspectCardTiming(oppositionId)),
          )
          .data!;
      expect(timing.toLowerCase(), contains('drishti'));
      expect(timing.toLowerCase(), contains('peak'));
      expect(timing.toLowerCase(), isNot(contains('exact')));

      await tester.tap(find.byKey(HomeKey.transitAspectCard(oppositionId)));
      await tester.pumpAndSettle();
      expect(
        tester.widget<Text>(find.byKey(HomeKey.transitDetailTitle)).data,
        title,
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('keeps provenance timing readable after same-mounted resize', (
      tester,
    ) async {
      _setViewport(tester);
      await tester.pumpWidget(
        _harness(
          FakeTransitRepository(events: const []),
          theme: AppTheme.western,
        ),
      );
      await tester.pumpAndSettle();
      final initialBloc = tester
          .element(find.byKey(HomeKey.transitOverviewBanner))
          .read<HomeTransitBloc>();
      for (final size in [
        const Size(390, 844),
        const Size(320, 844),
        const Size(844, 390),
      ]) {
        tester.view.physicalSize = size;
        await tester.pumpAndSettle();
        expect(
          tester
              .element(find.byKey(HomeKey.transitOverviewBanner))
              .read<HomeTransitBloc>(),
          same(initialBloc),
        );
        expect(
          tester
              .getTopLeft(
                find.byKey(HomeKey.transitAspectCardTiming(oppositionId)),
              )
              .dy,
          greaterThan(
            tester
                .getBottomLeft(
                  find.byKey(HomeKey.transitAspectCardSubtitle(oppositionId)),
                )
                .dy,
          ),
        );
        expect(tester.takeException(), isNull);
      }
    });

    for (final locale in ['en', 'fr', 'ja', 'ko']) {
      testWidgets(
        'keeps $locale Drishti qualification visible at narrow large text',
        (tester) async {
          _setViewport(tester);
          tester.view.physicalSize = const Size(320, 844);
          await tester.pumpWidget(
            _harness(
              FakeTransitRepository(events: const []),
              theme: AppTheme.western,
              locale: Locale(locale),
              textScale: 1.6,
            ),
          );
          await tester.pumpAndSettle();
          final titleFinder = find.byKey(
            HomeKey.transitAspectCardTitle(oppositionId),
          );
          final title = tester.widget<Text>(titleFinder);
          expect(title.maxLines, isNull);
          expect(title.overflow, isNot(TextOverflow.ellipsis));
          expect(
            title.data,
            contains(switch (locale) {
              'ja' => 'ドリシュティ',
              'ko' => '드리슈티',
              _ => 'Drishti',
            }),
          );
          final timing = tester.widget<Text>(
            find.byKey(HomeKey.transitAspectCardTiming(oppositionId)),
          );
          expect(timing.maxLines, isNull);
          expect(timing.overflow, isNot(TextOverflow.ellipsis));
          expect(
            tester
                .getTopLeft(
                  find.byKey(HomeKey.transitAspectCardTiming(oppositionId)),
                )
                .dy,
            greaterThan(tester.getBottomLeft(titleFinder).dy),
            reason:
                'narrow large-text timing follows the full qualified headline',
          );
          expect(tester.takeException(), isNull);
          await tester.runAsync(
            () => captureUiEvidence(
              tester,
              _captureBoundary,
              screen: 'home-aspect-card',
              state: 'qualified-large-text',
              locale: locale,
              theme: 'western',
            ),
          );
          await tester.tap(find.byKey(HomeKey.transitAspectCard(oppositionId)));
          await tester.pumpAndSettle();
          final detail = tester.widget<Text>(
            find.byKey(HomeKey.transitDetailTitle),
          );
          expect(detail.data, title.data);
          expect(detail.maxLines, isNull);
          expect(detail.overflow, isNot(TextOverflow.ellipsis));
          expect(tester.takeException(), isNull);
          await tester.runAsync(
            () => captureUiEvidence(
              tester,
              _captureBoundary,
              screen: 'home-aspect-detail',
              state: 'qualified-large-text',
              locale: locale,
              theme: 'western',
            ),
          );
        },
      );
    }

    testWidgets('names the aspect in western angular terms', (tester) async {
      _setViewport(tester);

      await tester.pumpWidget(
        _harness(FakeTransitRepository(), theme: AppTheme.western),
      );
      await tester.pumpAndSettle();

      expect(
        tester
            .widget<Text>(
              find.byKey(HomeKey.transitAspectCardTitle(oppositionId)),
            )
            .data,
        'Moon → Mercury: Drishti link (opposition-style)',
      );
      expect(
        tester
            .widget<Text>(
              find.byKey(HomeKey.transitAspectCardSubtitle(oppositionId)),
            )
            .data,
        'Aries → Libra',
      );
    });

    testWidgets('says "Peak", never "Exact", in western mode — the timestamp '
        'is the exact Drishti moment, not a western calculation', (
      tester,
    ) async {
      _setViewport(tester);

      await tester.pumpWidget(
        _harness(FakeTransitRepository(), theme: AppTheme.western),
      );
      await tester.pumpAndSettle();

      final timing = tester
          .widget<Text>(
            find.byKey(HomeKey.transitAspectCardTiming(oppositionId)),
          )
          .data;
      expect(timing, 'Drishti peak: 09:50 AM');
      expect(timing, isNot(contains('Exact')));
    });

    testWidgets('names the Drishti house in vedic mode, with a correct '
        'English ordinal', (tester) async {
      _setViewport(tester);

      await tester.pumpWidget(
        _harness(FakeTransitRepository(), theme: AppTheme.vedic),
      );
      await tester.pumpAndSettle();

      expect(
        tester
            .widget<Text>(
              find.byKey(HomeKey.transitAspectCardTitle(oppositionId)),
            )
            .data,
        "Moon's 7th Drishti to Mercury",
      );
      expect(
        tester
            .widget<Text>(find.byKey(HomeKey.transitAspectCardTitle(sextileId)))
            .data,
        // The regression this guards: naive interpolation renders "3th".
        startsWith("Mars's 3rd Drishti to"),
      );
      expect(
        tester
            .widget<Text>(
              find.byKey(HomeKey.transitAspectCardSubtitle(oppositionId)),
            )
            .data,
        'Moon in Mesha · Mercury in Tula',
        reason: 'drishti is directional, so each planet gets its own sign',
      );
      expect(
        tester
            .widget<Text>(
              find.byKey(HomeKey.transitAspectCardTiming(oppositionId)),
            )
            .data,
        'Exact at 09:50 AM',
      );
    });

    testWidgets('marks a retrograde planet with ℞', (tester) async {
      _setViewport(tester);

      await tester.pumpWidget(
        _harness(FakeTransitRepository(), theme: AppTheme.western),
      );
      await tester.pumpAndSettle();

      expect(
        tester
            .widget<Text>(find.byKey(HomeKey.transitAspectCardTitle(sextileId)))
            .data,
        'Mars → Venus ℞: Drishti link (sextile-style)',
        reason: 'only the retrograde side of the pair is marked',
      );
    });

    testWidgets('translates western aspect copy, planets and signs into '
        'Vietnamese', (tester) async {
      _setViewport(tester);

      await tester.pumpWidget(
        _harness(
          FakeTransitRepository(),
          theme: AppTheme.western,
          locale: const Locale('vi'),
        ),
      );
      await tester.pumpAndSettle();

      expect(
        tester
            .widget<Text>(
              find.byKey(HomeKey.transitAspectCardTitle(oppositionId)),
            )
            .data,
        'Mặt Trăng → Sao Thủy: Liên kết Drishti (kiểu đối đỉnh)',
      );
      expect(
        tester
            .widget<Text>(
              find.byKey(HomeKey.transitAspectCardSubtitle(oppositionId)),
            )
            .data,
        'Bạch Dương → Thiên Bình',
      );
      expect(
        tester
            .widget<Text>(
              find.byKey(HomeKey.transitAspectCardTiming(oppositionId)),
            )
            .data,
        startsWith('Đỉnh Drishti:'),
      );
    });

    testWidgets('translates vedic aspect copy into Vietnamese, with the '
        'ordinal carried by "thứ" rather than a suffix', (tester) async {
      _setViewport(tester);

      await tester.pumpWidget(
        _harness(
          FakeTransitRepository(),
          theme: AppTheme.vedic,
          locale: const Locale('vi'),
        ),
      );
      await tester.pumpAndSettle();

      expect(
        tester
            .widget<Text>(
              find.byKey(HomeKey.transitAspectCardTitle(oppositionId)),
            )
            .data,
        'Mặt Trăng chiếu Drishti thứ 7 tới Sao Thủy',
      );
      expect(
        tester
            .widget<Text>(
              find.byKey(HomeKey.transitAspectCardSubtitle(oppositionId)),
            )
            .data,
        'Mặt Trăng ở Mesha · Sao Thủy ở Tula',
      );
      expect(
        tester
            .widget<Text>(
              find.byKey(HomeKey.transitAspectCardTiming(oppositionId)),
            )
            .data,
        startsWith('Chính xác lúc'),
      );
    });

    testWidgets('translates the event rows too — the regression that left '
        '"Moon" and "Scorpio" untranslated in Vietnamese', (tester) async {
      _setViewport(tester);

      await tester.pumpWidget(
        _harness(
          FakeTransitRepository(),
          theme: AppTheme.western,
          locale: const Locale('vi'),
        ),
      );
      await tester.pumpAndSettle();

      expect(
        tester
            .widget<Text>(find.byKey(HomeKey.transitCardTitle('evt-sun')))
            .data,
        'Mặt Trời ở Xử Nữ',
      );
    });

    testWidgets('keeps the section when only aspects came back, since both '
        'kinds render under one heading', (tester) async {
      _setViewport(tester);

      await tester.pumpWidget(
        _harness(FakeTransitRepository(events: const [])),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(HomeKey.transitOverviewBanner), findsOneWidget);
      expect(
        find.byKey(HomeKey.transitAspectCard(oppositionId)),
        findsOneWidget,
      );
    });

    testWidgets('caps aspects independently of events, so a busy aspect '
        'window cannot crowd every event off the section', (tester) async {
      _setViewport(tester);
      final crowded = <TransitAspect>[
        for (var index = 0; index < 6; index++)
          FakeTransitRepository.defaultAspects.first.copyWith(
            pairKey: 'Pair:$index',
          ),
      ];

      await tester.pumpWidget(
        _harness(FakeTransitRepository(aspects: crowded)),
      );
      await tester.pumpAndSettle();

      expect(
        find.byKey(HomeKey.transitCard('evt-moon')),
        findsOneWidget,
        reason: 'events keep their own slots',
      );
      for (
        var index = 0;
        index < ITransitRepository.homeOverviewLimit;
        index++
      ) {
        expect(
          find.byKey(HomeKey.transitAspectCard(crowded[index].identityKey)),
          findsOneWidget,
        );
      }
      expect(
        find.byKey(HomeKey.transitAspectCard(crowded.last.identityKey)),
        findsNothing,
      );
    });
  });
}

void _setViewport(WidgetTester tester) {
  tester.view
    ..physicalSize = const Size(390, 844)
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

Widget _harness(
  FakeTransitRepository repository, {
  ThemeData? theme,
  Locale? locale,
  AstrologyMode requestMode = AstrologyMode.western,
  double textScale = 1,
}) {
  final router = GoRouter(
    navigatorKey: rootNavigatorKey,
    routes: [
      GoRoute(
        path: '/',
        builder: (context, state) => _homeContent(repository, requestMode),
      ),
    ],
  );
  addTearDown(router.dispose);
  return ScreenUtilPlusInit(
    designSize: const Size(390, 844),
    builder: (context, _) => MaterialApp.router(
      theme: const bool.fromEnvironment('CAPTURE_UI_EVIDENCE')
          ? (theme ?? AppTheme.vedic).copyWith(
              textTheme: (theme ?? AppTheme.vedic).textTheme.apply(
                fontFamilyFallback: const ['UiEvidenceFallback'],
              ),
            )
          : theme ?? AppTheme.vedic,
      locale: locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      routerConfig: router,
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(
          context,
        ).copyWith(textScaler: TextScaler.linear(textScale)),
        child: RepaintBoundary(
          key: _captureBoundary,
          child: const bool.fromEnvironment('CAPTURE_UI_EVIDENCE')
              ? DefaultTextStyle.merge(
                  style: const TextStyle(
                    fontFamilyFallback: ['UiEvidenceFallback'],
                  ),
                  child: child!,
                )
              : child!,
        ),
      ),
    ),
  );
}

Widget _homeContent(
  FakeTransitRepository repository,
  AstrologyMode requestMode,
) => RepaintBoundary(
  child: Scaffold(
    body: BlocProvider<HomeTransitBloc>(
      create: (_) =>
          HomeTransitBloc(repository)
            ..add(HomeTransitEvent.started(requestMode)),
      child: SingleChildScrollView(
        child: HomeTransitOverview(mode: requestMode),
      ),
    ),
  ),
);
