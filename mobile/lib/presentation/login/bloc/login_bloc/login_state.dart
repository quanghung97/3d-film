part of 'login_bloc.dart';

/// Login state: the async phase via the shared [AppBlocStatus], the last
/// [AppFailure] on failure, and on success the verified [UserEntity]
/// the login screen forwards to the app-scoped `AuthBloc`.
@freezed
abstract class LoginState with _$LoginState {
  const factory LoginState({
    @Default(AppBlocStatus.initial) AppBlocStatus status,
    AppFailure? error,
    UserEntity? user,
    @Default(false) bool requiresReactivation,
  }) = _LoginState;
}
