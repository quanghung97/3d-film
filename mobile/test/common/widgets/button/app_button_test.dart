import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/common/widgets/button/app_button.dart';
import 'package:lifelight/common/widgets/keys/app_button_key.dart';
import 'package:lifelight/core/theme/app_theme.dart';

void main() {
  testWidgets('renders the label', (tester) async {
    await tester.pumpWidget(
      _harness(AppButton(label: 'Continue', onPressed: () {})),
    );
    await tester.pumpAndSettle();

    expect(
      tester.widget<Text>(find.byKey(AppButtonKey.label)).data,
      'Continue',
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'applies size-based horizontal padding to buttons except text-only link',
    (tester) async {
      for (final variant in AppButtonVariant.values) {
        for (final size in AppButtonSize.values) {
          await tester.pumpWidget(
            _harness(
              AppButton(
                label: 'Label',
                size: size,
                variant: variant,
                onPressed: () {},
              ),
            ),
          );
          await tester.pumpAndSettle();

          final padding = tester.widget<Padding>(
            find.byKey(AppButtonKey.contentPadding),
          );
          final expectedPadding = switch (size) {
            AppButtonSize.s => 12.0,
            AppButtonSize.m => 16.0,
            AppButtonSize.l => 24.0,
          };
          final expectedHorizontalPadding = variant == AppButtonVariant.link
              ? 0.0
              : expectedPadding;

          expect(
            padding.padding,
            EdgeInsets.symmetric(horizontal: expectedHorizontalPadding.r),
          );
        }
      }
    },
  );

  for (final variant in AppButtonVariant.values) {
    for (final size in AppButtonSize.values) {
      testWidgets('renders $variant at size $size without exception', (
        tester,
      ) async {
        await tester.pumpWidget(
          _harness(
            AppButton(
              label: 'Label',
              variant: variant,
              size: size,
              onPressed: () {},
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byKey(AppButtonKey.button), findsOneWidget);
        expect(tester.takeException(), isNull);
      });
    }
  }

  testWidgets('invokes onPressed when tapped and enabled', (tester) async {
    var taps = 0;
    await tester.pumpWidget(
      _harness(AppButton(label: 'Continue', onPressed: () => taps++)),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(AppButtonKey.button));
    await tester.pumpAndSettle();

    expect(taps, 1);
    expect(tester.takeException(), isNull);
  });

  testWidgets('does not invoke onPressed when disabled', (tester) async {
    var taps = 0;
    await tester.pumpWidget(
      _harness(
        AppButton(label: 'Continue', enabled: false, onPressed: () => taps++),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(AppButtonKey.button), warnIfMissed: false);
    await tester.pumpAndSettle();

    expect(taps, 0);
    expect(tester.takeException(), isNull);
  });

  testWidgets('wrapped localized action grows without truncating large text', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 700);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      _harness(
        Center(
          child: SizedBox(
            width: 224,
            child: MediaQuery(
              data: const MediaQueryData(textScaler: TextScaler.linear(1.5)),
              child: AppButton(
                label: 'Kích hoạt lại và đăng nhập',
                wrapLabel: true,
                onPressed: () {},
              ),
            ),
          ),
        ),
      ),
    );
    final label = tester.widget<Text>(find.byKey(AppButtonKey.label));
    expect(label.maxLines, isNull);
    expect(label.overflow, isNot(TextOverflow.ellipsis));
    expect(
      tester.getSize(find.byKey(AppButtonKey.button)).height,
      greaterThan(48),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('dims the disabled button to half opacity', (tester) async {
    await tester.pumpWidget(
      _harness(AppButton(label: 'Continue', enabled: false, onPressed: () {})),
    );
    await tester.pumpAndSettle();

    final opacity = tester.widget<Opacity>(
      find.ancestor(
        of: find.byKey(AppButtonKey.button),
        matching: find.byType(Opacity),
      ),
    );
    expect(opacity.opacity, 0.5);
    expect(tester.takeException(), isNull);
  });

  testWidgets('keeps full opacity when enabled', (tester) async {
    await tester.pumpWidget(
      _harness(AppButton(label: 'Continue', onPressed: () {})),
    );
    await tester.pumpAndSettle();

    final opacityFinder = find.ancestor(
      of: find.byKey(AppButtonKey.button),
      matching: find.byType(Opacity),
    );
    if (opacityFinder.evaluate().isNotEmpty) {
      expect(tester.widget<Opacity>(opacityFinder).opacity, 1);
    }
    expect(tester.takeException(), isNull);
  });
}

Widget _harness(Widget child) => ScreenUtilPlusInit(
  designSize: const Size(390, 844),
  builder: (context, _) => MaterialApp(
    theme: AppTheme.western,
    home: Scaffold(body: child),
  ),
);
