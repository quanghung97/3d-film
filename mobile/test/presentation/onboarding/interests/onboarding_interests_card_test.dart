import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_theme.dart';
import 'package:lifelight/core/theme/app_typography.dart';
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
    final baseColors = AppTheme.western.extension<AppColors>()!;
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
          theme: AppTheme.western.copyWith(extensions: [appColors]),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const Scaffold(
            body: OnboardingInterestsCard(
              selected: [InterpretationDomain.spiritual],
              onInterestToggled: _noop,
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      tester.widget<Text>(find.byKey(OnboardingKey.interestsDescription)).style,
      AppTypography.of(
        tester.element(find.byKey(OnboardingKey.interestsDescription)),
      ).body.text4OnboardingIntro.copyWith(color: descriptionColor),
    );
    final divider = find.byKey(OnboardingKey.interestsDivider);
    expect(divider, findsOneWidget);
    expect(tester.widget<Divider>(divider).color, dividerColor);
    expect(
      tester.widget<Text>(find.byKey(OnboardingKey.interestsPrompt)).style,
      AppTypography.of(
        tester.element(find.byKey(OnboardingKey.interestsPrompt)),
      ).body.text3Intrinsic.semibold.copyWith(color: promptColor),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('renders exactly the five MVP interests', (tester) async {
    await tester.pumpWidget(
      ScreenUtilPlusInit(
        designSize: const Size(390, 844),
        builder: (context, _) => MaterialApp(
          theme: AppTheme.western,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const Scaffold(
            body: OnboardingInterestsCard(
              selected: [InterpretationDomain.spiritual],
              onInterestToggled: _noop,
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    const mvpInterests = ['health', 'career', 'finance', 'spiritual', 'love'];
    final catalog = find.byKey(OnboardingKey.interestsCatalog);
    expect(catalog, findsOneWidget);
    expect(
      tester.widget<Wrap>(catalog).children,
      hasLength(mvpInterests.length),
    );
    for (final interest in mvpInterests) {
      expect(
        find.byKey(OnboardingKey.interestOption(interest)),
        findsOneWidget,
      );
    }
    for (final removedInterest in [
      'spirituality',
      'lovePartnership',
      'family',
      'fengShuiLifestyle',
    ]) {
      expect(
        find.byKey(OnboardingKey.interestOption(removedInterest)),
        findsNothing,
      );
    }
  });
}

void _noop(InterpretationDomain interest) {}
