import 'package:astara/domain/user/entities/app_language_choice.dart';
import 'package:astara/core/bloc/app_language/app_language_bloc.dart';
import 'package:astara/core/bloc/auth/auth_bloc.dart';
import 'package:astara/core/storage/secure_store.dart';
import 'package:astara/data/auth/datasources/local_auth_session_store.dart';
import 'package:astara/domain/auth/entities/social_auth_provider.dart';
import 'package:astara/domain/auth/entities/user_entity.dart';
import 'package:astara/domain/auth/i_auth_repository.dart';
import 'package:astara/domain/payment/entities/payment_state_snapshot_entity.dart';
import 'package:astara/domain/payment/i_payment_repository.dart';
import 'package:astara/domain/user/i_user_repository.dart';

final class TestAuthBloc extends AuthBloc {
  TestAuthBloc({
    UserEntity user = _user,
    PaymentStateSnapshotEntity? paymentState,
    IPaymentRepository? paymentRepository,
    this.ignoreStartup = false,
    IAuthRepository? authRepository,
    LocalAuthSessionStore? localAuthSession,
  }) : super(
         authRepository ?? _UnusedAuthRepository(),
         localAuthSession ?? LocalAuthSessionStore(_InMemorySecureStore()),
         _UnusedUserRepository(user),
         paymentRepository ?? _UnusedPaymentRepository(),
       ) {
    emit(AuthState.authenticated(user, paymentState: paymentState));
  }

  /// An authenticated session carrying a known conversation quota.
  TestAuthBloc.withQuota({required int remaining, required int limit})
    : this(
        paymentState: PaymentStateSnapshotEntity(
          entitlement: const PaymentEntitlementEntity(plan: PaymentPlan.free),
          conversationQuota: ConversationQuotaEntity(
            remaining: remaining,
            limit: limit,
          ),
        ),
      );

  /// Events dispatched to this bloc, for asserting what a widget requested.
  ///
  /// Recorded in addition to normal delivery, so existing tests that drive real
  /// transitions through this bloc keep working.
  final dispatchedEvents = <AuthEvent>[];

  final bool ignoreStartup;

  @override
  void add(AuthEvent event) {
    dispatchedEvents.add(event);
    if (ignoreStartup && event is AuthStartupRequested) return;
    super.add(event);
  }
}

const _user = UserEntity(
  id: 'test-user',
  isNewUser: false,
  hasCompletedOnboarding: true,
  language: 'en',
  timezone: 'Asia/Ho_Chi_Minh',
);

/// Builds a language bloc backed by an empty store, for harnesses that mount a
/// screen reading `AppLanguageBloc` without caring about the persisted value.
AppLanguageBloc testAppLanguageBloc() =>
    AppLanguageBloc(_InMemorySecureStore());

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
  Future<void> logout() => throw UnimplementedError();

  @override
  Future<UserEntity> loginWithSocial({
    required SocialAuthProvider provider,
    required String idToken,
    required String language,
    String? timezone,
    String? authorizationCode,
    String? fullName,
    bool reactivateAccount = false,
  }) => throw UnimplementedError();
}

final class _UnusedUserRepository implements IUserRepository {
  @override
  Future<UserEntity> updateLanguage(
    AppLanguageChoice language, {
    bool Function()? isSessionCurrent,
  }) async => (await fetchMe()).copyWith(language: language.code);

  _UnusedUserRepository(this._user);

  final UserEntity _user;

  @override
  Future<UserEntity> fetchMe() async => _user;

  @override
  Future<UserEntity> updateTimezone(
    String timezone, {
    bool Function()? isSessionCurrent,
  }) => throw UnimplementedError();

  @override
  Future<void> deleteAccount() => throw UnimplementedError();
}

final class _UnusedPaymentRepository implements IPaymentRepository {
  /// Returns a resolved free snapshot rather than throwing: widgets under test
  /// legitimately request an entitlement refresh, and an `UnimplementedError`
  /// escapes the BLoC's `on ApiException` guard and fails the test.
  @override
  Future<PaymentStateSnapshotEntity> getEntitlement() async =>
      const PaymentStateSnapshotEntity(
        entitlement: PaymentEntitlementEntity(plan: PaymentPlan.free),
      );

  @override
  Future<PaymentStateSnapshotEntity> restore({
    required StorePaymentProvider provider,
    required StoreProductId? productRef,
    required String receiptData,
  }) => throw UnimplementedError();

  @override
  Future<PaymentStateSnapshotEntity> verify({
    required StorePaymentProvider provider,
    required StoreProductId? productRef,
    required String receiptData,
  }) => throw UnimplementedError();
}
