import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';
import 'package:lifelight/common/widgets/time_picker/app_time_picker_period.dart';
import 'package:lifelight/core/analytics/analytics_event.dart';
import 'package:lifelight/core/analytics/analytics_param.dart';
import 'package:lifelight/core/analytics/analytics_reporting.dart';
import 'package:lifelight/core/analytics/analytics_user_property.dart';
import 'package:lifelight/core/analytics/analytics_value.dart';
import 'package:lifelight/core/analytics/i_analytics_service.dart';
import 'package:lifelight/core/bloc/app_bloc_status.dart';
import 'package:lifelight/core/constants/app_constants.dart';
import 'package:lifelight/domain/core/failures/app_failure.dart';
import 'package:lifelight/domain/core/failures/app_failure_reason.dart';
import 'package:lifelight/domain/auth/entities/access_mode.dart';
import 'package:lifelight/domain/auth/entities/interpretation_preferences.dart';
import 'package:lifelight/domain/auth/entities/user_entity.dart';
import 'package:lifelight/domain/onboarding/entities/birth_place_entity.dart';
import 'package:lifelight/domain/onboarding/entities/onboarding_checkpoint.dart';
import 'package:lifelight/domain/onboarding/entities/onboarding_checkpoint_submission.dart';
import 'package:lifelight/domain/onboarding/entities/onboarding_options.dart';
import 'package:lifelight/domain/onboarding/entities/onboarding_submit_result.dart';
import 'package:lifelight/domain/onboarding/i_onboarding_repository.dart';
import 'package:lifelight/domain/payment/entities/payment_state_snapshot_entity.dart';
import 'package:lifelight/presentation/onboarding/bloc/onboarding_bloc/onboarding_checkpoint_page.dart';
import 'package:lifelight/shared/extensions/datetime_extensions.dart';

part 'onboarding_event.dart';
part 'onboarding_state.dart';
part 'onboarding_bloc.freezed.dart';

/// Owns the values collected across the onboarding flow.
///
/// `@injectable` (factory), so each onboarding flow gets a fresh instance,
/// resolved via `sl<OnboardingBloc>()` at the route boundary.
@injectable
class OnboardingBloc extends Bloc<OnboardingEvent, OnboardingState> {
  OnboardingBloc(this._onboardingRepository, this._analytics)
    : super(const OnboardingState()) {
    on<OnboardingInitialized>(_onInitialized);
    on<OnboardingPageChanged>(_onPageChanged);
    on<OnboardingNameChanged>(_onNameChanged);
    on<OnboardingGenderChanged>(_onGenderChanged);
    on<OnboardingOrientationChanged>(_onOrientationChanged);
    on<OnboardingBirthDateChanged>(_onBirthDateChanged);
    on<OnboardingBirthPlaceChanged>(_onBirthPlaceChanged);
    on<OnboardingBirthTimeKnowledgeChanged>(_onBirthTimeKnowledgeChanged);
    on<OnboardingBirthTimeChanged>(_onBirthTimeChanged);
    on<OnboardingBirthTimePeriodChanged>(_onBirthTimePeriodChanged);
    on<OnboardingInterestToggled>(_onInterestToggled);
    on<OnboardingReadingVoiceChanged>(_onReadingVoiceChanged);
    on<OnboardingReadingLengthChanged>(_onReadingLengthChanged);
    on<OnboardingProStatusChanged>(_onProStatusChanged);
    on<OnboardingConsentChanged>(_onConsentChanged);
    on<OnboardingContinueRequested>(_onContinueRequested);
  }

  final IOnboardingRepository _onboardingRepository;
  final IAnalyticsService _analytics;

  void _onInitialized(
    OnboardingInitialized event,
    Emitter<OnboardingState> emit,
  ) {
    final user = event.user;
    if (user == null) return;

    emit(
      _stateFromUser(
        user,
        status: AppBlocStatus.initial,
        skipBirthTimePicker:
            user.birthTimeKnowledge == BirthTimeKnowledge.unknown,
      ),
    );
  }

