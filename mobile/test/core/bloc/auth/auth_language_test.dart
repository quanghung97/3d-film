import 'package:astara/core/network/token_interceptor.dart';
import 'dart:async';
import 'package:flutter_test/flutter_test.dart';
import 'package:astara/core/bloc/auth/auth_bloc.dart';
import 'package:astara/core/storage/secure_store.dart';
import 'package:astara/data/auth/datasources/local_auth_session_store.dart';
import 'package:astara/domain/auth/entities/user_entity.dart';
import 'package:astara/domain/auth/i_auth_repository.dart';
import 'package:astara/domain/core/failures/app_failure.dart';
import 'package:astara/domain/core/failures/app_failure_reason.dart';
import 'package:astara/domain/payment/entities/payment_state_snapshot_entity.dart';
import 'package:astara/domain/payment/i_payment_repository.dart';
import 'package:astara/domain/user/entities/app_language_choice.dart';
import 'package:astara/domain/user/i_user_repository.dart';

const user = UserEntity(
  id: 'user-1',
  isNewUser: false,
  hasCompletedOnboarding: true,
  language: 'en',
  name: 'Original',
  timezone: 'UTC',
);
Future<void> flush() async {
  for (var i = 0; i < 20; i++) {
    await Future<void>.delayed(Duration.zero);
  }
}

