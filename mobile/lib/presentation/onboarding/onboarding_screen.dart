import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:go_router/go_router.dart';
import 'package:lifelight/app/router/routes.dart';
import 'package:lifelight/common/widgets/button/app_button.dart';
import 'package:lifelight/common/widgets/loading/app_loading.dart';
import 'package:lifelight/common/widgets/toast/app_toast.dart';
import 'package:lifelight/common/widgets/toast/app_toast_type.dart';
import 'package:lifelight/core/constants/app_constants.dart';
import 'package:lifelight/core/bloc/app_bloc_status.dart';
import 'package:lifelight/gen/assets.gen.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/onboarding/address/onboarding_address.dart';
import 'package:lifelight/presentation/onboarding/birth_time/onboarding_birth_time.dart';
import 'package:lifelight/presentation/onboarding/birth_time/onboarding_birth_time_picker.dart';
import 'package:lifelight/presentation/onboarding/bloc/onboarding_bloc/onboarding_bloc.dart';
import 'package:lifelight/presentation/onboarding/birthdate/onboarding_birthdate.dart';
import 'package:lifelight/presentation/onboarding/carousel/onboarding_carousel.dart';
import 'package:lifelight/presentation/onboarding/consent/onboarding_consent.dart';
import 'package:lifelight/presentation/onboarding/interests/onboarding_interests.dart';
import 'package:lifelight/presentation/onboarding/interests/onboarding_reading_length.dart';
import 'package:lifelight/presentation/onboarding/interests/onboarding_reading_length_options.dart';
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
  late final OnboardingBloc _onboardingBloc;

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
    _showCarousel = ValueNotifier<bool>(true);
    _onboardingBloc = context.read<OnboardingBloc>();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (_onboardingBloc.state.profileDefaultsInitialized) return;
      _onboardingBloc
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
    final state = _onboardingBloc.state;
    if (!state.canContinue) return;
    final physicalPage = AppConstants.onboardingPhysicalPageForIndex(
      state.currentPage,
    );
    if (physicalPage == AppConstants.onboardingConsentPhysicalPage) {
      _onboardingBloc.add(const OnboardingEvent.completeRequested());
      return;
    }
    if (physicalPage >= AppConstants.onboardingConsentPhysicalPage) {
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

  void _onPageChanged(int index) {
    _onboardingBloc.add(OnboardingEvent.pageChanged(index));

    //* Ensure default values for birth date and birth time if not set
    if (index == AppConstants.onboardingBirthDateStep - 1 &&
        _onboardingBloc.state.birthDate == null) {
      _onboardingBloc.add(
        OnboardingEvent.birthDateChanged(
          AppConstants.onboardingDefaultBirthDate,
        ),
      );
    }

    //* Ensure default values for birth time if not set
    if (index == AppConstants.onboardingBirthTimePickerStep - 1 &&
        _onboardingBloc.state.birthTimeKnowledge == BirthTimeKnowledge.known &&
        _onboardingBloc.state.birthTime == null) {
      _onboardingBloc.add(
        const OnboardingEvent.birthTimeChanged(
          AppConstants.onboardingDefaultBirthTime,
        ),
      );
    }
  }

  Future<void> _onPaidOptionSelected(OnboardingReadingLengthEnum length) async {
    if (_onboardingBloc.state.isPro) {
      _onReadingLengthChanged(length);
      return;
    }

    final isPro = await context.push<bool>(Routes.paywall) ?? false;
    if (!mounted || !isPro) return;

    _onboardingBloc.add(const OnboardingEvent.proStatusChanged(true));
    _onReadingLengthChanged(length);
  }

  void _onReadingLengthChanged(OnboardingReadingLengthEnum length) {
    _onboardingBloc.add(OnboardingEvent.readingLengthChanged(length));
  }

  Future<void> _onboardingListener(
    BuildContext context,
    OnboardingState state,
  ) async {
    if (state.status == AppBlocStatus.loading) {
      unawaited(AppLoading.show());
      return;
    }

    await AppLoading.dismiss(context);
    if (!context.mounted) return;

    if (state.status == AppBlocStatus.success) {
      await context.push(Routes.ahaMoment);
      return;
    }

    if (state.status == AppBlocStatus.failure) {
      final l10n = AppLocalizations.of(context)!;
      AppToast.show(
        message:
            state.error?.displayError(l10n) ?? l10n.onboardingCompleteFailed,
        type: AppToastType.error,
        messageKey: OnboardingKey.completionError,
      );
    }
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
        body: BlocListener<OnboardingBloc, OnboardingState>(
          listenWhen: (previous, current) => previous.status != current.status,
          listener: _onboardingListener,
          child: Stack(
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
                        buildWhen: (previous, current) => previous != current,
                        builder: (context, state) => PageView(
                          controller: _pageController,
                          onPageChanged: _onPageChanged,
                          children: [
                            //* Profile Section: Collects identity and orientation details.
                            OnboardingProfile(
                              step:
                                  AppConstants.onboardingSemanticStepForPhysicalPage(
                                    AppConstants.onboardingProfilePhysicalPage,
                                  ),
                              totalSteps: AppConstants.onboardingTotalSteps,
                              name: state.name,
                              gender: state.gender,
                              sexualOrientation: state.sexualOrientation,
                              onNameChanged: (name) {
                                _onboardingBloc.add(
                                  OnboardingEvent.nameChanged(name),
                                );
                              },
                              onGenderChanged: (gender) {
                                _onboardingBloc.add(
                                  OnboardingEvent.genderChanged(gender),
                                );
                              },
                              onOrientationChanged: (orientation) {
                                _onboardingBloc.add(
                                  OnboardingEvent.orientationChanged(
                                    orientation,
                                  ),
                                );
                              },
                            ),
                            //* Birthdate Section: Collects the user's birth date.
                            OnboardingBirthDate(
                              step:
                                  AppConstants.onboardingSemanticStepForPhysicalPage(
                                    AppConstants
                                        .onboardingBirthDatePhysicalPage,
                                  ),
                              totalSteps: AppConstants.onboardingTotalSteps,
                              birthDate:
                                  state.birthDate ??
                                  AppConstants.onboardingDefaultBirthDate,
                              onBirthDateChanged: (birthDate) {
                                _onboardingBloc.add(
                                  OnboardingEvent.birthDateChanged(birthDate),
                                );
                              },
                            ),
                            //* Address Section: Collects the birthplace used by the birth chart.
                            OnboardingAddress(
                              step:
                                  AppConstants.onboardingSemanticStepForPhysicalPage(
                                    AppConstants.onboardingAddressPhysicalPage,
                                  ),
                              totalSteps: AppConstants.onboardingTotalSteps,
                              selectedBirthPlace: state.birthPlace,
                              onBirthPlaceSelected: (birthPlace) {
                                _onboardingBloc.add(
                                  OnboardingEvent.birthPlaceChanged(birthPlace),
                                );
                              },
                            ),
                            //* Birth Time Section: Captures whether the exact birth time is known.
                            OnboardingBirthTime(
                              step:
                                  AppConstants.onboardingSemanticStepForPhysicalPage(
                                    AppConstants
                                        .onboardingBirthTimePhysicalPage,
                                  ),
                              totalSteps: AppConstants.onboardingTotalSteps,
                              selected: state.birthTimeKnowledge,
                              onChanged: (knowledge) {
                                _onboardingBloc.add(
                                  OnboardingEvent.birthTimeKnowledgeChanged(
                                    knowledge,
                                  ),
                                );
                              },
                            ),
                            //* Birth Time Picker Section: Collects the exact time or Journal-mode choice.
                            OnboardingBirthTimePicker(
                              step:
                                  AppConstants.onboardingSemanticStepForPhysicalPage(
                                    AppConstants
                                        .onboardingBirthTimePickerPhysicalPage,
                                  ),
                              totalSteps: AppConstants.onboardingTotalSteps,
                              birthTime:
                                  state.birthTime ??
                                  AppConstants.onboardingDefaultBirthTime,
                              knowledge: state.birthTimeKnowledge,
                              onTimeChanged: (birthTime) {
                                _onboardingBloc.add(
                                  OnboardingEvent.birthTimeChanged(birthTime),
                                );
                              },
                              onPeriodChanged: (period) {
                                _onboardingBloc.add(
                                  OnboardingEvent.birthTimePeriodChanged(
                                    period,
                                  ),
                                );
                              },
                              onUnknownSelected: () {
                                _onboardingBloc.add(
                                  const OnboardingEvent.birthTimeKnowledgeChanged(
                                    BirthTimeKnowledge.unknown,
                                  ),
                                );
                              },
                            ),
                            //* Interests Section: Selects the life domains for the initial reading.
                            OnboardingInterests(
                              step:
                                  AppConstants.onboardingSemanticStepForPhysicalPage(
                                    AppConstants
                                        .onboardingInterestsPhysicalPage,
                                  ),
                              totalSteps: AppConstants.onboardingTotalSteps,
                              selected: state.interests,
                              onInterestToggled: (interest) {
                                _onboardingBloc.add(
                                  OnboardingEvent.interestToggled(interest),
                                );
                              },
                            ),
                            //* Reading Voice Section: A technical seventh page that remains labeled step six.
                            OnboardingReadingVoiceStep(
                              step:
                                  AppConstants.onboardingSemanticStepForPhysicalPage(
                                    AppConstants
                                        .onboardingReadingVoicePhysicalPage,
                                  ),
                              totalSteps: AppConstants.onboardingTotalSteps,
                              selected: state.readingVoice,
                              onChanged: (voice) {
                                _onboardingBloc.add(
                                  OnboardingEvent.readingVoiceChanged(voice),
                                );
                              },
                            ),
                            BlocBuilder<OnboardingBloc, OnboardingState>(
                              buildWhen: (previous, current) =>
                                  previous.readingLength !=
                                      current.readingLength ||
                                  previous.isPro != current.isPro,
                              builder: (context, state) => OnboardingReadingLength(
                                step:
                                    AppConstants.onboardingSemanticStepForPhysicalPage(
                                      AppConstants
                                          .onboardingReadingLengthPhysicalPage,
                                    ),
                                totalSteps: AppConstants.onboardingTotalSteps,
                                selected: state.readingLength,
                                isPro: state.isPro,
                                onBriefSelected: _onReadingLengthChanged,
                                onPaidOptionSelected: _onPaidOptionSelected,
                              ),
                            ),
                            OnboardingConsent(
                              step:
                                  AppConstants.onboardingSemanticStepForPhysicalPage(
                                    AppConstants.onboardingConsentPhysicalPage,
                                  ),
                              totalSteps: AppConstants.onboardingTotalSteps,
                              accepted: state.consentAccepted,
                              onAcceptedChanged: (accepted) {
                                _onboardingBloc.add(
                                  OnboardingEvent.consentChanged(accepted),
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
                        buildWhen: (previous, current) => previous != current,
                        builder: (context, state) {
                          final canContinue =
                              state.canContinue &&
                              state.status != AppBlocStatus.loading;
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
      ),
    );
  }
}
