import 'package:astara/domain/user/entities/app_language_choice.dart';
import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:astara/core/bloc/auth/auth_bloc.dart';
import 'package:astara/core/services/device_timezone_service.dart';
import 'package:astara/core/storage/secure_store.dart';
import 'package:astara/data/auth/datasources/local_auth_session_store.dart';
import 'package:astara/domain/auth/entities/user_entity.dart';
import 'package:astara/domain/auth/i_auth_repository.dart';
import 'package:astara/domain/core/failures/app_failure.dart';
import 'package:astara/domain/core/failures/app_failure_reason.dart';
import 'package:astara/domain/payment/entities/payment_state_snapshot_entity.dart';
import 'package:astara/domain/payment/i_payment_repository.dart';
import 'package:astara/domain/user/i_user_repository.dart';

const _user = UserEntity(
  id: 'user-1',
  isNewUser: false,
  hasCompletedOnboarding: true,
  language: 'en',
  timezone: 'UTC',
  birthTimezone: 'America/New_York',
);

void main() {
  test(
    'startup syncs an onboarding session without changing birth timezone',
    () async {
      final user = _user.copyWith(hasCompletedOnboarding: false);
      final harness = await _Harness.create(user: user);
      harness.bloc.add(const AuthEvent.startupRequested());
      await _flush();

      expect(harness.repository.zones, ['Asia/Ho_Chi_Minh']);
      expect(harness.bloc.state, isA<AuthOnboardingRequired>());
      expect(harness.bloc.state.user?.timezone, 'Asia/Ho_Chi_Minh');
      expect(harness.bloc.state.user?.birthTimezone, 'America/New_York');
      await harness.bloc.close();
    },
  );

  test(
    'startup skips PATCH when the server already has the device zone',
    () async {
      final harness = await _Harness.create(
        user: _user.copyWith(timezone: 'Asia/Ho_Chi_Minh'),
      );
      harness.bloc.add(const AuthEvent.startupRequested());
      await _flush();
      expect(harness.detector.reads, 1);
      expect(harness.repository.zones, isEmpty);
      await harness.bloc.close();
    },
  );

  test('startup samples timezone while signed out without PATCH', () async {
    final harness = await _Harness.create(signedIn: false);
    harness.bloc.add(const AuthEvent.startupRequested());
    await _flush();
    expect(harness.detector.reads, 1);
    expect(harness.repository.zones, isEmpty);
    expect(harness.bloc.state, isA<AuthUnauthenticated>());
    await harness.bloc.close();
  });

  test(
    'resume reads afresh, skips unchanged zone and updates changed zone',
    () async {
      final harness = await _Harness.create();
      harness.bloc.add(const AuthEvent.loginSucceeded(_user));
      await _flush();
      harness.bloc.add(const AuthEvent.timezoneRefreshRequested());
      await _flush();
      expect(harness.repository.zones, ['Asia/Ho_Chi_Minh']);

      harness.detector.zone = 'Asia/Tokyo';
      harness.bloc.add(const AuthEvent.timezoneRefreshRequested());
      await _flush();
      expect(harness.repository.zones, ['Asia/Ho_Chi_Minh', 'Asia/Tokyo']);
      expect(harness.bloc.state.user?.timezone, 'Asia/Tokyo');
      expect(harness.detector.reads, 3);
      await harness.bloc.close();
    },
  );

  test('failed PATCH retries on the next trigger, not in a loop', () async {
    final harness = await _Harness.create();
    harness.repository.failure = const AppFailure(AppFailureReason.network);
    harness.bloc.add(const AuthEvent.loginSucceeded(_user));
    await _flush();
    expect(harness.repository.zones, hasLength(1));
    expect(harness.bloc.state.user?.timezone, 'UTC');
    harness.repository.failure = null;
    harness.bloc.add(const AuthEvent.timezoneRefreshRequested());
    await _flush();
    expect(harness.repository.zones, hasLength(2));
    expect(harness.bloc.state.user?.timezone, 'Asia/Ho_Chi_Minh');
    await harness.bloc.close();
  });

  test('native read failure does not overwrite the server with UTC', () async {
    final harness = await _Harness.create();
    harness.detector.zone = null;
    harness.bloc.add(const AuthEvent.loginSucceeded(_user));
    await _flush();
    expect(harness.repository.zones, isEmpty);
    expect(harness.bloc.state.user, _user);
    harness.detector.zone = 'Asia/Ho_Chi_Minh';
    harness.bloc.add(const AuthEvent.timezoneRefreshRequested());
    await _flush();
    expect(harness.repository.zones, ['Asia/Ho_Chi_Minh']);
    await harness.bloc.close();
  });

  test('cached zone is not acknowledged after startup GET failure', () async {
    final harness = await _Harness.create(
      user: _user.copyWith(timezone: 'Asia/Ho_Chi_Minh'),
    );
    harness.repository.fetchFailure = const AppFailure(
      AppFailureReason.network,
    );
    harness.bloc.add(const AuthEvent.startupRequested());
    await _flush();
    expect(harness.repository.zones, ['Asia/Ho_Chi_Minh']);
    await harness.bloc.close();
  });

  test(
    'coalesces resumes and sends the latest zone after an in-flight PATCH',
    () async {
      final harness = await _Harness.create();
      final pending = Completer<UserEntity>();
      harness.repository.pending = pending;
      harness.bloc.add(const AuthEvent.loginSucceeded(_user));
      await _flush();
      harness.detector.zone = 'Asia/Tokyo';
      harness.bloc.add(const AuthEvent.timezoneRefreshRequested());
      harness.bloc.add(const AuthEvent.timezoneRefreshRequested());
      await _flush();
      expect(harness.repository.zones, ['Asia/Ho_Chi_Minh']);
      harness.repository.pending = null;
      pending.complete(_user.copyWith(timezone: 'Asia/Ho_Chi_Minh'));
      await _flush();
      expect(harness.repository.zones, ['Asia/Ho_Chi_Minh', 'Asia/Tokyo']);
      expect(harness.bloc.state.user?.timezone, 'Asia/Tokyo');
      await harness.bloc.close();
    },
  );

  test(
    'late PATCH merges only timezone into the latest profile and payment flags',
    () async {
      final harness = await _Harness.create();
      final pending = Completer<UserEntity>();
      harness.repository.pending = pending;
      harness.bloc.add(const AuthEvent.loginSucceeded(_user));
      await _flush();
      harness.bloc.add(
        AuthEvent.userUpdated(user: _user.copyWith(name: 'Latest name')),
      );
      harness.payment.hold = true;
      harness.bloc.add(const AuthEvent.entitlementRefreshRequested());
      await _flush();
      expect(harness.bloc.state.isRefreshingEntitlement, isTrue);
      pending.complete(
        _user.copyWith(timezone: 'Asia/Ho_Chi_Minh', name: 'Stale name'),
      );
      await _flush();
      expect(harness.bloc.state.user?.name, 'Latest name');
      expect(harness.bloc.state.user?.timezone, 'Asia/Ho_Chi_Minh');
      expect(harness.bloc.state.isRefreshingEntitlement, isTrue);
      harness.payment.pending.complete(
        const PaymentStateSnapshotEntity(
          entitlement: PaymentEntitlementEntity(plan: PaymentPlan.free),
        ),
      );
      await _flush();
      await harness.bloc.close();
    },
  );

  test(
    'foreign profile update cannot replace the active owner or cache',
    () async {
      final harness = await _Harness.create();
      harness.detector.zone = null;
      harness.bloc.add(const AuthEvent.loginSucceeded(_user));
      await _flush();
      harness.bloc.add(
        AuthEvent.userUpdated(
          user: _user.copyWith(id: 'user-2', name: 'Foreign'),
        ),
      );
      await _flush();

      expect(harness.bloc.state.user?.id, _user.id);
      expect((await harness.store.read())?.cachedUser.id, _user.id);
      await harness.bloc.close();
    },
  );

  test('late profile update cannot restore the previous bloc owner', () async {
    final secureStore = _Store();
    final harness = await _Harness.create(secureStore: secureStore);
    harness.detector.zone = null;
    harness.bloc.add(const AuthEvent.loginSucceeded(_user));
    await _flush();
    final writeStarted = Completer<void>();
    final releaseWrite = Completer<void>();
    secureStore.beforeWrite = (key, value) async {
      if (key != 'app.user') return;
      secureStore.beforeWrite = null;
      writeStarted.complete();
      await releaseWrite.future;
    };
    harness.bloc.add(
      AuthEvent.userUpdated(user: _user.copyWith(name: 'Old profile')),
    );
    await writeStarted.future;
    harness.bloc.add(
      AuthEvent.loginSucceeded(
        _user.copyWith(id: 'user-2', name: 'New profile'),
      ),
    );
    await _flush();
    expect(harness.bloc.state.user?.id, 'user-2');
    releaseWrite.complete();
    await _flush();

    expect(harness.bloc.state.user?.id, 'user-2');
    expect(harness.bloc.state.user?.name, 'New profile');
    await harness.bloc.close();
  });

  test(
    'credential replacement invalidates PATCH before bloc adoption',
    () async {
      final harness = await _Harness.create();
      final detection = Completer<String?>();
      harness.detector.pending = detection;
      harness.bloc.add(const AuthEvent.loginSucceeded(_user));
      await _flush();
      await harness.store.save(
        accessToken: 'replacement-access',
        refreshToken: 'replacement-refresh',
        user: _user.copyWith(id: 'user-2', timezone: 'Asia/Tokyo'),
      );
      detection.complete('Asia/Ho_Chi_Minh');
      await _flush();
      expect(harness.repository.zones, isEmpty);
      expect(harness.bloc.state.user?.timezone, 'UTC');
      await harness.bloc.close();
    },
  );

  test('logout during detection prevents an authenticated PATCH', () async {
    final harness = await _Harness.create();
    final detection = Completer<String?>();
    harness.detector.pending = detection;
    harness.bloc.add(const AuthEvent.loginSucceeded(_user));
    await _flush();
    harness.bloc.add(const AuthEvent.loggedOut());
    await _flush();
    detection.complete('Asia/Ho_Chi_Minh');
    await _flush();
    expect(harness.repository.zones, isEmpty);
    expect(harness.bloc.state, isA<AuthUnauthenticated>());
    await harness.bloc.close();
  });

  test(
    'late PATCH cannot restore a logged-out session or cached user',
    () async {
      final harness = await _Harness.create();
      final pending = Completer<UserEntity>();
      harness.repository.pending = pending;
      harness.bloc.add(const AuthEvent.loginSucceeded(_user));
      await _flush();
      harness.bloc.add(const AuthEvent.loggedOut());
      await _flush();
      expect(harness.bloc.state, isA<AuthUnauthenticated>());
      pending.complete(_user.copyWith(timezone: 'Asia/Ho_Chi_Minh'));
      await _flush();
      expect(harness.bloc.state, isA<AuthUnauthenticated>());
      expect(await harness.store.read(), isNull);
      await harness.bloc.close();
    },
  );

  for (final replacementId in ['user-1', 'user-2']) {
    test(
      'late PATCH is ignored after session replacement by $replacementId',
      () async {
        final harness = await _Harness.create();
        final pending = Completer<UserEntity>();
        harness.repository.pending = pending;
        harness.bloc.add(const AuthEvent.loginSucceeded(_user));
        await _flush();
        harness.detector.zone = 'Asia/Tokyo';
        harness.bloc.add(
          AuthEvent.loginSucceeded(
            _user.copyWith(id: replacementId, timezone: 'Asia/Tokyo'),
          ),
        );
        await _flush();
        harness.repository.pending = null;
        pending.complete(_user.copyWith(timezone: 'Asia/Ho_Chi_Minh'));
        await _flush();
        expect(harness.bloc.state.user?.id, replacementId);
        expect(harness.bloc.state.user?.timezone, 'Asia/Tokyo');
        expect(harness.repository.zones, ['Asia/Ho_Chi_Minh']);
        await harness.bloc.close();
      },
    );
  }
}

