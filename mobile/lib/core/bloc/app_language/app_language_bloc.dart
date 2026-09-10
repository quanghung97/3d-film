import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';
import 'package:lifelight/core/i18n/app_language_manager.dart';
import 'package:lifelight/core/storage/secure_store.dart';
import 'package:lifelight/l10n/app_localizations.dart';

part 'app_language_event.dart';
part 'app_language_state.dart';
part 'app_language_bloc.freezed.dart';

/// Owns the persisted application language selected by the user.
@lazySingleton
class AppLanguageBloc extends Bloc<AppLanguageEvent, AppLanguageState> {
  AppLanguageBloc(this._store) : super(const AppLanguageState.initial()) {
    on<AppLanguageInitialRequested>(_onInitialRequested);
    on<AppLanguageChanged>(_onLanguageChanged);
  }

  static const cacheKey = 'app.language_code';
  static final supportedLanguageCodes = AppLocalizations.supportedLocales
      .map((locale) => locale.languageCode)
      .toSet();

  final SecureStore _store;

  Future<void> _onInitialRequested(
    AppLanguageInitialRequested event,
    Emitter<AppLanguageState> emit,
  ) async {
    try {
      final languageCode = await _store.read(cacheKey);
      emit(AppLanguageState.ready(_normalize(languageCode)));
    } on Object {
      emit(
        const AppLanguageState.ready(AppLanguageManager.defaultLanguageCode),
      );
    }
  }

  Future<void> _onLanguageChanged(
    AppLanguageChanged event,
    Emitter<AppLanguageState> emit,
  ) async {
    if (!supportedLanguageCodes.contains(event.languageCode)) return;

    try {
      await _store.write(cacheKey, event.languageCode);
      emit(AppLanguageState.ready(event.languageCode));
    } on Object {
      // Keep the current state when the selection cannot be persisted.
    }
  }

  String _normalize(String? languageCode) =>
      supportedLanguageCodes.contains(languageCode)
      ? languageCode!
      : AppLanguageManager.defaultLanguageCode;
}
