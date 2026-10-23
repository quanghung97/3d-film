import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:lifelight/app/router/routes.dart';
import 'package:lifelight/core/theme/app_theme.dart';
import 'package:lifelight/data/notification/models/responses/notification_response.dart';
import 'package:lifelight/domain/astrology/entities/astrology_mode.dart';
import 'package:lifelight/domain/core/failures/app_failure.dart';
import 'package:lifelight/domain/core/failures/app_failure_reason.dart';
import 'package:lifelight/domain/notification/entities/notification_entity.dart';
import 'package:lifelight/domain/notification/entities/notification_action.dart';
import 'package:lifelight/presentation/synastry/keys/synastry_key.dart';
import 'package:lifelight/domain/notification/i_notification_repository.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/nav_conversation/conversation_detail/conversation_draft_args.dart';
import 'package:lifelight/presentation/nav_home/keys/home_key.dart';
import 'package:lifelight/presentation/notification/keys/notification_key.dart';
import 'package:lifelight/presentation/notification/notification_navigation_service.dart';

import '../../support/fake_transit_api.dart';

void main() {
  testWidgets(
    'legacy sealed Synastry notice shows its envelope without opening',
    (tester) async {
      final repository = _Repository();
      final router = await _pump(tester);
      final service = NotificationNavigationService(repository);
      await service.followPushData(tester.element(find.byKey(_homeKey)), {
        'type': 'synastry-answered',
        'turnId': 't1',
      });
      await tester.pumpAndSettle();
      expect(find.byKey(SynastryKey.sealedScreen), findsOneWidget);
      expect(find.byKey(_lettersKey), findsNothing);
      expect(router.state.pathParameters['turnId'], 't1');
      expect(repository.requestedIds, isEmpty);
    },
  );

  for (final withAction in [false, true]) {
    testWidgets('opened Synastry awaits reading return (action: $withAction)', (
      tester,
    ) async {
      final notice = NotificationEntity(
        id: 'opened-notice',
        type: NotificationType.synastryAnswered,
        title: 'Opened reading',
        body: 'Controlled fixture',
        createdAt: DateTime.utc(2026, 10, 13),
        data: const {'turnId': 't1', 'status': 'answered_opened'},
        action: withAction
            ? const NotificationAction(
                version: 1,
                type: NotificationActionType.synastryLetters,
                turnId: 't1',
              )
            : null,
      );
      final repository = _Repository(notification: notice);
      final router = await _pump(tester);
      final service = NotificationNavigationService(repository);
      var returned = false;
      final following = service
          .followNotification(tester.element(find.byKey(_homeKey)), notice)
          .then((_) => returned = true);
      await tester.pumpAndSettle();
      expect(find.byKey(SynastryKey.readingScreen), findsOneWidget);
      expect(find.byKey(_lettersKey), findsNothing);
      expect(returned, isFalse);
      expect(repository.requestedIds, [notice.id]);
      expect(repository.readIds, isEmpty);
      router.pop();
      await tester.pumpAndSettle();
      await following;
      expect(returned, isTrue);
      expect(find.byKey(_homeKey), findsOneWidget);
    });
  }

  for (final freshStatus in ['answered_sealed', 'answered_opened', null]) {
    testWidgets('Synastry feed tap resolves current status: $freshStatus', (
      tester,
    ) async {
      final stale =
          _notice('synastry-answered', {
            'type': 'synastry_letters',
            'turnId': 't1',
          }).copyWith(
            data: const {'status': 'answered_opened'},
            readAt: DateTime.utc(2026, 10, 14),
          );
      final fresh = stale.copyWith(data: {'status': ?freshStatus});
      final repository = _Repository(notification: fresh);
      final router = await _pump(tester);
      final service = NotificationNavigationService(repository);
      unawaited(
        service.followNotification(tester.element(find.byKey(_homeKey)), stale),
      );
      await tester.pumpAndSettle();

      final opened = freshStatus == 'answered_opened';
      expect(
        find.byKey(
          opened ? SynastryKey.readingScreen : SynastryKey.sealedScreen,
        ),
        findsOneWidget,
        reason: 'current route: ${router.state.uri}',
      );
      expect(
        router.state.uri.path,
        opened
            ? Routes.synastryReadingLaunchPath('t1')
            : Routes.synastryResultPath('t1'),
      );
      expect(repository.requestedIds, [stale.id]);
      expect(repository.readIds, isEmpty);
      router.pop();
      await tester.pumpAndSettle();
    });
  }

  testWidgets(
    'Synastry feed ownership failure retries rather than opening stale data',
    (tester) async {
      final stale = _notice('synastry-answered', {
        'type': 'synastry_letters',
        'turnId': 't1',
      }).copyWith(data: const {'status': 'answered_opened'});
      final repository = _Repository(notification: stale)
        ..failure = const AppFailure(AppFailureReason.resourceNotFound);
      final router = await _pump(tester);
      final service = NotificationNavigationService(repository);
      unawaited(
        service.followNotification(tester.element(find.byKey(_homeKey)), stale),
      );
      await tester.pumpAndSettle();
      expect(find.byKey(NotificationKey.actionError), findsOneWidget);
      expect(find.byKey(SynastryKey.readingScreen), findsNothing);
      expect(find.byKey(SynastryKey.sealedScreen), findsNothing);
      expect(router.state.uri.path, Routes.home);

      repository
        ..failure = null
        ..notification = stale.copyWith(
          data: const {'status': 'answered_sealed'},
        );
      await tester.tap(find.byKey(NotificationKey.actionRetry));
      await tester.pumpAndSettle();
      expect(find.byKey(SynastryKey.sealedScreen), findsOneWidget);
      expect(repository.requestedIds, [stale.id, stale.id]);
      expect(repository.readIds, isEmpty);
    },
  );

  testWidgets('owned push uses the resource action and leaves letters unread', (
    tester,
  ) async {
    final repository = _Repository(
      notification: _notice('ask-answered', {
        'type': 'letters',
        'conversationId': 'c1',
      }),
    );
    final router = await _pump(tester);
    await NotificationNavigationService(repository).followPushData(
      tester.element(find.byKey(_homeKey)),
      {'type': 'ask-answered', 'notificationId': 'n1', 'turnId': 'untrusted'},
    );
    await tester.pumpAndSettle();
    expect(find.byKey(_askKey), findsOneWidget);
    expect(router.state.uri.path, Routes.conversationHistory);
    expect(repository.requestedIds, ['n1']);
    expect(repository.readIds, isEmpty);
  });

  testWidgets(
    'ownership failure stays put and retry resolves the same owned id',
    (tester) async {
      final repository = _Repository()
        ..failure = const AppFailure(AppFailureReason.resourceNotFound);
      final router = await _pump(tester);
      final service = NotificationNavigationService(repository);
      unawaited(
        service.followPushData(tester.element(find.byKey(_homeKey)), {
          'type': 'ask-answered',
          'notificationId': 'n1',
        }),
      );
      await tester.pumpAndSettle();
      expect(find.byKey(NotificationKey.actionError), findsOneWidget);
      expect(find.byKey(_askKey), findsNothing);
      repository
        ..failure = null
        ..notification = _notice('ask-answered', {'type': 'letters'});
      await tester.tap(find.byKey(NotificationKey.actionRetry));
      await tester.pumpAndSettle();
      expect(router.state.uri.path, Routes.conversationHistory);
      expect(repository.requestedIds, ['n1', 'n1']);
    },
  );

  testWidgets('duplicate delivery does not stack or fetch twice', (
    tester,
  ) async {
    final pending = Completer<NotificationEntity>();
    final repository = _Repository()..pending = pending;
    final router = await _pump(tester);
    final service = NotificationNavigationService(repository);
    final context = tester.element(find.byKey(_homeKey));
    const data = {'type': 'synastry-answered', 'notificationId': 'n1'};
    unawaited(service.followPushData(context, data));
    unawaited(service.followPushData(context, data));
    pending.complete(
      _notice('synastry-answered', {
        'type': 'synastry_letters',
        'turnId': 't1',
      }),
    );
    await tester.pumpAndSettle();
    expect(repository.requestedIds, ['n1']);
    expect(find.byKey(SynastryKey.sealedScreen), findsOneWidget);
    router.pop();
    await tester.pumpAndSettle();
    expect(find.byKey(_homeKey), findsOneWidget);
  });

  for (final snapshot in <Object?>[
    null,
    {'id': 'broken'},
    {'planet': 'Unknown'},
  ]) {
    testWidgets(
      'missing or malformed snapshot offers retry without opening another card: $snapshot',
      (tester) async {
        final repository = _Repository(
          notification: _notice('upcoming-event', {
            'type': 'transit_detail',
            'transitSnapshot': snapshot,
          }),
        );
        final router = await _pump(tester);
        final navigation = NotificationNavigationService(repository);
        unawaited(
          navigation.followPushData(tester.element(find.byKey(_homeKey)), {
            'notificationId': 'n1',
            'type': 'upcoming-event',
          }),
        );
        await tester.pumpAndSettle();
        expect(find.byKey(NotificationKey.actionError), findsOneWidget);
        expect(find.byKey(HomeKey.transitOrbitDetail), findsNothing);
        expect(router.state.uri.path, Routes.home);
        router.pop();
        await tester.pumpAndSettle();
      },
    );
  }

  testWidgets('logout invalidates a resource lookup before it navigates', (
    tester,
  ) async {
    final pending = Completer<NotificationEntity>();
    final repository = _Repository()..pending = pending;
    await _pump(tester);
    final service = NotificationNavigationService(repository);
    unawaited(
      service.followPushData(tester.element(find.byKey(_homeKey)), {
        'type': 'ask-answered',
        'notificationId': 'n1',
      }),
    );
    service.resetSession();
    pending.complete(_notice('ask-answered', {'type': 'letters'}));
    await tester.pumpAndSettle();
    expect(find.byKey(_homeKey), findsOneWidget);
    expect(find.byKey(_askKey), findsNothing);
  });

  for (final locale in ['en', 'vi']) {
    for (final mode in AstrologyMode.values) {
      final question = locale == 'vi'
          ? 'Tôi nên chuẩn bị gì cho giai đoạn Mộc Tinh?'
          : 'How can I prepare for my Jupiter period?';
      testWidgets(
        '$locale ${mode.name} Dasha opens an editable prepared draft',
        (tester) async {
          final repository = _Repository();
          final router = await _pump(tester, locale: locale, mode: mode);
          final notification = _notice('dasha-upcoming', {
            'type': 'ask_prefill',
            'question': question,
            'mode': mode.wireValue,
          });
          await NotificationNavigationService(repository).followNotification(
            tester.element(find.byKey(_homeKey)),
            notification,
          );
          await tester.pumpAndSettle();
          expect(find.byKey(_draftKey), findsOneWidget);
          expect(
            (router.state.extra! as ConversationDraftArgs).question,
            question,
          );
          expect((router.state.extra! as ConversationDraftArgs).mode, mode);
          expect(repository.readIds, isEmpty);
          expect(repository.requestedIds, isEmpty);
        },
      );

      testWidgets(
        '$locale ${mode.name} snapshot detail keeps its dates and suggested Ask',
        (tester) async {
          final repository = _Repository();
          final router = await _pump(tester, locale: locale, mode: mode);
          final card = FakeTransitApi.upcomingCardJson()
            ..['chatQuestions'] = [question]
            ..['narrativeWindow'] = {
              'startAtUtc': '2026-12-02T00:00:00Z',
              'startAtLocal': '2026-12-02T07:00:00+07:00',
              'endAtUtc': '2026-12-09T00:00:00Z',
              'endAtLocal': '2026-12-09T07:00:00+07:00',
              'precision': 'computed-transition',
              'role': 'transition',
            };
          final notice = _notice('upcoming-event', {
            'type': 'transit_detail',
            'mode': mode.wireValue,
            'transitSnapshot': card,
          });
          final service = NotificationNavigationService(repository);
          await service.followNotification(
            tester.element(find.byKey(_homeKey)),
            notice,
          );
          await tester.pumpAndSettle();
          expect(find.byKey(HomeKey.transitOrbitDetail), findsOneWidget);
          expect(
            tester
                .widget<Text>(find.byKey(HomeKey.transitOrbitDetailDays))
                .data,
            contains('2'),
          );
          final suggestion = find.byKey(
            HomeKey.transitOrbitDetailSuggestion(question),
          );
          await tester.ensureVisible(suggestion);
          await tester.tap(suggestion);
          await tester.pumpAndSettle();
          expect(find.byKey(_draftKey), findsOneWidget);
          final args = router.state.extra! as ConversationDraftArgs;
          expect(args.question, question);
          expect(args.mode, mode);
          expect(args.transit?.eventId, 'card-saturn');
          expect(args.transit?.occursAt, DateTime.utc(2026, 12, 2).toLocal());
          expect(args.transit?.exitAt, DateTime.utc(2026, 12, 9).toLocal());
          expect(repository.requestedIds, isEmpty);
        },
      );
    }
  }

  testWidgets('unknown action versions and types safely do nothing', (
    tester,
  ) async {
    await _pump(tester);
    final context = tester.element(find.byKey(_homeKey));
    final service = NotificationNavigationService(_Repository());
    for (final action in [
      {'version': 2, 'type': 'letters'},
      {'type': 'future_action'},
    ]) {
      await service.followNotification(
        context,
        _notice('ask-answered', action),
      );
      await tester.pumpAndSettle();
      expect(find.byKey(_homeKey), findsOneWidget);
      expect(find.byKey(_askKey), findsNothing);
    }
  });
}

