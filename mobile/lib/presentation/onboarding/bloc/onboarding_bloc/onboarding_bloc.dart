import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';
import 'package:lifelight/common/widgets/time_picker/app_time_picker_period.dart';
import 'package:lifelight/core/constants/app_constants.dart';
import 'package:lifelight/domain/onboarding/entities/birth_place_entity.dart';
import 'package:lifelight/presentation/onboarding/birth_time/onboarding_birth_time_options.dart';
import 'package:lifelight/presentation/onboarding/interests/onboarding_interests_options.dart';
import 'package:lifelight/presentation/onboarding/interests/onboarding_reading_length_options.dart';
import 'package:lifelight/presentation/onboarding/interests/onboarding_reading_voice_options.dart';
import 'package:lifelight/presentation/onboarding/profile/onboarding_profile_options.dart';

part 'onboarding_event.dart';
part 'onboarding_state.dart';
part 'onboarding_bloc.freezed.dart';

/// Owns the values collected across the onboarding flow.
///
/// `@injectable` (factory), so each onboarding flow gets a fresh instance,
/// resolved via `sl<OnboardingBloc>()` at the route boundary.
@injectable
class OnboardingBloc extends Bloc<OnboardingEvent, OnboardingState> {
  OnboardingBloc() : super(const OnboardingState()) {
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
  }

  void _onPageChanged(
    OnboardingPageChanged event,
    Emitter<OnboardingState> emit,
  ) {
    emit(state.copyWith(currentPage: event.index));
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
    final interests = List<OnboardingInterest>.from(state.interests);
    if (!interests.remove(event.interest)) {
      interests.add(event.interest);
    }
    emit(state.copyWith(interests: interests));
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
}