  void _onPageChanged(
    OnboardingPageChanged event,
    Emitter<OnboardingState> emit,
  ) {
    final clearsFailure =
        state.status == AppBlocStatus.failure &&
        event.index != state.currentPage;
    var nextState = state.copyWith(
      currentPage: event.index,
      status: clearsFailure ? AppBlocStatus.initial : state.status,
      error: clearsFailure ? null : state.error,
    );
    final physicalPage = AppConstants.onboardingPhysicalPageForIndex(
      event.index,
    );

    if (physicalPage == AppConstants.onboardingBirthDatePhysicalPage &&
        nextState.birthDate == null) {
      nextState = nextState.copyWith(
        birthDate: AppConstants.onboardingDefaultBirthDate,
      );
    }

    if (physicalPage == AppConstants.onboardingBirthTimePickerPhysicalPage &&
        nextState.birthTimeKnowledge == BirthTimeKnowledge.known &&
        nextState.birthTime == null) {
      const birthTime = AppConstants.onboardingDefaultBirthTime;
      nextState = nextState.copyWith(
        birthTime: birthTime,
        birthTimePeriod: AppTimePickerPeriod.fromHour(birthTime.hour),
      );
    }

    emit(nextState);
  }

  void _onNameChanged(
    OnboardingNameChanged event,
    Emitter<OnboardingState> emit,
  ) {
    emit(state.copyWith(name: event.name));
  }

  void _onGenderChanged(
    OnboardingGenderChanged event,
    Emitter<OnboardingState> emit,
  ) {
    emit(state.copyWith(gender: event.gender));
  }

  void _onOrientationChanged(
    OnboardingOrientationChanged event,
    Emitter<OnboardingState> emit,
  ) {
    emit(state.copyWith(sexualOrientation: event.orientation));
  }

  void _onBirthDateChanged(
    OnboardingBirthDateChanged event,
    Emitter<OnboardingState> emit,
  ) {
    emit(state.copyWith(birthDate: event.birthDate));
  }

  void _onBirthPlaceChanged(
    OnboardingBirthPlaceChanged event,
    Emitter<OnboardingState> emit,
  ) {
    final city = event.birthPlace.city?.trim();
    emit(
      state.copyWith(
        birthPlace: event.birthPlace,
        birthCity: city?.isNotEmpty == true
            ? city
            : event.birthPlace.displayName,
        birthTimezone:
            event.birthPlace.timezone ?? AppConstants.onboardingDefaultTimezone,
        birthLatitude: event.birthPlace.latitude,
        birthLongitude: event.birthPlace.longitude,
      ),
    );
  }

  Future<void> _onBirthTimeKnowledgeChanged(
    OnboardingBirthTimeKnowledgeChanged event,
    Emitter<OnboardingState> emit,
  ) async {
    final physicalPage = AppConstants.onboardingPhysicalPageForIndex(
      state.currentPage,
    );
    final skipsPickerFromKnowledgeStep =
        physicalPage == AppConstants.onboardingBirthTimePhysicalPage;
    final nextState = state.copyWith(
      birthTimeKnowledge: event.knowledge,
      birthTime: event.knowledge != BirthTimeKnowledge.unknown
          ? state.birthTime
          : null,
      skipBirthTimePicker:
          event.knowledge == BirthTimeKnowledge.unknown &&
          (skipsPickerFromKnowledgeStep || state.skipBirthTimePicker),
    );
    emit(nextState);

    if (event.knowledge == BirthTimeKnowledge.unknown &&
        physicalPage == AppConstants.onboardingBirthTimePhysicalPage) {
      await _onContinueRequested(const OnboardingContinueRequested(), emit);
    }
  }

  void _onBirthTimeChanged(
    OnboardingBirthTimeChanged event,
    Emitter<OnboardingState> emit,
  ) {
    emit(
      state.copyWith(
        birthTime: event.birthTime,
        birthTimePeriod: AppTimePickerPeriod.fromHour(event.birthTime.hour),
        birthTimeKnowledge: BirthTimeKnowledge.known,
        skipBirthTimePicker: false,
      ),
    );
  }

