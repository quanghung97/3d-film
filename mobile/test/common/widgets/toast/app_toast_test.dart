import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/app/router/app_router.dart';
import 'package:lifelight/common/widgets/keys/app_toast_key.dart';
import 'package:lifelight/common/widgets/toast/app_toast.dart';
import 'package:lifelight/common/widgets/toast/app_toast_type.dart';
import 'package:lifelight/core/theme/app_theme.dart';
import 'package:lifelight/l10n/app_localizations.dart';

void main() {
  setUp(() {
    final view =
        TestWidgetsFlutterBinding.instance.platformDispatcher.views.first;
    view.devicePixelRatio = 1.0;
    view.physicalSize = const Size(390, 844);
    addTearDown(() {
      view.resetPhysicalSize();
      view.resetDevicePixelRatio();
    });
  });

  group('rendering', () {
    testWidgets('renders the title above the message', (tester) async {
      await tester.pumpWidget(
        _harness(
          const AppToast(
            title: 'Vận Trình Khởi Sắc',
            message: 'Cung Mặt Trời của bạn đã chuyển dịch qua góc tốt lành.',
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(
        tester.widget<Text>(find.byKey(AppToastKey.title)).data,
        'Vận Trình Khởi Sắc',
      );
      expect(
        tester.widget<Text>(find.byKey(AppToastKey.message)).data,
        'Cung Mặt Trời của bạn đã chuyển dịch qua góc tốt lành.',
      );
      expect(
        tester.getTopLeft(find.byKey(AppToastKey.title)).dy,
        lessThan(tester.getTopLeft(find.byKey(AppToastKey.message)).dy),
      );
    });

    testWidgets('omits the title row when no title is supplied', (
      tester,
    ) async {
      await tester.pumpWidget(
        _harness(const AppToast(message: 'Chỉ có nội dung')),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(AppToastKey.title), findsNothing);
      expect(find.byKey(AppToastKey.message), findsOneWidget);
    });

    testWidgets('renders a distinct accent glyph per type', (tester) async {
      final tints = <AppToastType, Color>{};

      for (final type in AppToastType.values) {
        await tester.pumpWidget(
          _harness(AppToast(title: type.name, message: 'Nội dung', type: type)),
        );
        await tester.pumpAndSettle();

        tints[type] = type.accentColor;
        expect(
          find.byKey(AppToastKey.icon),
          findsOneWidget,
          reason: '${type.name} must render its own glyph',
        );
      }

      expect(
        tints.values.toSet(),
        hasLength(AppToastType.values.length),
        reason: 'each type needs a visually distinct accent',
      );
    });

    testWidgets('wraps a long message instead of clipping it', (tester) async {
      await tester.pumpWidget(
        _harness(
          const AppToast(
            title: 'Góc Chiếu Xung Khắc',
            message:
                'Sao Hỏa đang tạo góc vuông khó khăn với vị trí sao chủ quản. '
                'Nên giữ tâm thế bình tĩnh, tránh xung đột không đáng có.',
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(
        tester.getSize(find.byKey(AppToastKey.message)).height,
        greaterThan(40),
        reason: 'the description spans multiple lines at 390pt wide',
      );
    });
  });

  group('drag to dismiss', () {
    testWidgets('an upward drag removes the toast', (tester) async {
      await tester.pumpWidget(_overlayHarness());
      await tester.pump();

      AppToast.show(title: 'Nghịch Hành Cản Trở', message: 'Phiên đã hết hạn.');
      await tester.pumpAndSettle();
      expect(find.byKey(AppToastKey.card), findsOneWidget);

      await tester.drag(find.byKey(AppToastKey.card), const Offset(0, -200));
      await tester.pumpAndSettle();

      expect(find.byKey(AppToastKey.card), findsNothing);
    });

    testWidgets('a downward drag leaves the toast in place', (tester) async {
      await tester.pumpWidget(_overlayHarness());
      await tester.pump();

      AppToast.show(title: 'Nghịch Hành Cản Trở', message: 'Phiên đã hết hạn.');
      await tester.pumpAndSettle();

      await tester.drag(find.byKey(AppToastKey.card), const Offset(0, 200));
      await tester.pumpAndSettle();

      expect(find.byKey(AppToastKey.card), findsOneWidget);

      // Drain the auto-dismiss timer the surviving toast still owns.
      await tester.pump(const Duration(seconds: 4));
    });

    testWidgets('a dismissed toast does not double-remove on timeout', (
      tester,
    ) async {
      await tester.pumpWidget(_overlayHarness());
      await tester.pump();

      AppToast.show(title: 'Nghịch Hành Cản Trở', message: 'Phiên đã hết hạn.');
      await tester.pumpAndSettle();

      await tester.drag(find.byKey(AppToastKey.card), const Offset(0, -200));
      await tester.pumpAndSettle();
      // Let the auto-dismiss deadline pass after the manual dismissal.
      await tester.pump(const Duration(seconds: 4));

      expect(tester.takeException(), isNull);
      expect(find.byKey(AppToastKey.card), findsNothing);
    });
  });

  group('auto dismiss', () {
    testWidgets('removes itself once the duration elapses', (tester) async {
      await tester.pumpWidget(_overlayHarness());
      await tester.pump();

      AppToast.show(
        title: 'Kỳ Trăng Tròn Tiếp Theo',
        message: 'Trăng Tròn tại cung Song Tử sẽ diễn ra sau 3 ngày nữa.',
        duration: const Duration(seconds: 2),
      );
      await tester.pumpAndSettle();
      expect(find.byKey(AppToastKey.card), findsOneWidget);

      await tester.pump(const Duration(seconds: 3));
      await tester.pumpAndSettle();

      expect(find.byKey(AppToastKey.card), findsNothing);
    });
  });
}

/// Mounts one toast directly, for rendering assertions.
Widget _harness(Widget child) => ScreenUtilPlusInit(
  designSize: const Size(390, 844),
  builder: (context, _) => MaterialApp(
    theme: AppTheme.vedic,
    locale: const Locale('en'),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: Scaffold(
      body: Align(alignment: Alignment.topCenter, child: child),
    ),
  ),
);

/// Mounts a real root navigator so `AppToast.show` has an overlay to target.
Widget _overlayHarness() => ScreenUtilPlusInit(
  designSize: const Size(390, 844),
  builder: (context, _) => MaterialApp(
    navigatorKey: rootNavigatorKey,
    theme: AppTheme.vedic,
    locale: const Locale('en'),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: const Scaffold(body: SizedBox()),
  ),
);
