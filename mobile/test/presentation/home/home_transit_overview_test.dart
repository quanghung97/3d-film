import 'dart:async';

import 'package:lifelight/domain/astrology/entities/astrology_mode.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/app/router/app_router.dart';
import 'package:lifelight/core/network/api_exception.dart';
import 'package:lifelight/core/theme/app_theme.dart';
import 'package:lifelight/domain/astrology/entities/astrology_planet.dart';
import 'package:lifelight/domain/astrology/entities/zodiac_sign.dart';
import 'package:lifelight/domain/transit/entities/transit_aspect.dart';
import 'package:lifelight/domain/transit/entities/transit_event.dart';
import 'package:lifelight/domain/transit/i_transit_repository.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/nav_home/bloc/home_transit_bloc/home_transit_bloc.dart';
import 'package:lifelight/presentation/nav_home/keys/home_key.dart';
import 'package:lifelight/presentation/nav_home/widgets/home_transit_overview.dart';

import '../../support/fake_transit_repository.dart';

void main() {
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

  testWidgets('opens the selected event in a dismissible detail sheet with '
      'a reading based on its event type and sign', (tester) async {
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
    expect(
      tester.widget<Text>(find.byKey(HomeKey.transitDetailInterpretation)).data,
      contains('Moon'),
    );
    expect(
      tester.widget<Text>(find.byKey(HomeKey.transitDetailGuidance)).data,
      isNotEmpty,
    );
    await tester.tap(find.byKey(HomeKey.transitDetailClose));
    await tester.pumpAndSettle();
    expect(find.byKey(HomeKey.transitDetailSheet), findsNothing);
    expect(find.byKey(HomeKey.transitCard('evt-moon')), findsOneWidget);
  });

  testWidgets('reads the selected aspect as directional Drishti in Vedic '
      'mode, without pretending it is a western longitude aspect', (
    tester,
  ) async {
    _setViewport(tester);
    await tester.pumpWidget(
      _harness(FakeTransitRepository(), theme: AppTheme.vedic),
    );
    await tester.pumpAndSettle();
    final aspect = FakeTransitRepository.defaultAspects.first;

    await tester.ensureVisible(
      find.byKey(HomeKey.transitAspectCard(aspect.identityKey)),
    );
    await tester.tap(find.byKey(HomeKey.transitAspectCard(aspect.identityKey)));
    await tester.pumpAndSettle();

    expect(
      tester.widget<Text>(find.byKey(HomeKey.transitDetailTitle)).data,
      "Moon's 7th aspect on Mercury",
    );
    expect(
      tester.widget<Text>(find.byKey(HomeKey.transitDetailSummary)).data,
      contains('Aries'),
    );
    expect(
      tester.widget<Text>(find.byKey(HomeKey.transitDetailInterpretation)).data,
      contains('Mercury'),
    );
    expect(
      tester.widget<Text>(find.byKey(HomeKey.transitDetailTiming)).data,
      contains('Exact'),
    );
  });

  testWidgets('localizes the reading and keeps it scrollable at large text '
      'scale on a short screen', (tester) async {
    _setViewport(tester);
    tester.view.physicalSize = const Size(390, 600);
    await tester.pumpWidget(
      _harness(
        FakeTransitRepository(),
        theme: AppTheme.western,
        locale: const Locale('vi'),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(HomeKey.transitCard('evt-sun')));
    await tester.pumpAndSettle();

    expect(
      tester.widget<Text>(find.byKey(HomeKey.transitDetailTitle)).data,
      'Mặt Trời ở Xử Nữ',
    );
    expect(
      tester.widget<Text>(find.byKey(HomeKey.transitDetailInterpretation)).data,
      contains('Mặt Trời'),
    );
    expect(find.byKey(HomeKey.transitDetailScrollable), findsOneWidget);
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
      'Moon in Rohini',
      reason: 'a nakshatra change is placed by its nakshatra',
    );
    expect(
      tester.widget<Text>(find.byKey(HomeKey.transitCardTitle('evt-sun'))).data,
      'Sun in Virgo',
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
      'Moon in Rohini',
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
      '1:42\u202fPM',
    );
  });

  testWidgets('hides the whole section on an empty feed, so Home does not '
      'carry a heading with nothing under it', (tester) async {
    _setViewport(tester);

    await tester.pumpWidget(
      _harness(FakeTransitRepository(events: const [], aspects: const [])),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(HomeKey.transitOverviewBanner), findsNothing);
    expect(find.byKey(HomeKey.transitCardPlaceholder(0)), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('hides the section when the feed fails, rather than showing an '
      'error where a reading belongs', (tester) async {
    _setViewport(tester);
    final repository = FakeTransitRepository()
      ..failure = ApiException.customError(errorMessage: 'boom');

    await tester.pumpWidget(_harness(repository));
    // The placeholder shimmer repeats indefinitely until the async failure
    // lands; pumpAndSettle can time out before that transition is observed.
    for (var attempt = 0; attempt < 20; attempt++) {
      await tester.pump(const Duration(milliseconds: 50));
      if (find.byKey(HomeKey.transitOverviewBanner).evaluate().isEmpty) break;
    }

    expect(find.byKey(HomeKey.transitOverviewBanner), findsNothing);
    expect(tester.takeException(), isNull);
  });

  group('aspect rows', () {
    // The pair plus its exact moment, matching TransitAspect.identityKey —
    // pairKey alone would collide two windows of the same pair.
    const oppositionId = 'Moon:Mercury:7th House:2026-09-21T02:50:00.000Z';
    const sextileId = 'Mars:Venus:3rd House:2026-09-21T06:42:00.000Z';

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
        'Moon opposite Mercury',
      );
      expect(
        tester
            .widget<Text>(
              find.byKey(HomeKey.transitAspectCardSubtitle(oppositionId)),
            )
            .data,
        'Aries ↔ Libra',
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
      expect(timing, 'Peak at 9:50 AM');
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
        "Moon's 7th aspect on Mercury",
      );
      expect(
        tester
            .widget<Text>(find.byKey(HomeKey.transitAspectCardTitle(sextileId)))
            .data,
        // The regression this guards: naive interpolation renders "3th".
        startsWith("Mars's 3rd aspect on"),
      );
      expect(
        tester
            .widget<Text>(
              find.byKey(HomeKey.transitAspectCardSubtitle(oppositionId)),
            )
            .data,
        'Moon in Aries · Mercury in Libra',
        reason: 'drishti is directional, so each planet gets its own sign',
      );
      expect(
        tester
            .widget<Text>(
              find.byKey(HomeKey.transitAspectCardTiming(oppositionId)),
            )
            .data,
        'Exact at 9:50 AM',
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
        'Mars sextile Venus ℞',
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
        'Mặt Trăng đối đỉnh Sao Thủy',
      );
      expect(
        tester
            .widget<Text>(
              find.byKey(HomeKey.transitAspectCardSubtitle(oppositionId)),
            )
            .data,
        'Bạch Dương ↔ Thiên Bình',
      );
      expect(
        tester
            .widget<Text>(
              find.byKey(HomeKey.transitAspectCardTiming(oppositionId)),
            )
            .data,
        startsWith('Mạnh nhất lúc'),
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
        'Mặt Trăng chiếu Sao Thủy theo góc chiếu thứ 7',
      );
      expect(
        tester
            .widget<Text>(
              find.byKey(HomeKey.transitAspectCardSubtitle(oppositionId)),
            )
            .data,
        'Mặt Trăng ở Bạch Dương · Sao Thủy ở Thiên Bình',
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
}) => ScreenUtilPlusInit(
  designSize: const Size(390, 844),
  builder: (context, _) => MaterialApp(
    theme: theme ?? AppTheme.vedic,
    locale: locale,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    navigatorKey: rootNavigatorKey,
    home: Scaffold(
      body: BlocProvider<HomeTransitBloc>(
        create: (_) =>
            HomeTransitBloc(repository)
              ..add(const HomeTransitEvent.started(AstrologyMode.western)),
        child: const SingleChildScrollView(child: HomeTransitOverview()),
      ),
    ),
  ),
);
