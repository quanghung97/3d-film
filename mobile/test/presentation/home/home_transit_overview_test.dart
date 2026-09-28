import 'dart:async';

import 'package:lifelight/domain/core/failures/app_failure.dart';
import 'package:lifelight/domain/core/failures/app_failure_reason.dart';
import 'package:lifelight/domain/astrology/entities/astrology_mode.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/app/router/app_router.dart';
import 'package:lifelight/core/bloc/app_bloc_status.dart';
import 'package:lifelight/core/theme/app_theme.dart';
import 'package:lifelight/domain/astrology/entities/astrology_planet.dart';
import 'package:lifelight/domain/astrology/entities/zodiac_sign.dart';
import 'package:lifelight/domain/transit/entities/transit_aspect.dart';
import 'package:lifelight/domain/transit/entities/transit_event.dart';
import 'package:lifelight/domain/transit/entities/western_equivalent_aspect_type.dart';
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

  testWidgets(
    'a sign-only detail reads naturally without technical mode labels '
    'or repeating the headline',
    (tester) async {
      _setViewport(tester);
      await tester.pumpWidget(
        _harness(FakeTransitRepository(), theme: AppTheme.western),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(HomeKey.transitCard('evt-moon')));
      await tester.pumpAndSettle();

      final summary = tester
          .widget<Text>(find.byKey(HomeKey.transitDetailSummary))
          .data!;
      final reading = tester
          .widget<Text>(find.byKey(HomeKey.transitDetailInterpretation))
          .data!;
      final guidance = tester
          .widget<Text>(find.byKey(HomeKey.transitDetailGuidance))
          .data!;
      expect(summary, contains('Taurus'));
      expect(summary, isNot(contains('recorded')));
      // The Moon's focus phrase, read from the bundle rather than pinned to a
      // literal: this spec is about the reading staying plain-spoken and not
      // echoing the headline, so a copy reword should not fail it.
      final l10n = AppLocalizations.of(
        tester.element(find.byKey(HomeKey.transitDetailInterpretation)),
      )!;
      expect(reading, contains(l10n.transitDetailFocusMoon));
      expect(reading, isNot(contains('Rohini')));
      expect(reading.toLowerCase(), isNot(contains('western')));
      expect(reading.toLowerCase(), isNot(contains('calculated')));
      expect(reading, isNot(contains(summary)));
      expect(guidance.toLowerCase(), contains('notice'));
    },
  );

  testWidgets('Vedic detail uses reported nakshatra, ruler and pada without '
      'inventing their meanings', (tester) async {
    _setViewport(tester);
    final event = FakeTransitRepository.defaultEvents.first.copyWith(
      fromPosition: 'Krittika',
      ruler: AstrologyPlanet.moon,
      division: 2,
    );
    await tester.pumpWidget(
      _harness(
        FakeTransitRepository(events: [event], aspects: const []),
        theme: AppTheme.vedic,
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(HomeKey.transitCard(event.id)));
    await tester.pumpAndSettle();

    final reading = tester
        .widget<Text>(find.byKey(HomeKey.transitDetailInterpretation))
        .data!;
    expect(reading, contains('Rohini'));
    expect(reading, contains('Krittika'));
    expect(reading, contains('Pada 2'));
    expect(reading, contains('Moon'));
    expect(reading, isNot(contains('themes of Krittika')));
    expect(reading, isNot(contains('themes of Rohini')));
    expect(reading.toLowerCase(), isNot(contains('in a vedic reading')));
    expect(tester.takeException(), isNull);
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
      "Moon's 7th Drishti to Mercury",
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

  testWidgets('aspect reading stays approachable in either mode', (
    tester,
  ) async {
    _setViewport(tester);
    final aspect = FakeTransitRepository.defaultAspects.first;
    for (final western in [true, false]) {
      await tester.pumpWidget(
        _harness(
          FakeTransitRepository(events: const []),
          theme: western ? AppTheme.western : AppTheme.vedic,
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

      final reading = tester
          .widget<Text>(find.byKey(HomeKey.transitDetailInterpretation))
          .data!;
      final guidance = tester
          .widget<Text>(find.byKey(HomeKey.transitDetailGuidance))
          .data!;
      if (western) {
        expect(reading, contains('Moon'));
        expect(reading, contains('Mercury'));
        final l10n = AppLocalizations.of(
          tester.element(find.byKey(HomeKey.transitDetailInterpretation)),
        )!;
        expect(reading, contains(l10n.transitDetailFocusMoon));
        expect(reading, contains(l10n.transitDetailFocusMercury));
        expect(reading, isNot(contains('This could be a chance to notice')));
        expect(reading.toLowerCase(), isNot(contains('western')));
        expect(reading.toLowerCase(), isNot(contains('drishti')));
        expect(reading, isNot(contains('exact')));
        expect(guidance.toLowerCase(), isNot(contains('western')));
        expect(guidance, contains('Moon'));
        expect(guidance, contains('Mercury'));
        final method = tester
            .widget<Text>(find.byKey(HomeKey.transitDetailMethodNote))
            .data!;
        expect(method, contains('Drishti'));
        expect(method, contains('Western'));
        expect(method, contains('longitude'));
      } else {
        expect(reading, contains('7th'));
        expect(reading, contains('Moon'));
        expect(guidance, contains('Moon'));
        expect(guidance, contains('Mercury'));
        expect(find.byKey(HomeKey.transitDetailMethodNote), findsNothing);
      }
      await tester.tap(find.byKey(HomeKey.transitDetailClose));
      await tester.pumpAndSettle();
    }
  });

  testWidgets(
    'Jupiter casting the ninth Drishti on Moon reads as a relationship '
    'between perspective and feelings, not generic balance',
    (tester) async {
      _setViewport(tester);
      final aspect = FakeTransitRepository.defaultAspects.first.copyWith(
        pairKey: 'Jupiter:Moon:9th House',
        aspectingPlanet: AstrologyPlanet.jupiter,
        aspectedPlanet: AstrologyPlanet.moon,
        aspectHouse: 9,
        westernEquivalentAspectType: WesternEquivalentAspectType.trine,
      );
      await tester.pumpWidget(
        _harness(
          FakeTransitRepository(events: const [], aspects: [aspect]),
          theme: AppTheme.western,
          locale: const Locale('vi'),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(
        find.byKey(HomeKey.transitAspectCard(aspect.identityKey)),
      );
      await tester.pumpAndSettle();

      final reading = tester
          .widget<Text>(find.byKey(HomeKey.transitDetailInterpretation))
          .data!;
      final guidance = tester
          .widget<Text>(find.byKey(HomeKey.transitDetailGuidance))
          .data!;
      expect(reading, contains('Sao Mộc'));
      expect(reading, contains('Mặt Trăng'));
      expect(reading, contains('góc nhìn'));
      expect(reading, contains('cảm xúc'));
      expect(reading, contains('Bạch Dương'));
      expect(reading, contains('Thiên Bình'));
      expect(guidance, contains('góc nhìn'));
      expect(guidance, contains('cảm xúc'));
      expect(guidance, isNot(contains('cân bằng hoặc điều chỉnh')));
      expect(find.byKey(HomeKey.transitDetailMethodNote), findsOneWidget);
    },
  );

  testWidgets('a missing nakshatra falls back instead of naming the sign as '
      'the nakshatra', (tester) async {
    _setViewport(tester);
    final event = FakeTransitRepository.defaultEvents.first.copyWith(
      nakshatra: '',
      fromPosition: 'Krittika',
    );
    await tester.pumpWidget(
      _harness(
        FakeTransitRepository(events: [event], aspects: const []),
        theme: AppTheme.vedic,
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(HomeKey.transitCard(event.id)));
    await tester.pumpAndSettle();

    final reading = tester
        .widget<Text>(find.byKey(HomeKey.transitDetailInterpretation))
        .data!;
    expect(reading, isNot(contains('nakshatra Taurus')));
    expect(reading, isNot(contains('from Krittika to Taurus')));
    expect(tester.takeException(), isNull);
  });

  testWidgets('the same planet pair with a different aspect does not reuse '
      'the ninth-house Jupiter–Moon reading', (tester) async {
    _setViewport(tester);
    final aspect = FakeTransitRepository.defaultAspects.first.copyWith(
      pairKey: 'Jupiter:Moon:5th House',
      aspectingPlanet: AstrologyPlanet.jupiter,
      aspectedPlanet: AstrologyPlanet.moon,
      aspectHouse: 5,
      westernEquivalentAspectType: WesternEquivalentAspectType.trine,
    );
    await tester.pumpWidget(
      _harness(
        FakeTransitRepository(events: const [], aspects: [aspect]),
        theme: AppTheme.vedic,
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(HomeKey.transitAspectCard(aspect.identityKey)));
    await tester.pumpAndSettle();

    final reading = tester
        .widget<Text>(find.byKey(HomeKey.transitDetailInterpretation))
        .data!;
    expect(reading, contains('5th'));
    expect(reading, isNot(contains('ninth')));
    expect(find.byKey(HomeKey.transitDetailMethodNote), findsNothing);
  });

  testWidgets('does not explain an equivalent angle when the feed has none', (
    tester,
  ) async {
    _setViewport(tester);
    final aspect = FakeTransitRepository.defaultAspects.first.copyWith(
      westernEquivalentAspectType: WesternEquivalentAspectType.unknown,
    );
    await tester.pumpWidget(
      _harness(
        FakeTransitRepository(events: const [], aspects: [aspect]),
        theme: AppTheme.western,
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(HomeKey.transitAspectCard(aspect.identityKey)));
    await tester.pumpAndSettle();

    expect(find.byKey(HomeKey.transitDetailMethodNote), findsNothing);
    expect(
      tester.widget<Text>(find.byKey(HomeKey.transitDetailInterpretation)).data,
      isNot(contains('calculated')),
    );
    expect(tester.takeException(), isNull);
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
    final reading = tester
        .widget<Text>(find.byKey(HomeKey.transitDetailInterpretation))
        .data!;
    expect(reading.toLowerCase(), isNot(contains('phương tây')));
    expect(reading.toLowerCase(), isNot(contains('quy đổi')));
    expect(find.byKey(HomeKey.transitDetailScrollable), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'keeps Vietnamese aspect reading human and explains the method separately',
    (tester) async {
      _setViewport(tester);
      final aspect = FakeTransitRepository.defaultAspects.first;
      await tester.pumpWidget(
        _harness(
          FakeTransitRepository(events: const []),
          theme: AppTheme.western,
          locale: const Locale('vi'),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(
        find.byKey(HomeKey.transitAspectCard(aspect.identityKey)),
      );
      await tester.pumpAndSettle();

      final reading = tester
          .widget<Text>(find.byKey(HomeKey.transitDetailInterpretation))
          .data!;
      final guidance = tester
          .widget<Text>(find.byKey(HomeKey.transitDetailGuidance))
          .data!;
      expect(reading, contains('Mặt Trăng'));
      expect(reading.toLowerCase(), isNot(contains('phương tây')));
      expect(reading.toLowerCase(), isNot(contains('tương đương')));
      expect(guidance.toLowerCase(), isNot(contains('quy đổi')));
      expect(guidance, contains('Mặt Trăng'));
      expect(guidance, contains('Sao Thủy'));
      final method = tester
          .widget<Text>(find.byKey(HomeKey.transitDetailMethodNote))
          .data!;
      expect(method, contains('Drishti'));
      expect(method, contains('phương Tây'));
      expect(tester.takeException(), isNull);
    },
  );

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
        'Mặt Trăng chiếu Drishti thứ 7 tới Sao Thủy',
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
  AstrologyMode requestMode = AstrologyMode.western,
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
              ..add(HomeTransitEvent.started(requestMode)),
        child: SingleChildScrollView(
          child: HomeTransitOverview(mode: requestMode),
        ),
      ),
    ),
  ),
);