  void _onBirthTimePeriodChanged(
    OnboardingBirthTimePeriodChanged event,
    Emitter<OnboardingState> emit,
  ) {
    final birthTime = state.birthTime;
    if (birthTime == null) {
      emit(
        state.copyWith(
          birthTimePeriod: event.period,
          birthTimeKnowledge: BirthTimeKnowledge.known,
          skipBirthTimePicker: false,
        ),
      );
      return;
    }

    final displayHour = AppTimePickerPeriod.displayHourFor(birthTime.hour);
    emit(
      state.copyWith(
        birthTime: TimeOfDay(
          hour: event.period.canonicalHourFor(displayHour),
          minute: birthTime.minute,
        ),
        birthTimePeriod: event.period,
        birthTimeKnowledge: BirthTimeKnowledge.known,
        skipBirthTimePicker: false,
      ),
    );
  }

  void _onInterestToggled(
    OnboardingInterestToggled event,
    Emitter<OnboardingState> emit,
  ) {
    final requestedInterests = event.interests;
    final interest =
        event.interest ??
        (requestedInterests != null && requestedInterests.isNotEmpty
            ? requestedInterests.first
            : null);
    if (interest == null) return;
    emit(state.copyWith(interests: [interest]));
  }

  void _onReadingVoiceChanged(
    OnboardingReadingVoiceChanged event,
    Emitter<OnboardingState> emit,
  ) {
    emit(state.copyWith(readingVoice: event.voice));
  }

  void _onReadingLengthChanged(
    OnboardingReadingLengthChanged event,
    Emitter<OnboardingState> emit,
  ) {
    emit(state.copyWith(readingLength: event.length));
  }

  void _onProStatusChanged(
    OnboardingProStatusChanged event,
    Emitter<OnboardingState> emit,
  ) {
    emit(state.copyWith(isPro: event.isPro));
  }

  void _onConsentChanged(
    OnboardingConsentChanged event,
    Emitter<OnboardingState> emit,
  ) {
    emit(state.copyWith(consentAccepted: event.accepted));
  }

  Future<void> _onContinueRequested(
    OnboardingContinueRequested event,
    Emitter<OnboardingState> emit,
  ) async {
    if (state.isSubmitting || state.hasFinalSessionResult) return;

    final physicalPage = AppConstants.onboardingPhysicalPageForIndex(
      state.currentPage,
    );
    if (physicalPage == AppConstants.onboardingInterestsPhysicalPage) {
      emit(
        state.copyWith(
          currentPage: AppConstants.onboardingPageIndexForPhysicalPage(
            AppConstants.onboardingReadingVoicePhysicalPage,
          ),
          status: AppBlocStatus.initial,
          error: null,
          submitResult: null,
        ),
      );
      return;
    }

    final submission = _submissionFromState();
    if (submission == null) {
      emit(
        state.copyWith(
          status: AppBlocStatus.failure,
          error: const AppFailure(AppFailureReason.validationFailed),
          submittingCheckpoint: null,
          submitResult: null,
        ),
      );
      return;
    }

    final currentUser = state.currentUser;
    if (currentUser != null &&
        currentUser.computedNextRequiredCheckpoint != submission.checkpoint &&
        _submissionMatchesUser(submission, currentUser)) {
      final targetCheckpoint = _nextCheckpointAfterSubmission(
        submission,
        currentUser,
      );
      emit(
        state.copyWith(
          currentPage:
              OnboardingCheckpointPage.pageIndexFor(targetCheckpoint) ??
              state.currentPage,
          status: AppBlocStatus.success,
          error: null,
          submitResult: null,
        ),
      );
      return;
    }

    emit(
      state.copyWith(
        status: AppBlocStatus.loading,
        submittingCheckpoint: submission.checkpoint,
        submitResult: null,
        error: null,
      ),
    );

    try {
      final result = await _onboardingRepository.submit(submission);
      if (emit.isDone) return;

      await result.when(
        intermediate: (user) async {
          if (!user.hasCompletedOnboarding &&
              user.computedNextRequiredCheckpoint == null) {
            // The backend accepted the step but named no next one, so the
            // flow has nowhere to go. A malformed payload is not the user's
            // doing, so it reports as a server failure.
            throw const AppFailure(AppFailureReason.internalServerError);
          }

          _reportStepComplete(submission, user);

          if (emit.isDone) return;

          emit(
            _stateFromUser(
              user,
              status: AppBlocStatus.success,
              submitResult: result,
              targetCheckpoint: _nextCheckpointAfterSubmission(
                submission,
                user,
              ),
            ),
          );
        },
        finalSession: (user) async {
          final normalizedUser = _normalizeUnknownBirthTimeUser(user);
          _reportStepComplete(submission, normalizedUser);
          _reportOnboardingComplete(submission, normalizedUser);

          if (emit.isDone) return;

          emit(
            _stateFromUser(
              normalizedUser,
              status: AppBlocStatus.success,
              submitResult: OnboardingSubmitResult.finalSession(normalizedUser),
            ),
          );
        },
      );
    } on AppFailure catch (failure) {
      if (emit.isDone) return;
      emit(
        state.copyWith(
          status: AppBlocStatus.failure,
          error: failure,
          submittingCheckpoint: null,
          submitResult: null,
        ),
      );
    } catch (_) {
      // Backstop for a fault raised outside the repository boundary (a local
      // mapping error in the `when` branches above). It has no business
      // reason, so it reports as unknown rather than inventing one.
      if (emit.isDone) return;
      emit(
        state.copyWith(
          status: AppBlocStatus.failure,
          error: const AppFailure(AppFailureReason.unknown),
          submittingCheckpoint: null,
          submitResult: null,
        ),
      );
    }
  }

