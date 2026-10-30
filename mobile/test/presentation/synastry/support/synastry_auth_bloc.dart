import 'package:astara/domain/user/entities/app_language_choice.dart';
import 'package:astara/core/bloc/auth/auth_bloc.dart';
import 'package:astara/domain/auth/entities/user_entity.dart';
import 'package:astara/domain/auth/i_auth_repository.dart';
import 'package:astara/data/auth/datasources/local_auth_session_store.dart';
import 'package:astara/domain/payment/i_payment_repository.dart';
import 'package:astara/domain/user/i_user_repository.dart';

/// A signed-in [AuthBloc] for the Synastry harnesses.
///
/// `SynastryChartPair` labels "your chart" through `AuthUserWrapper`, so every
/// screen containing it needs an `AuthBloc` in scope — the app provides one at
/// its root.
///
/// Deliberately not `TestAuthBloc`: that one handles events for real, and a
/// mounted screen requests an entitlement refresh whose repeated resolution
/// never lets `pumpAndSettle` quiesce. This bloc seeds an authenticated state
/// and drops every event, which is all these harnesses need.
final class SynastryAuthBloc extends AuthBloc {
  SynastryAuthBloc({UserEntity user = _user})
    : super(
        _UnusedAuthRepository(),
        _UnusedSessionStore(),
        _UnusedUserRepository(),
        _UnusedPaymentRepository(),
      ) {
    emit(AuthState.authenticated(user));
  }

  /// Dropped on purpose — see the class doc.
  @override
  void add(AuthEvent event) {}
}

const _user = UserEntity(
  id: 'synastry-test-user',
  isNewUser: false,
  hasCompletedOnboarding: true,
  language: 'en',
);

final class _UnusedAuthRepository implements IAuthRepository {
  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

final class _UnusedSessionStore implements LocalAuthSessionStore {
  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

final class _UnusedUserRepository implements IUserRepository {
  @override
  Future<UserEntity> updateLanguage(
    AppLanguageChoice language, {
    bool Function()? isSessionCurrent,
  }) async => (await fetchMe()).copyWith(language: language.code);

  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

final class _UnusedPaymentRepository implements IPaymentRepository {
  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}