void main() {
  for (final choice in AppLanguageChoice.values) {
    test(
      'guest choice ${choice.code} reconciles after session adoption',
      () async {
        final h = await Harness.create(signedIn: false);
        h.bloc.add(AuthEvent.languageSyncRequested(choice));
        await flush();
        expect(h.repository.calls, isEmpty);
        await h.store.save(
          accessToken: 'access',
          refreshToken: 'refresh',
          user: user,
        );
        h.bloc.add(const AuthEvent.loginSucceeded(user));
        await flush();
        expect(h.repository.calls, [choice]);
        expect(h.bloc.state.acknowledgedLanguage, choice);
        expect(
          h.bloc.state.languageAcknowledgementRevision,
          0,
          reason:
              'Login keeps the active local language without restarting Home',
        );
        expect((await h.store.read())?.cachedUser.language, choice.code);
        await h.bloc.close();
      },
    );
  }
  test(
    'auth before language waits then acknowledges even when cached language already matches',
    () async {
      final h = await Harness.create(initial: user.copyWith(language: 'fr'));
      h.bloc.add(AuthEvent.loginSucceeded(user.copyWith(language: 'fr')));
      await flush();
      expect(h.repository.calls, isEmpty);
      h.bloc.add(const AuthEvent.languageSyncRequested(AppLanguageChoice.fr));
      await flush();
      expect(h.repository.calls, [AppLanguageChoice.fr]);
      expect(h.bloc.state.languageAcknowledgementRevision, greaterThan(0));
      await h.bloc.close();
    },
  );
  test(
    'coalesces rapid choices and finishes mutations in server order',
    () async {
      final h = await Harness.create();
      final first = Completer<UserEntity>();
      h.repository.pending = first;
      h.bloc.add(const AuthEvent.loginSucceeded(user));
      h.bloc.add(const AuthEvent.languageSyncRequested(AppLanguageChoice.es));
      await flush();
      expect(h.repository.calls, [AppLanguageChoice.es]);
      h.bloc.add(const AuthEvent.languageSyncRequested(AppLanguageChoice.fr));
      h.bloc.add(const AuthEvent.languageSyncRequested(AppLanguageChoice.vi));
      await flush();
      expect(h.repository.calls, [AppLanguageChoice.es]);
      expect(h.repository.guards.first!(), isFalse);
      h.repository.pending = null;
      first.complete(user.copyWith(language: 'es'));
      await flush();
      expect(h.repository.calls, [AppLanguageChoice.es, AppLanguageChoice.vi]);
      expect(h.bloc.state.acknowledgedLanguage, AppLanguageChoice.vi);
      expect(h.bloc.state.user?.language, 'vi');
      await h.bloc.close();
    },
  );
  test('failed A still drains pending B without spinning', () async {
    final h = await Harness.create();
    final first = Completer<UserEntity>();
    h.repository.pending = first;
    h.bloc.add(const AuthEvent.loginSucceeded(user));
    h.bloc.add(const AuthEvent.languageSyncRequested(AppLanguageChoice.es));
    await flush();
    expect(h.repository.calls, [AppLanguageChoice.es]);
    h.bloc.add(const AuthEvent.languageSyncRequested(AppLanguageChoice.fr));
    await flush();
    h.repository.pending = null;
    first.completeError(const AppFailure(AppFailureReason.network));
    await flush();
    expect(h.repository.calls, [AppLanguageChoice.es, AppLanguageChoice.fr]);
    expect(h.bloc.state.user?.language, 'fr');
    await h.bloc.close();
  });
  for (final fail in [false, true]) {
    test(
      'late startup ${fail ? 'failure' : 'success'} cannot overwrite a replacement account',
      () async {
        final h = await Harness.create();
        final fetch = Completer<UserEntity>();
        h.repository.fetchPending = fetch;
        h.bloc.add(const AuthEvent.languageSyncRequested(AppLanguageChoice.fr));
        h.bloc.add(const AuthEvent.startupRequested());
        await flush();
        expect(h.bloc.state, isA<AuthLoading>());
        final next = user.copyWith(id: 'user-2', name: 'Replacement');
        h.repository.user = next;
        await h.store.save(
          accessToken: 'next',
          refreshToken: 'next-refresh',
          user: next,
        );
        h.bloc.add(AuthEvent.loginSucceeded(next));
        await flush();
        expect(h.bloc.state.user?.id, 'user-2');
        if (fail) {
          fetch.completeError(
            const AppFailure(AppFailureReason.revokedSession),
          );
        } else {
          fetch.complete(user);
        }
        await flush();
        expect(h.bloc.state.user?.id, 'user-2');
        expect(h.bloc.state.acknowledgedLanguage, AppLanguageChoice.fr);
        expect(await h.store.hasSession(), isTrue);
        await h.bloc.close();
      },
    );
  }
  test(
    'offline startup cached choice retries on foreground and keeps credentials',
    () async {
      final h = await Harness.create(initial: user.copyWith(language: 'fr'));
      h.repository.fetchFailure = const AppFailure(AppFailureReason.network);
      h.repository.failure = const AppFailure(AppFailureReason.network);
      h.bloc.add(const AuthEvent.languageSyncRequested(AppLanguageChoice.fr));
      h.bloc.add(const AuthEvent.startupRequested());
      await flush();
      expect(h.repository.calls, [AppLanguageChoice.fr]);
      expect(h.bloc.state.user?.language, 'fr');
      expect(h.bloc.state.languageAcknowledgementRevision, 0);
      expect(await h.store.hasSession(), isTrue);
      h.repository.failure = null;
      h.bloc.add(const AuthEvent.languageRefreshRequested());
      await flush();
      expect(h.repository.calls, [AppLanguageChoice.fr, AppLanguageChoice.fr]);
      expect(h.bloc.state.acknowledgedLanguage, AppLanguageChoice.fr);
      final revision = h.bloc.state.languageAcknowledgementRevision;
      expect(revision, 0, reason: 'Restored language must not restart Home');
      h.bloc.add(const AuthEvent.languageRefreshRequested());
      await flush();
      expect(h.repository.calls, hasLength(3));
      expect(h.bloc.state.languageAcknowledgementRevision, revision);
      await h.bloc.close();
    },
  );
  test(
    'late language merges only its field into latest current profile and cached user',
    () async {
      final h = await Harness.create();
      final response = Completer<UserEntity>();
      h.repository.pending = response;
      h.bloc.add(const AuthEvent.loginSucceeded(user));
      h.bloc.add(const AuthEvent.languageSyncRequested(AppLanguageChoice.fr));
      await flush();
      expect(h.repository.calls, [AppLanguageChoice.fr]);
      final latest = user.copyWith(
        name: 'Latest',
        timezone: 'Asia/Tokyo',
        journalAiOptin: true,
      );
      h.bloc.add(AuthEvent.userUpdated(user: latest));
      await flush();
      response.complete(
        user.copyWith(
          language: 'fr',
          name: 'STALE',
          timezone: 'OLD',
          hasCompletedOnboarding: false,
        ),
      );
      await flush();
      expect(h.bloc.state, isA<AuthAuthenticated>());
      expect(h.bloc.state.user?.name, 'Latest');
      expect(h.bloc.state.user?.timezone, 'Asia/Tokyo');
      expect(h.bloc.state.user?.journalAiOptin, isTrue);
      final cached = (await h.store.read())!.cachedUser;
      expect(cached.name, 'Latest');
      expect(cached.timezone, 'Asia/Tokyo');
      expect(cached.language, 'fr');
      await h.bloc.close();
    },
  );
  for (final replacement in ['user-1', 'user-2']) {
    test(
      'old success cannot acknowledge replacement session $replacement',
      () async {
        final h = await Harness.create();
        final response = Completer<UserEntity>();
        h.repository.pending = response;
        h.bloc.add(const AuthEvent.loginSucceeded(user));
        h.bloc.add(const AuthEvent.languageSyncRequested(AppLanguageChoice.es));
        await flush();
        expect(h.repository.calls, [AppLanguageChoice.es]);
        final next = user.copyWith(id: replacement, name: 'Replacement');
        h.repository.user = next;
        await h.store.save(
          accessToken: 'next',
          refreshToken: 'next-refresh',
          user: next,
        );
        h.bloc.add(AuthEvent.loginSucceeded(next));
        h.bloc.add(const AuthEvent.languageSyncRequested(AppLanguageChoice.fr));
        await flush();
        expect(h.repository.guards.first!(), isFalse);
        h.repository.pending = null;
        response.complete(user.copyWith(language: 'es'));
        await flush();
        expect(h.repository.calls, [
          AppLanguageChoice.es,
          AppLanguageChoice.fr,
        ]);
        expect(h.bloc.state.user?.id, replacement);
        expect(h.bloc.state.user?.name, 'Replacement');
        expect(h.bloc.state.acknowledgedLanguage, AppLanguageChoice.fr);
        expect((await h.store.read())?.cachedUser.id, replacement);
        await h.bloc.close();
      },
    );
  }
  test(
    'same-choice session adoption stays pending behind an older request',
    () async {
      final h = await Harness.create();
      final old = Completer<UserEntity>();
      h.repository.pending = old;
      h.bloc.add(const AuthEvent.loginSucceeded(user));
      h.bloc.add(const AuthEvent.languageSyncRequested(AppLanguageChoice.fr));
      await flush();
      expect(h.repository.calls, [AppLanguageChoice.fr]);
      final next = user.copyWith(id: 'user-2');
      h.repository.user = next;
      await h.store.save(
        accessToken: 'next',
        refreshToken: 'next-refresh',
        user: next,
      );
      h.bloc.add(AuthEvent.loginSucceeded(next));
      await flush();
      h.repository.pending = null;
      old.complete(user.copyWith(language: 'fr'));
      await flush();
      expect(h.repository.calls, [AppLanguageChoice.fr, AppLanguageChoice.fr]);
      expect(h.bloc.state.acknowledgedLanguage, AppLanguageChoice.fr);
      expect(h.bloc.state.user?.id, 'user-2');
      await h.bloc.close();
    },
  );
  test(
    'old credential failure does not expire a replacement account',
    () async {
      final h = await Harness.create();
      final old = Completer<UserEntity>();
      h.repository.pending = old;
      h.bloc.add(const AuthEvent.loginSucceeded(user));
      h.bloc.add(const AuthEvent.languageSyncRequested(AppLanguageChoice.fr));
      await flush();
      expect(h.repository.calls, [AppLanguageChoice.fr]);
      final next = user.copyWith(id: 'user-2');
      h.repository.user = next;
      await h.store.save(
        accessToken: 'next',
        refreshToken: 'next-refresh',
        user: next,
      );
      h.bloc.add(AuthEvent.loginSucceeded(next));
      await flush();
      h.repository.pending = null;
      old.completeError(const AppFailure(AppFailureReason.revokedSession));
      await flush();
      expect(h.bloc.state.user?.id, 'user-2');
      expect(await h.store.hasSession(), isTrue);
      expect(h.bloc.state.acknowledgedLanguage, AppLanguageChoice.fr);
      await h.bloc.close();
    },
  );
  test(
    'replacement during token lookup fences dispatch before adoption',
    () async {
      final h = await Harness.create();
      h.bloc.add(const AuthEvent.loginSucceeded(user));
      await flush();
      final started = Completer<void>();
      final release = Completer<void>();
      var gated = false;
      h.secure.beforeRead = (key) async {
        if (key == TokenInterceptor.accessTokenKey && !gated) {
          gated = true;
          started.complete();
          await release.future;
        }
      };
      h.bloc.add(const AuthEvent.languageSyncRequested(AppLanguageChoice.fr));
      await started.future;
      final next = user.copyWith(id: 'user-2');
      final replacement = h.store.save(
        accessToken: 'next',
        refreshToken: 'next-refresh',
        user: next,
      );
      release.complete();
      await replacement;
      await flush();
      expect(h.repository.calls, isEmpty);
      h.repository.user = next;
      h.bloc.add(AuthEvent.loginSucceeded(next));
      await flush();
      expect(h.bloc.state.acknowledgedLanguage, AppLanguageChoice.fr);
      await h.bloc.close();
    },
  );
  test(
    'replacement during cached-user read fences the post-await merge',
    () async {
      final h = await Harness.create();
      h.bloc.add(const AuthEvent.loginSucceeded(user));
      await flush();
      final started = Completer<void>();
      final release = Completer<void>();
      var gated = false;
      h.secure.beforeRead = (key) async {
        if (key == 'app.user' && !gated) {
          gated = true;
          started.complete();
          await release.future;
        }
      };
      h.bloc.add(const AuthEvent.languageSyncRequested(AppLanguageChoice.fr));
      await started.future;
      final next = user.copyWith(id: 'user-2', name: 'New owner');
      final replacement = h.store.save(
        accessToken: 'next',
        refreshToken: 'next-refresh',
        user: next,
      );
      release.complete();
      await replacement;
      await flush();
      expect(h.bloc.state.languageAcknowledgementRevision, 0);
      expect((await h.store.read())?.cachedUser.id, 'user-2');
      h.repository.user = next;
      h.bloc.add(AuthEvent.loginSucceeded(next));
      await flush();
      expect(h.bloc.state.user?.name, 'New owner');
      expect(h.bloc.state.acknowledgedLanguage, AppLanguageChoice.fr);
      await h.bloc.close();
    },
  );
  test(
    'replacement during cache write cannot merge into the new session',
    () async {
      final h = await Harness.create();
      h.bloc.add(const AuthEvent.loginSucceeded(user));
      await flush();
      final started = Completer<void>();
      final release = Completer<void>();
      var gated = false;
      h.secure.beforeWrite = (key) async {
        if (key == 'app.user' && !gated) {
          gated = true;
          started.complete();
          await release.future;
        }
      };
      h.bloc.add(const AuthEvent.languageSyncRequested(AppLanguageChoice.fr));
      await started.future;
      final next = user.copyWith(id: 'user-2', name: 'Replacement');
      final replacement = h.store.save(
        accessToken: 'next',
        refreshToken: 'next-refresh',
        user: next,
      );
      release.complete();
      await replacement;
      await flush();
      expect(h.bloc.state.languageAcknowledgementRevision, 0);
      expect((await h.store.read())?.cachedUser, next);
      h.repository.user = next;
      h.bloc.add(AuthEvent.loginSucceeded(next));
      await flush();
      expect(h.bloc.state.acknowledgedLanguage, AppLanguageChoice.fr);
      await h.bloc.close();
    },
  );
  test(
    'a profile write queued behind acknowledgement preserves both language and new entitlement',
    () async {
      final h = await Harness.create();
      h.bloc.add(const AuthEvent.loginSucceeded(user));
      await flush();
      final started = Completer<void>();
      final release = Completer<void>();
      var gated = false;
      h.secure.beforeWrite = (key) async {
        if (key == 'app.user' && !gated) {
          gated = true;
          started.complete();
          await release.future;
        }
      };
      h.bloc.add(const AuthEvent.languageSyncRequested(AppLanguageChoice.fr));
      await started.future;
      const payment = PaymentStateSnapshotEntity(
        entitlement: PaymentEntitlementEntity(plan: PaymentPlan.pro),
      );
      h.bloc.add(const AuthEvent.entitlementSnapshotApplied(payment));
      await flush();
      release.complete();
      await flush();
      expect(h.bloc.state.user?.language, 'fr');
      expect(h.bloc.state.user?.plan, PaymentPlan.pro);
      expect(h.bloc.state.paymentState, payment);
      final cached = (await h.store.read())!.cachedUser;
      expect(cached.language, 'fr');
      expect(cached.plan, PaymentPlan.pro);
      await h.bloc.close();
    },
  );
  test('deletion invalidates an in-flight language acknowledgement', () async {
    final h = await Harness.create();
    final old = Completer<UserEntity>();
    h.repository.pending = old;
    final deletion = Completer<void>();
    h.repository.deletion = deletion;
    h.bloc.add(const AuthEvent.loginSucceeded(user));
    h.bloc.add(const AuthEvent.languageSyncRequested(AppLanguageChoice.fr));
    await flush();
    expect(h.repository.calls, [AppLanguageChoice.fr]);
    h.bloc.add(const AuthEvent.deleteAccount());
    await flush();
    expect(h.repository.guards.single!(), isFalse);
    old.complete(user.copyWith(language: 'fr'));
    await flush();
    expect(h.bloc.state.languageAcknowledgementRevision, 0);
    deletion.complete();
    await flush();
    expect(h.bloc.state, isA<AuthUnauthenticated>());
    expect(await h.store.read(), isNull);
    await h.bloc.close();
  });
  test(
    'language acknowledgement preserves newer entitlement and its refresh flag',
    () async {
      final h = await Harness.create();
      final old = Completer<UserEntity>();
      h.repository.pending = old;
      h.bloc.add(const AuthEvent.loginSucceeded(user));
      h.bloc.add(const AuthEvent.languageSyncRequested(AppLanguageChoice.fr));
      await flush();
      expect(h.repository.calls, [AppLanguageChoice.fr]);
      const payment = PaymentStateSnapshotEntity(
        entitlement: PaymentEntitlementEntity(plan: PaymentPlan.pro),
      );
      h.bloc.add(const AuthEvent.entitlementSnapshotApplied(payment));
      await flush();
      old.complete(user.copyWith(language: 'fr'));
      await flush();
      expect(h.bloc.state.paymentState, payment);
      expect(h.bloc.state.user?.plan, PaymentPlan.pro);
      expect((await h.store.read())?.cachedUser.plan, PaymentPlan.pro);
      await h.bloc.close();
    },
  );
  test(
    'late failure after logout cannot resurrect or acknowledge the session',
    () async {
      final h = await Harness.create();
      final response = Completer<UserEntity>();
      h.repository.pending = response;
      h.bloc.add(const AuthEvent.loginSucceeded(user));
      h.bloc.add(const AuthEvent.languageSyncRequested(AppLanguageChoice.fr));
      await flush();
      expect(h.repository.calls, [AppLanguageChoice.fr]);
      h.bloc.add(const AuthEvent.loggedOut());
      await flush();
      response.completeError(const AppFailure(AppFailureReason.network));
      await flush();
      expect(h.bloc.state, isA<AuthUnauthenticated>());
      expect(await h.store.read(), isNull);
      await h.bloc.close();
    },
  );
  test(
    'onboarding acknowledgement keeps checkpoint and session state shape',
    () async {
      final onboarding = user.copyWith(
        hasCompletedOnboarding: false,
        name: 'Draft',
      );
      final h = await Harness.create(initial: onboarding);
      h.bloc.add(AuthEvent.loginSucceeded(onboarding));
      h.bloc.add(const AuthEvent.languageSyncRequested(AppLanguageChoice.ja));
      await flush();
      expect(h.repository.calls, [AppLanguageChoice.ja]);
      expect(h.bloc.state, isA<AuthOnboardingRequired>());
      expect(h.bloc.state.user?.name, 'Draft');
      expect(h.bloc.state.acknowledgedLanguage, AppLanguageChoice.ja);
      h.bloc.add(
        AuthEvent.onboardingSnapshotUpdated(
          onboarding.copyWith(name: 'Next draft'),
        ),
      );
      await flush();
      expect(h.bloc.state.acknowledgedLanguage, AppLanguageChoice.ja);
      await h.bloc.close();
    },
  );
  test(
    'foreign or mismatched snapshots never acknowledge and retry only on trigger',
    () async {
      final h = await Harness.create();
      h.repository.response = user.copyWith(id: 'foreign', language: 'fr');
      h.bloc.add(const AuthEvent.loginSucceeded(user));
      h.bloc.add(const AuthEvent.languageSyncRequested(AppLanguageChoice.fr));
      await flush();
      expect(h.repository.calls, [AppLanguageChoice.fr]);
      expect(h.bloc.state.languageAcknowledgementRevision, 0);
      h.repository.response = user.copyWith(language: 'en');
      h.bloc.add(const AuthEvent.languageRefreshRequested());
      await flush();
      expect(h.repository.calls, hasLength(2));
      expect(h.bloc.state.languageAcknowledgementRevision, 0);
      h.repository.response = null;
      h.bloc.add(const AuthEvent.languageRefreshRequested());
      await flush();
      expect(h.bloc.state.acknowledgedLanguage, AppLanguageChoice.fr);
      await h.bloc.close();
    },
  );
}

