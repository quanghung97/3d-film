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
  testWidgets('startup renders the luminous brand artwork without old copy', (
    tester,
  ) async {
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
    await tester.runAsync(() async {
      final context = tester.element(find.byKey(SplashKey.screen));
      await precacheImage(
        const AssetImage('assets/images/splash_welcome.webp'),
        context,
      );
    });
    await tester.pumpAndSettle();
    expect(find.byKey(SplashKey.title), findsNothing);
    expect(find.byKey(SplashKey.tagline), findsNothing);
    final mark = find.byKey(SplashKey.ornament);
    expect(mark, findsOneWidget);
    expect(
      (tester.widget<Image>(mark).image as AssetImage).assetName,
      'assets/images/splash_welcome.webp',
    );
    expect(tester.widget<Image>(mark).fit, BoxFit.cover);
    expect(tester.getRect(mark), const Rect.fromLTWH(0, 0, 390, 844));
    expect(
      tester.getRect(find.byKey(SplashKey.artwork)),
      const Rect.fromLTWH(0, 0, 390, 844),
    );
    await tester.runAsync(
      () => captureUiEvidence(
        tester,
        SplashKey.captureBoundary,
        screen: 'astara-splash',
        state: 'luminous-brand',
        locale: 'en',
        theme: 'western',
      ),
    );
    for (final size in const [
      Size(320, 568),
      Size(844, 390),
      Size(768, 1024),
    ]) {
      tester.view.physicalSize = size;
      await tester.pumpAndSettle();
      expect(tester.getRect(mark), Offset.zero & size);
      expect(tester.takeException(), isNull);
    }
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await tester.pumpAndSettle();
    expect(mark, findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
    expect(find.byKey(SplashKey.screen), findsNothing);
  });
}
