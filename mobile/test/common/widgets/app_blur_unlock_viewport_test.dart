import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/common/widgets/app_blur_unlock_viewport.dart';
import 'package:lifelight/common/widgets/keys/app_blur_unlock_viewport_key.dart';
import 'package:lifelight/core/theme/app_theme.dart';
import 'package:lifelight/core/theme/app_colors.dart';

void main() {
  for (final size in [
    const Size(320, 568),
    const Size(390, 844),
    const Size(844, 390),
    const Size(768, 1024),
  ]) {
    testWidgets('pins only the visible blur at $size', (tester) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final showBlur = ValueNotifier(true);
      addTearDown(showBlur.dispose);
      await tester.pumpWidget(_harness(showBlur));
      await tester.pumpAndSettle();
      final action = find.byKey(AppBlurUnlockViewportKey.action);
      final scroll = find.byKey(AppBlurUnlockViewportKey.scroll);
      expect(action, findsNothing);
      expect(find.byKey(AppBlurUnlockViewportKey.backdrop), findsNothing);
      await tester.drag(scroll, const Offset(0, -1100));
      await tester.pumpAndSettle();
      expect(action.hitTestable(), findsOneWidget);
      final backdrop = find.byKey(AppBlurUnlockViewportKey.backdrop);
      expect(backdrop, findsOneWidget);
      final gradient =
          (tester.widget<DecoratedBox>(backdrop).decoration as BoxDecoration)
                  .gradient!
              as LinearGradient;
      final background = tester.element(backdrop).appColors.bg.scaffold;
      expect(gradient.begin, Alignment.topCenter);
      expect(gradient.end, Alignment.bottomCenter);
      expect(gradient.colors.first, background.withValues(alpha: 0));
      expect(gradient.colors.last, background.withValues(alpha: 0));
      expect(gradient.colors[1], background.withValues(alpha: .8));
      final viewport = tester.getRect(
        find.byKey(AppBlurUnlockViewportKey.viewport),
      );
      final pinned = tester.getRect(action);
      expect(viewport.bottom - pinned.bottom, closeTo(24.h, .001));
      expect(pinned.left, closeTo(16, .001));
      await tester.drag(scroll, const Offset(0, -200));
      await tester.pumpAndSettle();
      expect(tester.getRect(action), pinned);
      showBlur.value = false;
      await tester.pumpAndSettle();
      expect(action, findsNothing);
      expect(find.byKey(AppBlurUnlockViewportKey.backdrop), findsNothing);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets(
    'reacts to reveal layout without scrolling and removes stale action',
    (tester) async {
      final clearHeight = ValueNotifier(1600.0);
      final showBlur = ValueNotifier(true);
      addTearDown(clearHeight.dispose);
      addTearDown(showBlur.dispose);
      await tester.pumpWidget(_harness(showBlur, clearHeight: clearHeight));
      await tester.pumpAndSettle();
      final action = find.byKey(AppBlurUnlockViewportKey.action);
      expect(action, findsNothing);
      clearHeight.value = 100;
      await tester.pumpAndSettle();
      expect(action.hitTestable(), findsOneWidget);
      clearHeight.value = 1600;
      await tester.pumpAndSettle();
      expect(action, findsNothing);
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
      expect(tester.takeException(), isNull);
    },
  );
}

Widget _harness(
  ValueNotifier<bool> showBlur, {
  ValueNotifier<double>? clearHeight,
}) => ScreenUtilPlusInit(
  designSize: const Size(390, 844),
  builder: (context, _) => MaterialApp(
    theme: AppTheme.western,
    home: Scaffold(
      body: SafeArea(
        child: AppBlurUnlockViewport(
          key: AppBlurUnlockViewportKey.viewport,
          backdropKey: AppBlurUnlockViewportKey.backdrop,
          child: SingleChildScrollView(
            key: AppBlurUnlockViewportKey.scroll,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (clearHeight != null)
                  ValueListenableBuilder<double>(
                    valueListenable: clearHeight,
                    builder: (context, height, _) => SizedBox(height: height),
                  )
                else
                  const SizedBox(height: 1400),
                ValueListenableBuilder<bool>(
                  valueListenable: showBlur,
                  builder: (context, enabled, _) => enabled
                      ? const AppBlurUnlockRegion(
                          key: AppBlurUnlockViewportKey.region,
                          insets: EdgeInsets.symmetric(horizontal: 16),
                          action: SizedBox(
                            key: AppBlurUnlockViewportKey.action,
                            height: 48,
                            child: ColoredBox(color: Colors.amber),
                          ),
                          child: SizedBox(height: 2000),
                        )
                      : const SizedBox(height: 2000),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  ),
);
