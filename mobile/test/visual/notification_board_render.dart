// Visual-capture harness for the notification board (Figma `2174:26999`).
//
//   flutter test test/visual/notification_board_render.dart
//
// Writes .ui-workspace/notification-board/app_screenshots/app.png at the
// Figma canvas size (390x844 @2x), so compare_screenshots.py can diff it
// against the reference without rescaling either side.
//
// The screen is driven through the REAL NotificationListBloc with a stub
// repository holding the six rows the Figma frame shows.
//
// Not an acceptance test: behaviour lives in test/presentation/notification/.
import 'dart:io';
import 'dart:ui' show ImageByteFormat;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart' show FontLoader;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_svg/flutter_svg.dart' show svg;
import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/app/router/app_router.dart';
import 'package:lifelight/core/theme/app_theme.dart';
import 'package:lifelight/domain/notification/entities/notification_entity.dart';
import 'package:lifelight/domain/notification/entities/notification_page_entity.dart';
import 'package:lifelight/domain/notification/i_notification_repository.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/notification/bloc/notification_list_bloc.dart';
import 'package:lifelight/presentation/notification/notification_screen.dart';

import '../support/notification_repository_test_stubs.dart';

const _boundary = ValueKey<String>('notificationBoard.captureBoundary');

const _weekly =
    'Tuần này các hành tinh mang lại biến động lớn trong các mối quan hệ xã '
    'hội. Xem hướng dẫn cân bằng năng lượng.';

List<NotificationEntity> _figmaRows(DateTime now) => [
  NotificationEntity(
    id: 'priest-1',
    type: NotificationType.inspirational,
    title: 'Thư từ The Priest đã tới',
    body: 'Hãy vào và kiểm tra ngay',
    createdAt: now.subtract(const Duration(minutes: 30)),
  ),
  NotificationEntity(
    id: 'priest-2',
    type: NotificationType.inspirational,
    title: 'Thư từ The Priest đã tới',
    body: 'Hãy vào và kiểm tra ngay',
    createdAt: now.subtract(const Duration(minutes: 30)),
  ),
  NotificationEntity(
    id: 'questions-low',
    type: NotificationType.inspirational,
    title: 'Your Questions Are Running Low',
    body: 'You have 2 questions left today. Make them count.',
    createdAt: now.subtract(const Duration(hours: 1)),
  ),
  NotificationEntity(
    id: 'sun-sagittarius',
    type: NotificationType.inspirational,
    title: 'Mặt Trời đi vào Nhân Mã',
    body:
        'Khát vọng tự do và tri thức mới đang vẫy gọi bạn. Chu kỳ mới mang '
        'lại tinh thần lạc quan vượt trội.',
    createdAt: now.subtract(const Duration(days: 1)),
    readAt: now,
  ),
  for (final id in ['weekly-1', 'weekly-2'])
    NotificationEntity(
      id: id,
      type: NotificationType.inspirational,
      title: 'Dự báo tuần mới của bạn',
      body: _weekly,
      createdAt: now.subtract(const Duration(days: 3)),
      readAt: now,
    ),
];

void main() {
  setUpAll(() async {
    for (final family in const <String, String>{
      'Lora': 'assets/fonts/Lora-Variable.ttf',
      'Manjari': 'assets/fonts/Manjari-Regular.ttf',
    }.entries) {
      final loader = FontLoader(family.key)
        ..addFont(
          File(
            family.value,
          ).readAsBytes().then((bytes) => bytes.buffer.asByteData()),
        );
      await loader.load();
    }
  });

  testWidgets('renders the notification board to a PNG', (tester) async {
    final view =
        TestWidgetsFlutterBinding.instance.platformDispatcher.views.first;
    view.devicePixelRatio = 2;
    view.physicalSize = const Size(390 * 2, 844 * 2);
    // SafeArea must subtract the same chrome the Figma frame budgets for.
    view.viewPadding = const FakeViewPadding(top: 44 * 2, bottom: 34 * 2);
    view.padding = const FakeViewPadding(top: 44 * 2, bottom: 34 * 2);
    addTearDown(() {
      view.resetPhysicalSize();
      view.resetDevicePixelRatio();
      view.resetViewPadding();
      view.resetPadding();
    });

    final bloc = NotificationListBloc(
      _StubNotificationRepository(_figmaRows(DateTime.now().toUtc())),
    )..add(const NotificationListEvent.started());
    addTearDown(bloc.close);

    await tester.pumpWidget(
      ScreenUtilPlusInit(
        designSize: const Size(390, 844),
        builder: (context, _) => MaterialApp(
          theme: AppTheme.western,
          locale: const Locale('en'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          debugShowCheckedModeBanner: false,
          navigatorKey: rootNavigatorKey,
          home: RepaintBoundary(
            key: _boundary,
            child: BlocProvider<NotificationListBloc>.value(
              value: bloc,
              child: const NotificationScreen(),
            ),
          ),
        ),
      ),
    );

    for (var frame = 0; frame < 8; frame++) {
      await tester.pump(const Duration(milliseconds: 32));
    }

    // Image and SVG decoding resolve off the fake async zone; runAsync lets
    // those real futures complete so artwork actually appears.
    await tester.runAsync(() async {
      for (final element in find.byType(Image).evaluate()) {
        await precacheImage((element.widget as Image).image, element);
      }
      await Future<void>.delayed(const Duration(milliseconds: 300));
    });
    for (var frame = 0; frame < 8; frame++) {
      await tester.pump(const Duration(milliseconds: 32));
    }

    final boundary = tester.renderObject<RenderRepaintBoundary>(
      find.byKey(_boundary),
    );
    final image = boundary.toImageSync(pixelRatio: 2);
    final bytes = await image.toByteData(format: ImageByteFormat.png);
    image.dispose();

    final file = File(
      '../.ui-workspace/notification-board/app_screenshots/app.png',
    )..parent.createSync(recursive: true);
    file.writeAsBytesSync(bytes!.buffer.asUint8List());

    expect(file.existsSync(), isTrue);
    svg.cache.clear();
    // The feed keeps bloc streams open, so teardown never finishes; the PNG
    // is all this harness exists to produce.
    exit(0);
  });
}

final class _StubNotificationRepository
    with NoopDeviceTokenRegistration
    implements INotificationRepository {
  _StubNotificationRepository(this.rows);

  final List<NotificationEntity> rows;

  @override
  Future<int> getUnreadCount() async =>
      rows.where((row) => row.readAt == null).length;

  @override
  Future<NotificationPageEntity> getFeed({
    int page = 1,
    int limit = INotificationRepository.defaultPageSize,
  }) async => NotificationPageEntity(notifications: rows, hasNextPage: false);

  @override
  Future<void> markRead(String notificationId) async {}
}
