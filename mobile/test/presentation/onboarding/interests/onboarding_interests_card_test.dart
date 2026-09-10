import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_theme.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/onboarding/interests/onboarding_interests_options.dart';
import 'package:lifelight/presentation/onboarding/interests/widgets/onboarding_interests_card.dart';
import 'package:lifelight/presentation/onboarding/keys/onboarding_key.dart';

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

  testWidgets('uses semantic app colors for card content', (tester) async {
    final baseColors = AppTheme.light.extension<AppColors>()!;
    const descriptionColor = Color(0xFF123456);
    const promptColor = Color(0xFF234567);
    const dividerColor = Color(0xFF345678);
    final appColors = baseColors.copyWith(
      text: baseColors.text.copyWith(
        secondary: descriptionColor,
        onPrimary: promptColor,
      ),
      border: baseColors.border.copyWith(secondary: dividerColor),
    );

    await tester.pumpWidget(
      ScreenUtilPlusInit(
        designSize: const Size(390, 844),
        builder: (context, _) => MaterialApp(
          theme: AppTheme.light.copyWith(extensions: [appColors]),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const Scaffold(
            body: OnboardingInterestsCard(
              selected: [OnboardingInterest.spirituality],
              onInterestToggled: _noop,
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      tester
          .widget<Text>(find.byKey(OnboardingKey.interestsDescription))
          .style
          ?.color,
      descriptionColor,
    );
    expect(tester.widget<Divider>(find.byType(Divider)).color, dividerColor);
    expect(
      tester
          .widget<Text>(find.byKey(OnboardingKey.interestsPrompt))
          .style
          ?.color,
      promptColor,
    );
    expect(tester.takeException(), isNull);
  });
}

void _noop(OnboardingInterest interest) {}
