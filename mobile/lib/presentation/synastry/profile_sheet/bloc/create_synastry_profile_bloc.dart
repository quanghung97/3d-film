import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:lifelight/domain/astrology/entities/astrology_mode.dart';
import 'package:lifelight/domain/onboarding/entities/birth_place_entity.dart';
import 'package:lifelight/domain/synastry/entities/synastry_profile.dart';
import 'package:lifelight/domain/synastry/entities/synastry_turn.dart';
import 'package:lifelight/shared/extensions/datetime_extensions.dart';

part 'create_synastry_profile_bloc.freezed.dart';
part 'create_synastry_profile_event.dart';
part 'create_synastry_profile_state.dart';

/// Owns the typed form state for creating one synastry partner profile.
class CreateSynastryProfileBloc
    extends Bloc<CreateSynastryProfileEvent, CreateSynastryProfileState> {
  CreateSynastryProfileBloc() : super(const CreateSynastryProfileState()) {
    on<CreateSynastryProfileMockProfile>(_onMockProfile);
    on<CreateSynastryProfileNameChanged>(_onNameChanged);
    on<CreateSynastryProfileGenderChanged>(_onGenderChanged);
    on<CreateSynastryProfileOrientationChanged>(_onOrientationChanged);
    on<CreateSynastryProfileBirthDateChanged>(_onBirthDateChanged);
    on<CreateSynastryProfileBirthTimeChanged>(_onBirthTimeChanged);
    on<CreateSynastryProfileCityChanged>(_onCityChanged);
    on<CreateSynastryProfilePlaceChanged>(_onPlaceChanged);
    on<CreateSynastryProfileIntentChanged>(_onIntentChanged);
    on<CreateSynastryProfileWindowChanged>(_onWindowChanged);
  }

  void _onMockProfile(
    CreateSynastryProfileMockProfile event,
    Emitter<CreateSynastryProfileState> emit,
  ) => emit(
    state.copyWith(
      name: 'Debug Profile',
      birthCityQuery: 'Ho Chi Minh City, Vietnam',
      gender: SynastryProfileGender.female,
      orientation: null,
      birthPlace: const BirthPlaceEntity(
        placeId: 1,
        displayName: 'Ho Chi Minh City, Vietnam',
        latitude: 10.8231,
        longitude: 106.6297,
        timezone: 'Asia/Ho_Chi_Minh',
        city: 'Ho Chi Minh City',
        country: 'Vietnam',
      ),
      birthDate: DateTime(1994, 3, 2),
      birthTime: const TimeOfDay(hour: 12, minute: 0),
      intent: SynastryRelationshipIntent.love,
      window: SynastryWindowPreset.threeYears,
    ),
  );

  void _onNameChanged(
    CreateSynastryProfileNameChanged event,
    Emitter<CreateSynastryProfileState> emit,
  ) => emit(state.copyWith(name: event.value));

  void _onGenderChanged(
    CreateSynastryProfileGenderChanged event,
    Emitter<CreateSynastryProfileState> emit,
  ) => emit(
    state.copyWith(
      gender: event.value,
      orientation: event.value == SynastryProfileGender.other
          ? state.orientation
          : null,
    ),
  );

  void _onOrientationChanged(
    CreateSynastryProfileOrientationChanged event,
    Emitter<CreateSynastryProfileState> emit,
  ) => emit(state.copyWith(orientation: event.value));

  void _onBirthDateChanged(
    CreateSynastryProfileBirthDateChanged event,
    Emitter<CreateSynastryProfileState> emit,
  ) => emit(state.copyWith(birthDate: event.value));

  void _onBirthTimeChanged(
    CreateSynastryProfileBirthTimeChanged event,
    Emitter<CreateSynastryProfileState> emit,
  ) => emit(state.copyWith(birthTime: event.value));

  void _onCityChanged(
    CreateSynastryProfileCityChanged event,
    Emitter<CreateSynastryProfileState> emit,
  ) => emit(state.copyWith(birthCityQuery: event.value, birthPlace: null));

  void _onPlaceChanged(
    CreateSynastryProfilePlaceChanged event,
    Emitter<CreateSynastryProfileState> emit,
  ) => emit(
    state.copyWith(
      birthCityQuery: event.place.displayName,
      birthPlace: event.place,
    ),
  );

  void _onIntentChanged(
    CreateSynastryProfileIntentChanged event,
    Emitter<CreateSynastryProfileState> emit,
  ) => emit(state.copyWith(intent: event.value));

  void _onWindowChanged(
    CreateSynastryProfileWindowChanged event,
    Emitter<CreateSynastryProfileState> emit,
  ) => emit(state.copyWith(window: event.value));
}
