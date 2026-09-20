import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/core/theme/app_theme.dart';
import 'package:lifelight/domain/notification/entities/notification_entity.dart';
import 'package:lifelight/domain/notification/entities/notification_page_entity.dart';
import 'package:lifelight/domain/notification/i_notification_repository.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/notification/bloc/notification_list_bloc.dart';
import 'package:lifelight/presentation/notification/keys/notification_key.dart';
import 'package:lifelight/presentation/notification/notification_screen.dart';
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
}

NotificationPageEntity _page(List<String> ids, {bool unread = false}) =>
    NotificationPageEntity(
      notifications: [
        for (final id in ids)
          NotificationEntity(
            id: id,
            type: NotificationType.inspirational,
            title: 'Title $id',
            body: 'Body $id',
            createdAt: DateTime.now().toUtc().subtract(
              const Duration(hours: 5),
            ),
            readAt: unread ? null : DateTime.now().toUtc(),
          ),
      ],
      hasNextPage: false,
    );

final class _Repository with NoopDeviceTokenRegistration implements INotificationRepository {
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
