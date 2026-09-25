part of 'user_profile_bloc.dart';

@freezed
class UserProfileEvent with _$UserProfileEvent {
  const factory UserProfileEvent.started({
    UserEntity? initialUser,
    @Default(false) bool needFetch,
  }) = UserProfileStarted;

  const factory UserProfileEvent.getUser() = UserProfileGetUser;
}