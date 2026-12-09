import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:astara/core/theme/app_theme.dart';
import 'package:astara/l10n/app_localizations.dart';
import 'package:astara/presentation/onboarding/birth_time/widgets/onboarding_birth_time_picker_card.dart';
import 'package:astara/presentation/onboarding/keys/onboarding_key.dart';

void main() {
  testWidgets('exact time is required and no unknown-time action appears', (
    tester,
  ) async {
    await tester.pumpWidget(
      ScreenUtilPlusInit(
        designSize: const Size(390, 844),
        builder: (_, _) => MaterialApp(
          theme: AppTheme.western,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: OnboardingBirthTimePickerCard(
              birthTime: const TimeOfDay(hour: 16, minute: 0),
              onTimeChanged: (_) {},
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byKey(OnboardingKey.birthTimePickerHourWheel), findsOneWidget);
    expect(
      find.byKey(OnboardingKey.birthTimePickerMinuteWheel),
      findsOneWidget,
    );
    expect(find.byKey(OnboardingKey.birthTimePickerUnknownChip), findsNothing);
  });
}
