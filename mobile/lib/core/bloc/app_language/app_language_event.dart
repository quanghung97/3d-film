part of 'app_language_bloc.dart';

@freezed
sealed class AppLanguageEvent with _$AppLanguageEvent {
  /// Requests the language persisted by the previous app session.
  const factory AppLanguageEvent.initialRequested() =
      AppLanguageInitialRequested;

  /// Requests a supported language selected by the user.
  const factory AppLanguageEvent.languageChanged(
    String languageCode, {
    @Default(false) bool restartFromSettings,
  }) = AppLanguageChanged;
}
