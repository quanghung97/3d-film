import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/common/widgets/keys/refresh_wrapper_key.dart';
import 'package:lifelight/common/widgets/refresh_wrapper.dart';
import 'package:lifelight/core/theme/app_theme.dart';
import 'package:lifelight/l10n/app_localizations.dart';

void main() {
  testWidgets('does not show the refresh indicator while scrolling forward', (
    tester,
  ) async {
    await tester.pumpWidget(_harness());

    final gesture = await tester.startGesture(const Offset(200, 400));
    await gesture.moveBy(const Offset(0, -80));
    await tester.pump();

    expect(find.byKey(RefreshWrapperKey.indicator), findsNothing);

    await gesture.up();
  });

  testWidgets('shows the refresh indicator after a pull is armed', (
    tester,
  ) async {
    await tester.pumpWidget(_harness());

    final gesture = await tester.startGesture(const Offset(200, 400));
    await gesture.moveBy(const Offset(0, 200));
    await tester.pump();

    expect(find.byKey(RefreshWrapperKey.indicator), findsOneWidget);

    await gesture.up();
  });
}

Widget _harness() => ScreenUtilPlusInit(
  designSize: const Size(390, 844),
  builder: (context, _) => MaterialApp(
    theme: AppTheme.western,
    locale: const Locale('en'),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: Scaffold(
      body: RefreshWrapper(
        onRefresh: () async {},
        child: ListView.builder(
          physics: const AlwaysScrollableScrollPhysics(),
          itemCount: 20,
          itemBuilder: (_, index) =>
              SizedBox(height: 80, child: Text('$index')),
        ),
      ),
    ),
  ),
);
