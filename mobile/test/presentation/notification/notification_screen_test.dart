import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/core/theme/app_theme.dart';
import 'package:lifelight/domain/notification/entities/notification_entity.dart';
import 'package:lifelight/domain/notification/entities/notification_page_entity.dart';
import 'package:lifelight/domain/notification/i_notification_repository.dart';
import 'package:lifelight/app/router/routes.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/notification/bloc/notification_list_bloc.dart';
import 'package:lifelight/presentation/notification/keys/notification_key.dart';
import 'package:lifelight/presentation/notification/notification_navigation_service.dart';
import 'package:lifelight/presentation/notification/notification_screen.dart';
import 'package:lifelight/domain/synastry/i_synastry_repository.dart';
import '../../support/notification_repository_test_stubs.dart';

void main() {
  testWidgets('lists the loaded notifications as cards', (tester) async {
    _setFigmaViewport(tester);
    await tester.pumpWidget(
      _harness(
        _Repository(
          pages: [
            _page(['a', 'b']),
          ],
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(NotificationKey.turnItem('a')), findsOneWidget);
    expect(find.byKey(NotificationKey.turnItem('b')), findsOneWidget);
    expect(
      tester.widget<Text>(find.byKey(NotificationKey.turnTitle('a'))).data,
      'Title a',
    );
  });

  testWidgets('starts the feed below the board plaque with 12px gaps', (
    tester,
  ) async {
    _setFigmaViewport(tester);
    await tester.pumpWidget(
      _harness(
        _Repository(
          pages: [
            _page(['a', 'b']),
          ],
        ),
      ),
    );
    await tester.pumpAndSettle();

    final first = tester.getRect(find.byKey(NotificationKey.turnItem('a')));
    final second = tester.getRect(find.byKey(NotificationKey.turnItem('b')));

    // Figma `2174:27026`: the list starts under the 64px top bar with 64px of
    // top padding, i.e. y = 172 on the canvas, 128 below the status bar.
    expect(first.topLeft, const Offset(20, 128));
    expect(second.top - first.bottom, closeTo(12, 0.01));
  });

  testWidgets('shows the empty state when the feed has no notifications', (
    tester,
  ) async {
    _setFigmaViewport(tester);
    await tester.pumpWidget(_harness(_Repository(pages: [_page([])])));
    await tester.pumpAndSettle();

    final empty = find.byKey(NotificationKey.emptyMessage);
    final l10n = AppLocalizations.of(tester.element(empty))!;

    expect(tester.widget<Text>(empty).data, l10n.notificationScreenEmpty);
  });

  testWidgets('opens the detail sheet when a notification is tapped', (
    tester,
  ) async {
    _setFigmaViewport(tester);
    await tester.pumpWidget(
      _harness(
        _Repository(
          pages: [
            _page(['a']),
          ],
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(NotificationKey.turnItem('a')));
    await tester.pumpAndSettle();

    expect(find.byKey(NotificationKey.detailSheet), findsOneWidget);
    expect(
      tester.widget<Text>(find.byKey(NotificationKey.detailTitle)).data,
      'Title a',
    );
  });

  testWidgets(
    'opens a Synastry notification directly without the detail sheet',
    (tester) async {
      _setFigmaViewport(tester);
      final repository = _Repository(
        pages: [
          _page(
            ['a'],
            unread: true,
            type: NotificationType.synastryAnswered,
            data: const {'turnId': 't1'},
          ),
        ],
      );
      final navigationService = _RecordingNavigationService();
      final router = _routerHarness(
        repository,
        navigationService: navigationService,
      );
      addTearDown(router.dispose);
      await tester.pumpWidget(_routedApp(router));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(NotificationKey.turnItem('a')));
      await tester.pumpAndSettle();

      expect(find.byKey(NotificationKey.detailSheet), findsNothing);
      expect(navigationService.followed?.id, 'a');
      expect(repository.markedRead, ['a']);
    },
  );

  testWidgets('marks an unread notification read once opened', (tester) async {
    _setFigmaViewport(tester);
    final repository = _Repository(
      pages: [
        _page(['a'], unread: true),
      ],
    );
    await tester.pumpWidget(_harness(repository));
    await tester.pumpAndSettle();

    expect(find.byKey(NotificationKey.turnUnreadDot('a')), findsOneWidget);

    await tester.tap(find.byKey(NotificationKey.turnItem('a')));
    await tester.pumpAndSettle();

    expect(repository.markedRead, ['a']);
  });

  testWidgets('close button pops only the notification detail sheet', (
    tester,
  ) async {
    _setFigmaViewport(tester);
    final router = _routerHarness(
      _Repository(
        pages: [
          _page(['a']),
        ],
      ),
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(_routedApp(router));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(NotificationKey.turnItem('a')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(NotificationKey.detailCloseButton));
    await tester.pumpAndSettle();

    expect(find.byKey(NotificationKey.detailSheet), findsNothing);
    expect(find.byKey(NotificationKey.screen), findsOneWidget);
  });

  group('deep link after the detail sheet closes', () {
    testWidgets('follows the link when the close button is used', (
      tester,
    ) async {
      _setFigmaViewport(tester);
      final router = _routerHarness(
        _Repository(
          pages: [
            _page(['a'], type: NotificationType.ahaMomentReady),
          ],
        ),
      );
      addTearDown(router.dispose);
      await tester.pumpWidget(_routedApp(router));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(NotificationKey.turnItem('a')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(NotificationKey.detailCloseButton));
      await tester.pumpAndSettle();

      expect(find.byKey(_ahaKey), findsOneWidget);
    });

    testWidgets('closing twice still pops only the detail sheet', (
      tester,
    ) async {
      _setFigmaViewport(tester);
      final router = _routerHarness(
        _Repository(
          pages: [
            _page(['a'], type: NotificationType.ahaMomentReady),
          ],
        ),
      );
      addTearDown(router.dispose);
      await tester.pumpWidget(_routedApp(router));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(NotificationKey.turnItem('a')));
      await tester.pumpAndSettle();
      final closeOffset = tester.getCenter(
        find.byKey(NotificationKey.detailCloseButton),
      );
      await tester.tapAt(closeOffset);
      await tester.tapAt(closeOffset);
      await tester.pumpAndSettle();

      expect(find.byKey(_ahaKey), findsOneWidget);
    });

    testWidgets(
      'does NOT navigate when the sheet is dismissed by tapping outside',
      (tester) async {
        // Dismissing a notice is not the same as acting on it: a barrier tap
        // used to push the aha screen, stranding the user on a screen they
        // never asked for.
        _setFigmaViewport(tester);
        final router = _routerHarness(
          _Repository(
            pages: [
              _page(['a'], type: NotificationType.ahaMomentReady),
            ],
          ),
        );
        addTearDown(router.dispose);
        await tester.pumpWidget(_routedApp(router));
        await tester.pumpAndSettle();

        await tester.tap(find.byKey(NotificationKey.turnItem('a')));
        await tester.pumpAndSettle();
        // Tap the modal barrier: the top-left corner is outside the sheet.
        await tester.tapAt(const Offset(10, 10));
        await tester.pumpAndSettle();

        expect(find.byKey(NotificationKey.detailSheet), findsNothing);
        expect(find.byKey(_ahaKey), findsNothing);
      },
    );
  });
}

const _ahaKey = ValueKey<String>('test.ahaMoment');

GoRouter _routerHarness(
  INotificationRepository repository, {
  NotificationNavigationService? navigationService,
}) => GoRouter(
  initialLocation: Routes.notifications,
  routes: [
    GoRoute(
      path: Routes.notifications,
      builder: (context, state) => BlocProvider<NotificationListBloc>(
        create: (_) =>
            NotificationListBloc(repository)
              ..add(const NotificationListEvent.started()),
        child: NotificationScreen(navigationService: navigationService),
      ),
    ),
    GoRoute(
      path: Routes.ahaMoment,
      builder: (context, state) =>
          const Scaffold(key: _ahaKey, body: SizedBox.shrink()),
    ),
  ],
);

Widget _routedApp(GoRouter router) => ScreenUtilPlusInit(
  designSize: const Size(390, 844),
  builder: (context, _) => MaterialApp.router(
    theme: AppTheme.western,
    locale: const Locale('en'),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    routerConfig: router,
  ),
);

NotificationPageEntity _page(
  List<String> ids, {
  bool unread = false,
  NotificationType type = NotificationType.inspirational,
  Map<String, dynamic>? data,
}) => NotificationPageEntity(
  notifications: [
    for (final id in ids)
      NotificationEntity(
        id: id,
        type: type,
        title: 'Title $id',
        body: 'Body $id',
        data: data,
        createdAt: DateTime.now().toUtc().subtract(const Duration(hours: 5)),
        readAt: unread ? null : DateTime.now().toUtc(),
      ),
  ],
  hasNextPage: false,
);

final class _Repository
    with NoopDeviceTokenRegistration
    implements INotificationRepository {
  _Repository({required this.pages});

  final List<NotificationPageEntity> pages;
  final markedRead = <String>[];

  @override
  Future<int> getUnreadCount() async => 0;

  @override
  Future<NotificationPageEntity> getFeed({
    int page = 1,
    int limit = INotificationRepository.defaultPageSize,
  }) async => pages[page - 1];

  @override
  Future<void> markRead(String notificationId) async {
    markedRead.add(notificationId);
  }
}

final class _RecordingNavigationService extends NotificationNavigationService {
  _RecordingNavigationService() : super(_NoopSynastryRepository());

  NotificationEntity? followed;

  @override
  Future<void> followNotification(
    BuildContext context,
    NotificationEntity notification,
  ) async {
    followed = notification;
  }
}

final class _NoopSynastryRepository implements ISynastryRepository {
  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

Widget _harness(INotificationRepository repository) => ScreenUtilPlusInit(
  designSize: const Size(390, 844),
  builder: (context, _) => MaterialApp(
    theme: AppTheme.western,
    locale: const Locale('en'),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: BlocProvider<NotificationListBloc>(
      create: (_) =>
          NotificationListBloc(repository)
            ..add(const NotificationListEvent.started()),
      child: const NotificationScreen(),
    ),
  ),
);

void _setFigmaViewport(WidgetTester tester) {
  tester.view
    ..physicalSize = const Size(390, 844)
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}
