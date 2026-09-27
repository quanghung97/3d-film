part of 'login_bloc.dart';

/// Events that drive login.
@freezed
sealed class LoginEvent with _$LoginEvent {
  /// Runs social sign-in for [provider].
  const factory LoginEvent.socialRequested({
    required SocialAuthProvider provider,
    required String language,
    String? timezone,
  }) = LoginSocialRequested;
}
