import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:astara/core/theme/app_theme.dart';
import 'package:astara/l10n/app_localizations.dart';
import 'package:astara/presentation/onboarding/interests/widgets/onboarding_reading_voice_card.dart';
import 'package:astara/presentation/onboarding/keys/onboarding_key.dart';

void main() {
  testWidgets('reading voice choice uses compact 68 point design', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 844);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    await tester.pumpWidget(
      ScreenUtilPlusInit(
        designSize: const Size(390, 844),
        builder: (_, _) => MaterialApp(
          theme: AppTheme.western,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: ListView(
              children: [
                OnboardingReadingVoiceCard(
                  key: OnboardingKey.readingVoiceOption('beginnerFriendly'),
                  titleKey: OnboardingKey.readingVoiceTitle('beginnerFriendly'),
                  descriptionKey: OnboardingKey.readingVoiceDescription(
                    'beginnerFriendly',
                  ),
                  title: 'Beginner Friendly',
                  description: 'Clear, simple explanation',
                  selected: true,
                  onTap: () {},
                ),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(
      tester
          .getSize(
            find.byKey(OnboardingKey.readingVoiceOption('beginnerFriendly')),
          )
          .height,
      closeTo(68, .1),
    );
    expect(
      tester
          .widget<Text>(
            find.byKey(OnboardingKey.readingVoiceTitle('beginnerFriendly')),
          )
          .style!
          .fontSize,
      12,
    );
  });
}