class Repository implements IUserRepository {
  Repository(this.user);
  UserEntity user;
  final calls = <AppLanguageChoice>[];
  final guards = <bool Function()?>[];
  AppFailure? failure;
  AppFailure? fetchFailure;
  Completer<UserEntity>? pending;
  Completer<UserEntity>? fetchPending;
  Completer<void>? deletion;
  UserEntity? response;
  @override
  Future<UserEntity> updateLanguage(
    AppLanguageChoice language, {
    bool Function()? isSessionCurrent,
  }) async {
    calls.add(language);
    guards.add(isSessionCurrent);
    if (failure != null) throw failure!;
    return pending?.future ??
        response ??
        user.copyWith(language: language.code);
  }

  @override
  Future<UserEntity> fetchMe() async {
    if (fetchPending != null) return fetchPending!.future;
    if (fetchFailure != null) throw fetchFailure!;
    return user;
  }

  @override
  Future<UserEntity> updateTimezone(
    String timezone, {
    bool Function()? isSessionCurrent,
  }) async => user.copyWith(timezone: timezone);
  @override
  Future<void> deleteAccount() async {
    await deletion?.future;
  }
}

class Store implements SecureStore {
  final values = <String, String>{};
  Future<void> Function(String key)? beforeRead;
  Future<void> Function(String key)? beforeWrite;
  @override
  Future<String?> read(String key) async {
    await beforeRead?.call(key);
    return values[key];
  }

  @override
  Future<void> write(String key, String value) async {
    await beforeWrite?.call(key);
    values[key] = value;
  }

  @override
  Future<void> delete(String key) async => values.remove(key);
}

class AuthRepository implements IAuthRepository {
  @override
  Future<void> logout() async {}
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class PaymentRepository implements IPaymentRepository {
  @override
  Future<PaymentStateSnapshotEntity> getEntitlement() async =>
      const PaymentStateSnapshotEntity(
        entitlement: PaymentEntitlementEntity(plan: PaymentPlan.free),
      );
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class Harness {
  Harness(this.bloc, this.store, this.repository, this.secure);
  final AuthBloc bloc;
  final LocalAuthSessionStore store;
  final Repository repository;
  final Store secure;
  static Future<Harness> create({
    UserEntity initial = user,
    bool signedIn = true,
  }) async {
    final secure = Store();
    final store = LocalAuthSessionStore(secure);
    if (signedIn) {
      await store.save(
        accessToken: 'access',
        refreshToken: 'refresh',
        user: initial,
      );
    }
    final repository = Repository(initial);
    return Harness(
      AuthBloc(AuthRepository(), store, repository, PaymentRepository()),
      store,
      repository,
      secure,
    );
  }
}
