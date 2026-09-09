import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/common/widgets/button/app_button.dart';
import 'package:lifelight/core/constants/app_constants.dart';
import 'package:lifelight/gen/assets.gen.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/onboarding/bloc/onboarding_bloc/onboarding_bloc.dart';
import 'package:lifelight/presentation/onboarding/keys/onboarding_key.dart';
import 'package:lifelight/presentation/onboarding/profile/onboarding_profile.dart';

/// The entry point for the eight-step astrology onboarding flow.
class OnboardingScreen extends StatelessWidget {
  const OnboardingScreen({super.key});

  void _onContinue() {
    FocusManager.instance.primaryFocus?.unfocus();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        systemNavigationBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        systemNavigationBarIconBrightness: Brightness.light,
      ),
      child: Scaffold(
        key: OnboardingKey.screen,
        backgroundColor: Colors.black,
        body: Stack(
          fit: StackFit.expand,
          children: [
            Positioned.fill(
              child: Assets.images.imageOnboardingBackground.image(
                fit: BoxFit.cover,
              ),
            ),
            SafeArea(
              child: Column(
                children: [
                  Expanded(
                    child: BlocBuilder<OnboardingBloc, OnboardingState>(
                      buildWhen: (previous, current) =>
                          previous.gender != current.gender ||
                          previous.sexualOrientation !=
                              current.sexualOrientation,
                      builder: (context, state) => OnboardingProfile(
                        step: AppConstants.onboardingProfileStep,
                        totalSteps: AppConstants.onboardingTotalSteps,
                        gender: state.gender,
                        sexualOrientation: state.sexualOrientation,
                        onNameChanged: (name) {
                          context.read<OnboardingBloc>().add(
                            OnboardingEvent.nameChanged(name),
                          );
                        },
                        onGenderChanged: (gender) {
                          context.read<OnboardingBloc>().add(
                            OnboardingEvent.genderChanged(gender),
                          );
                        },
                        onOrientationChanged: (orientation) {
                          context.read<OnboardingBloc>().add(
                            OnboardingEvent.orientationChanged(orientation),
                          );
                        },
                      ),
                    ),
                  ),
                  SizedBox(
                    height: 86.h,
                    child: Padding(
                      padding: EdgeInsets.only(
                        left: 20.w,
                        right: 20.w,
                        top: 20.h,
                        bottom: 14.h,
                      ),
                      child: AppButton(
                        label: l10n.onboardingContinue,
                        buttonKey: OnboardingKey.continueButton,
                        size: AppButtonSize.l,
                        onPressed: _onContinue,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
