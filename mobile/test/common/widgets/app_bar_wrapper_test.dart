import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/common/widgets/app_bar_wrapper.dart';
import 'package:lifelight/common/widgets/keys/app_bar_wrapper_key.dart';
import 'package:lifelight/core/theme/app_theme.dart';
import 'package:lifelight/l10n/app_localizations.dart';

void main() {
  testWidgets('keeps the title centered when trailing has a wide layout', (
    tester,
  ) async {
    final oldPhysicalSize = tester.view.physicalSize;
    final oldDevicePixelRatio = tester.view.devicePixelRatio;
    tester.view
      ..physicalSize = const Size(390, 844)
      ..devicePixelRatio = 1;
    addTearDown(() {
      tester.view
        ..physicalSize = oldPhysicalSize
        ..devicePixelRatio = oldDevicePixelRatio;
    });

    await tester.pumpWidget(
      _harness(
        const AppBarWrapper(
          title: 'Ask The Priest',
          description: '1 of 1 remaining today',
          trailing: SizedBox(width: 100, height: 32),
        ),
      ),
    );

    final titleRect = tester.getRect(find.byKey(AppBarWrapperKey.title));
    expect(titleRect.center.dx, closeTo(195, 0.01));
    expect(find.byKey(AppBarWrapperKey.backButton), findsOneWidget);
    expect(find.byKey(AppBarWrapperKey.description), findsOneWidget);
    expect(find.byKey(AppBarWrapperKey.trailing), findsOneWidget);
  });
}

Widget _harness(Widget child) => ScreenUtilPlusInit(
  designSize: const Size(390, 844),
  builder: (context, _) => MaterialApp(
    theme: AppTheme.western,
    locale: const Locale('en'),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: child,
  ),
);
