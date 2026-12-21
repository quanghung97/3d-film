import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:astara/common/widgets/button/app_glass_button.dart';
import 'package:astara/core/analytics/noop_analytics_service.dart';
import 'package:astara/core/theme/app_theme.dart';
import 'package:astara/domain/onboarding/entities/onboarding_checkpoint_submission.dart';
import 'package:astara/domain/onboarding/entities/onboarding_submit_result.dart';
import 'package:astara/domain/onboarding/entities/birth_time_completion.dart';
import 'package:astara/domain/auth/entities/user_entity.dart';
import 'package:astara/domain/onboarding/i_onboarding_repository.dart';
import 'package:astara/l10n/app_localizations.dart';
import 'package:astara/presentation/onboarding/birth_time/onboarding_birth_time_options.dart';
import 'package:astara/presentation/onboarding/birth_time/onboarding_birth_time_picker.dart';
import 'package:astara/presentation/onboarding/bloc/onboarding_bloc/onboarding_bloc.dart';
import 'package:astara/presentation/onboarding/consent/onboarding_consent.dart';
import 'package:astara/presentation/onboarding/interests/onboarding_interests.dart';
import 'package:astara/presentation/onboarding/interests/onboarding_reading_depth.dart';
import 'package:astara/presentation/onboarding/interests/onboarding_reading_depth_options.dart';
import 'package:astara/presentation/onboarding/interests/onboarding_reading_voice.dart';
import 'package:astara/presentation/onboarding/interests/onboarding_reading_voice_options.dart';
import 'package:astara/presentation/onboarding/keys/onboarding_key.dart';
import 'package:astara/presentation/onboarding/shared/widgets/onboarding_background.dart';
import '../../../visual/ui_evidence_capture.dart';

class _NoRepository implements IOnboardingRepository {
  @override
  Future<UserEntity> completeBirthTime(BirthTimeCompletion completion) =>
      throw UnimplementedError();

  @override
  Future<OnboardingSubmitResult> submit(
    OnboardingCheckpointSubmission submission,
  ) => throw UnimplementedError();
}

void main() {
  setUpAll(() async => loadUiEvidenceFonts());
  for (final (index, locale) in [
    for (var index = 5; index <= 9; index++) (index, const Locale('en')),
    (7, const Locale('vi')),
    (8, const Locale('vi')),
  ]) {
    testWidgets('capture onboarding step $index in ${locale.languageCode}', (
      tester,
    ) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(390, 844);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPhysicalSize);
      final bloc = OnboardingBloc(
        _NoRepository(),
        const NoopAnalyticsService(),
      );
      addTearDown(bloc.close);
      final page = switch (index) {
        5 => OnboardingBirthTimePicker(
          step: 4,
          totalSteps: 8,
          birthTime: const TimeOfDay(hour: 16, minute: 0),
          knowledge: BirthTimeKnowledge.known,
          onTimeChanged: (_) {},
        ),
        6 => OnboardingInterests(
          step: 5,
          totalSteps: 8,
          selected: const [],
          onInterestToggled: (_) {},
        ),
        7 => OnboardingReadingVoiceStep(
          step: 6,
          totalSteps: 8,
          selected: ReadingVoiceEnum.beginnerFriendly,
          onChanged: (_) {},
        ),
        8 => OnboardingReadingDepth(
          step: 7,
          totalSteps: 8,
          selected: ReadingDepthEnum.brief,
          isPro: false,
          onBriefSelected: (_) {},
          onPaidOptionSelected: (_) {},
        ),
        _ => OnboardingConsent(
          step: 8,
          totalSteps: 8,
          accepted: false,
          onAcceptedChanged: (_) {},
        ),
      };
      await tester.pumpWidget(
        ScreenUtilPlusInit(
          designSize: const Size(390, 844),
          minTextAdapt: true,
          autoRebuild: false,
          builder: (_, _) => MaterialApp(
            theme: AppTheme.western,
            locale: locale,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: Scaffold(
              body: RepaintBoundary(
                key: OnboardingKey.captureBoundary,
                child: BlocProvider.value(
                  value: bloc,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      const OnboardingBackground(),
                      Column(
                        children: [
                          SizedBox(height: 44.h),
                          Expanded(child: page),
                          Padding(
                            padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 54.h),
                            child: AppGlassButton(
                              buttonKey: OnboardingKey.continueButton,
                              label: 'Continue',
                              onPressed: () {},
                            ),
                          ),
                        ],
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
      if (index == 7 || index == 8) {
        final indicator = index == 7
            ? OnboardingKey.readingVoiceSelectionIndicator('beginnerFriendly')
            : OnboardingKey.readingLengthSelectionIndicator('brief');
        expect(
          tester.widget<SizedBox>(find.byKey(indicator)).child,
          isA<Center>(),
        );
        final badge = index == 7
            ? OnboardingKey.readingVoiceLock('digitalSoulmate')
            : OnboardingKey.readingLengthLock('balanced');
        expect(tester.getSize(find.byKey(badge)).width, greaterThan(0));
      }
      expect(tester.takeException(), isNull);
      await tester.runAsync(
        () => captureUiEvidence(
          tester,
          OnboardingKey.captureBoundary,
          screen: switch (index) {
            7 => 'onboarding-reading-voice',
            8 => 'onboarding-reading-depth',
            _ => 'onboarding-step-$index',
          },
          state: 'after-selected',
          locale: locale.languageCode,
          theme: 'western',
        ),
      );
      if (index == 7 || index == 8) {
        for (final size in const [
          Size(320, 700),
          Size(700, 320),
          Size(390, 844),
        ]) {
          tester.view.physicalSize = size;
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
        }
      }
    });
  }
}
