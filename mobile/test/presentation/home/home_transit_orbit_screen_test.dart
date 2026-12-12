import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:astara/app/router/routes.dart';
import 'package:astara/core/bloc/auth/auth_bloc.dart';
import 'package:astara/core/theme/app_theme.dart';
import 'package:astara/domain/astrology/entities/astrology_mode.dart';
import 'package:astara/data/transit/models/responses/upcoming_transits_response.dart';
import 'package:astara/domain/transit/entities/upcoming_transit_timing.dart';
import 'package:astara/domain/conversation/entities/conversation_transit.dart';
import 'package:astara/domain/core/failures/app_failure.dart';
import 'package:astara/domain/core/failures/app_failure_reason.dart';
import 'package:astara/l10n/app_localizations.dart';
import 'package:astara/presentation/nav_conversation/conversation_detail/conversation_draft_args.dart';
import 'package:astara/presentation/nav_home/cubit/home_upcoming_transits_cubit.dart';
import 'package:astara/presentation/nav_home/home_transit_orbit_screen.dart';
import 'package:astara/presentation/nav_home/keys/home_key.dart';
import 'package:astara/presentation/notification/cubit/notification_badge_cubit.dart';

import '../../support/fake_transit_api.dart';
import '../../support/fake_transit_repository.dart';
import '../../support/fake_upcoming_transit_cache.dart';
import '../../support/home_dependencies_fixture.dart';
import '../../support/test_auth_bloc.dart';
import '../../support/upcoming_transit_fixtures.dart';