NotificationEntity _notice(String type, Map<String, dynamic> action) =>
    NotificationResponse.fromJson({
      'id': 'n1',
      'type': type,
      'title': 'Prepared notice',
      'body': 'Controlled fixture',
      'created_at': '2026-10-13T00:00:00Z',
      'data': {
        'action': {'version': 1, ...action},
      },
    }).toEntity();

const _homeKey = ValueKey<String>('test.home');
const _askKey = ValueKey<String>('test.ask');
const _lettersKey = ValueKey<String>('test.synastry.letters');
const _draftKey = ValueKey<String>('test.draft');

Future<GoRouter> _pump(
  WidgetTester tester, {
  String locale = 'en',
  AstrologyMode mode = AstrologyMode.vedic,
}) async {
  tester.view
    ..physicalSize = const Size(430, 932)
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final router = GoRouter(
    initialLocation: Routes.home,
    routes: [
      GoRoute(
        path: Routes.home,
        builder: (_, _) => const Scaffold(key: _homeKey),
      ),
      GoRoute(
        path: Routes.conversationHistory,
        builder: (_, _) => const Scaffold(key: _askKey),
      ),
      GoRoute(
        path: Routes.synastryLetters,
        builder: (_, _) => const Scaffold(key: _lettersKey),
      ),
      GoRoute(
        path: Routes.synastryResult,
        builder: (_, _) => const Scaffold(key: SynastryKey.sealedScreen),
      ),
      GoRoute(
        path: Routes.synastryReadingLaunch,
        builder: (_, _) => const Scaffold(key: SynastryKey.readingScreen),
      ),
      GoRoute(
        path: Routes.conversationDetail,
        builder: (_, _) => const Scaffold(key: _draftKey),
      ),
    ],
  );
  addTearDown(router.dispose);
  await tester.pumpWidget(
    ScreenUtilPlusInit(
      designSize: const Size(390, 844),
      builder: (_, _) => MaterialApp.router(
        theme: mode == AstrologyMode.vedic ? AppTheme.vedic : AppTheme.western,
        locale: Locale(locale),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        routerConfig: router,
      ),
    ),
  );
  await tester.pumpAndSettle();
  return router;
}

final class _Repository implements INotificationRepository {
  _Repository({this.notification});
  NotificationEntity? notification;
  Completer<NotificationEntity>? pending;
  Exception? failure;
  final requestedIds = <String>[];
  final readIds = <String>[];
  @override
  Future<NotificationEntity> getNotification(String notificationId) async {
    requestedIds.add(notificationId);
    if (failure case final error?) throw error;
    if (pending case final completer?) return completer.future;
    return notification!;
  }

  @override
  Future<void> markRead(String notificationId) async =>
      readIds.add(notificationId);
  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}
