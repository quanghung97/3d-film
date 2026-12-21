import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:astara/core/analytics/noop_analytics_service.dart';
import 'package:astara/domain/onboarding/entities/birth_time_completion.dart';
import 'package:astara/domain/auth/entities/user_entity.dart';
import 'package:astara/domain/onboarding/i_onboarding_repository.dart';
import 'package:astara/domain/onboarding/entities/onboarding_checkpoint_submission.dart';
import 'package:astara/domain/onboarding/entities/onboarding_submit_result.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:astara/core/theme/app_theme.dart';
import 'package:astara/l10n/app_localizations.dart';
import 'package:astara/presentation/onboarding/keys/onboarding_key.dart';
import 'package:astara/presentation/onboarding/profile/widgets/onboarding_profile_card.dart';
import 'package:astara/l10n/app_localizations_en.dart';
import 'package:astara/l10n/app_localizations_vi.dart';
import 'package:astara/presentation/onboarding/bloc/onboarding_bloc/onboarding_bloc.dart';
import 'package:astara/presentation/onboarding/profile/onboarding_profile.dart';

void main() {
  final l10n = AppLocalizationsEn();
  final l10nVi = AppLocalizationsVi();

  test('provides localized display names for gender values', () {
    expect(Gender.female.displayName(l10n), 'Female');
    expect(Gender.male.displayName(l10n), 'Male');
    expect(Gender.other.displayName(l10n), 'Other');
    expect(Gender.preferNotToSay.displayName(l10n), 'Prefer not to say');
  });

  test('provides Vietnamese display names for gender values', () {
    expect(Gender.female.displayName(l10nVi), 'Nữ');
    expect(Gender.male.displayName(l10nVi), 'Nam');
    expect(Gender.other.displayName(l10nVi), 'Khác');
    expect(Gender.preferNotToSay.displayName(l10nVi), 'Không muốn nêu');
  });

  test('provides stable option keys for retained genders', () {
    expect(Gender.male.optionKey, 'male');
    expect(Gender.female.optionKey, 'female');
    expect(Gender.other.optionKey, 'other');
    expect(Gender.preferNotToSay.optionKey, 'prefer_not_to_say');
  });

  for (final scenario in [
    (
      size: const Size(320, 568),
      locale: const Locale('en'),
      scale: 1.0,
      keyboard: 200.0,
    ),
    (
      size: const Size(390, 844),
      locale: const Locale('vi'),
      scale: 2.0,
      keyboard: 0.0,
    ),
    (
      size: const Size(844, 390),
      locale: const Locale('en'),
      scale: 1.0,
      keyboard: 120.0,
    ),
    (
      size: const Size(768, 1024),
      locale: const Locale('vi'),
      scale: 1.0,
      keyboard: 0.0,
    ),
  ]) {
    testWidgets(
      'content-sized profile fits ${scenario.size} ${scenario.locale} text ${scenario.scale}',
      (tester) async {
        tester.view.physicalSize = scenario.size;
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        await tester.pumpWidget(
          ScreenUtilPlusInit(
            designSize: const Size(390, 844),
            builder: (_, _) => MaterialApp(
              theme: AppTheme.western,
              locale: scenario.locale,
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              builder: (context, child) => MediaQuery(
                data: MediaQuery.of(context).copyWith(
                  textScaler: TextScaler.linear(scenario.scale),
                  padding: const EdgeInsets.only(top: 24, bottom: 16),
                  viewInsets: EdgeInsets.only(bottom: scenario.keyboard),
                ),
                child: child!,
              ),
              home: Scaffold(
                body: SafeArea(
                  child: SingleChildScrollView(
                    child: OnboardingProfileCard(
                      name: 'Linh',
                      gender: Gender.preferNotToSay,
                      onNameChanged: (_) {},
                      onGenderChanged: (_) {},
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.pump();
        final card = tester.getRect(find.byKey(OnboardingKey.profileCard));
        final lastOption = tester.getRect(
          find.byKey(OnboardingKey.genderOption('prefer_not_to_say')),
        );
        expect(card.bottom, greaterThan(lastOption.bottom));
        expect(card.bottom - lastOption.bottom, closeTo(9.r, 1));
        expect(find.byKey(OnboardingKey.nameField), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );
  }

  testWidgets('positions profile fields near the heading', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final bloc = OnboardingBloc(
      _UnusedRepository(),
      const NoopAnalyticsService(),
    );
    addTearDown(bloc.close);
    await tester.pumpWidget(
      ScreenUtilPlusInit(
        designSize: const Size(390, 844),
        builder: (_, _) => MaterialApp(
          theme: AppTheme.western,
          locale: const Locale('en'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: BlocProvider<OnboardingBloc>.value(
            value: bloc,
            child: Scaffold(
              body: Column(
                children: [
                  Expanded(
                    child: OnboardingProfile(
                      step: 1,
                      totalSteps: 8,
                      name: 'Linh',
                      gender: Gender.female,
                      onNameChanged: (_) {},
                      onGenderChanged: (_) {},
                    ),
                  ),
                  const SizedBox(height: 80, key: OnboardingKey.continueButton),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final title = tester.getRect(find.byKey(OnboardingKey.title));
    final card = tester.getRect(find.byKey(OnboardingKey.profileCard));
    final footer = tester.getRect(find.byKey(OnboardingKey.continueButton));
    expect(card.top - title.bottom, lessThan(40));
    expect(card.bottom, lessThan(footer.top));
    expect(tester.takeException(), isNull);
  });

  test('requires gender when a name is present', () {
    const state = OnboardingState(name: 'Linh');
    expect(state.gender, isNull);
    expect(state.canContinue, isFalse);
    expect(state.copyWith(gender: Gender.other).canContinue, isTrue);
  });
}

final class _UnusedRepository implements IOnboardingRepository {
  @override
  Future<UserEntity> completeBirthTime(BirthTimeCompletion completion) =>
      throw UnimplementedError();

  @override
  Future<OnboardingSubmitResult> submit(
    OnboardingCheckpointSubmission submission,
  ) => throw UnimplementedError();
}
