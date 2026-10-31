import 'dart:async';

import 'package:astara/core/bloc/auth/auth_bloc.dart';
import 'package:astara/core/notifications/push_notification_service.dart';
import 'package:astara/core/storage/secure_store.dart';
import 'package:astara/data/auth/datasources/local_auth_session_store.dart';
import 'package:astara/domain/auth/entities/user_entity.dart';
import 'package:astara/domain/auth/i_auth_repository.dart';
import 'package:astara/domain/conversation/i_conversation_cache.dart';
import 'package:astara/domain/core/failures/app_failure.dart';
import 'package:astara/domain/core/failures/app_failure_reason.dart';
import 'package:astara/domain/payment/entities/payment_state_snapshot_entity.dart';
import 'package:astara/domain/payment/i_payment_repository.dart';
import 'package:astara/domain/user/i_user_repository.dart';
import 'package:flutter_test/flutter_test.dart';

const _user = UserEntity(
  id: 'owner',
  isNewUser: false,
  hasCompletedOnboarding: true,
  language: 'en',
);
const _snapshot = PaymentStateSnapshotEntity(
  entitlement: PaymentEntitlementEntity(plan: PaymentPlan.pro),
);

AuthEvent _received() => const AuthEvent.entitlementSnapshotReceived(
  userId: 'owner',
  requestId: 1,
  snapshot: _snapshot,
);

void main() {
  final snapshotEvents = <String, AuthEvent Function()>{
    'received': _received,
    'applied': () => const AuthEvent.entitlementSnapshotApplied(_snapshot),
  };

  for (final entry in snapshotEvents.entries) {
    test('${entry.key} snapshot cannot restore a completed logout', () async {
      final h = await _Harness.create();
      final pendingWrite = h.store.pauseUserUpdate = Completer<void>();
      final snapshotDone = h.bloc.dispatch(entry.value());
      await h.store.userUpdateStarted.future;

      await h.bloc.dispatch(const AuthEvent.loggedOut());
      expect(h.bloc.state, isA<AuthUnauthenticated>());
      pendingWrite.complete();
      await snapshotDone;

      expect(h.bloc.state, isA<AuthUnauthenticated>());
      expect(h.push.registerCalls, 1);
      expect(await h.store.read(), isNull);
    });

    test(
      '${entry.key} snapshot cannot replace a newly adopted account',
      () async {
        final h = await _Harness.create();
        final pendingWrite = h.store.pauseUserUpdate = Completer<void>();
        final snapshotDone = h.bloc.dispatch(entry.value());
        await h.store.userUpdateStarted.future;
        final nextUser = _user.copyWith(id: 'next-owner');
        await h.store.save(
          accessToken: 'next-access',
          refreshToken: 'next-refresh',
          user: nextUser,
        );
        await h.bloc.dispatch(AuthEvent.loginSucceeded(nextUser));
        pendingWrite.complete();
        await snapshotDone;

        expect(h.bloc.state.user, nextUser);
        expect(h.bloc.state.paymentState, isNull);
        expect(h.push.registerCalls, 2);
        expect((await h.store.read())?.cachedUser, nextUser);
      },
    );
  }

  final duringLogoutEvents = <String, AuthEvent Function()>{
    ...snapshotEvents,
    'refresh': () => const AuthEvent.entitlementRefreshRequested(),
  };
  for (final entry in duringLogoutEvents.entries) {
    test('${entry.key} entitlement event is ignored during logout', () async {
      final h = await _Harness.create();
      final pendingClear = h.store.pauseClear = Completer<void>();
      final logoutDone = h.bloc.dispatch(const AuthEvent.loggedOut());
      await h.store.clearStarted.future;
      expect(h.bloc.state.user?.id, _user.id);
      expect(h.bloc.isEndingSession, isTrue);

      await h.bloc.dispatch(entry.value());
      pendingClear.complete();
      await logoutDone;

      expect(h.bloc.state, isA<AuthUnauthenticated>());
      expect(h.push.registerCalls, 1);
      expect(h.store.updatedUsers, isEmpty);
      expect(h.payments.calls, 0);
    });
  }

  test('expired entitlement cleanup cannot sign out a new account', () async {
    final cache = _ControlledConversationCache();
    final h = await _Harness.create(
      conversationCache: cache,
      entitlementError: const AppFailure(AppFailureReason.invalidSession),
    );
    final refreshDone = h.bloc.dispatch(
      const AuthEvent.entitlementRefreshRequested(),
    );
    await cache.clearStarted.future;
    final nextUser = _user.copyWith(id: 'next-owner');
    await h.store.save(
      accessToken: 'next-access',
      refreshToken: 'next-refresh',
      user: nextUser,
    );
    await h.bloc.dispatch(AuthEvent.loginSucceeded(nextUser));
    cache.releaseClear.complete();
    await refreshDone;

    expect(h.bloc.state.user, nextUser);
    expect(h.bloc.state, isA<AuthAuthenticated>());
    expect(h.push.registerCalls, 2);
    expect((await h.store.read())?.cachedUser, nextUser);
  });
}

