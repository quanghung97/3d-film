import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:astara/core/theme/app_theme.dart';
import 'package:astara/core/theme/app_colors.dart';
import 'package:astara/l10n/app_localizations.dart';
import 'package:astara/presentation/onboarding/interests/onboarding_interests_options.dart';
import 'package:astara/presentation/onboarding/interests/widgets/onboarding_interests_card.dart';
import 'package:astara/presentation/onboarding/keys/onboarding_key.dart';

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

  testWidgets('shows interests directly without an explanatory card', (
    tester,
  ) async {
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
    expect(find.byKey(OnboardingKey.interestsDescription), findsNothing);
    expect(find.byKey(OnboardingKey.interestsPrompt), findsNothing);
    expect(find.byKey(OnboardingKey.interestsDivider), findsNothing);
    expect(find.byKey(OnboardingKey.interestsCatalog), findsOneWidget);
    final label = find.byKey(OnboardingKey.interestLabel('health'));
    expect(
      tester.widget<Text>(label).style!.color,
      tester.element(label).appColors.text.onOverlay,
    );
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
