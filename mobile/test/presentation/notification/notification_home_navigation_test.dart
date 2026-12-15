import 'dart:async';

import '../../support/film_test_doubles.dart';
import 'package:astara/domain/film/i_film_repository.dart';
import 'package:astara/domain/film/i_film_sky_repository.dart';
import 'package:astara/domain/film/i_film_upcoming_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:astara/app/di/injection.dart';
import 'package:astara/app/router/app_router.dart';
import 'package:astara/app/router/routes.dart';
import 'package:astara/common/widgets/bottom_nav/app_bottom_nav.dart';
import 'package:astara/core/analytics/noop_analytics_service.dart';
import 'package:astara/core/auth/i_social_auth_service.dart';
import 'package:astara/core/bloc/app_language/app_language_bloc.dart';
import 'package:astara/core/bloc/auth/auth_bloc.dart';
import 'package:astara/core/theme/app_theme.dart';
import 'package:astara/core/i18n/app_language_manager.dart';
import 'package:astara/domain/conversation/i_conversation_repository.dart';
import 'package:astara/domain/location/i_location_manager.dart';
import 'package:astara/presentation/nav_conversation/conversation_compose/keys/conversation_compose_key.dart';
import 'package:astara/gen/assets.gen.dart';
import 'package:astara/domain/astrology/entities/astrology_mode.dart';
import 'package:astara/domain/auth/entities/user_entity.dart';
import 'package:astara/domain/conversation/entities/conversation_cache_entry.dart';
import 'package:astara/domain/conversation/entities/conversation_summary.dart';
import 'package:astara/domain/conversation/i_conversation_cache.dart';
import 'package:astara/domain/journal/entities/journal_pin_status.dart';
import 'package:astara/domain/journal/i_journal_repository.dart';
import 'package:astara/domain/notification/entities/notification_action.dart';
import 'package:astara/domain/notification/entities/notification_entity.dart';
import 'package:astara/domain/notification/entities/notification_page_entity.dart';
import 'package:astara/domain/notification/i_notification_repository.dart';
import 'package:astara/data/notification/models/responses/notification_response.dart';
import 'package:astara/presentation/nav_calendar/keys/calendar_key.dart';
import 'package:astara/domain/onboarding/entities/onboarding_options.dart';
import 'package:astara/domain/core/failures/app_failure.dart';
import 'package:astara/domain/core/failures/app_failure_reason.dart';
import 'package:astara/domain/synastry/i_synastry_repository.dart';
import 'package:astara/presentation/synastry/bloc/synastry_letters_bloc.dart';
import 'package:astara/domain/synastry/entities/synastry_turn.dart';
import 'package:astara/presentation/synastry/bloc/synastry_reading_flow_bloc.dart';
import 'package:astara/presentation/synastry/keys/synastry_key.dart';
import 'package:astara/l10n/app_localizations.dart';
import 'package:astara/presentation/nav_calendar/cubit/calendar_view_cubit.dart';
import 'package:astara/presentation/notification/cubit/notification_badge_cubit.dart';
import 'package:astara/presentation/nav_conversation/conversation_list/bloc/conversation_list_bloc.dart';
import 'package:astara/presentation/nav_conversation/conversation_list/keys/conversation_list_key.dart';
import 'package:astara/presentation/nav_home/bloc/interpretation_deep_dive/interpretation_deep_dive_bloc.dart';
import 'package:astara/presentation/nav_home/cubit/home_page_controller_cubit.dart';
import 'package:astara/presentation/nav_home/keys/home_key.dart';
import 'package:astara/presentation/nav_journal/bloc/journal_gate_bloc.dart';
import 'package:astara/presentation/nav_journal/journal_list/bloc/journal_list_bloc.dart';
import 'package:astara/presentation/notification/bloc/notification_list_bloc.dart';
import 'package:astara/presentation/notification/keys/notification_key.dart';
import 'package:astara/presentation/notification/notification_navigation_service.dart';

import '../../support/home_dependencies_fixture.dart';
import '../../support/fake_transit_repository.dart';
import '../../support/conversation_location_test_doubles.dart';
import '../../support/notification_action_journey_harness.dart';
import '../../support/notification_repository_test_stubs.dart';
import '../../support/test_auth_bloc.dart';
import '../../visual/ui_evidence_capture.dart';

void main() => notificationHomeNavigationJourneyTests();