Future<void> _flush() async {
  for (var i = 0; i < 12; i++) {
    await Future<void>.delayed(Duration.zero);
  }
}

class _Detector extends DeviceTimezoneService {
  String? zone = 'Asia/Ho_Chi_Minh';
  int reads = 0;
  Completer<String?>? pending;
  @override
  Future<String?> getCurrentTimezone() async {
    reads++;
    final request = pending;
    if (request != null) return request.future;
    return zone;
  }
}

class _Repository implements IUserRepository {
  @override
  Future<UserEntity> updateLanguage(
    AppLanguageChoice language, {
    bool Function()? isSessionCurrent,
  }) async => (await fetchMe()).copyWith(language: language.code);

  _Repository(this.user);
  final UserEntity user;
  final zones = <String>[];
  AppFailure? failure;
  AppFailure? fetchFailure;
  Completer<UserEntity>? pending;
  @override
  Future<UserEntity> fetchMe() async {
    if (fetchFailure case final error?) throw error;
    return user;
  }

  @override
  Future<UserEntity> updateTimezone(
    String timezone, {
    bool Function()? isSessionCurrent,
  }) async {
    zones.add(timezone);
    if (failure case final error?) throw error;
    return pending?.future ?? user.copyWith(timezone: timezone);
  }

  @override
  Future<void> deleteAccount() async {}
}