final class _Harness {
  _Harness(this.bloc, this.store, this.push, this.payments);

  final _ObservedAuthBloc bloc;
  final _ControlledSessionStore store;
  final _RecordingPushService push;
  final _PaymentRepository payments;

  static Future<_Harness> create({
    IConversationCache? conversationCache,
    AppFailure? entitlementError,
  }) async {
    final store = _ControlledSessionStore();
    await store.save(
      accessToken: 'access',
      refreshToken: 'refresh',
      user: _user,
    );
    final push = _RecordingPushService();
    final payments = _PaymentRepository(entitlementError);
    final bloc = _ObservedAuthBloc(store, push, payments, conversationCache);
    addTearDown(bloc.close);
    await bloc.dispatch(const AuthEvent.loginSucceeded(_user));
    expect(push.registerCalls, 1);
    return _Harness(bloc, store, push, payments);
  }
}

final class _ObservedAuthBloc extends AuthBloc {
  _ObservedAuthBloc(
    LocalAuthSessionStore store,
    PushNotificationService push,
    IPaymentRepository payments,
    IConversationCache? conversationCache,
  ) : super(
        _AuthRepository(),
        store,
        _UnusedUserRepository(),
        payments,
        conversationCache: conversationCache,
        pushNotificationService: push,
      );

  final _completions = Map<AuthEvent, Completer<void>>.identity();

  Future<void> dispatch(AuthEvent event) {
    final done = Completer<void>();
    _completions[event] = done;
    add(event);
    return done.future;
  }

  @override
  void onDone(AuthEvent event, [Object? error, StackTrace? stackTrace]) {
    super.onDone(event, error, stackTrace);
    final done = _completions.remove(event);
    if (error == null) {
      done?.complete();
    } else {
      done?.completeError(error, stackTrace);
    }
  }
}

final class _ControlledSessionStore extends LocalAuthSessionStore {
  _ControlledSessionStore() : super(_MemorySecureStore());

  Completer<void>? pauseUserUpdate;
  Completer<void>? pauseClear;
  final userUpdateStarted = Completer<void>();
  final clearStarted = Completer<void>();
  final updatedUsers = <UserEntity>[];

  @override
  Future<void> updateCachedUser(UserEntity user) async {
    updatedUsers.add(user);
    await super.updateCachedUser(user);
    if (!userUpdateStarted.isCompleted) userUpdateStarted.complete();
    await pauseUserUpdate?.future;
  }

  @override
  Future<void> clear() async {
    await super.clear();
    if (!clearStarted.isCompleted) clearStarted.complete();
    await pauseClear?.future;
  }
}

final class _MemorySecureStore implements SecureStore {
  final _values = <String, String>{};

  @override
  Future<String?> read(String key) async => _values[key];

  @override
  Future<void> write(String key, String value) async => _values[key] = value;

  @override
  Future<void> delete(String key) async => _values.remove(key);
}

final class _AuthRepository implements IAuthRepository {
  @override
  Future<void> logout() async {}

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError(invocation.memberName.toString());
}

final class _UnusedUserRepository implements IUserRepository {
  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError(invocation.memberName.toString());
}

final class _PaymentRepository implements IPaymentRepository {
  _PaymentRepository(this.error);

  final AppFailure? error;
  int calls = 0;

  @override
  Future<PaymentStateSnapshotEntity> getEntitlement() async {
    ++calls;
    if (error != null) throw error!;
    return _snapshot;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError(invocation.memberName.toString());
}

final class _ControlledConversationCache implements IConversationCache {
  final clearStarted = Completer<void>();
  final releaseClear = Completer<void>();

  @override
  Future<void> clearOwner({required String ownerUserId}) async {
    if (clearStarted.isCompleted) return;
    clearStarted.complete();
    await releaseClear.future;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError(invocation.memberName.toString());
}

final class _RecordingPushService implements PushNotificationService {
  int registerCalls = 0;

  @override
  Future<void> registerCurrentToken() async => ++registerCalls;

  @override
  Future<void> unregisterCurrentToken() async {}

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError(invocation.memberName.toString());
}
