import 'package:astara/core/theme/app_theme.dart';
import 'package:astara/l10n/app_localizations.dart';
import 'package:astara/presentation/splash/keys/splash_key.dart';
import 'package:astara/presentation/splash/splash_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../visual/ui_evidence_capture.dart';

void main() => splashScreenTests();

void splashScreenTests() {
  setUpAll(loadUiEvidenceFonts);
  testWidgets(
    'startup renders accessible live brand copy without delaying exit',
    (tester) async {
      tester.view
        ..physicalSize = const Size(390, 844)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(
        ScreenUtilPlusInit(
          designSize: const Size(390, 844),
          minTextAdapt: true,
          autoRebuild: false,
          builder: (_, _) => MaterialApp(
            theme: AppTheme.western,
            locale: const Locale('en'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: const RepaintBoundary(
              key: SplashKey.captureBoundary,
              child: SplashScreen(),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.runAsync(
        () => precacheImage(
          const AssetImage('assets/images/splash_background.webp'),
          tester.element(find.byKey(SplashKey.screen)),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byKey(SplashKey.title), findsOneWidget);
      expect(tester.widget<Text>(find.byKey(SplashKey.title)).data, 'Astara');
      expect(
        tester.widget<Text>(find.byKey(SplashKey.tagline)).data,
        'Vedic wisdom, personally yours',
      );
      final style = tester.widget<Text>(find.byKey(SplashKey.title)).style!;
      expect(style.fontFamily, 'Lora');
      expect(style.fontSize, 40);
      expect(style.fontWeight, FontWeight.w400);
      expect(style.height, 1.28);
      expect(tester.getCenter(find.byKey(SplashKey.title)).dx, closeTo(195, 1));
      expect(
        tester.getRect(find.byKey(SplashKey.artwork)),
        const Rect.fromLTWH(0, 0, 390, 844),
      );
      await tester.runAsync(
        () => captureUiEvidence(
          tester,
          SplashKey.captureBoundary,
          screen: 'astara-splash',
          state: 'startup',
          locale: 'en',
          theme: 'western',
        ),
      );
      tester.view.physicalSize = const Size(320, 568);
      await tester.pumpAndSettle();
      expect(tester.getCenter(find.byKey(SplashKey.title)).dx, closeTo(160, 1));
      expect(tester.takeException(), isNull);
      for (final size in const [Size(844, 390), Size(768, 1024)]) {
        tester.view.physicalSize = size;
        await tester.pumpAndSettle();
        expect(
          tester.getCenter(find.byKey(SplashKey.title)).dx,
          closeTo(size.width / 2, 1),
        );
        expect(tester.takeException(), isNull);
      }
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await tester.pumpAndSettle();
      expect(find.byKey(SplashKey.tagline), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
      expect(find.byKey(SplashKey.screen), findsNothing);
    },
  );
}
