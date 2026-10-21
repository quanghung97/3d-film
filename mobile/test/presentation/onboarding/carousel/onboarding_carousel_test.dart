import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show FontLoader;
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/core/theme/app_theme.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/onboarding/carousel/onboarding_carousel.dart';
import 'package:lifelight/presentation/onboarding/keys/onboarding_key.dart';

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

  for (final scenario in [
    (locale: 'en', size: const Size(390, 844), textScale: 1.0),
    (locale: 'vi', size: const Size(390, 844), textScale: 1.0),
    (locale: 'en', size: const Size(320, 568), textScale: 1.0),
    (locale: 'vi', size: const Size(390, 844), textScale: 1.5),
  ]) {
    testWidgets(
      'renders all six slides in ${scenario.locale} at ${scenario.size} with text scale ${scenario.textScale}',
      (tester) async {
        tester.view.devicePixelRatio = 1;
        tester.view.physicalSize = scenario.size;
        addTearDown(tester.view.resetDevicePixelRatio);
        addTearDown(tester.view.resetPhysicalSize);
        final semantics = tester.ensureSemantics();
        try {
          var completed = 0;
          await tester.pumpWidget(
            ScreenUtilPlusInit(
              designSize: const Size(390, 844),
              builder: (context, _) => MaterialApp(
                theme: AppTheme.western,
                locale: Locale(scenario.locale),
                localizationsDelegates: AppLocalizations.localizationsDelegates,
                supportedLocales: AppLocalizations.supportedLocales,
                builder: (context, child) => MediaQuery(
                  data: MediaQuery.of(
                    context,
                  ).copyWith(textScaler: TextScaler.linear(scenario.textScale)),
                  child: child!,
                ),
                home: Scaffold(
                  body: OnboardingCarousel(onComplete: () => completed++),
                ),
              ),
            ),
          );
          await tester.pumpAndSettle();
          final l10n = AppLocalizations.of(
            tester.element(find.byKey(OnboardingKey.carousel)),
          )!;
          final titles = [
            l10n.onboardingSlide1Title,
            l10n.onboardingSlide2Title,
            l10n.onboardingSlide3Title,
            l10n.onboardingSlide4Title,
            l10n.onboardingSlide5Title,
            l10n.onboardingSlide6Title,
          ];
          final descriptions = [
            l10n.onboardingSlide1Description,
            l10n.onboardingSlide2Description,
            l10n.onboardingSlide3Description,
            l10n.onboardingSlide4Description,
            l10n.onboardingSlide5Description,
            l10n.onboardingSlide6Description,
          ];
          const artwork = [
            'assets/images/image_onboarding_priest.webp',
            'assets/images/image_onboarding_destiny.webp',
            'assets/images/image_onboarding_letters.webp',
            'assets/images/image_onboarding_birth_time.webp',
            'assets/images/image_onboarding_letters.webp',
            'assets/images/image_onboarding_letters.webp',
          ];
          final carouselRect = tester.getRect(
            find.byKey(OnboardingKey.carousel),
          );
          expect(carouselRect.left, 0);
          expect(carouselRect.width, scenario.size.width);
          final fixedControls = [
            OnboardingKey.carouselSkipButton,
            OnboardingKey.carouselContinueButton,
          ];
          final fixedElements = {
            for (final key in fixedControls)
              key: tester.element(find.byKey(key)),
          };
          final fixedRects = {
            for (final key in fixedControls)
              key: tester.getRect(find.byKey(key)),
          };
          final gesture = await tester.startGesture(
            tester.getCenter(find.byKey(OnboardingKey.carousel)),
          );
          await gesture.moveBy(const Offset(-120, 0));
          await tester.pump();
          for (final key in fixedControls) {
            expect(find.byKey(key), findsOneWidget);
            expect(tester.getRect(find.byKey(key)), fixedRects[key]);
            expect(tester.element(find.byKey(key)), same(fixedElements[key]));
          }
          await gesture.moveBy(const Offset(120, 0));
          await gesture.up();
          await tester.pumpAndSettle();
          final background = tester.element(
            find.byKey(OnboardingKey.carouselBackground),
          );
          final backgroundRect = tester.getRect(
            find.byKey(OnboardingKey.carouselBackground),
          );
          final indicator = tester.element(
            find.byKey(OnboardingKey.carouselIndicator),
          );
          final indicatorRect = tester.getRect(
            find.byKey(OnboardingKey.carouselIndicator),
          );
          for (var index = 0; index < titles.length; index++) {
            for (final key in fixedControls) {
              expect(tester.element(find.byKey(key)), same(fixedElements[key]));
              expect(tester.getRect(find.byKey(key)), fixedRects[key]);
            }
            expect(
              tester.element(find.byKey(OnboardingKey.carouselBackground)),
              same(background),
            );
            expect(
              tester.getRect(find.byKey(OnboardingKey.carouselBackground)),
              backgroundRect,
            );
            expect(
              tester.element(find.byKey(OnboardingKey.carouselIndicator)),
              same(indicator),
            );
            expect(
              tester.getRect(find.byKey(OnboardingKey.carouselIndicator)),
              indicatorRect,
            );
            expect(completed, 0);
            expect(
              tester
                  .widget<Text>(find.byKey(OnboardingKey.carouselTitle(index)))
                  .data,
              titles[index],
            );
            expect(
              tester
                  .widget<Text>(
                    find.byKey(OnboardingKey.carouselDescription(index)),
                  )
                  .data,
              descriptions[index],
            );
            final image = tester.widget<Image>(
              find.byKey(OnboardingKey.carouselArtwork(index)),
            );
            expect((image.image as AssetImage).assetName, artwork[index]);
            expect(
              tester
                  .getSemantics(
                    find.byKey(OnboardingKey.carouselContinueButton),
                  )
                  .label,
              endsWith(
                index == titles.length - 1
                    ? l10n.onboardingGetStarted
                    : l10n.onboardingContinue,
              ),
            );
            expect(tester.takeException(), isNull, reason: 'Slide $index');
            await tester.tap(find.byKey(OnboardingKey.carouselContinueButton));
            await tester.pumpAndSettle();
          }
          expect(completed, 1);
        } finally {
          semantics.dispose();
        }
      },
    );
  }

  testWidgets('Skip still completes the carousel from a newly added slide', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 844);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    var completed = 0;
    await tester.pumpWidget(
      ScreenUtilPlusInit(
        designSize: const Size(390, 844),
        builder: (context, _) => MaterialApp(
          theme: AppTheme.western,
          locale: const Locale('en'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: OnboardingCarousel(onComplete: () => completed++),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    for (var index = 0; index < 3; index++) {
      await tester.tap(find.byKey(OnboardingKey.carouselContinueButton));
      await tester.pumpAndSettle();
    }
    expect(find.byKey(OnboardingKey.carouselTitle(3)), findsOneWidget);
    await tester.tap(find.byKey(OnboardingKey.carouselSkipButton));
    await tester.pumpAndSettle();
    expect(completed, 1);
  });
}
