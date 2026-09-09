import 'dart:ui' show Tristate;

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/core/theme/app_theme.dart';
import 'package:lifelight/core/constants/app_constants.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/onboarding/bloc/onboarding_bloc/onboarding_bloc.dart';
import 'package:lifelight/presentation/onboarding/keys/onboarding_key.dart';
import 'package:lifelight/presentation/onboarding/onboarding_screen.dart';
import 'package:lifelight/presentation/onboarding/profile/onboarding_profile.dart';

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

  testWidgets('renders the profile step and updates selected options', (
    tester,
  ) async {
    await tester.pumpWidget(_harness());
    await tester.pumpAndSettle();

    expect(find.byKey(OnboardingKey.screen), findsOneWidget);
    expect(
      tester.widget<Text>(find.byKey(OnboardingKey.title)).data,
      'Tell us about yourself',
    );
    expect(
      tester.widget<Text>(find.byKey(OnboardingKey.stepLabel)).data,
      'Step 1 of ${AppConstants.onboardingTotalSteps}',
    );
    expect(find.byKey(OnboardingKey.profileCard), findsOneWidget);
    expect(find.byKey(OnboardingKey.nameField), findsOneWidget);
    expect(find.byKey(OnboardingKey.continueButton), findsOneWidget);

    final male = find.byKey(OnboardingKey.genderOption('male'));
    final female = find.byKey(OnboardingKey.genderOption('female'));
    expect(
      tester.getSemantics(male).flagsCollection.isSelected,
      Tristate.isTrue,
    );
    expect(
      tester.getSemantics(female).flagsCollection.isSelected,
      Tristate.isFalse,
    );

    await tester.tap(female);
    await tester.pump();

    expect(
      tester
          .element(find.byKey(OnboardingKey.screen))
          .read<OnboardingBloc>()
          .state
          .gender,
      Gender.female,
    );
    expect(
      tester.getSemantics(female).flagsCollection.isSelected,
      Tristate.isTrue,
    );
    expect(
      tester.getSemantics(male).flagsCollection.isSelected,
      Tristate.isFalse,
    );

    await tester.enterText(find.byKey(OnboardingKey.nameField), 'Linh');
    expect(find.text('Linh'), findsOneWidget);
    expect(
      tester
          .element(find.byKey(OnboardingKey.screen))
          .read<OnboardingBloc>()
          .state
          .name,
      'Linh',
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('keeps the form usable on a short phone viewport', (
    tester,
  ) async {
    final view =
        TestWidgetsFlutterBinding.instance.platformDispatcher.views.first;
    view.physicalSize = const Size(320, 700);

    await tester.pumpWidget(_harness());
    await tester.pumpAndSettle();

    expect(find.byKey(OnboardingKey.screen), findsOneWidget);
    expect(find.byKey(OnboardingKey.continueButton), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}

Widget _harness() => ScreenUtilPlusInit(
  designSize: const Size(390, 844),
  builder: (context, _) => MaterialApp(
    theme: AppTheme.light,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: BlocProvider(
      create: (_) => OnboardingBloc(),
      child: const OnboardingScreen(),
    ),
  ),
);