  /// Sheet 1 #3 `onboarding_step_complete`, once the backend has accepted the
  /// checkpoint — a locally attempted step that the server rejected is not a
  /// completed one.
  void _reportStepComplete(
    OnboardingCheckpointSubmission submission,
    UserEntity user,
  ) {
    unawaited(
      _analytics.logEvent(
        AnalyticsEvent.onboardingStepComplete,
        parameters: {
          AnalyticsParam.stepName: submission.checkpoint.analyticsValue,
          AnalyticsParam.hasBirthTime: AnalyticsValue.flag(
            value: _hasBirthTime(user),
          ),
        },
      ),
    );
  }

  /// Sheet 1 #5 `consent_accepted` and #4 `onboarding_complete`, plus the
  /// Sheet 3 properties whose trigger is `onboarding_complete`.
  ///
  /// Both fire from the final session rather than from the local consent tick:
  /// the tick is a UI state the user can still abandon, while this result is
  /// the server's confirmation that onboarding is actually done.
  void _reportOnboardingComplete(
    OnboardingCheckpointSubmission submission,
    UserEntity user,
  ) {
    if (submission.checkpoint == OnboardingCheckpoint.consent) {
      unawaited(
        _analytics.logEvent(
          AnalyticsEvent.consentAccepted,
          parameters: {
            AnalyticsParam.consentVersion: const AnalyticsValue.text(
              AppConstants.consentVersion,
            ),
          },
        ),
      );
      unawaited(
        _analytics.setUserProperty(
          AnalyticsUserProperty.consentVersion,
          const AnalyticsValue.text(AppConstants.consentVersion),
        ),
      );
    }

    // `accessMode` is the server's own post-onboarding decision. Absent, the
    // birth time decides it the same way the backend does, rather than
    // defaulting to the more valuable mode.
    final mode = user.birthTimeKnowledge == BirthTimeKnowledge.unknown
        ? AccessMode.journal
        : user.accessMode ??
              (_hasBirthTime(user) ? AccessMode.lifeMap : AccessMode.journal);
    final interest = user.interests?.firstOrNull;

    unawaited(
      _analytics.logEvent(
        AnalyticsEvent.onboardingComplete,
        parameters: {
          AnalyticsParam.mode: mode.analyticsValue,
          if (interest != null)
            AnalyticsParam.interest: interest.analyticsValue,
        },
      ),
    );
    unawaited(
      _analytics.setUserProperty(
        AnalyticsUserProperty.appMode,
        mode.analyticsValue,
      ),
    );
    unawaited(
      _analytics.setUserProperty(
        AnalyticsUserProperty.hasBirthTime,
        AnalyticsValue.flag(value: _hasBirthTime(user)),
      ),
    );
    if (interest != null) {
      unawaited(
        _analytics.setUserProperty(
          AnalyticsUserProperty.primaryInterest,
          interest.analyticsValue,
        ),
      );
    }
    if (user.readingVoice case final voice?) {
      unawaited(
        _analytics.setUserProperty(
          AnalyticsUserProperty.interpretationStyle,
          voice.analyticsValue,
        ),
      );
    }
    if (user.readingLength case final length?) {
      unawaited(
        _analytics.setUserProperty(
          AnalyticsUserProperty.interpretationLength,
          length.analyticsValue,
        ),
      );
    }
  }

