import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';
import 'package:lifelight/common/widgets/time_picker/app_time_picker_period.dart';
import 'package:lifelight/core/bloc/app_bloc_status.dart';
import 'package:lifelight/core/constants/app_constants.dart';
import 'package:lifelight/core/network/api_exception.dart';
import 'package:lifelight/domain/auth/entities/user_entity.dart';
import 'package:lifelight/domain/onboarding/entities/birth_place_entity.dart';
import 'package:lifelight/domain/onboarding/entities/onboarding_submission.dart';
import 'package:lifelight/domain/onboarding/i_onboarding_repository.dart';
import 'package:lifelight/presentation/onboarding/birth_time/onboarding_birth_time_options.dart';
import 'package:lifelight/presentation/onboarding/interests/onboarding_interests_options.dart';
import 'package:lifelight/presentation/onboarding/interests/onboarding_reading_length_options.dart';
import 'package:lifelight/presentation/onboarding/interests/onboarding_reading_voice_options.dart';
import 'package:lifelight/presentation/onboarding/profile/onboarding_profile_options.dart';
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
  OnboardingBloc(this._onboardingRepository) : super(const OnboardingState()) {
    on<OnboardingInitialized>(_onInitialized);
    on<OnboardingPageChanged>(_onPageChanged);
    on<OnboardingNameChanged>(_onNameChanged);
    on<OnboardingGenderChanged>(_onGenderChanged);
    on<OnboardingOrientationChanged>(_onOrientationChanged);
    on<OnboardingProfileDefaultsInitialized>(_onProfileDefaultsInitialized);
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
    on<OnboardingCompleteRequested>(_onCompleteRequested);
  }

  final IOnboardingRepository _onboardingRepository;

  void _onInitialized(
    OnboardingInitialized event,
    Emitter<OnboardingState> emit,
  ) {
    final user = event.user;

    if (user == null) {
      emit(state.copyWith(profileDefaultsInitialized: true));
      return;
    }

    final birthTime = user.birthHour != null && user.birthMinute != null
        ? TimeOfDay(hour: user.birthHour!, minute: user.birthMinute!)
        : null;

    emit(
      state.copyWith(
        currentPage: user.targetOnboardingPageIndex,
        name: user.name ?? '',
        gender: user.gender ?? Gender.male,
        sexualOrientation:
            user.sexualOrientation ?? SexualOrientation.heterosexuality,
        birthDate: user.birthDate,
        birthPlace: user.birthPlace,
        birthTimeKnowledge: user.birthTimeKnowledge ?? BirthTimeKnowledge.known,
        birthTime: birthTime,
        birthTimePeriod: (user.birthHour ?? 0) >= 12
            ? AppTimePickerPeriod.pm
            : AppTimePickerPeriod.am,
        interests: user.interests ?? state.interests,
        readingVoice: user.readingVoice ?? state.readingVoice,
        readingLength: user.readingLength ?? state.readingLength,
        isPro: user.isPro,
        consentAccepted: user.consentAccepted,
        profileDefaultsInitialized: true,
      ),
    );
  }

  void _onPageChanged(
    OnboardingPageChanged event,
    Emitter<OnboardingState> emit,
  ) {
    var nextState = state.copyWith(currentPage: event.index);
    final physicalPage = AppConstants.onboardingPhysicalPageForIndex(
      event.index,
    );

    if (physicalPage == AppConstants.onboardingBirthDatePhysicalPage &&
        nextState.birthDate == null) {
      nextState = nextState.copyWith(
        birthDate: state.birthDate ?? AppConstants.onboardingDefaultBirthDate,
      );
    }

    if (physicalPage == AppConstants.onboardingBirthTimePickerPhysicalPage &&
        nextState.birthTimeKnowledge == BirthTimeKnowledge.known) {
      final birthTime =
          nextState.birthTime ?? AppConstants.onboardingDefaultBirthTime;
      nextState = nextState.copyWith(
        birthTime: state.birthTime ?? birthTime,
        birthTimePeriod: state.birthTimePeriod,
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

  void _onProfileDefaultsInitialized(
    OnboardingProfileDefaultsInitialized event,
    Emitter<OnboardingState> emit,
  ) {
    if (state.profileDefaultsInitialized) return;
    emit(state.copyWith(profileDefaultsInitialized: true));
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
    emit(state.copyWith(birthPlace: event.birthPlace));
  }

  void _onBirthTimeKnowledgeChanged(
    OnboardingBirthTimeKnowledgeChanged event,
    Emitter<OnboardingState> emit,
  ) {
    emit(state.copyWith(birthTimeKnowledge: event.knowledge));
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
      ),
    );
  }

  void _onInterestToggled(
    OnboardingInterestToggled event,
    Emitter<OnboardingState> emit,
  ) {
    if (event.interests?.isNotEmpty == true) {
      emit(state.copyWith(interests: event.interests ?? []));

      return;
    }

    if (event.interest != null) {
      final interests = List<OnboardingInterest>.from(state.interests);
      if (!interests.remove(event.interest)) {
        interests.add(event.interest!);
      }
      emit(state.copyWith(interests: interests));
    }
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

  Future<void> _onCompleteRequested(
    OnboardingCompleteRequested event,
    Emitter<OnboardingState> emit,
  ) async {
    if (state.status == AppBlocStatus.loading || !state.consentAccepted) {
      return;
    }

    final submission = _submissionFromState();
    if (submission == null) {
      emit(
        state.copyWith(
          status: AppBlocStatus.failure,
          error: ApiException.customError(),
        ),
      );
      return;
    }

    emit(state.copyWith(status: AppBlocStatus.loading, error: null));
    try {
      await _onboardingRepository.complete(submission);
      emit(state.copyWith(status: AppBlocStatus.success));
    } on ApiException catch (error) {
      emit(state.copyWith(status: AppBlocStatus.failure, error: error));
    } catch (error, stackTrace) {
      emit(
        state.copyWith(
          status: AppBlocStatus.failure,
          error: ApiException.error(error, stackTrace),
        ),
      );
    }
  }

  OnboardingSubmission? _submissionFromState() {
    final birthDate = state.birthDate;
    final birthPlace = state.birthPlace;
    final birthTime = state.birthTime;
    final selectedInterest = _selectedInterest();
    final birthTimeKnown = state.birthTimeKnowledge == BirthTimeKnowledge.known;

    if (birthDate == null ||
        birthPlace == null ||
        (birthTimeKnown && birthTime == null)) {
      return null;
    }

    return OnboardingSubmission(
      name: state.name.trim(),
      gender: state.gender,
      sexualOrientation: state.sexualOrientation,
      preferredInterpretationStyle: state.readingVoice,
      preferredInterpretationLength: state.readingLength,
      selectedInterest: selectedInterest,
      birthTimeKnown: birthTimeKnown,
      birthDate: birthDate.toYYYYMMDD(),
      birthTime: birthTimeKnown ? birthTime!.toHHMMSS() : null,
      birthCity:
          birthPlace.city ?? birthPlace.displayName.split(',').first.trim(),
      timezone: AppConstants.onboardingDefaultTimezone,
      birthLatitude: birthPlace.latitude,
      birthLongitude: birthPlace.longitude,
      tosAccepted: state.consentAccepted,
      financeDisclaimerShown: state.consentAccepted,
    );
  }

  OnboardingInterest _selectedInterest() => state.interests.isEmpty
      ? OnboardingInterest.spirituality
      : state.interests.first;
}
