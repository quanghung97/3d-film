part of 'app_language_bloc.dart';

@freezed
sealed class AppLanguageState with _$AppLanguageState {
  /// Language restoration has not completed yet.
  const factory AppLanguageState.initial() = AppLanguageInitial;

  /// A supported language is ready for the app and backend requests.
  const factory AppLanguageState.ready(
    String languageCode, {
    @Default(0) int selectionRevision,
    @Default(false) bool restartFromSettings,
  }) = AppLanguageReady;
}

extension AppLanguageStateX on AppLanguageState {
  String get languageCode {
    return when(
      initial: () => AppLanguageManager.defaultLanguageCode,
      ready: (languageCode, _, _) => languageCode,
    );
  }
}
