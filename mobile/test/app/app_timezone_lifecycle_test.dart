import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:lifelight/app/app.dart';
import 'package:lifelight/core/bloc/app_language/app_language_bloc.dart';
import 'package:lifelight/core/bloc/auth/auth_bloc.dart';
import 'package:lifelight/core/i18n/app_language_manager.dart';
import 'package:lifelight/core/storage/secure_store.dart';
import 'package:lifelight/data/auth/datasources/local_auth_session_store.dart';
import 'package:lifelight/domain/auth/i_auth_repository.dart';
import 'package:lifelight/domain/payment/i_payment_repository.dart';
import 'package:lifelight/domain/user/i_user_repository.dart';

void main() {
  testWidgets(
    'root forwards resume without push and removes observer on dispose',
    (tester) async {
      final auth = _AuthBloc();
      final language = AppLanguageBloc(_Store());
      final router = GoRouter(
        routes: [
          GoRoute(path: '/', builder: (_, _) => const SizedBox.shrink()),
        ],
      );
      await tester.pumpWidget(
        LifelightApp(
          authBloc: auth,
          appLanguageBloc: language,
          appLanguageManager: AppLanguageManager(),
          routerConfig: router,
        ),
      );
      await tester.pump();
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pump();
      expect(auth.refreshes, 1);

      await tester.pumpWidget(const SizedBox.shrink());
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pump();
      expect(auth.refreshes, 1);
      router.dispose();
      await tester.runAsync(() async {
        await auth.close();
        await language.close();
      });
    },
  );
}

class _AuthBloc extends AuthBloc {
  _AuthBloc()
    : super(
        _AuthRepository(),
        LocalAuthSessionStore(_Store()),
        _UserRepository(),
        _PaymentRepository(),
      );
  int refreshes = 0;
  @override
  void add(AuthEvent event) {
    if (event is AuthTimezoneRefreshRequested) refreshes++;
  }
}

class _Store implements SecureStore {
  @override
  Future<String?> read(String key) async => null;
  @override
  Future<void> write(String key, String value) async {}
  @override
  Future<void> delete(String key) async {}
}

class _AuthRepository implements IAuthRepository {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _UserRepository implements IUserRepository {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _PaymentRepository implements IPaymentRepository {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
