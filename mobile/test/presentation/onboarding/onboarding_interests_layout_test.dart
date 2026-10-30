import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:astara/core/theme/app_theme.dart';
import 'package:astara/l10n/app_localizations.dart';
import 'package:astara/presentation/onboarding/interests/widgets/onboarding_interests_card.dart';
import 'package:astara/presentation/onboarding/keys/onboarding_key.dart';
import '../../visual/ui_evidence_capture.dart';

void main() {
  setUpAll(loadUiEvidenceFonts);
  for (final locale in ['vi', 'en', 'es', 'fr', 'zh', 'ja', 'ko']) {
    for (final width in (locale == 'vi' ? [390.0, 320.0] : [320.0])) {
      for (final scale in [1.0, 2.0]) {
        testWidgets(
          'full $locale interest labels at $width text scale $scale',
          (tester) async {
            tester.view.physicalSize = Size(width, 1000);
            tester.view.devicePixelRatio = 1;
            addTearDown(tester.view.resetPhysicalSize);
            addTearDown(tester.view.resetDevicePixelRatio);
            await tester.pumpWidget(
              ScreenUtilPlusInit(
                designSize: const Size(390, 844),
                builder: (_, _) => MaterialApp(
                  locale: Locale(locale),
                  theme: AppTheme.western,
                  localizationsDelegates:
                      AppLocalizations.localizationsDelegates,
                  supportedLocales: AppLocalizations.supportedLocales,
                  home: MediaQuery(
                    data: MediaQueryData(textScaler: TextScaler.linear(scale)),
                    child: Scaffold(
                      body: SingleChildScrollView(
                        child: RepaintBoundary(
                          key: OnboardingKey.captureBoundary,
                          child: OnboardingInterestsCard(
                            selected: const [],
                            onInterestToggled: (_) {},
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            );
            await tester.pumpAndSettle();
            for (final code in [
              'health',
              'career',
              'finance',
              'spiritual',
              'love',
            ]) {
              final label = find.byKey(OnboardingKey.interestLabel(code));
              final text = tester.widget<Text>(label);
              expect(text.maxLines, isNull);
              expect(text.overflow, isNot(TextOverflow.ellipsis));
              expect(
                tester.renderObject<RenderParagraph>(label).didExceedMaxLines,
                isFalse,
              );
              expect(
                tester
                    .getRect(find.byKey(OnboardingKey.interestsCard))
                    .contains(tester.getRect(label).bottomRight),
                isTrue,
              );
            }
            expect(
              tester
                  .widget<Text>(find.byKey(OnboardingKey.interestLabel('love')))
                  .data,
              (await AppLocalizations.delegate.load(
                Locale(locale),
              )).onboardingInterestLovePartnership,
            );
            expect(tester.takeException(), isNull);
            await tester.runAsync(
              () => captureUiEvidence(
                tester,
                OnboardingKey.captureBoundary,
                screen: 'onboarding-interests',
                state: 'full-labels-text-scale-$scale',
                locale: locale,
                theme: 'western',
              ),
            );
          },
        );
      }
    }
  }
}
