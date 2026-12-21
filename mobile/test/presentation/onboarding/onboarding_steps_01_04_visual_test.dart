import 'package:astara/core/analytics/noop_analytics_service.dart';
import 'package:astara/core/bloc/app_language/app_language_bloc.dart';
import 'package:astara/core/storage/secure_store.dart';
import 'package:astara/core/theme/app_theme.dart';
import 'package:astara/domain/onboarding/entities/birth_place_entity.dart';
import 'package:astara/domain/onboarding/entities/onboarding_checkpoint_submission.dart';
import 'package:astara/domain/onboarding/entities/onboarding_submit_result.dart';
import 'package:astara/domain/onboarding/i_birth_place_repository.dart';
import 'package:astara/domain/onboarding/entities/birth_time_completion.dart';
import 'package:astara/domain/auth/entities/user_entity.dart';
import 'package:astara/domain/onboarding/i_onboarding_repository.dart';
import 'package:astara/l10n/app_localizations.dart';
import 'package:astara/presentation/onboarding/address/onboarding_address.dart';
import 'package:astara/presentation/onboarding/birthdate/onboarding_birthdate.dart';
import 'package:astara/presentation/onboarding/bloc/address_search_bloc/address_search_bloc.dart';
import 'package:astara/presentation/onboarding/bloc/onboarding_bloc/onboarding_bloc.dart';
import 'package:astara/presentation/onboarding/keys/onboarding_key.dart';
import 'package:astara/presentation/onboarding/language/onboarding_language.dart';
import 'package:astara/presentation/onboarding/profile/onboarding_profile.dart';
import 'package:astara/presentation/onboarding/shared/widgets/onboarding_background.dart';
import 'package:astara/common/widgets/button/app_glass_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../visual/ui_evidence_capture.dart';

void main() {
  setUpAll(loadUiEvidenceFonts);
  for (var step = 1; step <= 4; step++) {
    testWidgets('capture onboarding step $step', (tester) async {
      tester.view
        ..physicalSize = const Size(390, 844)
        ..devicePixelRatio = 1
        ..padding = const FakeViewPadding(top: 44, bottom: 34)
        ..viewPadding = const FakeViewPadding(top: 44, bottom: 34);
      addTearDown(tester.view.reset);
      tester.binding.platformDispatcher.localesTestValue = const [Locale('en')];
      addTearDown(tester.binding.platformDispatcher.clearLocalesTestValue);
      final language = AppLanguageBloc(_Store());
      final onboarding = OnboardingBloc(
        _OnboardingRepository(),
        const NoopAnalyticsService(),
      );
      final search = AddressSearchBloc(_Places());
      addTearDown(language.close);
      addTearDown(onboarding.close);
      addTearDown(search.close);
      await tester.pumpWidget(
        ScreenUtilPlusInit(
          designSize: const Size(390, 844),
          builder: (_, _) => MaterialApp(
            theme: AppTheme.western,
            locale: const Locale('en'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: MultiBlocProvider(
              providers: [
                BlocProvider.value(value: language),
                BlocProvider.value(value: onboarding),
                BlocProvider.value(value: search),
              ],
              child: RepaintBoundary(
                key: OnboardingKey.captureBoundary,
                child: Scaffold(
                  body: Stack(
                    fit: StackFit.expand,
                    children: [
                      const OnboardingBackground(),
                      if (step == 1)
                        OnboardingLanguage(onComplete: () {})
                      else
                        SafeArea(
                          child: Column(
                            children: [
                              Expanded(
                                child: switch (step) {
                                  2 => OnboardingProfile(
                                    step: 2,
                                    totalSteps: 8,
                                    name: '',
                                    gender: Gender.female,
                                    onNameChanged: (_) {},
                                    onGenderChanged: (_) {},
                                  ),
                                  3 => OnboardingBirthDate(
                                    step: 3,
                                    totalSteps: 8,
                                    birthDate: DateTime(1996, 7, 16),
                                    onBirthDateChanged: (_) {},
                                  ),
                                  _ => OnboardingAddress(
                                    step: 4,
                                    totalSteps: 8,
                                    onBirthPlaceSelected: (_) {},
                                  ),
                                },
                              ),
                              Padding(
                                padding: EdgeInsets.fromLTRB(
                                  20.w,
                                  0,
                                  20.w,
                                  20.h,
                                ),
                                child: AppGlassButton(
                                  label: 'Continue',
                                  onPressed: () {},
                                  buttonKey: OnboardingKey.continueButton,
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      if (step == 4) {
        await tester.enterText(
          find.byKey(OnboardingKey.addressSearchField),
          'Var',
        );
        await tester.pump(const Duration(milliseconds: 400));
        await tester.pumpAndSettle();
        expect(find.byKey(OnboardingKey.addressResult(1)), findsOneWidget);
      }
      if (step == 3 || step == 4) {
        final key = step == 3
            ? OnboardingKey.birthDateCard
            : OnboardingKey.addressCard;
        final center = tester.getRect(find.byKey(key)).center.dy;
        if (const bool.fromEnvironment('CAPTURE_UI_EVIDENCE')) {
          expect(center, closeTo(423.5, 1));
        } else {
          expect(center, inInclusiveRange(423, 438));
        }
      }
      await tester.runAsync(
        () => captureUiEvidence(
          tester,
          OnboardingKey.captureBoundary,
          screen: 'onboarding-step-$step',
          state: step == 4 ? 'results' : 'initial',
          locale: 'en',
          theme: 'western',
        ),
      );
      if (step != 3) {
        tester.view.physicalSize = const Size(320, 700);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 100));
        expect(find.byKey(OnboardingKey.captureBoundary), findsOneWidget);
      }
      expect(tester.takeException(), isNull);
    });
  }
}

class _Store implements SecureStore {
  @override
  Future<String?> read(String key) async => null;
  @override
  Future<void> write(String key, String value) async {}
  @override
  Future<void> delete(String key) async {}
}

class _OnboardingRepository implements IOnboardingRepository {
  @override
  Future<UserEntity> completeBirthTime(BirthTimeCompletion completion) =>
      throw UnimplementedError();

  @override
  Future<OnboardingSubmitResult> submit(
    OnboardingCheckpointSubmission submission,
  ) => throw UnimplementedError();
}

class _Places implements IBirthPlaceRepository {
  @override
  Future<List<BirthPlaceEntity>> searchCities(String query) async => [
    for (final item in [
      (1, 'Varanasi, Uttar Pradesh, India'),
      (2, 'Vargarda, Sweden'),
      (3, 'Vargarda, Sweden'),
      (4, 'Varadero, Cuba'),
    ])
      BirthPlaceEntity(
        placeId: item.$1,
        displayName: item.$2,
        latitude: 0,
        longitude: 0,
        city: item.$2,
        country: 'Fixture',
      ),
  ];
}
