import 'package:astara/core/theme/app_theme.dart';
import 'package:astara/l10n/app_localizations.dart';
import 'package:astara/presentation/onboarding/birthdate/widgets/onboarding_birthdate_card.dart';
import 'package:astara/presentation/onboarding/keys/onboarding_key.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('birthdate exposes the compact wheel without a card heading', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ScreenUtilPlusInit(
        designSize: const Size(390, 844),
        builder: (_, _) => MaterialApp(
          theme: AppTheme.western,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: Center(
              child: OnboardingBirthDateCard(
                birthDate: DateTime(1996, 7, 16),
                onBirthDateChanged: (_) {},
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(
      tester.getSize(find.byKey(OnboardingKey.birthDateCard)).height,
      closeTo(204, 1),
    );
    expect(find.byKey(OnboardingKey.birthDateCardTitle), findsNothing);
    expect(find.byKey(OnboardingKey.birthDateDatePicker), findsOneWidget);
    final day = find.byKey(OnboardingKey.birthDateDayValue);
    final month = find.byKey(OnboardingKey.birthDateMonthValue);
    final year = find.byKey(OnboardingKey.birthDateYearValue);
    final oldSize = tester.getSize(
      find.byKey(OnboardingKey.birthDateDatePicker),
    );
    final before = [
      for (final key in [day, month, year]) tester.widget<Text>(key).data,
    ];

    tester.view.physicalSize = const Size(320, 700);
    await tester.pumpAndSettle();
    expect(
      tester.getSize(find.byKey(OnboardingKey.birthDateDatePicker)).height,
      lessThan(oldSize.height),
    );
    expect([
      for (final key in [day, month, year]) tester.widget<Text>(key).data,
    ], before);
    expect(tester.takeException(), isNull);
  });
}
