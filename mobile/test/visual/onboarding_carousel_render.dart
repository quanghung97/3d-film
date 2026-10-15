import 'dart:io';
import 'dart:ui' show ImageByteFormat;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart' show FontLoader;
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/core/theme/app_theme.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/onboarding/carousel/onboarding_carousel.dart';
import 'package:lifelight/presentation/onboarding/keys/onboarding_key.dart';

// Capture the real carousel at Figma's canvas without introducing device chrome.
void main() {
  setUpAll(() async {
    final loader = FontLoader('Lora')
      ..addFont(
        File(
          'assets/fonts/Lora-Variable.ttf',
        ).readAsBytes().then((bytes) => bytes.buffer.asByteData()),
      );
    await loader.load();
  });

  for (final locale in ['en', 'vi']) {
    testWidgets('captures all six $locale carousel slides', (tester) async {
      tester.view.devicePixelRatio = 2;
      tester.view.physicalSize = const Size(780, 1688);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPhysicalSize);
      await tester.pumpWidget(
        ScreenUtilPlusInit(
          designSize: const Size(390, 844),
          builder: (context, _) => MaterialApp(
            theme: AppTheme.western,
            locale: Locale(locale),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            debugShowCheckedModeBanner: false,
            home: RepaintBoundary(
              key: OnboardingKey.screen,
              child: Scaffold(body: OnboardingCarousel(onComplete: () {})),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final context = tester.element(find.byKey(OnboardingKey.carousel));
      await tester.runAsync(() async {
        for (final path in const [
          'assets/images/image_onboarding_priest.webp',
          'assets/images/image_onboarding_destiny.webp',
          'assets/images/image_onboarding_letters.webp',
          'assets/images/image_onboarding_birth_time.webp',
        ]) {
          await precacheImage(AssetImage(path), context);
        }
      });
      await tester.pumpAndSettle();
      final timestamp = DateTime.now()
          .toIso8601String()
          .substring(0, 19)
          .replaceAll('-', '')
          .replaceAll(':', '')
          .replaceAll('T', '-');
      for (var index = 0; index < 6; index++) {
        expect(find.byKey(OnboardingKey.carouselTitle(index)), findsOneWidget);
        expect(tester.takeException(), isNull);
        await tester.runAsync(() async {
          final boundary = tester.renderObject<RenderRepaintBoundary>(
            find.byKey(OnboardingKey.screen),
          );
          final image = await boundary.toImage(pixelRatio: 2);
          final bytes = await image.toByteData(format: ImageByteFormat.png);
          image.dispose();
          final file = File(
            '../.ui-workspace/onboarding-carousel-login/app_screenshots/'
            'onboarding-carousel--after-slide-${index + 1}--390x844--$locale--western--$timestamp.png',
          );
          await file.parent.create(recursive: true);
          await file.writeAsBytes(bytes!.buffer.asUint8List());
        });
        await tester.tap(find.byKey(OnboardingKey.carouselContinueButton));
        await tester.pumpAndSettle();
      }
    });
  }
}
