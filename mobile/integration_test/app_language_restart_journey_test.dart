import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:integration_test/integration_test.dart';
import 'package:lifelight/app/app.dart';
import 'package:lifelight/app/router/app_router.dart';
import 'package:lifelight/app/router/routes.dart';
import 'package:lifelight/common/widgets/bottom_nav/app_bottom_nav.dart';
import 'package:lifelight/common/widgets/keys/app_bottom_nav_key.dart';
import 'package:lifelight/core/bloc/app_language/app_language_bloc.dart';
import 'package:lifelight/core/bloc/auth/auth_bloc.dart';
import 'package:lifelight/core/storage/secure_store.dart';
import 'package:lifelight/core/i18n/app_language_manager.dart';
import 'package:lifelight/domain/conversation/entities/conversation_cache_entry.dart';
import 'package:lifelight/domain/conversation/entities/conversation_accepted_seed.dart';
import 'package:lifelight/domain/conversation/entities/conversation_summary.dart';
import 'package:lifelight/domain/conversation/entities/conversation_page.dart';
import 'package:lifelight/domain/conversation/entities/create_conversation_input.dart';
import 'package:lifelight/domain/conversation/entities/send_message_result.dart';
import 'package:lifelight/domain/conversation/i_conversation_cache.dart';
import 'package:lifelight/domain/conversation/i_conversation_repository.dart';
import 'package:lifelight/presentation/home_page_view.dart';
import 'package:lifelight/presentation/nav_conversation/conversation_list/bloc/conversation_list_bloc.dart';
import 'package:lifelight/presentation/nav_home/keys/home_key.dart';
import 'package:lifelight/presentation/nav_journal/journal_list/bloc/journal_list_bloc.dart';
import 'package:lifelight/presentation/nav_profile/keys/nav_profile_key.dart';
import 'package:lifelight/presentation/notification/cubit/notification_badge_cubit.dart';

import '../test/support/conversation_repository_test_stubs.dart';
import '../test/support/fake_transit_repository.dart';
import '../test/support/home_dependencies_fixture.dart';
import 'package:lifelight/data/auth/datasources/local_auth_session_store.dart';
import 'package:lifelight/domain/auth/entities/user_entity.dart';
import 'package:lifelight/domain/auth/entities/social_auth_provider.dart';
import 'package:lifelight/domain/auth/i_auth_repository.dart';
import 'package:lifelight/domain/payment/i_payment_repository.dart';
import 'package:lifelight/domain/payment/entities/payment_state_snapshot_entity.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets(
    'Profile language change reloads Home while retaining the session',
    (tester) async {
      final store = _MemoryStore();
      final languageBloc = AppLanguageBloc(store);
      final authBloc = _JourneyAuthBloc();
      final manager = AppLanguageManager();
      final transits = FakeTransitRepository();
      final journal = InertJournalRepository();
      final conversations = _EmptyConversations();
      final ready = languageBloc.stream.firstWhere(
        (state) => state is AppLanguageReady,
      );
      languageBloc.add(const AppLanguageEvent.initialRequested());
      await ready;
      final router = GoRouter(
        navigatorKey: rootNavigatorKey,
        initialLocation: Routes.home,
        routes: [
          ShellRoute(
            builder: (context, state, child) => MultiBlocProvider(
              providers: [
                BlocProvider<ConversationListBloc>(
                  lazy: false,
                  create: (_) => ConversationListBloc(
                    conversations,
                    _EmptyCache(),
                    'test-user',
                  )..add(const ConversationListEvent.started()),
                ),
                BlocProvider<NotificationBadgeCubit>(
                  create: (_) =>
                      NotificationBadgeCubit(InertNotificationRepository()),
                ),
                BlocProvider<JournalListBloc>(
                  create: (_) => JournalListBloc(journal),
                ),
              ],
              child: child,
            ),
            routes: [
              GoRoute(
                path: Routes.home,
                builder: (context, state) => HomePageView(
                  user: authBloc.state.user,
                  dependencies: homeDependenciesFixture(
                    journalRepository: journal,
                    transitRepository: transits,
                  ),
                ),
              ),
            ],
          ),
        ],
      );
      addTearDown(router.dispose);
      addTearDown(languageBloc.close);
      addTearDown(authBloc.close);

      await tester.pumpWidget(
        LifelightApp(
          authBloc: authBloc,
          appLanguageBloc: languageBloc,
          appLanguageManager: manager,
          routerConfig: router,
        ),
      );
      await tester.pumpAndSettle();
      final startupEvents = authBloc.dispatchedEvents
          .whereType<AuthStartupRequested>()
          .length;
      final userId = authBloc.state.user!.id;
      expect(transits.upcomingLanguages, ['en']);
      final homeBefore = tester
          .widget<PageView>(find.byKey(HomeKey.content))
          .controller!;

      await tester.tap(
        find.byKey(AppBottomNavKey.tab(AppBottomNavDestination.profile.name)),
      );
      await tester.pumpAndSettle();
      await tester.ensureVisible(
        find.byKey(NavProfileKey.languagePreferenceTile),
      );
      await tester.tap(find.byKey(NavProfileKey.languagePreferenceTile));
      await tester.pumpAndSettle();
      expect(
        find.byKey(NavProfileKey.languageSelectionIndicator('en')),
        findsOneWidget,
      );
      await tester.tap(find.byKey(NavProfileKey.languageOption('vi')));
      await tester.pumpAndSettle();

      expect(find.byKey(NavProfileKey.languageSheet), findsNothing);
      expect(
        tester.widget<PageView>(find.byKey(HomeKey.content)).controller,
        isNot(same(homeBefore)),
      );
      expect(
        tester.widget<PageView>(find.byKey(HomeKey.content)).controller!.page,
        0,
      );
      expect(transits.upcomingLanguages.last, 'vi');
      expect(conversations.loads, greaterThan(1));
      expect(manager.languageCode, 'vi');
      expect(store.values[AppLanguageBloc.cacheKey], 'vi');
      expect(store.values['retained-data'], 'saved');
      expect(authBloc.state.user!.id, userId);
      expect(
        authBloc.dispatchedEvents.whereType<AuthStartupRequested>().length,
        startupEvents,
      );
      expect(router.canPop(), isFalse);
      if (const bool.fromEnvironment('CAPTURE_LOCALE_UI')) {
        final timestamp = DateTime.now()
            .toUtc()
            .toIso8601String()
            .replaceAll('-', '')
            .replaceAll(':', '')
            .replaceFirst('T', '-')
            .substring(0, 15);
        await IntegrationTestWidgetsFlutterBinding.instance.takeScreenshot(
          'home--after-language-restart--iphone-14-pro-max--vi--western--$timestamp',
        );
      }

      await tester.tap(
        find.byKey(AppBottomNavKey.tab(AppBottomNavDestination.profile.name)),
      );
      await tester.pumpAndSettle();
      await tester.ensureVisible(
        find.byKey(NavProfileKey.languagePreferenceTile),
      );
      await tester.tap(find.byKey(NavProfileKey.languagePreferenceTile));
      await tester.pumpAndSettle();
      expect(
        find.byKey(NavProfileKey.languageSelectionIndicator('vi')),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
    },
  );
}

