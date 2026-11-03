import 'package:astara/domain/user/entities/app_language_choice.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:astara/core/analytics/analytics_event.dart';
import 'package:astara/core/analytics/analytics_user_property.dart';
import 'package:astara/core/bloc/auth/auth_bloc.dart';
import 'package:astara/core/storage/secure_store.dart';
import 'package:astara/data/auth/datasources/local_auth_session_store.dart';
import 'package:astara/domain/auth/entities/social_auth_provider.dart';
import 'package:astara/domain/auth/i_auth_repository.dart';
import 'package:astara/domain/payment/entities/payment_state_snapshot_entity.dart';
import 'package:astara/domain/payment/i_payment_repository.dart';
import 'package:astara/domain/user/i_user_repository.dart';
import 'package:astara/core/theme/app_theme.dart';
import 'package:astara/domain/auth/entities/user_entity.dart';
import 'package:astara/domain/onboarding/entities/onboarding_options.dart';
import 'package:astara/l10n/app_localizations.dart';
import 'package:astara/presentation/aha_moment/aha_moment_screen.dart';
import 'package:astara/presentation/aha_moment/keys/aha_moment_key.dart';

import '../../core/analytics/fake_analytics_service.dart';

void main() {
  setUp(() {
    final view =
        TestWidgetsFlutterBinding.instance.platformDispatcher.views.first;
    view.devicePixelRatio = 1.0;
    view.physicalSize = const Size(390, 844);
    addTearDown(() {
      view.resetPhysicalSize();
      view.resetDevicePixelRatio();
    });
  });

  testWidgets('reports aha_moment_viewed with the interest and account', (
    tester,
  ) async {
    final analytics = FakeAnalyticsService();
    await tester.pumpWidget(_harness(analytics, user: _user()));
    await tester.pump();

    expect(find.byKey(AhaMomentKey.screen), findsOneWidget);
    expect(analytics.parametersOf(AnalyticsEvent.ahaMomentViewed), {
      'interest': 'love',
      'account_id': 'user-7',
    });
    expect(
      analytics.propertyOf(AnalyticsUserProperty.ahaMomentConsumed),
      'true',
    );
  });

  testWidgets('does not attribute an anonymous screen to a free account', (
    tester,
  ) async {
    final analytics = FakeAnalyticsService();
    await tester.pumpWidget(_harness(analytics, user: null));
    await tester.pump();

    expect(analytics.logged(AnalyticsEvent.ahaMomentViewed), isFalse);
  });

  testWidgets('reports once per open, not on every rebuild', (tester) async {
    final analytics = FakeAnalyticsService();
    await tester.pumpWidget(_harness(analytics, user: _user()));
    await tester.pump();
    await tester.pumpWidget(_harness(analytics, user: _user()));
    await tester.pump();

    expect(
      analytics.names.where(
        (name) => name == AnalyticsEvent.ahaMomentViewed.wireName,
      ),
      hasLength(1),
    );
  });
}

UserEntity _user() => const UserEntity(
  id: 'user-7',
  isNewUser: true,
  hasCompletedOnboarding: true,
  language: 'vi',
  interests: [InterpretationDomain.love],
);

Widget _harness(FakeAnalyticsService analytics, {required UserEntity? user}) =>
    ScreenUtilPlusInit(
      designSize: const Size(390, 844),
      builder: (context, _) => MaterialApp(
        theme: AppTheme.western,
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: user == null
            ? AhaMomentScreen(analytics: analytics, firstFreeView: true)
            : BlocProvider<AuthBloc>.value(
                value: _StubAuthBloc(user),
                child: AhaMomentScreen(
                  analytics: analytics,
                  firstFreeView: true,
                ),
              ),
      ),
    );

/// Real [AuthBloc] over unused collaborators, holding one authenticated state.
/// The screen reads only `state.user`, so nothing else is exercised — the same
/// shape `app_router_test.dart` uses.
final class _StubAuthBloc extends AuthBloc {
  _StubAuthBloc(UserEntity user)
    : super(
        _UnusedAuthRepository(),
        LocalAuthSessionStore(_InMemorySecureStore()),
        _UnusedUserRepository(),
        _UnusedPaymentRepository(),
      ) {
    emit(AuthState.authenticated(user));
  }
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

  @override
  Future<UserEntity> fetchMe() => throw UnimplementedError();

  @override
  Future<UserEntity> updateTimezone(
    String timezone, {
    bool Function()? isSessionCurrent,
  }) => throw UnimplementedError();

  @override
  Future<void> deleteAccount() => throw UnimplementedError();
}

final class _UnusedPaymentRepository implements IPaymentRepository {
  @override
  Future<PaymentStateSnapshotEntity> getEntitlement() =>
      throw UnimplementedError();

  @override
  Future<PaymentStateSnapshotEntity> verify({
    required StorePaymentProvider provider,
    required StoreProductId? productRef,
    required String receiptData,
  }) => throw UnimplementedError();

  @override
  Future<PaymentStateSnapshotEntity> restore({
    required StorePaymentProvider provider,
    required StoreProductId? productRef,
    required String receiptData,
  }) => throw UnimplementedError();
}
