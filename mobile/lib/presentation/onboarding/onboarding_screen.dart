import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/common/widgets/button/app_button.dart';
import 'package:lifelight/core/constants/app_constants.dart';
import 'package:lifelight/gen/assets.gen.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/onboarding/address/onboarding_address.dart';
import 'package:lifelight/presentation/onboarding/birth_time/onboarding_birth_time.dart';
import 'package:lifelight/presentation/onboarding/birth_time/onboarding_birth_time_picker.dart';
import 'package:lifelight/presentation/onboarding/bloc/onboarding_bloc/onboarding_bloc.dart';
import 'package:lifelight/presentation/onboarding/birthdate/onboarding_birthdate.dart';
import 'package:lifelight/presentation/onboarding/carousel/onboarding_carousel.dart';
import 'package:lifelight/presentation/onboarding/interests/onboarding_interests.dart';
import 'package:lifelight/presentation/onboarding/interests/onboarding_reading_voice.dart';
import 'package:lifelight/presentation/onboarding/keys/onboarding_key.dart';
import 'package:lifelight/presentation/onboarding/profile/onboarding_profile.dart';

/// The entry point for the eight-step astrology onboarding flow.
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  late final PageController _pageController;
  late final ValueNotifier<bool> _showCarousel;

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
    _showCarousel = ValueNotifier<bool>(true);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final bloc = context.read<OnboardingBloc>();
      if (bloc.state.profileDefaultsInitialized) return;
      bloc
        ..add(const OnboardingEvent.genderChanged(Gender.male))
        ..add(
          const OnboardingEvent.orientationChanged(
            SexualOrientation.heterosexuality,
          ),
        )
        ..add(const OnboardingEvent.profileDefaultsInitialized());
    });
  }

  @override
  void dispose() {
    _pageController.dispose();
    _showCarousel.dispose();
    super.dispose();
  }

  void _onContinue(BuildContext context) {
    FocusManager.instance.primaryFocus?.unfocus();
    final state = context.read<OnboardingBloc>().state;
    if (!state.canContinue) return;
    if (state.currentPage >= AppConstants.onboardingInterestsStep) {
      return;
    }

    _pageController.nextPage(
      duration: const Duration(milliseconds: 240),
      curve: Curves.easeOut,
    );
  }

  void _onCarouselComplete() {
    _showCarousel.value = false;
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
        resizeToAvoidBottomInset: false,
        body: Stack(
          fit: StackFit.expand,
          children: [
            Positioned.fill(
              child: Assets.images.imageOnboardingBackground.image(
                fit: BoxFit.cover,
              ),
            ),
            ValueListenableBuilder<bool>(
              valueListenable: _showCarousel,
              builder: (context, showCarousel, child) => showCarousel
                  ? OnboardingCarousel(onComplete: _onCarouselComplete)
                  : child!,
              child: Column(
                children: [
                  44.verticalSpace,
                  Expanded(
                    child: BlocBuilder<OnboardingBloc, OnboardingState>(
                      buildWhen: (previous, current) =>
                          previous.currentPage != current.currentPage ||
                          previous.name != current.name ||
                          previous.gender != current.gender ||
                          previous.sexualOrientation !=
                              current.sexualOrientation ||
                          previous.birthDate != current.birthDate ||
                          previous.birthPlace != current.birthPlace ||
                          previous.birthTimeKnowledge !=
                              current.birthTimeKnowledge ||
                          previous.birthTime != current.birthTime ||
                          previous.birthTimePeriod != current.birthTimePeriod ||
                          previous.readingVoice != current.readingVoice ||
                          !listEquals(previous.interests, current.interests),
                      builder: (context, state) => PageView(
                        controller: _pageController,
                        onPageChanged: (index) {
                          final bloc = context.read<OnboardingBloc>();
                          bloc.add(OnboardingEvent.pageChanged(index));
                          if (index ==
                                  AppConstants.onboardingBirthDateStep - 1 &&
                              bloc.state.birthDate == null) {
                            bloc.add(
                              OnboardingEvent.birthDateChanged(
                                AppConstants.onboardingDefaultBirthDate,
                              ),
                            );
                          }
                          if (index ==
                                  AppConstants.onboardingBirthTimePickerStep -
                                      1 &&
                              bloc.state.birthTimeKnowledge ==
                                  BirthTimeKnowledge.known &&
                              bloc.state.birthTime == null) {
                            bloc.add(
                              const OnboardingEvent.birthTimeChanged(
                                AppConstants.onboardingDefaultBirthTime,
                              ),
                            );
                          }
                        },
                        children: [
                          //* Profile Section: Collects identity and orientation details.
                          OnboardingProfile(
                            step: AppConstants.onboardingProfileStep,
                            totalSteps: AppConstants.onboardingTotalSteps,
                            name: state.name,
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
                          //* Birthdate Section: Collects the user's birth date.
                          OnboardingBirthDate(
                            step: AppConstants.onboardingBirthDateStep,
                            totalSteps: AppConstants.onboardingTotalSteps,
                            birthDate:
                                state.birthDate ??
                                AppConstants.onboardingDefaultBirthDate,
                            onBirthDateChanged: (birthDate) {
                              context.read<OnboardingBloc>().add(
                                OnboardingEvent.birthDateChanged(birthDate),
                              );
                            },
                          ),
                          //* Address Section: Collects the birthplace used by the birth chart.
                          OnboardingAddress(
                            step: AppConstants.onboardingAddressStep,
                            totalSteps: AppConstants.onboardingTotalSteps,
                            selectedBirthPlace: state.birthPlace,
                            onBirthPlaceSelected: (birthPlace) {
                              context.read<OnboardingBloc>().add(
                                OnboardingEvent.birthPlaceChanged(birthPlace),
                              );
                            },
                          ),
                          //* Birth Time Section: Captures whether the exact birth time is known.
                          OnboardingBirthTime(
                            step: AppConstants.onboardingBirthTimeStep,
                            totalSteps: AppConstants.onboardingTotalSteps,
                            selected: state.birthTimeKnowledge,
                            onChanged: (knowledge) {
                              context.read<OnboardingBloc>().add(
                                OnboardingEvent.birthTimeKnowledgeChanged(
                                  knowledge,
                                ),
                              );
                            },
                          ),
                          //* Birth Time Picker Section: Collects the exact time or Journal-mode choice.
                          OnboardingBirthTimePicker(
                            step: AppConstants.onboardingBirthTimePickerStep,
                            totalSteps: AppConstants.onboardingTotalSteps,
                            birthTime:
                                state.birthTime ??
                                AppConstants.onboardingDefaultBirthTime,
                            knowledge: state.birthTimeKnowledge,
                            onTimeChanged: (birthTime) {
                              context.read<OnboardingBloc>().add(
                                OnboardingEvent.birthTimeChanged(birthTime),
                              );
                            },
                            onPeriodChanged: (period) {
                              context.read<OnboardingBloc>().add(
                                OnboardingEvent.birthTimePeriodChanged(period),
                              );
                            },
                            onUnknownSelected: () {
                              context.read<OnboardingBloc>().add(
                                const OnboardingEvent.birthTimeKnowledgeChanged(
                                  BirthTimeKnowledge.unknown,
                                ),
                              );
                            },
                          ),
                          //* Interests Section: Selects the life domains for the initial reading.
                          OnboardingInterests(
                            step: AppConstants.onboardingInterestsStep,
                            totalSteps: AppConstants.onboardingTotalSteps,
                            selected: state.interests,
                            onInterestToggled: (interest) {
                              context.read<OnboardingBloc>().add(
                                OnboardingEvent.interestToggled(interest),
                              );
                            },
                          ),
                          //* Reading Voice Section: A technical seventh page that remains labeled step six.
                          OnboardingReadingVoiceStep(
                            step: AppConstants.onboardingInterestsStep,
                            totalSteps: AppConstants.onboardingTotalSteps,
                            selected: state.readingVoice,
                            onChanged: (voice) {
                              context.read<OnboardingBloc>().add(
                                OnboardingEvent.readingVoiceChanged(voice),
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                  ),
                  Padding(
                    padding: EdgeInsets.only(
                      left: 20.w,
                      right: 20.w,
                      bottom: 40.h,
                    ),
                    child: BlocBuilder<OnboardingBloc, OnboardingState>(
                      buildWhen: (previous, current) =>
                          previous.currentPage != current.currentPage ||
                          previous.name != current.name ||
                          previous.gender != current.gender ||
                          previous.sexualOrientation !=
                              current.sexualOrientation ||
                          previous.birthDate != current.birthDate ||
                          previous.birthPlace != current.birthPlace ||
                          previous.birthTimeKnowledge !=
                              current.birthTimeKnowledge ||
                          previous.birthTime != current.birthTime ||
                          previous.birthTimePeriod != current.birthTimePeriod ||
                          previous.readingVoice != current.readingVoice ||
                          !listEquals(previous.interests, current.interests),
                      builder: (context, state) {
                        final canContinue = state.canContinue;
                        return AppButton(
                          label: l10n.onboardingContinue,
                          buttonKey: OnboardingKey.continueButton,
                          size: AppButtonSize.l,
                          enabled: canContinue,
                          onPressed: canContinue
                              ? () => _onContinue(context)
                              : null,
                        );
                      },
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
