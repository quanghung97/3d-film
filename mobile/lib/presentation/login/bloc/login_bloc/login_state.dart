part of 'login_bloc.dart';

/// Login state: the async phase via the shared [AppBlocStatus], the last
/// [ApiException] on failure, and on success the verified [AuthSessionEntity]
/// the login screen forwards to the app-scoped `AuthBloc`.
@freezed
abstract class LoginState with _$LoginState {
  const factory LoginState({
    @Default(AppBlocStatus.initial) AppBlocStatus status,
    ApiException? error,
    AuthSessionEntity? session,
  }) = _LoginState;
}