void notificationHomeNavigationJourneyTests() {
  notificationSynastryNavigationJourneyTests();
  for (final source in ['push', 'legacy']) {
    testWidgets(
      'daily calendar from $source waits while initial transit data is pending',
      (tester) async {
        final notice = _calendarNotice();
        final ready = Completer<void>();
        final transits = FakeTransitRepository()
          ..pendingUpcoming = ready.future;
        final harness = await _pump(
          tester,
          notices: [notice],
          transitRepository: transits,
          beforeInitialDataCompletes: (navigation) async {
            await navigation.followPushData(rootNavigatorKey.currentContext!, {
              'type': 'daily-calendar',
              if (source == 'push') 'notificationId': notice.id,
            });
            ready.complete();
          },
        );

        _expectRetainedHome(tester, harness, AppBottomNavDestination.calendar);
        expect(harness.calendar.state.tab, CalendarTab.personalized);
        expect(find.byKey(CalendarKey.personalizedScroll), findsOneWidget);
        expect(find.byKey(CalendarKey.journalView), findsNothing);
        expect(tester.takeException(), isNull);
      },
    );
  }
  for (final source in ['feed', 'push', 'legacy']) {
    testWidgets(
      'daily calendar selects retained personalized tab from $source',
      (tester) async {
        final notice = _calendarNotice();
        final harness = await _pump(tester, notices: [notice]);
        harness.calendar.tabSelected(CalendarTab.journal);
        harness.calendar.monthChanged(2);
        final month = harness.calendar.state.month;
        harness.router.push<void>(Routes.notifications);
        await _frames(tester);

        if (source == 'feed') {
          await tester.tap(find.byKey(NotificationKey.turnItem(notice.id)));
        } else {
          unawaited(
            harness.navigation
                .followPushData(rootNavigatorKey.currentContext!, {
                  'type': 'daily-calendar',
                  if (source == 'push') 'notificationId': notice.id,
                }),
          );
        }
        await _frames(tester);

        _expectRetainedHome(tester, harness, AppBottomNavDestination.calendar);
        expect(harness.calendar.state.tab, CalendarTab.personalized);
        expect(harness.calendar.state.month, month);
        expect(find.byKey(CalendarKey.personalizedScroll), findsOneWidget);
        expect(find.byKey(CalendarKey.journalView), findsNothing);
        expect(tester.takeException(), isNull);
        if (source == 'push') {
          await _captureCalendarNavigation(tester, 'retained-home-push');
        }
      },
    );
  }

  testWidgets('daily calendar without retained Home opens personalized route', (
    tester,
  ) async {
    final notice = _calendarNotice();
    final harness = await _pump(tester, notices: [notice]);
    harness.router.go(Routes.notifications);
    await _frames(tester);
    expect(find.byKey(HomeKey.screen, skipOffstage: false), findsNothing);

    unawaited(
      harness.navigation.followPushData(rootNavigatorKey.currentContext!, {
        'type': 'daily-calendar',
        'notificationId': notice.id,
      }),
    );
    await _frames(tester);

    expect(harness.router.state.uri.path, '/calendar');
    expect(find.byKey(CalendarKey.personalizedScroll), findsOneWidget);
    expect(find.byKey(CalendarKey.journalView), findsNothing);
    expect(tester.takeException(), isNull);
    await _captureCalendarNavigation(tester, 'direct-push');
  });

  for (final ownedPush in [false, true]) {
    testWidgets('Home action stays put (owned push: $ownedPush)', (
      tester,
    ) async {
      final harness = await _pump(tester);
      harness.pages.selectPage(AppBottomNavDestination.calendar.index);
      await _frames(tester);
      harness.router.push<void>(Routes.notifications);
      await _frames(tester);
      final configuration = harness.router.routerDelegate.currentConfiguration;
      if (ownedPush) {
        await harness.navigation.followPushData(
          rootNavigatorKey.currentContext!,
          {'notificationId': 'home-notice', 'type': 'ask-answered'},
        );
      } else {
        await tester.tap(find.byKey(NotificationKey.turnItem('home-notice')));
      }
      await _frames(tester);
      expect(find.byKey(NotificationKey.screen), findsOneWidget);
      expect(
        harness.router.routerDelegate.currentConfiguration,
        same(configuration),
      );
      expect(harness.pages.state.page, AppBottomNavDestination.calendar.index);
      expect(
        harness.notifications.reads,
        ownedPush ? isEmpty : ['home-notice'],
      );
    });
  }

  testWidgets('legacy Home push does not dismiss Notifications', (
    tester,
  ) async {
    final harness = await _pump(tester);
    harness.router.push<void>(Routes.notifications);
    await _frames(tester);
    await harness.navigation.followPushData(rootNavigatorKey.currentContext!, {
      'type': 'vedic-tip',
    });
    await _frames(tester);
    expect(find.byKey(NotificationKey.screen), findsOneWidget);
    expect(harness.router.state.uri.path, Routes.notifications);
  });

  for (final source in ['feed', 'push', 'legacy']) {
    testWidgets('Letters selects retained Home from $source', (tester) async {
      final harness = await _pump(tester);
      harness.calendar.monthChanged(2);
      final month = harness.calendar.state.month;
      harness.router.push<void>(Routes.notifications);
      await _frames(tester);
      final calls = harness.conversations.listCalls;
      if (source == 'feed') {
        await tester.tap(
          find.byKey(NotificationKey.turnItem('letters-notice')),
        );
      } else {
        unawaited(
          harness.navigation.followPushData(rootNavigatorKey.currentContext!, {
            'type': 'ask-answered',
            if (source == 'push') 'notificationId': 'letters-notice',
          }),
        );
      }
      await _frames(tester);
      _expectRetainedHome(tester, harness, AppBottomNavDestination.ask);
      expect(harness.calendar.state.month, month);
      expect(harness.conversations.listCalls, calls + 1);
      expect(harness.conversations.reads, 0);
      expect(
        find.byKey(ConversationListKey.unreadConversation('sealed-ask')),
        findsOneWidget,
      );

      final refreshed = harness.conversations.listCalls;
      unawaited(
        harness.navigation.followPushData(rootNavigatorKey.currentContext!, {
          'type': 'ask-answered',
        }),
      );
      await _frames(tester);
      _expectRetainedHome(tester, harness, AppBottomNavDestination.ask);
      expect(harness.conversations.listCalls, refreshed + 1);
      expect(harness.router.state.uri.path, Routes.conversationHistory);
      await tester.tap(find.byKey(ConversationListKey.backButton));
      await _frames(tester);
      expect(find.byKey(ConversationComposeKey.askScreen), findsOneWidget);
      expect(harness.router.canPop(), isFalse);
    });
  }

  testWidgets('Letters reveals Home under nested and root overlays', (
    tester,
  ) async {
    final harness = await _pump(tester);
    final context = tester.element(find.byKey(HomeKey.content));
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => const Scaffold(body: SizedBox.shrink()),
      ),
    );
    harness.router.push<void>(Routes.notifications);
    await _frames(tester);
    unawaited(
      harness.navigation.followPushData(rootNavigatorKey.currentContext!, {
        'type': 'ask-answered',
      }),
    );
    await _frames(tester);
    _expectRetainedHome(tester, harness, AppBottomNavDestination.ask);
    expect(harness.router.state.uri.path, Routes.conversationHistory);
    expect(harness.router.canPop(), isTrue);
    await tester.tap(find.byKey(ConversationListKey.backButton));
    await _frames(tester);
    expect(find.byKey(ConversationComposeKey.askScreen), findsOneWidget);
    expect(harness.router.canPop(), isFalse);
  });

  testWidgets('a blocked overlay does not replace the retained Home', (
    tester,
  ) async {
    final harness = await _pump(tester);
    Navigator.of(rootNavigatorKey.currentContext!).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => const PopScope(
          canPop: false,
          child: Scaffold(body: SizedBox.shrink()),
        ),
      ),
    );
    await _frames(tester);
    unawaited(
      harness.navigation.followPushData(rootNavigatorKey.currentContext!, {
        'type': 'ask-answered',
      }),
    );
    await _frames(tester);
    expect(harness.pages.state.page, AppBottomNavDestination.home.index);
    expect(harness.router.canPop(), isTrue);
    expect(find.byKey(HomeKey.screen, skipOffstage: false), findsOneWidget);
    expect(harness.controller.hasClients, isTrue);
  });

  testWidgets('session reset cancels tab selection while revealing Home', (
    tester,
  ) async {
    final harness = await _pump(tester);
    harness.router.push<void>(Routes.notifications);
    await _frames(tester);
    final following = harness.navigation.followPushData(
      rootNavigatorKey.currentContext!,
      {'type': 'ask-answered'},
    );
    harness.navigation.resetSession();
    await _frames(tester);
    await following;
    expect(harness.pages.state.page, AppBottomNavDestination.home.index);
    expect(harness.controller.hasClients, isTrue);
  });

  testWidgets('direct notification arrival falls back when Home is absent', (
    tester,
  ) async {
    final harness = await _pump(tester);
    harness.router.go(Routes.notifications);
    await _frames(tester);
    expect(find.byKey(HomeKey.screen, skipOffstage: false), findsNothing);
    await tester.tap(find.byKey(NotificationKey.turnItem('letters-notice')));
    await _frames(tester);
    expect(find.byKey(ConversationListKey.screen), findsOneWidget);
    expect(harness.router.state.uri.path, Routes.conversationHistory);
    expect(find.byKey(HomeKey.screen, skipOffstage: false), findsNothing);
    await tester.tap(find.byKey(ConversationListKey.backButton));
    await _frames(tester);
    expect(find.byKey(ConversationComposeKey.askScreen), findsOneWidget);
    expect(harness.router.state.uri.path, Routes.conversationList);
  });
}

