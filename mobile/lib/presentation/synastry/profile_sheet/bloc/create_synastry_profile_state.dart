part of 'create_synastry_profile_bloc.dart';

@freezed
abstract class CreateSynastryProfileState with _$CreateSynastryProfileState {
  const factory CreateSynastryProfileState({
    @Default('') String name,
    @Default('') String birthCityQuery,
    SynastryProfileGender? gender,
    SynastryProfileOrientation? orientation,
    BirthPlaceEntity? birthPlace,
    DateTime? birthDate,
    TimeOfDay? birthTime,
    @Default(SynastryWindowPreset.threeYears) SynastryWindowPreset window,
  }) = _CreateSynastryProfileState;
}

extension CreateSynastryProfileStateX on CreateSynastryProfileState {
  bool get canSave =>
      name.trim().isNotEmpty &&
      gender != null &&
      birthDate != null &&
      birthTime != null &&
      birthPlace?.timezone?.isNotEmpty == true;

  CreateSynastryProfile? toInput() {
    final place = birthPlace;
    final date = birthDate;
    final time = birthTime;
    final selectedGender = gender;
    if (!canSave || place == null || date == null || time == null) return null;

    return CreateSynastryProfile(
      name: name.trim(),
      birthDate: date.toYYYYMMDD(),
      birthTime: time.toHHMMSS(),
      birthCity: place.city?.trim().isNotEmpty == true
          ? place.city!.trim()
          : place.displayName,
      timezone: place.timezone!,
      latitude: place.latitude,
      longitude: place.longitude,
      gender: selectedGender!,
      sexualOrientation: selectedGender == SynastryProfileGender.other
          ? orientation
          : null,
    );
  }
}