  /// Whether the canonical snapshot carries an exact birth time.
  ///
  /// Read from the hour/minute the server returned, not from the
  /// known/unknown answer: a user can answer "known" and not have submitted
  /// the time yet, and Sheet 1's `has_birth_time` means the time itself.
  bool _hasBirthTime(UserEntity user) =>
      user.birthHour != null && user.birthMinute != null;

  UserEntity _normalizeUnknownBirthTimeUser(UserEntity user) {
    if (user.birthTimeKnowledge != BirthTimeKnowledge.unknown) return user;

    return user.copyWith(
      accessMode: AccessMode.journal,
      birthHour: null,
      birthMinute: null,
    );
  }

  OnboardingCheckpointSubmission? _submissionFromState() {
    final physicalPage = AppConstants.onboardingPhysicalPageForIndex(
      state.currentPage,
    );
    final city = state.birthCity?.trim();
    final selectedInterest = state.interests.length == 1
        ? state.interests.first
        : null;

    return switch (physicalPage) {
      AppConstants.onboardingProfilePhysicalPage
          when state.name.trim().isNotEmpty &&
              state.gender != null &&
              state.sexualOrientation != null =>
        OnboardingCheckpointSubmission(
          checkpoint: OnboardingCheckpoint.profile,
          name: state.name.trim(),
          gender: state.gender,
          sexualOrientation: state.sexualOrientation,
        ),
      AppConstants.onboardingBirthDatePhysicalPage
          when state.birthDate != null =>
        OnboardingCheckpointSubmission(
          checkpoint: OnboardingCheckpoint.birthDate,
          birthDate: state.birthDate,
        ),
      AppConstants.onboardingAddressPhysicalPage
          when city?.isNotEmpty == true &&
              state.birthTimezone?.trim().isNotEmpty == true &&
              ((state.birthLatitude == null && state.birthLongitude == null) ||
                  (state.birthLatitude != null &&
                      state.birthLongitude != null)) =>
        OnboardingCheckpointSubmission(
          checkpoint: OnboardingCheckpoint.birthPlace,
          birthCity: city,
          timezone: state.birthTimezone,
          birthLatitude: state.birthLatitude,
          birthLongitude: state.birthLongitude,
        ),
      AppConstants.onboardingBirthTimePhysicalPage =>
        OnboardingCheckpointSubmission(
          checkpoint: OnboardingCheckpoint.birthTimeKnowledge,
          birthTimeKnowledge: state.birthTimeKnowledge,
        ),
      AppConstants.onboardingBirthTimePickerPhysicalPage
          when state.birthTimeKnowledge == BirthTimeKnowledge.unknown =>
        const OnboardingCheckpointSubmission(
          checkpoint: OnboardingCheckpoint.birthTimeKnowledge,
          birthTimeKnowledge: BirthTimeKnowledge.unknown,
        ),
      AppConstants.onboardingBirthTimePickerPhysicalPage
          when state.birthTimeKnowledge == BirthTimeKnowledge.known &&
              state.birthTime != null =>
        OnboardingCheckpointSubmission(
          checkpoint: OnboardingCheckpoint.birthTime,
          birthTime: state.birthTime!.toHHMMSS(),
        ),
      AppConstants.onboardingReadingVoicePhysicalPage
          when selectedInterest != null =>
        OnboardingCheckpointSubmission(
          checkpoint: OnboardingCheckpoint.preferences,
          selectedInterest: selectedInterest,
          readingVoice: state.readingVoice,
        ),
      AppConstants.onboardingReadingLengthPhysicalPage =>
        OnboardingCheckpointSubmission(
          checkpoint: OnboardingCheckpoint.readingLength,
          readingLength: state.readingLength,
        ),
      AppConstants.onboardingConsentPhysicalPage when state.consentAccepted =>
        OnboardingCheckpointSubmission(
          checkpoint: OnboardingCheckpoint.consent,
          name: state.name.trim(),
          gender: state.gender,
          sexualOrientation: state.sexualOrientation,
          birthDate: state.birthDate,
          birthCity: city,
          timezone: state.birthTimezone,
          birthLatitude: state.birthLatitude,
          birthLongitude: state.birthLongitude,
          birthTimeKnowledge: state.birthTimeKnowledge,
          birthTime:
              state.birthTimeKnowledge == BirthTimeKnowledge.known &&
                  state.birthTime != null
              ? state.birthTime!.toHHMMSS()
              : null,
          selectedInterest: selectedInterest,
          readingVoice: state.readingVoice,
          readingLength: state.readingLength,
          tosAccepted: true,
          financeDisclaimerShown: true,
        ),
      _ => null,
    };
  }