void main() {
  final transits = UpcomingTransitFixtures.transits;
  final soonest = transits.first;

  late FakeTransitRepository repository;

  setUp(() {
    repository = FakeTransitRepository();
  });

  testWidgets('fills the orbit area with a skeleton on the first load', (
    tester,
  ) async {
    final gate = Completer<void>();
    repository.pendingUpcoming = gate.future;
    await _pumpScreen(tester, repository);
    await tester.pump();

    expect(find.byKey(HomeKey.transitOrbitLoading), findsOneWidget);
    expect(find.byKey(HomeKey.transitOrbitSkeletonPlanet), findsOneWidget);
    expect(find.byKey(HomeKey.transitOrbitSkeletonDate), findsOneWidget);
    expect(find.byKey(HomeKey.transitOrbitSkeletonTitle), findsOneWidget);
    expect(find.byKey(HomeKey.transitOrbit), findsNothing);
    expect(
      find.byKey(HomeKey.transitOrbitBackdrop),
      findsOneWidget,
      reason: 'the sky stays behind the header while the transits load',
    );

    gate.complete();
    await tester.pumpAndSettle();
    expect(find.byKey(HomeKey.transitOrbitLoading), findsNothing);
    expect(find.byKey(HomeKey.transitOrbit), findsOneWidget);
  });

  testWidgets('draws the skeleton where the orbit lands', (tester) async {
    final gate = Completer<void>();
    repository.pendingUpcoming = gate.future;
    await _pumpScreen(tester, repository);
    await tester.pump();
    final planet = tester.getRect(
      find.byKey(HomeKey.transitOrbitSkeletonPlanet),
    );
    final date = tester.getTopLeft(
      find.byKey(HomeKey.transitOrbitSkeletonDate),
    );
    final title = tester.getTopLeft(
      find.byKey(HomeKey.transitOrbitSkeletonTitle),
    );

    gate.complete();
    await tester.pumpAndSettle();

    final realPlanet = tester.getRect(
      find.byKey(HomeKey.transitOrbitPlanet(soonest.planet.name)),
    );
    expect(
      (planet.center - realPlanet.center).distance,
      lessThan(8),
      reason: 'the placeholder planet sits on the planet',
    );
    expect(
      (date -
              tester.getTopLeft(
                find.byKey(HomeKey.transitOrbitSectionMonth(soonest.id)),
              ))
          .distance,
      lessThan(4),
    );
    expect(
      (title -
              tester.getTopLeft(
                find.byKey(HomeKey.transitOrbitSectionTitle(soonest.id)),
              ))
          .distance,
      lessThan(4),
    );
  });

  testWidgets('shows the cached orbit at once, without the skeleton', (
    tester,
  ) async {
    final gate = Completer<void>();
    repository.pendingUpcoming = gate.future;
    await _pumpScreen(
      tester,
      repository,
      cache: FakeUpcomingTransitCache({
        (_owner, AstrologyMode.western, 'en'): transits,
      }),
    );
    expect(find.byKey(HomeKey.transitOrbitLoading), findsNothing);

    await tester.pump();

    expect(find.byKey(HomeKey.transitOrbitLoading), findsNothing);
    expect(
      find.byKey(HomeKey.transitOrbitViewDetail(soonest.id)),
      findsOneWidget,
    );

    gate.complete();
    await tester.pumpAndSettle();
    expect(find.byKey(HomeKey.transitOrbitLoading), findsNothing);
  });

  testWidgets('a failed refresh keeps the cached orbit, with no error', (
    tester,
  ) async {
    repository.upcomingFailure = const AppFailure(AppFailureReason.network);
    await _pumpScreen(
      tester,
      repository,
      cache: FakeUpcomingTransitCache({
        (_owner, AstrologyMode.western, 'en'): transits,
      }),
    );
    await tester.pumpAndSettle();

    expect(
      find.byKey(HomeKey.transitOrbitViewDetail(soonest.id)),
      findsOneWidget,
    );
    expect(find.byKey(HomeKey.transitOrbitStatusMessage), findsNothing);
    expect(find.byKey(HomeKey.transitOrbitRetryButton), findsNothing);
  });

  testWidgets('focuses the first ongoing transit after a delayed fetch', (
    tester,
  ) async {
    final gate = Completer<void>();
    repository
      ..pendingUpcoming = gate.future
      ..upcoming = [
        transits[0].copyWith(timing: UpcomingTransitTiming.justHappened),
        transits[1].copyWith(timing: UpcomingTransitTiming.ongoing),
        transits[2].copyWith(timing: UpcomingTransitTiming.ongoing),
      ];
    await _pumpScreen(tester, repository);
    await tester.pump();
    expect(find.byKey(HomeKey.transitOrbitLoading), findsOneWidget);
    gate.complete();
    await tester.pumpAndSettle();
    expect(
      find.byKey(HomeKey.transitOrbitViewDetail(transits[1].id)),
      findsOneWidget,
    );
    expect(
      find.byKey(HomeKey.transitOrbitViewDetail(transits[0].id)),
      findsNothing,
    );
  });

  testWidgets('fresh timing corrects automatic cache focus', (tester) async {
    final gate = Completer<void>();
    repository
      ..pendingUpcoming = gate.future
      ..upcoming = [
        transits[0],
        transits[1].copyWith(timing: UpcomingTransitTiming.ongoing),
        transits[2],
      ];
    await _pumpScreen(
      tester,
      repository,
      cache: FakeUpcomingTransitCache({
        (_owner, AstrologyMode.western, 'en'): transits,
      }),
    );
    await tester.pump();
    expect(
      find.byKey(HomeKey.transitOrbitViewDetail(transits[0].id)),
      findsOneWidget,
    );
    gate.complete();
    await tester.pumpAndSettle();
    expect(
      find.byKey(HomeKey.transitOrbitViewDetail(transits[1].id)),
      findsOneWidget,
    );
  });

  testWidgets('cached ongoing focus appears before the fetch completes', (
    tester,
  ) async {
    final gate = Completer<void>();
    repository.pendingUpcoming = gate.future;
    final cached = [
      transits[0],
      transits[1].copyWith(timing: UpcomingTransitTiming.ongoing),
    ];
    await _pumpScreen(
      tester,
      repository,
      cache: FakeUpcomingTransitCache({
        (_owner, AstrologyMode.western, 'en'): cached,
      }),
    );
    await tester.pump();
    expect(
      find.byKey(HomeKey.transitOrbitViewDetail(transits[1].id)),
      findsOneWidget,
    );
    gate.complete();
    await tester.pumpAndSettle();
  });

  for (final interaction in ['tap', 'drag']) {
    testWidgets('cached item $interaction survives the upcoming refresh', (
      tester,
    ) async {
      final gate = Completer<void>();
      repository
        ..pendingUpcoming = gate.future
        ..upcoming = [
          transits[0].copyWith(timing: UpcomingTransitTiming.ongoing),
          ...transits.skip(1),
        ];
      await _pumpScreen(
        tester,
        repository,
        cache: FakeUpcomingTransitCache({
          (_owner, AstrologyMode.western, 'en'): transits,
        }),
      );
      await tester.pump();
      if (interaction == 'tap') {
        await tester.tap(
          find.byKey(HomeKey.transitOrbitSection(transits[1].id)),
        );
      } else {
        await tester.drag(
          find.byKey(HomeKey.transitOrbit),
          const Offset(0, -300),
        );
      }
      await tester.pumpAndSettle();
      gate.complete();
      await tester.pumpAndSettle();
      if (interaction == 'tap') {
        expect(
          tester.widget<Text>(find.byKey(HomeKey.transitOrbitDetailTitle)).data,
          transits[1].title,
        );
        await tester.tap(find.byKey(HomeKey.transitOrbitDetailBack));
        await tester.pumpAndSettle();
      }
      expect(
        find.byKey(
          HomeKey.transitOrbitViewDetail(
            interaction == 'tap' ? transits[0].id : transits[1].id,
          ),
        ),
        findsOneWidget,
      );
    });
  }

  testWidgets('focuses ongoing after filtering an unsupported planet', (
    tester,
  ) async {
    repository.upcoming = UpcomingTransitsResponse.fromJson({
      'cards': [
        FakeTransitApi.upcomingCardJson(id: 'unsupported', planet: 'Chiron')
          ..['timing'] = 'ongoing',
        FakeTransitApi.upcomingCardJson(id: 'past', planet: 'Sun')
          ..['timing'] = 'just_happened',
        FakeTransitApi.upcomingCardJson(id: 'ongoing', planet: 'Mars')
          ..['timing'] = 'ongoing',
      ],
    }).toEntities();
    await _pumpScreen(tester, repository);
    await tester.pumpAndSettle();
    expect(
      find.byKey(HomeKey.transitOrbitViewDetail('ongoing')),
      findsOneWidget,
    );
  });

  testWidgets('opens the orbit on the soonest transit', (tester) async {
    await _pumpScreen(tester, repository);
    await tester.pumpAndSettle();

    expect(find.byKey(HomeKey.transitOrbit), findsOneWidget);
    expect(
      find.byKey(HomeKey.transitOrbitViewDetail(soonest.id)),
      findsOneWidget,
    );
    expect(
      tester
          .widget<Text>(
            find.byKey(HomeKey.transitOrbitSectionTitle(soonest.id)),
          )
          .data,
      soonest.title,
    );
    expect(
      find.byKey(HomeKey.transitOrbitPlanet(soonest.planet.name)),
      findsOneWidget,
    );
    expect(find.byKey(HomeKey.transitOrbitStatusMessage), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('says the next three months hold no transits', (tester) async {
    repository.upcoming = const [];
    await _pumpScreen(tester, repository);
    await tester.pumpAndSettle();

    expect(find.byKey(HomeKey.transitOrbit), findsNothing);
    expect(
      tester.widget<Text>(find.byKey(HomeKey.transitOrbitStatusMessage)).data,
      'No major transits in the next 3 months.',
    );
    expect(find.byKey(HomeKey.transitOrbitRetryButton), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('says so in Vietnamese for a Vietnamese reader', (tester) async {
    repository.upcoming = const [];
    await _pumpScreen(tester, repository, locale: const Locale('vi'));
    await tester.pumpAndSettle();

    expect(
      tester.widget<Text>(find.byKey(HomeKey.transitOrbitStatusMessage)).data,
      'Không có vận trình lớn nào trong 3 tháng tới.',
    );
  });

  testWidgets('offers a retry after a failed load, which brings the orbit', (
    tester,
  ) async {
    repository.upcomingFailure = const AppFailure(AppFailureReason.network);
    await _pumpScreen(tester, repository);
    await tester.pumpAndSettle();

    expect(find.byKey(HomeKey.transitOrbit), findsNothing);
    expect(
      tester.widget<Text>(find.byKey(HomeKey.transitOrbitStatusMessage)).data,
      "We couldn't load your upcoming transits. Please try again.",
    );
    expect(find.byKey(HomeKey.transitOrbitRetryButton), findsOneWidget);

    repository.upcomingFailure = null;
    await tester.tap(find.byKey(HomeKey.transitOrbitRetryButton));
    await tester.pumpAndSettle();

    expect(repository.upcomingCallCount, 2);
    expect(find.byKey(HomeKey.transitOrbitStatusMessage), findsNothing);
    expect(
      find.byKey(HomeKey.transitOrbitViewDetail(soonest.id)),
      findsOneWidget,
    );
  });

  testWidgets('retry retains the rendered Vietnamese language', (tester) async {
    repository.upcomingFailure = const AppFailure(AppFailureReason.network);
    await _pumpScreen(tester, repository, locale: const Locale('vi'));
    await tester.pumpAndSettle();
    expect(repository.upcomingLanguages, ['vi']);
    repository.upcomingFailure = null;
    await tester.tap(find.byKey(HomeKey.transitOrbitRetryButton));
    await tester.pumpAndSettle();
    expect(repository.upcomingLanguages, ['vi', 'vi']);
    expect(
      find.byKey(HomeKey.transitOrbitViewDetail(soonest.id)),
      findsOneWidget,
    );
  });

  testWidgets('retry preserves the current chart cache context', (
    tester,
  ) async {
    repository.upcomingFailure = const AppFailure(AppFailureReason.network);
    final cubit = await _pumpScreen(
      tester,
      repository,
      contextKey: 'current-chart-context',
    );
    await tester.pumpAndSettle();
    expect(find.byKey(HomeKey.transitOrbitRetryButton), findsOneWidget);

    repository.upcomingFailure = null;
    await tester.tap(find.byKey(HomeKey.transitOrbitRetryButton));
    await tester.pumpAndSettle();
    await cubit.load(
      ownerUserId: _owner,
      mode: AstrologyMode.western,
      languageCode: 'en',
      contextKey: 'current-chart-context',
    );
    await tester.pump();

    expect(repository.upcomingCallCount, 2);
    expect(find.byKey(HomeKey.transitOrbit), findsOneWidget);
    expect(find.byKey(HomeKey.transitOrbitRetryButton), findsNothing);
  });

  testWidgets('a background refresh keeps the focused transit in view', (
    tester,
  ) async {
    final gate = Completer<void>();
    repository
      ..pendingUpcoming = gate.future
      // A sooner transit arrived since the list was cached.
      ..upcoming = [_newcomer, ...transits];
    await _pumpScreen(
      tester,
      repository,
      cache: FakeUpcomingTransitCache({
        (_owner, AstrologyMode.western, 'en'): transits,
      }),
    );
    await tester.pump();
    final orbit = find.byKey(HomeKey.transitOrbit);
    await tester.drag(orbit, const Offset(0, -300));
    await tester.pumpAndSettle();
    await tester.drag(orbit, const Offset(0, -300));
    await tester.pumpAndSettle();
    expect(
      find.byKey(HomeKey.transitOrbitViewDetail(transits[2].id)),
      findsOneWidget,
    );

    gate.complete();
    await tester.pumpAndSettle();

    expect(
      find.byKey(HomeKey.transitOrbitViewDetail(transits[2].id)),
      findsOneWidget,
      reason: 'the refresh must not turn the orbit under the reader',
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('a refresh without the focused transit stays as near as it can', (
    tester,
  ) async {
    final gate = Completer<void>();
    repository
      ..pendingUpcoming = gate.future
      ..upcoming = transits.sublist(0, 2);
    await _pumpScreen(
      tester,
      repository,
      cache: FakeUpcomingTransitCache({
        (_owner, AstrologyMode.western, 'en'): transits,
      }),
    );
    await tester.pump();
    final orbit = find.byKey(HomeKey.transitOrbit);
    await tester.drag(orbit, const Offset(0, -300));
    await tester.pumpAndSettle();
    await tester.drag(orbit, const Offset(0, -300));
    await tester.pumpAndSettle();

    gate.complete();
    await tester.pumpAndSettle();

    expect(
      find.byKey(HomeKey.transitOrbitViewDetail(transits[1].id)),
      findsOneWidget,
      reason: 'the focused transit is gone, so the orbit stops at the end',
    );
    expect(tester.takeException(), isNull);
  });

  group('asking from a transit', () {
    testWidgets(
      'offers every question and opens the draft with the selected one',
      (tester) async {
        final questions = ['What should I focus on?', 'How can I prepare?'];
        final card = FakeTransitApi.upcomingCardJson()
          ..['chatQuestions'] = questions;
        repository.upcoming = UpcomingTransitsResponse.fromJson({
          'cards': [card],
        }).toEntities();
        final drafts = <ConversationDraftArgs>[];
        await _pumpScreen(tester, repository, drafts: drafts);
        await tester.pumpAndSettle();
        await tester.tap(
          find.byKey(HomeKey.transitOrbitViewDetail(card['id'] as String)),
        );
        await tester.pumpAndSettle();
        for (final question in questions) {
          expect(
            find.byKey(HomeKey.transitOrbitDetailSuggestion(question)),
            findsOneWidget,
          );
          expect(
            tester
                .widget<Text>(
                  find.byKey(
                    HomeKey.transitOrbitDetailSuggestionText(question),
                  ),
                )
                .data,
            question,
          );
        }
        final description = tester.getRect(
          find.byKey(HomeKey.transitOrbitDetailDescription),
        );
        final askTitle = tester.getRect(
          find.byKey(HomeKey.transitOrbitDetailAskTitle),
        );
        final lastQuestion = tester.getRect(
          find.byKey(HomeKey.transitOrbitDetailSuggestion(questions.last)),
        );
        final astroNoteTitle = tester.getRect(
          find.byKey(HomeKey.transitOrbitDetailAstroNoteTitle),
        );
        final astroNote = tester.getRect(
          find.byKey(HomeKey.transitOrbitDetailAstroNote),
        );
        final milestones = tester.getRect(
          find.byKey(HomeKey.transitOrbitDetailEntry),
        );
        final ornament = tester.getRect(
          find.byKey(HomeKey.transitOrbitDetailAskOrnament),
        );
        expect(askTitle.top, greaterThan(description.bottom));
        expect(ornament.top, greaterThan(lastQuestion.bottom));
        expect(astroNoteTitle.top, greaterThan(ornament.bottom));
        expect(milestones.top, greaterThan(astroNote.bottom));
        await tester.ensureVisible(
          find.byKey(HomeKey.transitOrbitDetailSuggestion(questions.last)),
        );
        await tester.tap(
          find.byKey(HomeKey.transitOrbitDetailSuggestion(questions.last)),
        );
        await tester.pumpAndSettle();
        expect(drafts.single.question, questions.last);
        expect(drafts.single.transit!.eventId, card['id']);
        expect(drafts.single.quote, isNull);
      },
    );

    testWidgets('about the whole transit opens the draft on its suggested '
        'question', (tester) async {
      final drafts = <ConversationDraftArgs>[];
      await _pumpScreen(tester, repository, drafts: drafts);
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(HomeKey.transitOrbitViewDetail(soonest.id)));
      await tester.pumpAndSettle();
      await tester.ensureVisible(
        find.byKey(
          HomeKey.transitOrbitDetailSuggestion(soonest.chatQuestions.first),
        ),
      );
      await tester.tap(
        find.byKey(
          HomeKey.transitOrbitDetailSuggestion(soonest.chatQuestions.first),
        ),
      );
      await tester.pumpAndSettle();

      final args = drafts.single;
      expect(args.question, soonest.chatQuestions.first);
      expect(args.submitImmediately, isFalse);
      expect(args.quote, isNull);
      final transit = args.transit!;
      expect(transit.eventId, soonest.id);
      expect(transit.title, soonest.title);
      expect(transit.planet, soonest.planet);
      expect(transit.occursAt, soonest.occursAt);
      expect(transit.description, soonest.description);
      expect(transit.astroNote, soonest.astroNote);
      expect(transit.entryAt, soonest.entryAt);
      expect(transit.exitAt, soonest.exitAt);
    });

    testWidgets('from the orbit\'s own link opens the draft on its suggested '
        'question, without the detail', (tester) async {
      final drafts = <ConversationDraftArgs>[];
      await _pumpScreen(tester, repository, drafts: drafts);
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(HomeKey.transitOrbitAsk(soonest.id)));
      await tester.pumpAndSettle();

      expect(drafts, hasLength(1));
      expect(
        find.byKey(HomeKey.transitOrbitDetail, skipOffstage: false),
        findsNothing,
        reason: 'the link asks straight away, as the detail\'s button does',
      );
      final args = drafts.single;
      expect(args.question, soonest.chatQuestions.first);
      expect(args.quote, isNull);
      expect(
        args.transit,
        ConversationTransit(
          eventId: soonest.id,
          title: soonest.title!,
          planet: soonest.planet,
          occursAt: soonest.occursAt,
          description: soonest.description,
          astroNote: soonest.astroNote,
          entryAt: soonest.entryAt,
          exitAt: soonest.exitAt,
        ),
      );
    });

    testWidgets('about a selected passage quotes it without a suggested '
        'question', (tester) async {
      final drafts = <ConversationDraftArgs>[];
      await _pumpScreen(tester, repository, drafts: drafts);
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(HomeKey.transitOrbitViewDetail(soonest.id)));
      await tester.pumpAndSettle();
      await tester.longPressAt(
        tester.getTopLeft(find.byKey(HomeKey.transitOrbitDetailDescription)) +
            const Offset(12, 8),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(HomeKey.transitOrbitDetailSelectionAsk));
      await tester.pumpAndSettle();

      final args = drafts.single;
      expect(args.quote, 'The');
      expect(args.question, isNull);
      expect(args.transit?.eventId, soonest.id);
      expect(args.transit?.astroNote, soonest.astroNote);
    });
  });
}

const _draftKey = ValueKey<String>('test.conversationDraft');

/// The signed-in [TestAuthBloc] user, whose cache the orbit reads.
const _owner = 'test-user';

/// A transit sooner than every fixture, as a refresh might bring.
final _newcomer = UpcomingTransitFixtures.transits.last.copyWith(
  id: 'upcoming-newcomer',
  occursAt: DateTime(2026, 9, 20),
);

/// Mounts the Home orbit under a router that records each draft it is asked
/// to open, with the transits read from [repository].
Future<HomeUpcomingTransitsCubit> _pumpScreen(
  WidgetTester tester,
  FakeTransitRepository repository, {
  FakeUpcomingTransitCache? cache,
  List<ConversationDraftArgs>? drafts,
  Locale locale = const Locale('en'),
  String contextKey = '',
}) async {
  tester.view
    ..physicalSize = const Size(390, 844)
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);

  final cubit =
      HomeUpcomingTransitsCubit(repository, cache ?? FakeUpcomingTransitCache())
        ..load(
          ownerUserId: _owner,
          mode: AstrologyMode.western,
          languageCode: locale.languageCode,
          contextKey: contextKey,
        );
  final router = GoRouter(
    initialLocation: Routes.home,
    routes: [
      GoRoute(
        path: Routes.home,
        builder: (context, state) =>
            const Scaffold(body: HomeTransitOrbitScreen()),
      ),
      GoRoute(
        path: Routes.conversationDraft,
        builder: (context, state) {
          drafts?.add(state.extra! as ConversationDraftArgs);
          return const Scaffold(key: _draftKey);
        },
      ),
    ],
  );
  addTearDown(router.dispose);

  await tester.pumpWidget(
    ScreenUtilPlusInit(
      designSize: const Size(390, 844),
      builder: (context, _) => MaterialApp.router(
        theme: AppTheme.western,
        locale: locale,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        routerConfig: router,
        builder: (context, child) => MultiBlocProvider(
          providers: [
            BlocProvider<AuthBloc>(create: (_) => TestAuthBloc()),
            BlocProvider<NotificationBadgeCubit>(
              create: (_) =>
                  NotificationBadgeCubit(InertNotificationRepository()),
            ),
            BlocProvider<HomeUpcomingTransitsCubit>(create: (_) => cubit),
          ],
          child: child ?? const SizedBox.shrink(),
        ),
      ),
    ),
  );
  return cubit;
}
