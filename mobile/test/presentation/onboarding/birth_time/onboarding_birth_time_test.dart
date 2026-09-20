import 'dart:ui' show Tristate;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/core/theme/app_theme.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/onboarding/birth_time/onboarding_birth_time.dart';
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

  testWidgets('renders the exact birth time question and both choices', (
    tester,
  ) async {
    await tester.pumpWidget(_harness());
    await tester.pumpAndSettle();

    expect(
      tester.widget<Text>(find.byKey(OnboardingKey.title)).data,
      'Do you know your exact birth time?',
    );
    expect(
      tester.widget<Text>(find.byKey(OnboardingKey.stepLabel)).data,
      'Step 4 of 8',
    );
    expect(find.byKey(OnboardingKey.birthTimeCard), findsOneWidget);
    expect(find.byKey(OnboardingKey.birthTimeYesOption), findsOneWidget);
    expect(find.byKey(OnboardingKey.birthTimeNoOption), findsOneWidget);
    expect(find.byKey(OnboardingKey.birthTimeYesBackground), findsOneWidget);
    expect(find.byKey(OnboardingKey.birthTimeNoBackground), findsOneWidget);
    expect(find.text('Yes, I know my birth time'), findsOneWidget);
    expect(find.text('No, I don\'t know my time'), findsOneWidget);
    expect(
      tester
          .getSemantics(find.byKey(OnboardingKey.birthTimeYesOption))
          .flagsCollection
          .isSelected,
      Tristate.isTrue,
    );
    expect(
      tester
          .getSemantics(find.byKey(OnboardingKey.birthTimeNoOption))
          .flagsCollection
          .isSelected,
      Tristate.isFalse,
    );
  });

  testWidgets('notifies when the user selects that the time is unknown', (
    tester,
  ) async {
    BirthTimeKnowledge? selected;

    await tester.pumpWidget(_harness(onChanged: (value) => selected = value));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(OnboardingKey.birthTimeNoOption));
    await tester.pump();

    expect(selected, BirthTimeKnowledge.unknown);
  });
}

Widget _harness({ValueChanged<BirthTimeKnowledge>? onChanged}) =>
    ScreenUtilPlusInit(
      designSize: const Size(390, 844),
      builder: (context, _) => MaterialApp(
        theme: AppTheme.western,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: OnboardingBirthTime(
          step: 4,
          totalSteps: 8,
          selected: BirthTimeKnowledge.known,
          onChanged: onChanged ?? (_) {},
        ),
      ),
    );