  bool _submissionMatchesUser(
    OnboardingCheckpointSubmission submission,
    UserEntity user,
  ) => switch (submission.checkpoint) {
    OnboardingCheckpoint.profile =>
      user.profileSubmittedAt != null &&
          user.name?.trim() == submission.name?.trim() &&
          user.gender == submission.gender &&
          user.sexualOrientation == submission.sexualOrientation,
    OnboardingCheckpoint.birthDate => _isSameCalendarDate(
      user.birthDate,
      submission.birthDate,
    ),
    OnboardingCheckpoint.birthPlace =>
      user.birthCity?.trim() == submission.birthCity?.trim() &&
          user.birthTimezone?.trim() == submission.timezone?.trim() &&
          user.birthLatitude == submission.birthLatitude &&
          user.birthLongitude == submission.birthLongitude,
    OnboardingCheckpoint.birthTimeKnowledge =>
      user.birthTimeKnowledge == submission.birthTimeKnowledge,
    OnboardingCheckpoint.birthTime =>
      user.birthTimeKnowledge == BirthTimeKnowledge.known &&
          user.birthHour == _hourFromSubmission(submission.birthTime) &&
          user.birthMinute == _minuteFromSubmission(submission.birthTime),
    OnboardingCheckpoint.preferences =>
      user.interests?.length == 1 &&
          user.interests?.single == submission.selectedInterest &&
          user.readingVoice == submission.readingVoice,
    OnboardingCheckpoint.readingLength =>
      user.readingLength == submission.readingLength,
    OnboardingCheckpoint.consent => user.consentAccepted,
  };

  bool _isSameCalendarDate(DateTime? left, DateTime? right) =>
      left?.year == right?.year &&
      left?.month == right?.month &&
      left?.day == right?.day;

  int? _hourFromSubmission(String? birthTime) => _birthTimeParts(birthTime)?.$1;

  int? _minuteFromSubmission(String? birthTime) =>
      _birthTimeParts(birthTime)?.$2;

  (int, int)? _birthTimeParts(String? birthTime) {
    final parts = birthTime?.split(':');
    if (parts?.length != 3) return null;

    final hour = int.tryParse(parts![0]);
    final minute = int.tryParse(parts[1]);
    return hour == null || minute == null ? null : (hour, minute);
  }

