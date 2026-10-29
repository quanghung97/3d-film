import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:astara/core/i18n/app_language_manager.dart';
import 'package:astara/core/bloc/app_language/app_language_bloc.dart';
import 'package:astara/core/storage/secure_store.dart';

void main() {
  final binding = TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() {
    binding.platformDispatcher.localesTestValue = const [Locale('vi', 'VN')];
  });
  tearDown(binding.platformDispatcher.clearLocalesTestValue);

  for (final scenario in const [
    (locales: [Locale('en', 'US')], expected: 'en'),
    (locales: [Locale('vi', 'VN')], expected: 'vi'),
    (locales: [Locale('ja'), Locale('en', 'GB')], expected: 'ja'),
    (locales: [Locale('ja')], expected: 'ja'),
    (locales: [Locale('xx')], expected: 'en'),
    (locales: [Locale('de'), Locale('vi')], expected: 'en'),
    (locales: [Locale('ko', 'KR')], expected: 'ko'),
    (locales: [Locale('zh', 'CN')], expected: 'zh'),
    (locales: [Locale('fr', 'FR')], expected: 'fr'),
    (locales: [Locale('es', 'ES')], expected: 'es'),
  ]) {
    test(
      'resolves device locales ${scenario.locales} without saving a preference',
      () async {
        binding.platformDispatcher.localesTestValue = scenario.locales;
        final store = _InMemorySecureStore();
        final bloc = AppLanguageBloc(store);
        addTearDown(bloc.close);
        final ready = bloc.stream.first;
        bloc.add(const AppLanguageEvent.initialRequested());
        expect(await ready, AppLanguageState.ready(scenario.expected));
        expect(store.values, isEmpty);
        expect(AppLanguageManager().languageCode, scenario.expected);
      },
    );
  }

  test(
    'delayed restoration cannot overwrite a persisted manual choice',
    () async {
      final store = _ControlledStore();
      store.restoration = Completer<String?>();
      final bloc = AppLanguageBloc(store);
      bloc.add(const AppLanguageEvent.initialRequested());
      await Future<void>.delayed(Duration.zero);
      bloc.add(const AppLanguageEvent.languageChanged('fr'));
      await Future<void>.delayed(Duration.zero);
      store.restoration!.complete('vi');
      await Future<void>.delayed(Duration.zero);
      expect(bloc.state.languageCode, 'fr');
      await bloc.close();
    },
  );

  test(
    'manual writes finish in order and retain the latest persisted choice',
    () async {
      final store = _ControlledStore();
      store.firstWrite = Completer<void>();
      final bloc = AppLanguageBloc(store);
      bloc.add(const AppLanguageEvent.languageChanged('es'));
      await Future<void>.delayed(Duration.zero);
      final latest = bloc.stream.firstWhere(
        (state) => state.languageCode == 'fr',
      );
      bloc.add(const AppLanguageEvent.languageChanged('fr'));
      await Future<void>.delayed(Duration.zero);
      store.firstWrite!.complete();
      await store.lastWriteDone.future;
      await latest;
      await Future<void>.delayed(Duration.zero);
      expect(store.value, 'fr');
      expect(bloc.state.languageCode, 'fr');
      await bloc.close();
    },
  );

  test(
    'same explicit choice emits a retry signal without changing locale',
    () async {
      final store = _InMemorySecureStore({AppLanguageBloc.cacheKey: 'fr'});
      final bloc = AppLanguageBloc(store);
      bloc.add(const AppLanguageEvent.initialRequested());
      await bloc.stream.first;
      final repeated = bloc.stream.first;
      bloc.add(const AppLanguageEvent.languageChanged('fr'));
      final ready = await repeated;
      expect(ready.languageCode, 'fr');
      expect((ready as AppLanguageReady).selectionRevision, 1);
      await bloc.close();
    },
  );
  test(
    'failed persistence retains the current locale and does not block the next choice',
    () async {
      final store = _FailOnceStore();
      final bloc = AppLanguageBloc(store);
      bloc.add(const AppLanguageEvent.initialRequested());
      await bloc.stream.first;
      bloc.add(const AppLanguageEvent.languageChanged('fr'));
      await Future<void>.delayed(Duration.zero);
      expect(bloc.state.languageCode, 'en');
      final saved = bloc.stream.first;
      bloc.add(const AppLanguageEvent.languageChanged('ja'));
      await saved;
      expect(bloc.state.languageCode, 'ja');
      expect(store.value, 'ja');
      await bloc.close();
    },
  );
  test('saved English overrides Vietnamese device locale', () async {
    final bloc = AppLanguageBloc(
      _InMemorySecureStore({AppLanguageBloc.cacheKey: 'en'}),
    );
    addTearDown(bloc.close);
    final ready = bloc.stream.first;
    bloc.add(const AppLanguageEvent.initialRequested());
    expect(await ready, const AppLanguageState.ready('en'));
  });

  test('saved Vietnamese overrides English device locale', () async {
    binding.platformDispatcher.localesTestValue = const [Locale('en', 'US')];
    final bloc = AppLanguageBloc(
      _InMemorySecureStore({AppLanguageBloc.cacheKey: 'vi'}),
    );
    addTearDown(bloc.close);
    final ready = bloc.stream.first;
    bloc.add(const AppLanguageEvent.initialRequested());
    expect(await ready, const AppLanguageState.ready('vi'));
  });

  test('storage read failure uses the device locale', () async {
    binding.platformDispatcher.localesTestValue = const [Locale('en', 'GB')];
    final bloc = AppLanguageBloc(_FailingReadStore());
    addTearDown(bloc.close);
    final ready = bloc.stream.first;
    bloc.add(const AppLanguageEvent.initialRequested());
    expect(await ready, const AppLanguageState.ready('en'));
  });

  test('restores a supported cached language during initialization', () async {
    final bloc = AppLanguageBloc(
      _InMemorySecureStore({'app.language_code': 'vi'}),
    );
    addTearDown(bloc.close);

    expectLater(bloc.stream, emits(const AppLanguageState.ready('vi')));

    bloc.add(const AppLanguageEvent.initialRequested());
  });

  test(
    'falls back to Vietnamese when the cached language is unsupported',
    () async {
      final bloc = AppLanguageBloc(
        _InMemorySecureStore({'app.language_code': 'xx'}),
      );
      addTearDown(bloc.close);

      expectLater(bloc.stream, emits(const AppLanguageState.ready('vi')));

      bloc.add(const AppLanguageEvent.initialRequested());
    },
  );

  test('persists a valid language change before emitting it', () async {
    final store = _InMemorySecureStore();
    final bloc = AppLanguageBloc(store);
    addTearDown(bloc.close);
    final ready = expectLater(
      bloc.stream,
      emits(const AppLanguageState.ready('vi')),
    );

    bloc.add(const AppLanguageEvent.languageChanged('vi'));
    await ready;

    expect(await store.read('app.language_code'), 'vi');
  });

  test('keeps the current language when persistence fails', () async {
    final bloc = AppLanguageBloc(_FailingWriteStore());
    addTearDown(bloc.close);

    bloc.add(const AppLanguageEvent.initialRequested());
    await Future<void>.delayed(Duration.zero);
    expect(bloc.state, const AppLanguageState.ready('vi'));

    bloc.add(const AppLanguageEvent.languageChanged('vi'));
    await Future<void>.delayed(Duration.zero);

    expect(bloc.state, const AppLanguageState.ready('vi'));
  });
}

