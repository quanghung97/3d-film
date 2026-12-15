import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:integration_test/integration_test.dart';
import 'package:astara/app/notifications/push_notification_coordinator.dart';
import 'package:astara/app/router/app_router.dart';
import 'package:astara/app/router/routes.dart';
import 'package:astara/common/widgets/keys/app_toast_key.dart';
import 'package:astara/core/notifications/push_message.dart';
import 'package:astara/core/bloc/auth/auth_bloc.dart';
import 'package:astara/domain/auth/entities/user_entity.dart';
import 'package:astara/core/notifications/push_notification_service.dart';
import 'package:astara/core/theme/app_theme.dart';
import 'package:astara/domain/notification/entities/notification_entity.dart';
import 'package:astara/domain/notification/entities/notification_page_entity.dart';
import 'package:astara/domain/notification/i_notification_repository.dart';
import 'package:astara/l10n/app_localizations.dart';
import 'package:astara/presentation/notification/bloc/notification_list_bloc.dart';
import 'package:astara/presentation/notification/keys/notification_key.dart';
import 'package:astara/presentation/notification/notification_route_mapper.dart';
import 'package:astara/presentation/notification/notification_screen.dart';
import '../test/support/notification_repository_test_stubs.dart';
import '../test/presentation/notification/notification_action_journey_test.dart'
    as action_journeys;
