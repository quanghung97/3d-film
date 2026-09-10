import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';
import 'package:lifelight/domain/onboarding/entities/birth_place_entity.dart';
import 'package:lifelight/presentation/onboarding/birth_time/onboarding_birth_time_options.dart';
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
    on<OnboardingBirthDateChanged>(_onBirthDateChanged);
    on<OnboardingBirthPlaceChanged>(_onBirthPlaceChanged);
    on<OnboardingBirthTimeKnowledgeChanged>(_onBirthTimeKnowledgeChanged);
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
}