final class _JourneyAuthBloc extends AuthBloc {
  _JourneyAuthBloc()
    : super(
        _AuthRepository(),
        LocalAuthSessionStore(_MemoryStore()),
        InertUserRepository(),
        _PaymentRepository(),
      ) {
    emit(
      const AuthState.authenticated(
        UserEntity(
          id: 'test-user',
          isNewUser: false,
          hasCompletedOnboarding: true,
          language: 'en',
        ),
      ),
    );
  }

  final dispatchedEvents = <AuthEvent>[];

  @override
  void add(AuthEvent event) {
    if (event is AuthStartupRequested) {
      dispatchedEvents.add(event);
      return;
    }
    dispatchedEvents.add(event);
    super.add(event);
  }
}

final class _AuthRepository implements IAuthRepository {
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
  }) => throw UnimplementedError();
}

final class _PaymentRepository implements IPaymentRepository {
  @override
  Future<PaymentStateSnapshotEntity> getEntitlement() async =>
      const PaymentStateSnapshotEntity(
        entitlement: PaymentEntitlementEntity(plan: PaymentPlan.free),
      );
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

final class _MemoryStore implements SecureStore {
  final values = <String, String>{
    AppLanguageBloc.cacheKey: 'en',
    'retained-data': 'saved',
  };
  @override
  Future<void> delete(String key) async => values.remove(key);
  @override
  Future<String?> read(String key) async => values[key];
  @override
  Future<void> write(String key, String value) async => values[key] = value;
}

final class _EmptyConversations
    with ConversationRepositoryTestStubs
    implements IConversationRepository {
  int loads = 0;
  @override
  Future<ConversationPage> getConversations({
    String? after,
    int limit = 20,
  }) async {
    loads++;
    return const ConversationPage(
      conversations: [],
      endCursor: null,
      hasNextPage: false,
    );
  }

  @override
  Future<SendMessageResult> createConversation(CreateConversationInput input) =>
      throw UnimplementedError();
}

final class _EmptyCache implements IConversationCache {
  @override
  Future<void> clearOwner({required String ownerUserId}) async {}
  @override
  Future<ConversationCacheEntry?> readConversation({
    required String ownerUserId,
    required String conversationId,
  }) async => null;
  @override
  Future<List<ConversationCacheEntry>> readRecent({
    required String ownerUserId,
  }) async => [];
  @override
  Future<void> upsert({
    required String ownerUserId,
    required ConversationCacheEntry entry,
  }) async {}
  @override
  Future<void> upsertSummaries({
    required String ownerUserId,
    required List<ConversationSummary> summaries,
  }) async {}
  @override
  Future<void> upsertAcceptedSeed({
    required String ownerUserId,
    required ConversationAcceptedSeed seed,
    required DateTime updatedAt,
  }) async {}
}
