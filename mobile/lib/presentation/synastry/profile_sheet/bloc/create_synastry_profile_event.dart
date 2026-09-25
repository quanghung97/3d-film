part of 'create_synastry_profile_bloc.dart';

@freezed
sealed class CreateSynastryProfileEvent with _$CreateSynastryProfileEvent {
  const factory CreateSynastryProfileEvent.mockProfile() =
      CreateSynastryProfileMockProfile;

  const factory CreateSynastryProfileEvent.nameChanged(String value) =
      CreateSynastryProfileNameChanged;

  const factory CreateSynastryProfileEvent.genderChanged(
    SynastryProfileGender value,
  ) = CreateSynastryProfileGenderChanged;

  const factory CreateSynastryProfileEvent.orientationChanged(
    SynastryProfileOrientation value,
  ) = CreateSynastryProfileOrientationChanged;

  const factory CreateSynastryProfileEvent.birthDateChanged(DateTime value) =
      CreateSynastryProfileBirthDateChanged;

  const factory CreateSynastryProfileEvent.birthTimeChanged(TimeOfDay value) =
      CreateSynastryProfileBirthTimeChanged;

  const factory CreateSynastryProfileEvent.cityChanged(String value) =
      CreateSynastryProfileCityChanged;

  const factory CreateSynastryProfileEvent.placeSelected(
    BirthPlaceEntity place,
  ) = CreateSynastryProfilePlaceChanged;

  const factory CreateSynastryProfileEvent.intentChanged(
    SynastryRelationshipIntent value,
  ) = CreateSynastryProfileIntentChanged;

  const factory CreateSynastryProfileEvent.windowChanged(
    SynastryWindowPreset value,
  ) = CreateSynastryProfileWindowChanged;
}
