import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:integration_test/integration_test.dart';
import 'package:lifelight/app/app.dart';
import 'package:lifelight/core/bloc/app_language/app_language_bloc.dart';
import 'package:lifelight/core/bloc/auth/auth_bloc.dart';
import 'package:lifelight/core/i18n/app_language_manager.dart';
import 'package:lifelight/core/services/device_timezone_service.dart';
import 'package:lifelight/core/storage/secure_store.dart';
import 'package:lifelight/data/auth/datasources/local_auth_session_store.dart';
import 'package:lifelight/domain/auth/entities/user_entity.dart';
import 'package:lifelight/domain/auth/i_auth_repository.dart';
import 'package:lifelight/domain/payment/entities/payment_state_snapshot_entity.dart';
import 'package:lifelight/domain/payment/i_payment_repository.dart';
import 'package:lifelight/domain/user/i_user_repository.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets(
    'startup and resumed device-zone changes sync independently of birthplace',
    (tester) async {
      const channel = MethodChannel('flutter_timezone');
      var zone = 'Asia/Ho_Chi_Minh';
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(channel, (
        call,
      ) async {
        if (call.method == 'getLocalTimezone') return {'identifier': zone};
        throw MissingPluginException();
      });
      final store = LocalAuthSessionStore(_Store());
      const user = UserEntity(
        id: 'fixture-user',
        isNewUser: false,
        hasCompletedOnboarding: false,
        language: 'en',
        timezone: 'UTC',
        birthTimezone: 'Europe/London',
      );
      await store.save(
        accessToken: 'fixture-access',
        refreshToken: 'fixture-refresh',
        user: user,
      );
      final repository = _Repository(user);
      final auth = AuthBloc(
        _AuthRepository(),
        store,
        repository,
        _PaymentRepository(),
        deviceTimezoneService: DeviceTimezoneService(),
      );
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
      for (var i = 0; i < 20; i++) {
        await tester.pump(const Duration(milliseconds: 10));
      }
      expect(repository.zones, ['Asia/Ho_Chi_Minh']);
      expect(auth.state.user?.birthTimezone, 'Europe/London');

      zone = 'Asia/Tokyo';
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      for (var i = 0; i < 20; i++) {
        await tester.pump(const Duration(milliseconds: 10));
      }
      expect(repository.zones, ['Asia/Ho_Chi_Minh', 'Asia/Tokyo']);
      expect(auth.state.user?.timezone, 'Asia/Tokyo');
      expect(auth.state.user?.birthTimezone, 'Europe/London');

      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      for (var i = 0; i < 20; i++) {
        await tester.pump(const Duration(milliseconds: 10));
      }
      expect(repository.zones, hasLength(2));
      await tester.pumpWidget(const SizedBox.shrink());
      router.dispose();
      await tester.runAsync(() async {
        await auth.close();
        await language.close();
      });
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        channel,
        null,
      );
    },
  );

  test(
    'native timezone detector returns a named identifier on the device',
    () async {
      final identifier = await DeviceTimezoneService().getCurrentTimezone();
      expect(identifier, isNotNull);
      expect(identifier, isNotEmpty);
      expect(identifier, isNot(matches(r'^[+-]')));
    },
  );
}

class _Store implements SecureStore {
  final values = <String, String>{};
  @override
  Future<String?> read(String key) async => values[key];
  @override
  Future<void> write(String key, String value) async => values[key] = value;
  @override
  Future<void> delete(String key) async => values.remove(key);
}

class _Repository implements IUserRepository {
  _Repository(this.user);
  final UserEntity user;
  final zones = <String>[];
  @override
  Future<UserEntity> fetchMe() async => user;
  @override
  Future<UserEntity> updateTimezone(
    String timezone, {
    bool Function()? isSessionCurrent,
  }) async {
    zones.add(timezone);
    return user.copyWith(timezone: timezone);
  }

  @override
  Future<void> deleteAccount() async {}
}

class _AuthRepository implements IAuthRepository {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _PaymentRepository implements IPaymentRepository {
  @override
  Future<PaymentStateSnapshotEntity> getEntitlement() async =>
      const PaymentStateSnapshotEntity(
        entitlement: PaymentEntitlementEntity(plan: PaymentPlan.free),
      );
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
