part of 'user_profile_bloc.dart';

@freezed
abstract class UserProfileState with _$UserProfileState {
  const factory UserProfileState({
    @Default(AppBlocStatus.initial) AppBlocStatus status,
    UserEntity? user,
    ApiException? error,
  }) = _UserProfileState;
}
