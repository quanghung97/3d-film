import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/core/bloc/app_language/app_language_bloc.dart';
import 'package:lifelight/core/storage/secure_store.dart';

void main() {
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
        _InMemorySecureStore({'app.language_code': 'ja'}),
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

final class _FailingWriteStore implements SecureStore {
  @override
  Future<void> delete(String key) async {}

  @override
  Future<String?> read(String key) async => null;

  @override
  Future<void> write(String key, String value) => Future.error(Exception());
}
