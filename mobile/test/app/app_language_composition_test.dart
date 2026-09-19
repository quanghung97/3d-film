import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:lifelight/app/app.dart';
import 'package:lifelight/core/bloc/app_language/app_language_bloc.dart';
import 'package:lifelight/core/bloc/auth/auth_bloc.dart';
import 'package:lifelight/core/i18n/app_language_manager.dart';
import 'package:lifelight/core/network/api_exception.dart';
import 'package:lifelight/core/storage/secure_store.dart';
import 'package:lifelight/data/auth/datasources/local_auth_session_store.dart';
import 'package:lifelight/domain/auth/entities/auth_session_entity.dart';
import 'package:lifelight/domain/auth/entities/user_entity.dart';
import 'package:lifelight/domain/auth/entities/linked_provider_entity.dart';
import 'package:lifelight/domain/auth/i_auth_repository.dart';
import 'package:lifelight/domain/payment/entities/payment_state_snapshot_entity.dart';
import 'package:lifelight/domain/payment/i_payment_repository.dart';
import 'package:lifelight/domain/user/i_user_repository.dart';
import 'package:lifelight/presentation/app_language/keys/app_language_key.dart';

void main() {
  testWidgets('waits for restoration then syncs the selected language', (
    tester,
  ) async {
    final manager = AppLanguageManager();
    final languageBloc = AppLanguageBloc(_InMemorySecureStore());
    final authBloc = AuthBloc(
      _UnusedAuthRepository(),
      LocalAuthSessionStore(_InMemorySecureStore()),
      _UnusedUserRepository(),
      _UnusedPaymentRepository(),
    );
    addTearDown(languageBloc.close);
    addTearDown(authBloc.close);

    await tester.pumpWidget(
      LifelightApp(
        authBloc: authBloc,
        appLanguageBloc: languageBloc,
        appLanguageManager: manager,
        routerConfig: GoRouter(
          routes: [
            GoRoute(
              path: '/',
              builder: (context, state) => const SizedBox.shrink(),
            ),
          ],
        ),
      ),
    );

    expect(find.byKey(AppLanguageKey.materialApp), findsNothing);

    languageBloc.add(const AppLanguageEvent.languageChanged('vi'));
    await tester.pumpAndSettle();

    final app = tester.widget<MaterialApp>(
      find.byKey(AppLanguageKey.materialApp),
    );
    expect(app.locale, const Locale('vi'));
    expect(manager.languageCode, 'vi');
  });
}

final class _InMemorySecureStore implements SecureStore {
  @override
  Future<void> delete(String key) async {}

  @override
  Future<String?> read(String key) async => null;

  @override
  Future<void> write(String key, String value) async {}
}

final class _UnusedAuthRepository implements IAuthRepository {
  @override
  Future<LinkedProviderEntity> linkProvider({
    required String provider,
    required String idToken,
    String? authorizationCode,
  }) => throw UnimplementedError();

  @override
  Future<void> unlinkProvider(String provider) => throw UnimplementedError();

  @override
  Future<void> logout() => throw UnimplementedError();

  @override
  Future<AuthSessionEntity> loginWithSocial({
    required String provider,
    required String idToken,
    required String language,
    String? timezone,
    String? authorizationCode,
  }) => throw UnimplementedError();
}

final class _UnusedUserRepository implements IUserRepository {
  @override
  Future<UserEntity> fetchMe() async => throw ApiException.customError();

  @override
  Future<void> deleteAccount() async => throw ApiException.customError();
}

final class _UnusedPaymentRepository implements IPaymentRepository {
  @override
  Future<PaymentStateSnapshotEntity> getEntitlement() =>
      throw UnimplementedError();

  @override
  Future<PaymentStateSnapshotEntity> restore({
    required StorePaymentProvider provider,
    required StoreProductId productRef,
    required String receiptData,
  }) => throw UnimplementedError();

  @override
  Future<PaymentStateSnapshotEntity> verify({
    required StorePaymentProvider provider,
    required StoreProductId productRef,
    required String receiptData,
  }) => throw UnimplementedError();
}