class _AuthRepository implements IAuthRepository {
  @override
  Future<void> logout() async {}
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _PaymentRepository implements IPaymentRepository {
  final pending = Completer<PaymentStateSnapshotEntity>();
  bool hold = false;
  @override
  Future<PaymentStateSnapshotEntity> getEntitlement() async => hold
      ? pending.future
      : const PaymentStateSnapshotEntity(
          entitlement: PaymentEntitlementEntity(plan: PaymentPlan.free),
        );
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Store implements SecureStore {
  final values = <String, String>{};
  Future<void> Function(String, String)? beforeWrite;
  @override
  Future<String?> read(String key) async => values[key];
  @override
  Future<void> write(String key, String value) async {
    await beforeWrite?.call(key, value);
    values[key] = value;
  }

  @override
  Future<void> delete(String key) async => values.remove(key);
}

class _Harness {
  _Harness(this.bloc, this.detector, this.repository, this.store, this.payment);
  final AuthBloc bloc;
  final _Detector detector;
  final _Repository repository;
  final LocalAuthSessionStore store;
  final _PaymentRepository payment;

  static Future<_Harness> create({
    UserEntity user = _user,
    bool signedIn = true,
    _Store? secureStore,
  }) async {
    final store = LocalAuthSessionStore(secureStore ?? _Store());
    if (signedIn) {
      await store.save(
        accessToken: 'test-access',
        refreshToken: 'test-refresh',
        user: user,
      );
    }
    final detector = _Detector();
    final repository = _Repository(user);
    final payment = _PaymentRepository();
    final bloc = AuthBloc(
      _AuthRepository(),
      store,
      repository,
      payment,
      deviceTimezoneService: detector,
    );
    return _Harness(bloc, detector, repository, store, payment);
  }
}
