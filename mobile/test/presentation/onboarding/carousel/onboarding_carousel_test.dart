import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show FontLoader;
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:astara/core/theme/app_theme.dart';
import 'package:astara/l10n/app_localizations.dart';
import 'package:astara/presentation/onboarding/carousel/onboarding_carousel.dart';
import 'package:astara/presentation/onboarding/carousel/widgets/onboarding_carousel_video.dart';
import 'package:astara/presentation/onboarding/keys/onboarding_key.dart';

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
    (locale: 'en', size: const Size(430, 932), textScale: 1.0),
    (locale: 'en', size: const Size(844, 390), textScale: 1.0),
    (locale: 'vi', size: const Size(768, 1024), textScale: 1.0),
  ]) {
    testWidgets(
      'renders exactly two ordered slides in ${scenario.locale} at ${scenario.size} with text scale ${scenario.textScale}',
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
                home: RepaintBoundary(
                  key: OnboardingKey.captureBoundary,
                  child: Scaffold(
                    body: OnboardingCarousel(onComplete: () => completed++),
                  ),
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
            l10n.onboardingSlide5Title,
          ];
          final descriptions = [
            l10n.onboardingSlide1Description,
            l10n.onboardingSlide5Description,
          ];
          expect(
            find.byKey(OnboardingKey.carouselIndicatorDot(1)),
            findsOneWidget,
          );
          expect(
            find.byKey(OnboardingKey.carouselIndicatorDot(2)),
            findsNothing,
          );
          const artwork = [
            'assets/videos/onboarding_carousel_priest.mp4',
            'assets/videos/onboarding_carousel_compatibility.mp4',
          ];
          if (scenario.size == const Size(390, 844) &&
              scenario.textScale == 1) {
            final skipLabel = tester.getRect(
              find.byKey(OnboardingKey.carouselSkipLabel),
            );
            expect(skipLabel.top, closeTo(56, 0.1));
            expect(skipLabel.right, closeTo(366, 0.1));
            final cta = tester.getRect(
              find.byKey(OnboardingKey.carouselContinueButton),
            );
            expect(cta.height, closeTo(52, 0.1));
            final label = tester.widget<Text>(
              find.byKey(OnboardingKey.carouselContinueLabel),
            );
            expect(label.style!.fontSize, closeTo(16, 0.1));
            expect(label.style!.fontWeight, FontWeight.w400);
          }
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
          await gesture.moveBy(const Offset(-40, 0));
          await tester.pump();
          final firstDot = find.byKey(OnboardingKey.carouselIndicatorDot(0));
          final nextDot = find.byKey(OnboardingKey.carouselIndicatorDot(1));
          final indicatorContext = tester.element(firstDot);
          expect(
            tester.getSize(firstDot).width,
            inExclusiveRange(indicatorContext.w(6), indicatorContext.w(24)),
          );
          expect(
            tester.getSize(nextDot).width,
            inExclusiveRange(indicatorContext.w(6), indicatorContext.w(24)),
          );
          expect(
            tester.getSize(firstDot).width + tester.getSize(nextDot).width,
            closeTo(indicatorContext.w(30), 0.01),
          );
          expect(
            tester.getSize(firstDot).height,
            closeTo(indicatorContext.h(6), 0.01),
          );
          for (final key in fixedControls) {
            expect(find.byKey(key), findsOneWidget);
            expect(tester.getRect(find.byKey(key)), fixedRects[key]);
            expect(tester.element(find.byKey(key)), same(fixedElements[key]));
          }
          await gesture.moveBy(const Offset(160, 0));
          await gesture.up();
          await tester.pumpAndSettle();
          expect(tester.getSize(firstDot).width, indicatorContext.w(24));
          expect(tester.getSize(nextDot).width, indicatorContext.w(6));
          expect(
            tester.getRect(nextDot).left - tester.getRect(firstDot).right,
            closeTo(indicatorContext.w(8), 0.01),
          );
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
            if (scenario.locale == 'en' &&
                scenario.size == const Size(390, 844)) {
              expect(
                tester
                    .getRect(find.byKey(OnboardingKey.carouselTitle(index)))
                    .top,
                closeTo(531, 1),
              );
            }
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
            final image = tester.widget<OnboardingCarouselVideo>(
              find.byKey(OnboardingKey.carouselArtwork(index)),
            );
            expect(image.asset, artwork[index]);
            expect(image.active, isTrue);
            final fadeFinder = find.byKey(
              OnboardingKey.carouselArtworkFade(index),
            );
            expect(fadeFinder, findsOneWidget);
            final fade = tester.widget<DecoratedBox>(fadeFinder);
            final gradient =
                (fade.decoration as BoxDecoration).gradient! as LinearGradient;
            expect(gradient.begin, Alignment.topCenter);
            expect(gradient.end, Alignment.bottomCenter);
            expect(gradient.colors, const [
              Color(0x000A0A0A),
              Color(0xFF0A0A0A),
            ]);
            final artworkRect = tester.getRect(
              find.byKey(OnboardingKey.carouselArtwork(index)),
            );
            final fadeRect = tester.getRect(fadeFinder);
            expect(fadeRect.bottom, closeTo(artworkRect.bottom, 0.01));
            expect(
              fadeRect.height / artworkRect.height,
              closeTo(145 / 504, 0.001),
            );
            if (scenario.locale == 'en' &&
                scenario.size == const Size(430, 932)) {
              expect(
                tester
                    .getSize(find.byKey(OnboardingKey.carouselArtwork(index)))
                    .height,
                lessThanOrEqualTo(430 * 504 / 390),
              );
            }
            if (Platform.environment['CAPTURE_CAROUSEL_UI'] == 'true' &&
                    scenario.locale == 'en' &&
                    [
                      const Size(390, 844),
                      const Size(320, 568),
                    ].contains(scenario.size) ||
                Platform.environment['CAPTURE_CAROUSEL_UI'] == 'true' &&
                    scenario.size == const Size(768, 1024)) {
              await _capture(tester, index, scenario.size, scenario.locale);
            }
            expect(
              tester
                  .getSemantics(
                    find.byKey(OnboardingKey.carouselContinueButton),
                  )
                  .label,
              endsWith(l10n.onboardingContinue),
            );
            if (scenario.size == const Size(320, 568) ||
                scenario.size == const Size(768, 1024)) {
              final titleBefore = tester.getRect(
                find.byKey(OnboardingKey.carouselTitle(index)),
              );
              expect(
                tester
                    .getRect(
                      find.byKey(OnboardingKey.carouselDescription(index)),
                    )
                    .bottom,
                lessThanOrEqualTo(carouselRect.bottom + 1),
              );
              await tester.drag(
                find.byKey(OnboardingKey.carouselTitle(index)),
                const Offset(0, -500),
              );
              await tester.pumpAndSettle();
              expect(
                tester.getRect(find.byKey(OnboardingKey.carouselTitle(index))),
                titleBefore,
              );
              expect(
                tester
                    .getRect(
                      find.byKey(OnboardingKey.carouselDescription(index)),
                    )
                    .bottom,
                lessThanOrEqualTo(carouselRect.bottom + 1),
                reason:
                    'The complete copy remains reachable above the fixed footer',
              );
            }
            expect(tester.takeException(), isNull, reason: 'Slide $index');
            await tester.tap(find.byKey(OnboardingKey.carouselContinueButton));
            await tester.pumpAndSettle();
          }
          expect(completed, 1);
          await tester.drag(
            find.byKey(OnboardingKey.carousel),
            const Offset(800, 0),
          );
          await tester.pumpAndSettle();
          expect(
            tester
                .widget<PageView>(find.byKey(OnboardingKey.carousel))
                .controller!
                .page,
            lessThan(2),
          );
        } finally {
          semantics.dispose();
        }
      },
    );
  }

  testWidgets(
    'resizes indicator on the same mounted carousel without losing the page',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(390, 844);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPhysicalSize);
      await tester.pumpWidget(
        ScreenUtilPlusInit(
          designSize: const Size(390, 844),
          minTextAdapt: true,
          autoRebuild: false,
          builder: (context, _) => MaterialApp(
            theme: AppTheme.western,
            locale: const Locale('en'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: Scaffold(body: OnboardingCarousel(onComplete: () {})),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(OnboardingKey.carouselContinueButton));
      await tester.pumpAndSettle();
      final carouselElement = tester.element(
        find.byKey(OnboardingKey.carousel),
      );
      final active = find.byKey(OnboardingKey.carouselIndicatorDot(1));
      for (final size in [
        const Size(430, 932),
        const Size(320, 568),
        const Size(390, 844),
      ]) {
        tester.view.physicalSize = size;
        await tester.pumpAndSettle();
        final context = tester.element(active);
        expect(
          tester.element(find.byKey(OnboardingKey.carousel)),
          same(carouselElement),
        );
        expect(
          tester
              .widget<PageView>(find.byKey(OnboardingKey.carousel))
              .controller!
              .page,
          1,
        );
        expect(tester.getSize(active).width, closeTo(context.w(24), 0.01));
        expect(tester.getSize(active).height, closeTo(context.h(6), 0.01));
        expect(tester.takeException(), isNull);
      }
    },
  );

  for (final reducedMotion in [false, true]) {
    testWidgets(
      'guards rapid Continue taps with reduced motion $reducedMotion',
      (tester) async {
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
              builder: (context, child) => MediaQuery(
                data: MediaQuery.of(
                  context,
                ).copyWith(disableAnimations: reducedMotion),
                child: child!,
              ),
              home: Scaffold(
                body: OnboardingCarousel(onComplete: () => completed++),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        final continueButton = find.byKey(OnboardingKey.carouselContinueButton);
        await tester.tap(continueButton);
        await tester.tap(continueButton);
        await tester.pump();
        final page = tester.widget<PageView>(
          find.byKey(OnboardingKey.carousel),
        );
        if (reducedMotion) {
          expect(page.controller!.page, 1);
        } else {
          await tester.pump(const Duration(milliseconds: 210));
          expect(page.controller!.page, greaterThan(0));
          expect(page.controller!.page, lessThan(1));
          expect(
            tester
                .getSize(find.byKey(OnboardingKey.carouselIndicatorDot(0)))
                .width,
            inExclusiveRange(
              tester.element(continueButton).w(6),
              tester.element(continueButton).w(24),
            ),
          );
          expect(
            tester
                .getSize(find.byKey(OnboardingKey.carouselIndicatorDot(1)))
                .width,
            inExclusiveRange(
              tester.element(continueButton).w(6),
              tester.element(continueButton).w(24),
            ),
          );
        }
        await tester.pumpAndSettle();
        expect(page.controller!.page, 1);
        for (var index = 1; index < 2; index++) {
          await tester.tap(continueButton);
          await tester.pumpAndSettle();
        }
        await tester.tap(continueButton);
        await tester.pump();
        expect(completed, 1);
      },
    );
  }

  testWidgets('Skip still completes the carousel from the second slide', (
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
    for (var index = 0; index < 1; index++) {
      await tester.tap(find.byKey(OnboardingKey.carouselContinueButton));
      await tester.pumpAndSettle();
    }
    expect(find.byKey(OnboardingKey.carouselTitle(1)), findsOneWidget);
    final skip = find.byKey(OnboardingKey.carouselSkipButton);
    final skipStyle = tester.widget<TextButton>(skip).style!;
    expect(
      skipStyle.padding!.resolve({}),
      EdgeInsets.symmetric(
        horizontal: tester.element(skip).w(12),
        vertical: tester.element(skip).h(6),
      ),
    );
    expect(skipStyle.shape!.resolve({}), isA<RoundedRectangleBorder>());
    final originalRect = tester.getRect(skip);
    tester.view.physicalSize = const Size(320, 568);
    await tester.pumpAndSettle();
    final resizedStyle = tester.widget<TextButton>(skip).style!;
    expect(
      resizedStyle.padding!.resolve({}),
      EdgeInsets.symmetric(
        horizontal: tester.element(skip).w(12),
        vertical: tester.element(skip).h(6),
      ),
    );
    expect(tester.getRect(skip).right, 320 - tester.element(skip).w(12));
    expect(tester.getRect(skip).width, lessThan(originalRect.width));
    final background = tester
        .widget<TextButton>(skip)
        .style!
        .backgroundColor
        ?.resolve({});
    expect(background, Colors.transparent);
    await tester.tap(skip);
    await tester.pumpAndSettle();
    expect(completed, 1);
  });
}

Future<void> _capture(
  WidgetTester tester,
  int index,
  Size size,
  String locale,
) async {
  await tester.pump();
  final boundary = tester.renderObject<RenderRepaintBoundary>(
    find.byKey(OnboardingKey.captureBoundary),
  );
  final bytes = await tester.runAsync(() async {
    final image = await boundary.toImage();
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    image.dispose();
    return data;
  });
  final timestamp = DateTime.now().toUtc().toIso8601String().replaceAll(
    RegExp(r'[^0-9]'),
    '',
  );
  await tester.runAsync(() async {
    final directory = Directory(
      '../.ui-workspace/login-onboarding-carousel/app_screenshots',
    );
    await directory.create(recursive: true);
    await File(
      '${directory.path}/onboarding-carousel-static--after-slide-${index + 1}--${size.width.toInt()}x${size.height.toInt()}--$locale--western--$timestamp.png',
    ).writeAsBytes(bytes!.buffer.asUint8List());
  });
}
