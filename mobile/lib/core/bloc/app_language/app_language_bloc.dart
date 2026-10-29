import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';
import 'package:astara/core/i18n/app_language_manager.dart';
import 'package:astara/core/storage/secure_store.dart';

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
  static final supportedLanguageCodes = AppLanguageManager.supportedLanguages
      .toSet();

  final SecureStore _store;
  int _savedChoiceRevision = 0;
  Future<void> _pendingWrites = Future<void>.value();

  Future<void> _onInitialRequested(
    AppLanguageInitialRequested event,
    Emitter<AppLanguageState> emit,
  ) async {
    final revision = _savedChoiceRevision;
    try {
      final languageCode = await _store.read(cacheKey);
      if (revision != _savedChoiceRevision || emit.isDone) return;
      emit(AppLanguageState.ready(_normalize(languageCode)));
    } on Object {
      if (revision != _savedChoiceRevision || emit.isDone) return;
      emit(AppLanguageState.ready(AppLanguageManager.defaultLanguageCode));
    }
  }

  Future<void> _onLanguageChanged(
    AppLanguageChanged event,
    Emitter<AppLanguageState> emit,
  ) async {
    if (!supportedLanguageCodes.contains(event.languageCode)) return;

    final pending = _pendingWrites.then((_) async {
      try {
        await _store.write(cacheKey, event.languageCode);
        ++_savedChoiceRevision;
        if (!emit.isDone) {
          final previous = state;
          final selectionRevision =
              previous is AppLanguageReady &&
                  previous.languageCode == event.languageCode
              ? previous.selectionRevision + 1
              : 0;
          emit(
            AppLanguageState.ready(
              event.languageCode,
              selectionRevision: selectionRevision,
              restartFromSettings: event.restartFromSettings,
            ),
          );
        }
      } on Object {
        // A failed write cannot report a saved choice or block later choices.
      }
    });
    _pendingWrites = pending;
    await pending;
  }

  String _normalize(String? languageCode) =>
      supportedLanguageCodes.contains(languageCode)
      ? languageCode!
      : AppLanguageManager.defaultLanguageCode;
}