import '../test/presentation/notification/notification_home_navigation_test.dart'
    as home_navigation;

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  action_journeys.main();
  home_navigation.notificationHomeNavigationJourneyTests();

  testWidgets('reads a notice from the notification center', (tester) async {
    final repository = _NotificationRepository();
    final router = GoRouter(
      navigatorKey: rootNavigatorKey,
      initialLocation: Routes.notifications,
      routes: [
        GoRoute(
          path: Routes.notifications,
          builder: (context, state) => BlocProvider<NotificationListBloc>(
            create: (_) =>
                NotificationListBloc(repository)
                  ..add(const NotificationListEvent.started()),
            child: const NotificationScreen(),
          ),
        ),
      ],
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(
      ScreenUtilPlusInit(
        designSize: const Size(390, 844),
        builder: (context, _) => MaterialApp.router(
          debugShowCheckedModeBanner: false,
          theme: AppTheme.vedic,
          locale: const Locale('en'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          routerConfig: router,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(NotificationKey.turnItem('n-1')), findsOneWidget);
    expect(find.byKey(NotificationKey.turnUnreadDot('n-1')), findsOneWidget);
    await binding.takeScreenshot('notification_center_list');

    await tester.tap(find.byKey(NotificationKey.turnItem('n-1')));
    await tester.pumpAndSettle();

    expect(find.byKey(NotificationKey.detailSheet), findsOneWidget);
    expect(find.byKey(NotificationKey.detailBannerLabel), findsOneWidget);
    await binding.takeScreenshot('notification_detail_sheet');

    expect(repository.markedRead, ['n-1']);

    await tester.tap(find.byKey(NotificationKey.detailCloseButton));
    await tester.pumpAndSettle();

    expect(find.byKey(NotificationKey.detailSheet), findsNothing);
    expect(find.byKey(NotificationKey.turnUnreadDot('n-1')), findsNothing);
  });

  testWidgets('follows actionable notices directly to Letters', (tester) async {
    final repository = _NotificationRepository();
    final router = GoRouter(
      navigatorKey: rootNavigatorKey,
      initialLocation: Routes.notifications,
      routes: [
        GoRoute(
          path: Routes.notifications,
          builder: (context, state) => BlocProvider<NotificationListBloc>(
            create: (_) =>
                NotificationListBloc(repository)
                  ..add(const NotificationListEvent.started()),
            child: const NotificationScreen(),
          ),
        ),
        GoRoute(
          path: Routes.synastryResult,
          builder: (context, state) => Scaffold(
            body: Text(
              state.pathParameters['turnId'] ?? '',
              key: _synastryTurnKey,
            ),
          ),
        ),
        GoRoute(
          path: Routes.conversationList,
          builder: (context, state) =>
              const Scaffold(key: _askListKey, body: SizedBox.shrink()),
        ),
        GoRoute(
          path: Routes.conversationDetail,
          builder: (context, state) => Scaffold(
            key: _conversationKey,
            body: Text(state.pathParameters['conversationId'] ?? ''),
          ),
        ),
      ],
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(
      ScreenUtilPlusInit(
        designSize: const Size(390, 844),
        builder: (context, _) => MaterialApp.router(
          debugShowCheckedModeBanner: false,
          theme: AppTheme.vedic,
          locale: const Locale('en'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          routerConfig: router,
        ),
      ),
    );
    await tester.pumpAndSettle();

    // n-2 is an `ask-failed` notice, which routes to the ask list.
    await tester.tap(find.byKey(NotificationKey.turnItem('n-2')));
    await tester.pumpAndSettle();
    expect(find.byKey(NotificationKey.detailSheet), findsNothing);

    expect(find.byKey(_askListKey), findsOneWidget);

    // Back to the center, then open the notice carrying a deep-link turnId.
    router.go(Routes.notifications);
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(NotificationKey.turnItem('n-3')));
    await tester.pumpAndSettle();
    expect(find.byKey(NotificationKey.detailSheet), findsNothing);

    final conversation = find.byKey(_askListKey);
    expect(conversation, findsOneWidget);
    expect(router.state.uri.path, Routes.conversationList);

    router.go(Routes.notifications);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(NotificationKey.turnItem('n-4')));
    await tester.pumpAndSettle();
    expect(find.byKey(NotificationKey.detailSheet), findsNothing);

    expect(tester.widget<Text>(find.byKey(_synastryTurnKey)).data, 'syn-42');
  });

  testWidgets('a tapped push deep links, a foreground push only toasts', (
    tester,
  ) async {
    // The transport publishes events; this app composition owns what they do.
    final push = _PushTransport();
    final router = GoRouter(
      navigatorKey: rootNavigatorKey,
      initialLocation: Routes.notifications,
      routes: [
        GoRoute(
          path: Routes.birthChart,
          builder: (_, _) => const Scaffold(key: _filmKey),
        ),
        GoRoute(
          path: Routes.notifications,
          builder: (context, state) => BlocProvider<NotificationListBloc>(
            create: (_) =>
                NotificationListBloc(_NotificationRepository())
                  ..add(const NotificationListEvent.started()),
            child: const NotificationScreen(),
          ),
        ),
        GoRoute(
          path: Routes.conversationList,
          builder: (context, state) =>
              const Scaffold(key: _askListKey, body: SizedBox.shrink()),
        ),
      ],
    );
    addTearDown(router.dispose);

    var detailVisible = true;
    final coordinator = PushNotificationCoordinator(
      service: push,
      resolveContext: () => rootNavigatorKey.currentContext,
      isConversationDetailVisible: () => detailVisible,
      readAuthState: () => const AuthState.authenticated(
        UserEntity(
          id: 'current-user',
          isNewUser: false,
          hasCompletedOnboarding: true,
          language: 'en',
        ),
      ),
    )..start();
    addTearDown(coordinator.dispose);

    await tester.pumpWidget(
      ScreenUtilPlusInit(
        designSize: const Size(390, 844),
        builder: (context, _) => MaterialApp.router(
          debugShowCheckedModeBanner: false,
          theme: AppTheme.vedic,
          locale: const Locale('en'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          routerConfig: router,
        ),
      ),
    );
    await tester.pumpAndSettle();

    push.emitForeground(
      const PushMessage(
        data: {
          'recipientUserId': 'current-user',
          'type': 'ask-answered',
          'conversationId': 'another-conversation',
        },
        title: 'Your answer is ready',
      ),
    );
    await tester.pump();
    await tester.pump();
    expect(find.byKey(AppToastKey.message), findsNothing);
    detailVisible = false;

    // A push outside conversation detail still surfaces copy.
    push.emitForeground(
      const PushMessage(
        data: {'type': 'ask-failed', 'recipientUserId': 'current-user'},
        title: 'We could not reach your advisor',
        body: 'Please try again',
      ),
    );
    await tester.pump();
    await tester.pump();
    await tester.pump();

    expect(
      tester.widget<Text>(find.byKey(AppToastKey.message)).data,
      'We could not reach your advisor — Please try again',
    );
    expect(find.byKey(_askListKey), findsNothing);
    await binding.takeScreenshot('notification_push_foreground_toast');

    // Let the toast expire so it does not outlive this journey.
    await tester.pump(const Duration(seconds: 4));

    // Delayed delivery for the previous account must neither toast nor navigate.
    const stale = PushMessage(
      data: {'type': 'ask-failed', 'recipientUserId': 'previous-user'},
      title: 'Old account preview',
    );
    push.emitForeground(stale);
    push.emitOpened(stale);
    await tester.pumpAndSettle();
    expect(find.byKey(AppToastKey.message), findsNothing);
    expect(find.byKey(_askListKey), findsNothing);

    // The same payload, this time tapped, is what navigates.
    push.emitOpened(
      const PushMessage(
        data: {'type': 'ask-failed', 'recipientUserId': 'current-user'},
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(_askListKey), findsOneWidget);
    await binding.takeScreenshot('notification_push_tap_deep_link');

    const filmReady = PushMessage(
      data: {
        'type': 'film-ready',
        'recipientUserId': 'current-user',
        'notificationId': 'film-1',
      },
      title: 'Your Film is ready',
      body: 'Open Birth Chart to watch it.',
    );
    push.emitForeground(filmReady);
    await tester.pumpAndSettle();
    expect(
      tester.widget<Text>(find.byKey(AppToastKey.message)).data,
      'Your Film is ready — Open Birth Chart to watch it.',
    );
    expect(find.byKey(_filmKey), findsNothing);
    await binding.takeScreenshot('film_ready_foreground_toast');
    await tester.pump(const Duration(seconds: 4));
    push.emitOpened(filmReady);
    await tester.pumpAndSettle();
    expect(find.byKey(_filmKey), findsOneWidget);
  });
}

/// A [PushNotificationService] stand-in that publishes the same typed events
/// the real FCM transport does, without needing a Firebase-delivered push.
final class _PushTransport implements PushNotificationService {
  final _foreground = StreamController<PushMessage>.broadcast();
  final _opened = StreamController<PushMessage>.broadcast();

  @override
  Stream<PushMessage> get foregroundMessages => _foreground.stream;

  @override
  Stream<PushMessage> get openedMessages => _opened.stream;

  void emitForeground(PushMessage message) => _foreground.add(message);
  void emitOpened(PushMessage message) => _opened.add(message);

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError(invocation.memberName.toString());
}

const _askListKey = ValueKey<String>('journey.askList');
const _filmKey = ValueKey<String>('journey.film');
const _conversationKey = ValueKey<String>('journey.conversation');
const _synastryTurnKey = ValueKey<String>('journey.synastryTurn');

final class _NotificationRepository
    with NoopDeviceTokenRegistration
    implements INotificationRepository {
  final markedRead = <String>[];

  @override
  Future<int> getUnreadCount() async => 1;

  @override
  Future<NotificationPageEntity> getFeed({
    int page = 1,
    int limit = INotificationRepository.defaultPageSize,
  }) async => NotificationPageEntity(
    notifications: [
      NotificationEntity(
        id: 'n-1',
        type: NotificationType.unknown,
        title: 'Tử vi hôm nay: Sư Tử',
        body:
            'Hôm nay, vũ trụ mở ra một cánh cổng năng lượng vô cùng dồi dào '
            'cho các Sư Tử. Mặt Trời, hành tinh chủ quản của bạn, đang tạo '
            'những góc chiếu hài hòa, thúc đẩy lòng kiêu hãnh và khao khát '
            'khẳng định bản thân.',
        createdAt: DateTime.now().toUtc(),
      ),
      NotificationEntity(
        id: 'n-2',
        type: NotificationType.askFailed,
        title: 'Thư từ The Priest đã tới',
        body: 'Hãy vào và kiểm tra ngay',
        createdAt: DateTime.now().toUtc().subtract(const Duration(hours: 5)),
        readAt: DateTime.now().toUtc(),
      ),
      // Carries the deep-link id the backend forwards from `args.turnId`.
      NotificationEntity(
        id: 'n-3',
        type: NotificationType.askAnswered,
        title: 'Your Ask Answer',
        body: 'Your advisor has answered your question.',
        data: const {NotificationRouteMapper.turnIdKey: 'turn-42'},
        createdAt: DateTime.now().toUtc().subtract(const Duration(days: 1)),
        readAt: DateTime.now().toUtc(),
      ),
      NotificationEntity(
        id: 'n-4',
        type: NotificationType.synastryAnswered,
        title: 'Your Synastry Reading',
        body: 'Your reading is ready. Open the letter to see it.',
        data: const {NotificationRouteMapper.turnIdKey: 'syn-42'},
        createdAt: DateTime.now().toUtc().subtract(const Duration(days: 2)),
        readAt: DateTime.now().toUtc(),
      ),
    ],
    hasNextPage: false,
  );

  @override
  Future<void> markRead(String notificationId) async {
    markedRead.add(notificationId);
  }
}