  OnboardingCheckpoint? _nextCheckpointAfterSubmission(
    OnboardingCheckpointSubmission submission,
    UserEntity user,
  ) => switch (submission.checkpoint) {
    OnboardingCheckpoint.profile => OnboardingCheckpoint.birthDate,
    OnboardingCheckpoint.birthDate => OnboardingCheckpoint.birthPlace,
    OnboardingCheckpoint.birthPlace => OnboardingCheckpoint.birthTimeKnowledge,
    OnboardingCheckpoint.birthTimeKnowledge =>
      submission.birthTimeKnowledge == BirthTimeKnowledge.unknown
          ? OnboardingCheckpoint.preferences
          : OnboardingCheckpoint.birthTime,
    OnboardingCheckpoint.birthTime => OnboardingCheckpoint.preferences,
    OnboardingCheckpoint.preferences => OnboardingCheckpoint.readingLength,
    OnboardingCheckpoint.readingLength => OnboardingCheckpoint.consent,
    OnboardingCheckpoint.consent => user.computedNextRequiredCheckpoint,
  };

  OnboardingState _stateFromUser(
    UserEntity user, {
    required AppBlocStatus status,
    OnboardingSubmitResult? submitResult,
    OnboardingCheckpoint? targetCheckpoint,
    bool? skipBirthTimePicker,
  }) {
    final canonicalBirthTime =
        user.birthTimeKnowledge == BirthTimeKnowledge.known &&
            user.birthHour != null &&
            user.birthMinute != null
        ? TimeOfDay(hour: user.birthHour!, minute: user.birthMinute!)
        : null;
    final targetPage = OnboardingCheckpointPage.pageIndexFor(
      targetCheckpoint ?? user.computedNextRequiredCheckpoint,
    );
    final targetPhysicalPage = targetPage == null
        ? null
        : AppConstants.onboardingPhysicalPageForIndex(targetPage);
    // `birth_time_knowledge` is an explicit saved answer, never a guess. An
    // unanswered canonical value keeps whatever the user has already chosen
    // in this session rather than being overwritten with a fabricated one.
    final birthTimeKnowledge =
        user.birthTimeKnowledge ?? state.birthTimeKnowledge;
    final birthDate =
        user.birthDate ??
        (targetPhysicalPage == AppConstants.onboardingBirthDatePhysicalPage
            ? AppConstants.onboardingDefaultBirthDate
            : null);
    final birthTime =
        canonicalBirthTime ??
        (targetPhysicalPage ==
                    AppConstants.onboardingBirthTimePickerPhysicalPage &&
                birthTimeKnowledge == BirthTimeKnowledge.known
            ? AppConstants.onboardingDefaultBirthTime
            : null);

    return state.copyWith(
      currentPage: targetPage ?? state.currentPage,
      currentUser: user,
      // `email` is identity data, never a Profile-completion signal, so it must
      // not hydrate the submitted display name.
      name: user.name ?? state.name,
      gender: user.gender ?? state.gender,
      sexualOrientation: user.sexualOrientation ?? state.sexualOrientation,
      birthDate: birthDate,
      // A canonical snapshot does not contain the geocoder identity needed by
      // BirthPlaceEntity. Keep its partial place fields separately instead.
      birthPlace: null,
      birthCity: user.birthCity,
      birthTimezone: user.birthTimezone,
      birthLatitude: user.birthLatitude,
      birthLongitude: user.birthLongitude,
      birthTimeKnowledge: birthTimeKnowledge,
      birthTime: birthTime,
      birthTimePeriod: birthTime == null
          ? state.birthTimePeriod
          : AppTimePickerPeriod.fromHour(birthTime.hour),
      skipBirthTimePicker: skipBirthTimePicker ?? state.skipBirthTimePicker,
      // The backend sends an empty list, not null, until `preferences` is
      // submitted, so an empty canonical list means "not answered yet" and
      // must not wipe the local selection.
      interests: user.interests?.isNotEmpty == true
          ? user.interests!
          : state.interests,
      readingVoice: user.readingVoice ?? state.readingVoice,
      readingLength: user.readingLength ?? state.readingLength,
      isPro: user.plan == PaymentPlan.pro,
      consentAccepted: user.consentAccepted,
      status: status,
      submittingCheckpoint: null,
      submitResult: submitResult,
      error: null,
    );
  }
}
