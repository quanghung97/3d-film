import 'dart:async' show Completer;

import 'package:astara/app/app.dart';
import 'package:astara/app/router/routes.dart';
import 'package:astara/core/bloc/app_language/app_language_bloc.dart';
import 'package:astara/core/i18n/app_language_manager.dart';
import 'package:astara/core/storage/secure_store.dart';
import 'package:astara/data/film/film_voice_pack_store.dart';
import 'package:astara/presentation/nav_home/keys/home_key.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../support/test_auth_bloc.dart';

void main() => registerFilmVoiceStartupTest();

void registerFilmVoiceStartupTest() {
  testWidgets('app starts the restored Film voice before opening Film', (
    tester,
  ) async {
    final store = _LanguageStore();
    final languages = AppLanguageBloc(store);
    final auth = TestAuthBloc();
    final calls = <String>[];
    final vi = _PendingVoicePack('vi', calls);
    final es = _PendingVoicePack('es', calls);
    final router = GoRouter(
      initialLocation: Routes.home,
      routes: [
        GoRoute(
          path: Routes.home,
          builder: (_, _) => const Scaffold(key: HomeKey.screen),
        ),
      ],
    );
    addTearDown(router.dispose);
    addTearDown(languages.close);
    addTearDown(auth.close);
    await tester.pumpWidget(
      AstaraApp(
        appLanguageBloc: languages,
        appLanguageManager: AppLanguageManager(),
        authBloc: auth,
        routerConfig: router,
        filmVoicePackFor: (locale) => switch (locale) {
          'vi' => vi,
          'es' => es,
          _ => throw StateError('Unexpected preload: $locale'),
        },
      ),
    );
    languages.add(const AppLanguageEvent.initialRequested());
    await tester.pump();
    expect(calls, isEmpty);
    store.restored.complete('vi');
    await tester.pumpAndSettle();
    expect(find.byKey(HomeKey.screen), findsOneWidget);
    expect(calls, ['vi']);
    expect(vi.download?.isCancelled, isFalse);

    languages.add(const AppLanguageEvent.languageChanged('es'));
    await tester.pumpAndSettle();
    expect(calls, ['vi', 'es']);
    expect(vi.download?.isCancelled, isTrue);
    expect(es.download?.isCancelled, isFalse);

    await tester.pumpWidget(const SizedBox.shrink());
    expect(es.download?.isCancelled, isTrue);
  });
}

final class _LanguageStore implements SecureStore {
  final restored = Completer<String?>();

  @override
  Future<String?> read(String key) => restored.future;

  @override
  Future<void> write(String key, String value) async {}

  @override
  Future<void> delete(String key) async {}
}

final class _PendingVoicePack extends FilmVoicePackStore {
  _PendingVoicePack(String locale, this.calls) : super(locale: locale);

  final List<String> calls;
  CancelToken? download;

  @override
  Future<bool> isInstalled() async => false;

  @override
  Future<void> install({
    required CancelToken cancelToken,
    required void Function(int bytes) onProgress,
  }) async {
    calls.add(locale);
    download = cancelToken;
    throw await cancelToken.whenCancel;
  }
}