final class _InMemorySecureStore implements SecureStore {
  _InMemorySecureStore([Map<String, String> values = const {}])
    : values = Map<String, String>.of(values);

  final Map<String, String> values;

  @override
  Future<void> delete(String key) async => values.remove(key);

  @override
  Future<String?> read(String key) async => values[key];

  @override
  Future<void> write(String key, String value) async => values[key] = value;
}

final class _FailingReadStore implements SecureStore {
  @override
  Future<String?> read(String key) => Future.error(Exception());

  @override
  Future<void> delete(String key) async {}

  @override
  Future<void> write(String key, String value) async {}
}

final class _FailingWriteStore implements SecureStore {
  @override
  Future<void> delete(String key) async {}

  @override
  Future<String?> read(String key) async => null;

  @override
  Future<void> write(String key, String value) => Future.error(Exception());
}

final class _ControlledStore implements SecureStore {
  Completer<String?>? restoration;
  Completer<void>? firstWrite;
  int writes = 0;
  final lastWriteDone = Completer<void>();
  String? value;
  @override
  Future<String?> read(String key) async => restoration?.future ?? value;
  @override
  Future<void> write(String key, String value) async {
    if (writes++ == 0 && firstWrite != null) await firstWrite!.future;
    this.value = value;
    if (value == 'fr' && !lastWriteDone.isCompleted) lastWriteDone.complete();
  }

  @override
  Future<void> delete(String key) async => value = null;
}

final class _FailOnceStore implements SecureStore {
  String value = 'en';
  int writes = 0;
  @override
  Future<String?> read(String key) async => value;
  @override
  Future<void> write(String key, String value) async {
    if (writes++ == 0) throw StateError('storage unavailable');
    this.value = value;
  }

  @override
  Future<void> delete(String key) async {}
}
