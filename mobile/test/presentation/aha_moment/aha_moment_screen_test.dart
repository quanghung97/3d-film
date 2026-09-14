import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/core/theme/app_theme.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/aha_moment/aha_moment_screen.dart';
import 'package:lifelight/presentation/aha_moment/keys/aha_moment_key.dart';

void main() {
  setUp(() {
    final view =
        TestWidgetsFlutterBinding.instance.platformDispatcher.views.first;
    view.devicePixelRatio = 1;
    view.physicalSize = const Size(390, 844);
    addTearDown(() {
      view.resetPhysicalSize();
      view.resetDevicePixelRatio();
    });
  });

  testWidgets('renders the design copy for the first glimpse', (tester) async {
    await tester.pumpWidget(
      ScreenUtilPlusInit(
        designSize: const Size(390, 844),
        builder: (context, _) => MaterialApp(
          theme: AppTheme.light,
          locale: const Locale('en'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const AhaMomentScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(AhaMomentKey.screen), findsOneWidget);
    expect(find.byKey(AhaMomentKey.eyebrow), findsOneWidget);
    expect(find.byKey(AhaMomentKey.title), findsOneWidget);
    expect(find.byKey(AhaMomentKey.card), findsOneWidget);
    expect(find.byKey(AhaMomentKey.cardTitle), findsOneWidget);
    expect(find.text('Your First Glimpse'), findsOneWidget);
    expect(find.text('Astrology Interpretation'), findsOneWidget);
  });

  testWidgets('exposes a keyed continuation after the first glimpse', (
    tester,
  ) async {
    var continued = false;
    await tester.pumpWidget(
      ScreenUtilPlusInit(
        designSize: const Size(390, 844),
        builder: (context, _) => MaterialApp(
          theme: AppTheme.light,
          locale: const Locale('en'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: AhaMomentScreen(onContinue: () => continued = true),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(AhaMomentKey.continueButton));

    expect(continued, isTrue);
  });
}