void notificationSynastryNavigationJourneyTests() {
  setUpAll(loadUiEvidenceFonts);
  for (final status in [
    SynastryTurnStatus.answeredSealed,
    SynastryTurnStatus.answeredOpened,
    SynastryTurnStatus.answeredLocked,
  ]) {
    for (final notificationRead in [false, true]) {
      testWidgets(
        'Synastry notification ${status.name} from Home (notice read: $notificationRead)',
        (tester) async {
          final notice = _synastryNotice(status, read: notificationRead);
          final synastry = JourneySynastry(AstrologyMode.western)
            ..status = status;
          final harness = await _pump(
            tester,
            notices: [notice],
            synastry: synastry,
          );
          harness.router.push<void>(Routes.notifications);
          await _frames(tester);
          expect(
            find.byKey(NotificationKey.turnUnreadDot(notice.id)),
            notificationRead ? findsNothing : findsOneWidget,
          );

          await tester.tap(find.byKey(NotificationKey.turnItem(notice.id)));
          await _frames(tester);

          expect(tester.takeException(), isNull);
          expect(find.byKey(SynastryKey.letters), findsNothing);
          expect(
            find.byKey(HomeKey.screen, skipOffstage: false),
            findsOneWidget,
          );
          if (status == SynastryTurnStatus.answeredSealed) {
            expect(find.byKey(SynastryKey.sealedScreen), findsOneWidget);
            expect(find.byKey(SynastryKey.sealedEnvelope), findsOneWidget);
            expect(find.byKey(SynastryKey.readingScreen), findsNothing);
            expect(
              harness.router.state.uri.path,
              Routes.synastryResultPath('sealed-synastry'),
            );
            expect(
              synastry.opens,
              0,
              reason: 'reading a notice must not open its letter',
            );
          } else {
            expect(find.byKey(SynastryKey.readingScreen), findsOneWidget);
            expect(find.byKey(SynastryKey.sealedScreen), findsNothing);
            expect(
              harness.router.state.uri.path,
              Routes.synastryReadingLaunchPath('sealed-synastry'),
            );
            expect(synastry.opens, 1);
            expect(
              find.byKey(
                status == SynastryTurnStatus.answeredLocked
                    ? SynastryKey.readingLockedState
                    : SynastryKey.readingNarrative,
              ),
              findsOneWidget,
            );
          }
          expect(
            harness.notifications.reads,
            notificationRead ? isEmpty : [notice.id],
          );
          if (!notificationRead) {
            await _captureSynastryNavigation(tester, status.name);
          }

          harness.router.pop();
          await _frames(tester);
          expect(find.byKey(NotificationKey.screen), findsOneWidget);
          expect(
            find.byKey(NotificationKey.turnUnreadDot(notice.id)),
            findsNothing,
          );
          harness.router.pop();
          await _frames(tester);
          expect(find.byKey(HomeKey.screen), findsOneWidget);
          expect(harness.controller.hasClients, isTrue);
          expect(harness.router.canPop(), isFalse);
          expect(
            synastry.opens,
            status == SynastryTurnStatus.answeredSealed ? 0 : 1,
          );
          expect(tester.takeException(), isNull);
        },
      );
    }
  }

  for (final status in SynastryTurnStatus.values) {
    testWidgets('Synastry notification direct launch respects ${status.name}', (
      tester,
    ) async {
      final synastry = JourneySynastry(AstrologyMode.western)..status = status;
      final harness = await _pump(tester, synastry: synastry);
      harness.router.push<void>(
        Routes.synastryReadingLaunchPath('sealed-synastry'),
      );
      await _frames(tester);
      final reason = 'current route: ${harness.router.state.uri}';
      final canOpen =
          status == SynastryTurnStatus.answeredOpened ||
          status == SynastryTurnStatus.answeredLocked;
      expect(synastry.opens, canOpen ? 1 : 0, reason: reason);
      expect(synastry.turnReads, 1);
      if (canOpen) {
        expect(
          find.byKey(SynastryKey.readingScreen),
          findsOneWidget,
          reason: reason,
        );
        expect(
          find.byKey(
            status == SynastryTurnStatus.answeredLocked
                ? SynastryKey.readingLockedState
                : SynastryKey.readingNarrative,
          ),
          findsOneWidget,
        );
      } else if (status == SynastryTurnStatus.answeredSealed) {
        expect(
          find.byKey(SynastryKey.sealedScreen),
          findsOneWidget,
          reason: reason,
        );
        expect(
          harness.router.state.uri.path,
          Routes.synastryResultPath('sealed-synastry'),
        );
        synastry.status = SynastryTurnStatus.answeredOpened;
        final context = tester.element(find.byKey(SynastryKey.sealedScreen));
        await tester.runAsync(
          () => Future.wait([
            precacheImage(
              Assets.images.ornamentalDialogBackground.provider(),
              context,
            ),
            precacheImage(
              Assets.images.synastry.imageSynastryEnvelopeFlap.provider(),
              context,
            ),
          ]),
        );
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(SynastryKey.sealedEnvelope));
        await _frames(tester);
        expect(find.byKey(SynastryKey.readingScreen), findsOneWidget);
        expect(synastry.opens, 1);
      } else {
        expect(find.byKey(SynastryKey.letters), findsOneWidget, reason: reason);
        expect(harness.router.state.uri.path, Routes.synastryLetters);
      }
      expect(tester.takeException(), isNull);
      harness.router.pop();
      await _frames(tester);
      expect(find.byKey(HomeKey.screen), findsOneWidget);
    });
  }

  for (final failure in [
    AppFailureReason.network,
    AppFailureReason.resourceNotFound,
  ]) {
    testWidgets(
      'Synastry notification direct launch retries ${failure.name} lookup',
      (tester) async {
        final synastry = JourneySynastry(AstrologyMode.western)
          ..status = SynastryTurnStatus.answeredOpened
          ..turnFailure = AppFailure(failure);
        final harness = await _pump(tester, synastry: synastry);
        harness.router.push<void>(
          Routes.synastryReadingLaunchPath('sealed-synastry'),
        );
        await _frames(tester);
        expect(
          find.byKey(SynastryKey.sealedError),
          findsOneWidget,
          reason: 'current route: ${harness.router.state.uri}',
        );
        expect(find.byKey(SynastryKey.readingScreen), findsNothing);
        expect(synastry.opens, 0);
        expect(synastry.turnReads, 1);
        synastry.turnFailure = null;
        await tester.tap(find.byKey(SynastryKey.sealedRetryButton));
        await _frames(tester);
        expect(find.byKey(SynastryKey.readingScreen), findsOneWidget);
        expect(synastry.turnReads, 2);
        expect(synastry.opens, 1);
        expect(tester.takeException(), isNull);
      },
    );
  }

  testWidgets(
    'Synastry notification covered launch does not replace a newer route',
    (tester) async {
      final gate = Completer<void>();
      final synastry = JourneySynastry(AstrologyMode.western)
        ..status = SynastryTurnStatus.answeredOpened
        ..turnGate = gate;
      final harness = await _pump(tester, synastry: synastry);
      harness.router.push<void>(
        Routes.synastryReadingLaunchPath('sealed-synastry'),
      );
      await _frames(tester);
      harness.router.push<void>(Routes.notifications);
      await _frames(tester);
      gate.complete();
      await _frames(tester);
      expect(find.byKey(NotificationKey.screen), findsOneWidget);
      expect(harness.router.state.uri.path, Routes.notifications);
      expect(synastry.opens, 0);
      harness.router.pop();
      await _frames(tester);
      expect(find.byKey(SynastryKey.sealedError), findsOneWidget);
      synastry.turnGate = null;
      await tester.tap(find.byKey(SynastryKey.sealedRetryButton));
      await _frames(tester);
      expect(find.byKey(SynastryKey.readingScreen), findsOneWidget);
      expect(synastry.opens, 1);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'Synastry notification refreshes a stale sealed notice before routing',
    (tester) async {
      final notice = _synastryNotice(
        SynastryTurnStatus.answeredSealed,
        read: true,
      );
      final synastry = JourneySynastry(AstrologyMode.western)
        ..status = SynastryTurnStatus.answeredOpened;
      final harness = await _pump(
        tester,
        notices: [notice],
        synastry: synastry,
      );
      harness.router.push<void>(Routes.notifications);
      await _frames(tester);
      // The feed is already mounted when the letter is opened elsewhere.
      harness.notifications.notices[0] = notice.copyWith(
        data: const {'status': 'answered_opened'},
      );

      await tester.tap(find.byKey(NotificationKey.turnItem(notice.id)));
      await _frames(tester);
      expect(
        find.byKey(SynastryKey.readingScreen),
        findsOneWidget,
        reason: 'current route: ${harness.router.state.uri}',
      );
      expect(find.byKey(SynastryKey.readingNarrative), findsOneWidget);
      expect(find.byKey(SynastryKey.sealedScreen), findsNothing);
      expect(
        harness.router.state.uri.path,
        Routes.synastryReadingLaunchPath('sealed-synastry'),
      );
      expect(synastry.opens, 1);
      expect(harness.notifications.lookups, [notice.id]);
      expect(harness.notifications.reads, isEmpty);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('Synastry notification opens its sealed letter only on tap', (
    tester,
  ) async {
    final notice = _synastryNotice(
      SynastryTurnStatus.answeredSealed,
      read: true,
    );
    final synastry = JourneySynastry(AstrologyMode.western)
      ..status = SynastryTurnStatus.answeredOpened;
    final harness = await _pump(tester, notices: [notice], synastry: synastry);
    harness.router.push<void>(Routes.notifications);
    await _frames(tester);
    await tester.tap(find.byKey(NotificationKey.turnItem(notice.id)));
    await _frames(tester);
    expect(find.byKey(SynastryKey.sealedScreen), findsOneWidget);
    expect(synastry.opens, 0);

    await tester.tap(find.byKey(SynastryKey.sealedEnvelope));
    await _frames(tester);
    expect(find.byKey(SynastryKey.readingScreen), findsOneWidget);
    expect(find.byKey(SynastryKey.readingNarrative), findsOneWidget);
    expect(find.byKey(SynastryKey.sealedScreen), findsNothing);
    expect(harness.router.state.uri.path, Routes.synastryReading);
    expect(synastry.opens, 1);
    expect(tester.takeException(), isNull);
    harness.router.pop();
    await _frames(tester);
    expect(find.byKey(NotificationKey.screen), findsOneWidget);
    expect(synastry.opens, 1);
  });

  testWidgets('Synastry notification without status stays sealed', (
    tester,
  ) async {
    final notice = _synastryNotice(
      SynastryTurnStatus.answeredSealed,
      read: false,
    ).copyWith(data: const {});
    final synastry = JourneySynastry(AstrologyMode.western);
    final harness = await _pump(tester, notices: [notice], synastry: synastry);
    harness.router.push<void>(Routes.notifications);
    await _frames(tester);
    await tester.tap(find.byKey(NotificationKey.turnItem(notice.id)));
    await _frames(tester);
    expect(find.byKey(SynastryKey.sealedScreen), findsOneWidget);
    expect(find.byKey(SynastryKey.readingScreen), findsNothing);
    expect(
      harness.router.state.uri.path,
      Routes.synastryResultPath('sealed-synastry'),
    );
    expect(synastry.opens, 0);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'Synastry notification reading failure stays visible and retries',
    (tester) async {
      final notice = _synastryNotice(
        SynastryTurnStatus.answeredOpened,
        read: false,
      );
      final synastry = JourneySynastry(AstrologyMode.western)
        ..status = SynastryTurnStatus.answeredOpened
        ..openFailure = true;
      final harness = await _pump(
        tester,
        notices: [notice],
        synastry: synastry,
      );
      harness.router.push<void>(Routes.notifications);
      await _frames(tester);
      await tester.tap(find.byKey(NotificationKey.turnItem(notice.id)));
      await _frames(tester);
      expect(find.byKey(SynastryKey.sealedError), findsOneWidget);
      expect(find.byKey(SynastryKey.sealedRetryButton), findsOneWidget);
      expect(
        harness.router.state.uri.path,
        Routes.synastryReadingLaunchPath('sealed-synastry'),
      );
      expect(synastry.opens, 1);
      expect(tester.takeException(), isNull);

      synastry.openFailure = false;
      await tester.tap(find.byKey(SynastryKey.sealedRetryButton));
      await _frames(tester);
      expect(find.byKey(SynastryKey.readingScreen), findsOneWidget);
      expect(find.byKey(SynastryKey.readingNarrative), findsOneWidget);
      expect(synastry.opens, 2);
      expect(tester.takeException(), isNull);
    },
  );
}

Future<void> _captureCalendarNavigation(
  WidgetTester tester,
  String state,
) async {
  if (!const bool.fromEnvironment('CAPTURE_UI_EVIDENCE')) return;
  final context = tester.element(
    find.byKey(NotificationKey.navigationEvidence),
  );
  await tester.runAsync(
    () => Future.wait([
      for (final asset in Assets.images.calendar.values)
        if (asset is AssetGenImage) precacheImage(asset.provider(), context),
    ]),
  );
  await tester.pumpAndSettle();
  await tester.runAsync(
    () => captureUiEvidence(
      tester,
      NotificationKey.navigationEvidence,
      screen: 'daily-calendar',
      state: state,
      locale: 'en',
      theme: 'western',
    ),
  );
}

Future<void> _captureSynastryNavigation(
  WidgetTester tester,
  String state,
) async {
  if (!const bool.fromEnvironment('CAPTURE_UI_EVIDENCE')) return;
  final context = tester.element(
    find.byKey(NotificationKey.navigationEvidence),
  );
  await tester.runAsync(
    () => Future.wait([
      precacheImage(Assets.images.imageWelcomeBackground.provider(), context),
      for (final asset in Assets.images.synastry.values)
        if (asset is AssetGenImage) precacheImage(asset.provider(), context),
    ]),
  );
  await tester.pumpAndSettle();
  await tester.runAsync(
    () => captureUiEvidence(
      tester,
      NotificationKey.navigationEvidence,
      screen: 'notification-synastry',
      state: state,
      locale: 'en',
      theme: 'western',
    ),
  );
}

NotificationEntity _calendarNotice() => NotificationResponse.fromJson({
  'id': 'calendar-notice',
  'type': 'daily-calendar',
  'title': 'Your day at a glance',
  'body': 'Check your supportive and caution periods.',
  'created_at': DateTime.now().toUtc().toIso8601String(),
  'data': {
    'action': {'version': 1, 'type': 'calendar', 'mode': 'western'},
  },
}).toEntity();

NotificationEntity _synastryNotice(
  SynastryTurnStatus status, {
  required bool read,
}) => NotificationEntity(
  id: 'synastry-notice',
  type: NotificationType.synastryAnswered,
  title: 'Your Synastry reading',
  body: 'A controlled reading is ready.',
  data: {'status': status.wireValue},
  action: const NotificationAction(
    version: 1,
    type: NotificationActionType.synastryLetters,
    turnId: 'sealed-synastry',
  ),
  createdAt: DateTime.now(),
  readAt: read ? DateTime.now() : null,
);

void _expectRetainedHome(
  WidgetTester tester,
  _Harness harness,
  AppBottomNavDestination destination,
) {
  final content = find.byKey(HomeKey.content, skipOffstage: false);
  expect(content, findsOneWidget);
  expect(find.byKey(HomeKey.screen, skipOffstage: false), findsOneWidget);
  expect(tester.widget<PageView>(content).controller, same(harness.controller));
  expect(
    tester.element(content).read<HomePageControllerCubit>(),
    same(harness.pages),
  );
  expect(
    tester.element(content).read<CalendarViewCubit>(),
    same(harness.calendar),
  );
  expect(harness.pages.state.page, destination.index);
  expect(harness.controller.page, destination.index.toDouble());
  expect(find.byKey(NotificationKey.screen), findsNothing);
}

Future<void> _frames(WidgetTester tester) async {
  for (var frame = 0; frame < 24; frame++) {
    await tester.pump(const Duration(milliseconds: 40));
  }
}

Future<_Harness> _pump(
  WidgetTester tester, {
  List<NotificationEntity>? notices,
  JourneySynastry? synastry,
  FakeTransitRepository? transitRepository,
  Future<void> Function(NotificationNavigationService)?
  beforeInitialDataCompletes,
}) async {
  await sl.reset();
  tester.view
    ..physicalSize = const Size(430, 932)
    ..devicePixelRatio = 1
    ..viewPadding = const FakeViewPadding(top: 59, bottom: 34)
    ..padding = const FakeViewPadding(top: 59, bottom: 34);
  addTearDown(tester.view.reset);
  final notifications = _Notifications();
  if (notices != null) {
    notifications.notices
      ..clear()
      ..addAll(notices);
  }
  if (synastry != null) {
    sl.registerSingleton<ISynastryRepository>(synastry);
    sl.registerFactory(() => SynastryReadingFlowBloc(synastry));
    sl.registerFactory(() => SynastryLettersBloc(synastry));
  }
  final navigation = NotificationNavigationService(notifications);
  final conversations = JourneyConversations();
  sl.registerSingleton<AppLanguageManager>(testLanguageManager('en'));
  sl.registerSingleton<IConversationRepository>(conversations);
  sl.registerSingleton<ILocationManager>(FakeLocationManager(testCoordinate()));
  final journal = _Journal();
  final auth = TestAuthBloc(
    user: const UserEntity(
      id: 'test-user',
      isNewUser: false,
      hasCompletedOnboarding: true,
      hasJournalPin: true,
      language: 'en',
      mode: AstrologyMode.western,
    ),
  );
  mockFilmPreferences();
  sl.registerSingleton<IFilmRepository>(InertFilmRepository());
  sl.registerSingleton<IFilmSkyRepository>(InertFilmSkyRepository());
  sl.registerSingleton<IFilmUpcomingRepository>(InertFilmUpcomingRepository());
  final dependencies = homeDependenciesFixture(
    journalRepository: journal,
    notificationRepository: notifications,
    transitRepository: transitRepository,
  );
  sl.registerSingleton<INotificationRepository>(notifications);
  sl.registerSingleton<NotificationNavigationService>(navigation);
  sl.registerSingleton<IJournalRepository>(journal);
  sl.registerFactory(dependencies.createNotificationStatus);
  sl.registerFactory(dependencies.createUpcomingTransits);
  sl.registerFactory(dependencies.createCalendarMuhurta);
  sl.registerFactory(dependencies.createCalendarMonth);
  sl.registerFactory(dependencies.createRectificationEntry);
  sl.registerFactory(dependencies.createSynastryWorkflow);
  sl.registerFactory(dependencies.createAddressSearch);
  sl.registerFactory(dependencies.createUserProfile);
  sl.registerFactory(dependencies.createLifeMapChart);
  sl.registerFactoryParam<
    InterpretationDeepDiveBloc,
    InterpretationDomain,
    void
  >((domain, _) => dependencies.createDeepDive(domain));
  sl.registerFactoryParam<ConversationListBloc, String, void>(
    (owner, _) => ConversationListBloc(conversations, _Cache(), owner),
  );
  sl.registerFactory(
    () =>
        JournalGateBloc(journal, _Social(), auth, const NoopAnalyticsService()),
  );
  sl.registerFactory(() => JournalListBloc(journal));
  sl.registerFactory(() => NotificationListBloc(notifications));
  // The shell resolves the badge independently of Home's dependency bundle.
  sl.registerFactory(() => NotificationBadgeCubit(notifications));
  final language = testAppLanguageBloc();
  final router = buildAppRouter(auth)..go(Routes.home);
  addTearDown(() async {
    await tester.pumpWidget(const SizedBox.shrink());
    router.dispose();
    await auth.close();
    await language.close();
    await sl.reset();
  });
  await tester.pumpWidget(
    MultiBlocProvider(
      providers: [
        BlocProvider<AuthBloc>.value(value: auth),
        BlocProvider<AppLanguageBloc>.value(value: language),
      ],
      child: ScreenUtilPlusInit(
        designSize: const Size(390, 844),
        builder: (_, _) => MaterialApp.router(
          theme: AppTheme.western,
          locale: const Locale('en'),
          routerConfig: router,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          builder: (_, child) => RepaintBoundary(
            key: NotificationKey.navigationEvidence,
            child: child,
          ),
        ),
      ),
    ),
  );
  await _frames(tester);
  if (beforeInitialDataCompletes != null) {
    expect(find.byKey(HomeKey.upcomingLoading), findsOneWidget);
    await beforeInitialDataCompletes(navigation);
    await _frames(tester);
  }
  final content = find.byKey(HomeKey.content);
  return _Harness(
    router,
    navigation,
    notifications,
    conversations,
    tester.widget<PageView>(content).controller!,
    tester.element(content).read<HomePageControllerCubit>(),
    tester.element(content).read<CalendarViewCubit>(),
  );
}

final class _Harness {
  _Harness(
    this.router,
    this.navigation,
    this.notifications,
    this.conversations,
    this.controller,
    this.pages,
    this.calendar,
  );
  final GoRouter router;
  final NotificationNavigationService navigation;
  final _Notifications notifications;
  final JourneyConversations conversations;
  final PageController controller;
  final HomePageControllerCubit pages;
  final CalendarViewCubit calendar;
}

final class _Notifications
    with NoopDeviceTokenRegistration
    implements INotificationRepository {
  final reads = <String>[];
  final lookups = <String>[];
  final notices = [
    NotificationEntity(
      id: 'home-notice',
      type: NotificationType.askAnswered,
      title: 'Home notice',
      body: 'Controlled fixture',
      createdAt: DateTime.now(),
      action: const NotificationAction(
        version: 1,
        type: NotificationActionType.home,
      ),
    ),
    NotificationEntity(
      id: 'letters-notice',
      type: NotificationType.askAnswered,
      title: 'Letters notice',
      body: 'Controlled fixture',
      createdAt: DateTime.now(),
    ),
  ];
  @override
  Future<NotificationEntity> getNotification(String notificationId) async {
    lookups.add(notificationId);
    return notices.singleWhere((notice) => notice.id == notificationId);
  }

  @override
  Future<int> getUnreadCount() async => notices.length;
  @override
  Future<NotificationPageEntity> getFeed({
    int page = 1,
    int limit = 20,
  }) async => NotificationPageEntity(
    notifications: List.of(notices),
    hasNextPage: false,
  );
  @override
  Future<void> markRead(String notificationId) async {
    reads.add(notificationId);
    final index = notices.indexWhere((notice) => notice.id == notificationId);
    notices[index] = notices[index].copyWith(readAt: DateTime.now());
  }
}

final class _Journal implements IJournalRepository {
  @override
  Future<JournalPinStatus> getPinStatus() async =>
      const JournalPinStatus(set: true, unlocked: false);
  @override
  void clearLease() {}
  @override
  Future<void> lock() async {}
  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

final class _Social implements ISocialAuthService {
  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

final class _Cache implements IConversationCache {
  @override
  Future<List<ConversationCacheEntry>> readRecent({
    required String ownerUserId,
  }) async => [];
  @override
  Future<void> upsertSummaries({
    required String ownerUserId,
    required List<ConversationSummary> summaries,
  }) async {}
  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}
