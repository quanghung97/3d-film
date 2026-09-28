import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:go_router/go_router.dart';
import 'package:lifelight/app/router/routes.dart';
import 'package:lifelight/common/failures/app_failure_display.dart';
import 'package:lifelight/common/widgets/button/app_button.dart';
import 'package:lifelight/common/widgets/loading/app_loading.dart';
import 'package:lifelight/common/widgets/toast/app_toast.dart';
import 'package:lifelight/core/bloc/auth/auth_bloc.dart';
import 'package:lifelight/core/constants/app_constants.dart';
import 'package:lifelight/core/constants/app_error_code_constants.dart';
import 'package:lifelight/core/bloc/app_bloc_status.dart';
import 'package:lifelight/domain/auth/entities/user_entity.dart';
import 'package:lifelight/domain/onboarding/entities/onboarding_checkpoint.dart';
import 'package:lifelight/domain/onboarding/entities/onboarding_submit_result.dart';
import 'package:lifelight/domain/payment/entities/payment_state_snapshot_entity.dart';
import 'package:lifelight/domain/paywall/entities/paywall_result.dart';
import 'package:lifelight/gen/assets.gen.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/onboarding/address/onboarding_address.dart';
import 'package:lifelight/presentation/onboarding/birth_time/onboarding_birth_time.dart';
import 'package:lifelight/presentation/onboarding/birth_time/onboarding_birth_time_picker.dart';
import 'package:lifelight/presentation/onboarding/bloc/onboarding_bloc/onboarding_bloc.dart';
import 'package:lifelight/presentation/onboarding/bloc/onboarding_bloc/onboarding_checkpoint_page.dart';
import 'package:lifelight/presentation/onboarding/birthdate/onboarding_birthdate.dart';
import 'package:lifelight/presentation/onboarding/carousel/onboarding_carousel.dart';
import 'package:lifelight/presentation/onboarding/consent/onboarding_consent.dart';
import 'package:lifelight/presentation/onboarding/interests/onboarding_interests.dart';
import 'package:lifelight/presentation/onboarding/interests/onboarding_reading_depth.dart';
import 'package:lifelight/presentation/onboarding/interests/onboarding_reading_depth_options.dart';
import 'package:lifelight/presentation/onboarding/interests/onboarding_reading_voice.dart';
import 'package:lifelight/presentation/onboarding/keys/onboarding_key.dart';
import 'package:lifelight/presentation/onboarding/profile/onboarding_profile.dart';
import 'package:lifelight/presentation/aha_moment/aha_moment_screen.dart';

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
  late final UserEntity? _initialUser;
  late final int _initialPageCount;
  late final bool _shouldLogout;
  int? _programmaticPageTarget;

  @override
  void initState() {
    super.initState();

    _onboardingBloc = context.read<OnboardingBloc>();
    final authState = context.read<AuthBloc>().state;
    _initialUser = authState.user;
    final initialPage = OnboardingCheckpointPage.pageIndexFor(
      _initialUser?.computedNextRequiredCheckpoint,
    );
    final skipBirthTimePicker = _shouldSkipBirthTimePickerForUser(_initialUser);
    _initialPageCount =
        _pageViewIndexForPhysicalPage(
          initialPage ?? 0,
          skipBirthTimePicker: skipBirthTimePicker,
        ) +
        1;
    _shouldLogout =
        authState is AuthOnboardingRequired &&
        authState.isColdStartSession &&
        _initialUser?.computedNextRequiredCheckpoint ==
            OnboardingCheckpoint.profile;

    _pageController = PageController(
      initialPage: _pageViewIndexForPhysicalPage(
        initialPage ?? 0,
        skipBirthTimePicker: skipBirthTimePicker,
      ),
    );
    _showCarousel = ValueNotifier(!_shouldLogout && _initialUser == null);

    if (_shouldLogout) {
      // The app reset this unfinished session; the user did not ask to sign
      // out, so nothing is announced.
      context.read<AuthBloc>().add(
        const AuthEvent.loggedOut(
          reason: AppErrorCodeConstants.onboardingResetReason,
        ),
      );
      return;
    }

    _onboardingBloc.add(OnboardingEvent.initialized(user: _initialUser));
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
    if (!state.canContinue || state.isSubmitting) return;
    _onboardingBloc.add(const OnboardingEvent.continueRequested());
  }

  void _onCarouselComplete() {
    _showCarousel.value = false;
  }

  bool _shouldSkipBirthTimePickerForUser(UserEntity? user) =>
      user?.birthTimeKnowledge == BirthTimeKnowledge.unknown;

  List<int> _physicalPageIndices({required bool skipBirthTimePicker}) {
    final pageIndices = List<int>.generate(
      AppConstants.onboardingConsentPhysicalPage,
      (index) => index,
    );
    if (skipBirthTimePicker) {
      pageIndices.remove(
        AppConstants.onboardingPageIndexForPhysicalPage(
          AppConstants.onboardingBirthTimePickerPhysicalPage,
        ),
      );
    }
    return pageIndices;
  }

  int _pageViewIndexForPhysicalPage(
    int physicalPageIndex, {
    required bool skipBirthTimePicker,
  }) {
    final pageIndex = _physicalPageIndices(
      skipBirthTimePicker: skipBirthTimePicker,
    ).indexOf(physicalPageIndex);
    return pageIndex < 0 ? 0 : pageIndex;
  }

  List<Widget> _visiblePages(OnboardingState state, List<Widget> pages) {
    final physicalPageIndices = _physicalPageIndices(
      skipBirthTimePicker: state.skipBirthTimePicker,
    );
    final savedPageIndices = OnboardingCheckpointPage.completedSegmentIndexes(
      state.currentUser,
    ).map(OnboardingCheckpointPage.pageIndexForSemanticStep).nonNulls;
    final furthestVisiblePhysicalPage = [
      state.currentPage,
      ...savedPageIndices,
    ].reduce((left, right) => left > right ? left : right);
    final currentPageIndex = physicalPageIndices.indexOf(
      furthestVisiblePhysicalPage,
    );
    final currentPageCount =
        (currentPageIndex < 0
            ? furthestVisiblePhysicalPage
            : currentPageIndex) +
        1;
    final visiblePageCount = currentPageCount > _initialPageCount
        ? currentPageCount
        : _initialPageCount;
    return physicalPageIndices
        .take(visiblePageCount)
        .map((physicalPageIndex) => pages[physicalPageIndex])
        .toList(growable: false);
  }

  void _onPageChanged(int index) {
    final programmaticTarget = _programmaticPageTarget;
    if (programmaticTarget != null) {
      if (index == programmaticTarget) {
        _programmaticPageTarget = null;
      }
      if (index == programmaticTarget) return;
    }

    final state = _onboardingBloc.state;
    final physicalPageIndices = _physicalPageIndices(
      skipBirthTimePicker: state.skipBirthTimePicker,
    );
    if (index >= physicalPageIndices.length) return;
    final physicalPageIndex = physicalPageIndices[index];

    if (!state.canAccessPage(physicalPageIndex)) {
      _moveToPage(state.currentPage);
      return;
    }
    _onboardingBloc.add(OnboardingEvent.pageChanged(physicalPageIndex));
  }

  void _moveToPage(int physicalPageIndex) {
    final pageIndex = _pageViewIndexForPhysicalPage(
      physicalPageIndex,
      skipBirthTimePicker: _onboardingBloc.state.skipBirthTimePicker,
    );
    if (!_pageController.hasClients ||
        _pageController.page?.round() == pageIndex) {
      return;
    }
    _programmaticPageTarget = pageIndex;
    unawaited(
      _pageController
          .animateToPage(
            pageIndex,
            duration: const Duration(milliseconds: 240),
            curve: Curves.easeOut,
          )
          .whenComplete(() {
            if (_programmaticPageTarget == pageIndex) {
              _programmaticPageTarget = null;
            }
          }),
    );
  }

  Future<void> _onPaidOptionSelected(ReadingDepthEnum length) async {
    if (_onboardingBloc.state.isPro) {
      _onReadingLengthChanged(length);
      return;
    }

    // A locked option is only selectable once the Store purchase is verified,
    // so send the user to the paywall and keep the previous choice until then.
    final result = await context.push<PaywallResult>(
      Routes.paywall,
      extra: PaywallTrigger.onboarding,
    );
    if (!mounted) return;

    final snapshot = result?.snapshot;
    if (result?.verified != true || snapshot == null) return;

    context.read<AuthBloc>().add(
      AuthEvent.entitlementSnapshotApplied(snapshot),
    );
    _onboardingBloc.add(OnboardingEvent.proStatusChanged(snapshot.isPro));
    if (snapshot.isPro) _onReadingLengthChanged(length);
  }

  void _onReadingLengthChanged(ReadingDepthEnum length) {
    _onboardingBloc.add(OnboardingEvent.readingLengthChanged(length));
  }

  void _onPageListener(BuildContext context, OnboardingState state) {
    final pageIndex = _pageViewIndexForPhysicalPage(
      state.currentPage,
      skipBirthTimePicker: state.skipBirthTimePicker,
    );
    if (_pageController.hasClients &&
        _pageController.page?.round() == pageIndex) {
      return;
    }
    _jumpToPage(state.currentPage);
  }

  void _jumpToPage(int physicalPageIndex) {
    final pageIndex = _pageViewIndexForPhysicalPage(
      physicalPageIndex,
      skipBirthTimePicker: _onboardingBloc.state.skipBirthTimePicker,
    );
    if (!_pageController.hasClients ||
        _pageController.page?.round() == pageIndex) {
      return;
    }
    _programmaticPageTarget = pageIndex;
    _pageController.jumpToPage(pageIndex);
    _programmaticPageTarget = null;
  }

  void _onSubmitResult(BuildContext context, OnboardingState state) {
    final result = state.submitResult!;

    result.when(
      intermediate: (user) => context.read<AuthBloc>().add(
        AuthEvent.onboardingSnapshotUpdated(user),
      ),
      finalSession: (user) {
        final isPro = user.plan == PaymentPlan.pro;
        // Resolve the router before the authenticated transition unmounts this
        // screen, so the push below still has a valid delegate.
        final router = GoRouter.of(context);
        context.read<AuthBloc>().add(AuthEvent.onboardingSessionSaved(user));
        // Stack the one-time Aha moment over the authenticated destination
        // once that redirect has settled; pushing in the same frame would be
        // discarded by the stack rebuild. Push (not go) keeps the back gesture
        // working, since the Aha screen has no exit control of its own.
        WidgetsBinding.instance.addPostFrameCallback(
          (_) => router.push(
            Routes.ahaMoment,
            extra: AhaMomentRouteArgs(openPaywallAfterDelay: !isPro),
          ),
        );
      },
    );
  }

  void _onStatusListener(BuildContext context, OnboardingState state) {
    if (state.status.isLoading) {
      AppLoading.show();
    } else {
      AppLoading.dismiss(context);

      if (state.status.isFailure) {
        AppToast.show(
          message: state.error.displayMessageOrGeneric(
            AppLocalizations.of(context)!,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_shouldLogout) return const SizedBox.shrink();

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
        body: MultiBlocListener(
          listeners: [
            BlocListener<OnboardingBloc, OnboardingState>(
              listenWhen: (previous, current) =>
                  previous.submitResult != current.submitResult &&
                  current.submitResult != null &&
                  current.status == AppBlocStatus.success,
              listener: _onSubmitResult,
            ),
            BlocListener<OnboardingBloc, OnboardingState>(
              listenWhen: (previous, current) =>
                  previous.currentPage != current.currentPage,
              listener: _onPageListener,
            ),
            BlocListener<OnboardingBloc, OnboardingState>(
              listenWhen: (previous, current) =>
                  previous.status != current.status,
              listener: _onStatusListener,
            ),
          ],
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
                        builder: (context, state) => AbsorbPointer(
                          absorbing: state.isSubmitting,
                          child: PageView(
                            key: OnboardingKey.pageView,
                            controller: _pageController,
                            physics: state.isSubmitting
                                ? const NeverScrollableScrollPhysics()
                                : const PageScrollPhysics(),
                            onPageChanged: _onPageChanged,
                            children: _visiblePages(state, [
                              //* Profile Section: Collects identity and orientation details.
                              OnboardingProfile(
                                step:
                                    AppConstants.onboardingSemanticStepForPhysicalPage(
                                      AppConstants
                                          .onboardingProfilePhysicalPage,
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
                                      AppConstants
                                          .onboardingAddressPhysicalPage,
                                    ),
                                totalSteps: AppConstants.onboardingTotalSteps,
                                selectedBirthPlace: state.birthPlace,
                                initialBirthCity: state.birthCity,
                                onBirthPlaceSelected: (birthPlace) {
                                  _onboardingBloc.add(
                                    OnboardingEvent.birthPlaceChanged(
                                      birthPlace,
                                    ),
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
                                    OnboardingEvent.interestToggled(
                                      interest: interest,
                                    ),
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
                                builder: (context, state) => OnboardingReadingDepth(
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
                                      AppConstants
                                          .onboardingConsentPhysicalPage,
                                    ),
                                totalSteps: AppConstants.onboardingTotalSteps,
                                accepted: state.consentAccepted,
                                onAcceptedChanged: (accepted) {
                                  _onboardingBloc.add(
                                    OnboardingEvent.consentChanged(accepted),
                                  );
                                },
                              ),
                            ]),
                          ),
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
                              state.canContinue && !state.isSubmitting;
                          return Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              if (state.status == AppBlocStatus.failure)
                                Padding(
                                  padding: EdgeInsets.only(bottom: 12.h),
                                  child: Text(
                                    state.error?.displayMessage(l10n) ??
                                        l10n.onboardingCompleteFailed,
                                    key: OnboardingKey.continueError,
                                    textAlign: TextAlign.center,
                                  ),
                                ),
                              AppButton(
                                label: l10n.onboardingContinue,
                                buttonKey: OnboardingKey.continueButton,
                                size: AppButtonSize.l,
                                enabled: canContinue,
                                onPressed: canContinue
                                    ? () => _onContinue(context)
                                    : null,
                              ),
                            ],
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
