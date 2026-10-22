import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:integration_test/integration_test.dart';
import 'package:lifelight/app/router/app_router.dart';
import 'package:lifelight/app/router/routes.dart';
import 'package:lifelight/common/widgets/keys/app_bottom_nav_key.dart';
import 'package:lifelight/core/bloc/auth/auth_bloc.dart';
import 'package:lifelight/core/i18n/app_language_manager.dart';
import 'package:lifelight/core/identifiers/client_message_id_generator.dart';
import 'package:lifelight/core/analytics/noop_analytics_service.dart';
import 'package:lifelight/core/analytics/event_tracking_manager.dart';
import 'package:lifelight/core/theme/app_theme.dart';
import 'package:lifelight/domain/conversation/entities/conversation_accepted_seed.dart';
import 'package:lifelight/domain/conversation/entities/conversation_cache_entry.dart';
import 'package:lifelight/domain/conversation/entities/conversation_page.dart';
import 'package:lifelight/domain/conversation/entities/conversation_summary.dart';
import 'package:lifelight/domain/conversation/entities/create_conversation_input.dart';
import 'package:lifelight/domain/conversation/entities/send_message_result.dart';
import 'package:lifelight/domain/conversation/i_conversation_cache.dart';
import 'package:lifelight/domain/conversation/i_conversation_repository.dart';
import 'package:lifelight/domain/location/entities/location_coordinate.dart';
import 'package:lifelight/domain/location/entities/location_permission_state.dart';
import 'package:lifelight/domain/location/i_location_manager.dart';
import 'package:lifelight/domain/notification/entities/notification_page_entity.dart';
import 'package:lifelight/domain/notification/i_notification_repository.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/nav_conversation/conversation_compose/keys/conversation_compose_key.dart';
import 'package:lifelight/presentation/nav_conversation/conversation_detail/bloc/conversation_detail_bloc.dart';
import 'package:lifelight/presentation/nav_conversation/conversation_detail/conversation_detail_screen.dart';
import 'package:lifelight/presentation/nav_conversation/conversation_detail/keys/conversation_detail_key.dart';
import 'package:lifelight/presentation/nav_conversation/conversation_list/bloc/conversation_list_bloc.dart';
import 'package:lifelight/presentation/nav_conversation/conversation_list/keys/conversation_list_key.dart';
import 'package:lifelight/presentation/home_page_view.dart';
import 'package:lifelight/presentation/nav_journal/journal_list/bloc/journal_list_bloc.dart';
import 'package:lifelight/presentation/notification/cubit/notification_badge_cubit.dart';

import '../test/support/home_dependencies_fixture.dart';
import '../test/support/test_auth_bloc.dart';
import '../test/support/conversation_repository_test_stubs.dart';
import '../test/support/notification_repository_test_stubs.dart';

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('opens the composer from the empty conversation list', (
    tester,
  ) async {
    final journalRepository = InertJournalRepository();
    final router = GoRouter(
      navigatorKey: rootNavigatorKey,
      initialLocation: Routes.home,
      routes: [
        GoRoute(
          path: Routes.home,
          builder: (context, state) => MultiBlocProvider(
            providers: [
              BlocProvider<AuthBloc>(create: (_) => TestAuthBloc()),
              BlocProvider(create: (_) => JournalListBloc(journalRepository)),
              BlocProvider(
                create: (_) => ConversationListBloc(
                  _EmptyConversationRepository(),
                  _ConversationListCache(),
                  'user-1',
                )..add(const ConversationListEvent.started()),
              ),
              BlocProvider(
                create: (_) =>
                    NotificationBadgeCubit(_NotificationRepository())..load(),
              ),
            ],
            child: HomePageView(
              dependencies: homeDependenciesFixture(
                journalRepository: journalRepository,
              ),
            ),
          ),
        ),
        GoRoute(
          path: Routes.conversationDetail,
          // The draft id opens the detail route with no server-side
          // Conversation: the compose empty state renders in place.
          builder: (context, state) => MultiBlocProvider(
            providers: [
              // The composer gates its send action on a resolved entitlement.
              BlocProvider<AuthBloc>(
                create: (_) => TestAuthBloc.withQuota(remaining: 1, limit: 1),
              ),
              BlocProvider(
                create: (_) => ConversationDetailBloc(
                  _EmptyConversationRepository(),
                  _ConversationListCache(),
                  _LocationManager(),
                  AppLanguageManager()..updateLanguage('en'),
                  const _ClientMessageIdGenerator(),
                  EventTrackingManager(const NoopAnalyticsService()),
                  'user-1',
                )..add(const ConversationDetailEvent.draftStarted()),
              ),
            ],
            child: const ConversationDetailScreen(),
          ),
        ),
      ],
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(
      ScreenUtilPlusInit(
        designSize: const Size(390, 844),
        builder: (context, _) => MaterialApp.router(
          debugShowCheckedModeBanner: false,
          theme: AppTheme.vedic,
          locale: const Locale('en'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          routerConfig: router,
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(AppBottomNavKey.tab('ask')));
    await tester.pumpAndSettle();
    expect(find.byKey(ConversationListKey.screen), findsOneWidget);
    await _captureSuggestions(binding, 'conversation-list', 'general');
    _expectCenteredCategorySeparators(tester);
    final inboxTopics = find.byKey(ConversationComposeKey.topics);
    final initialInboxTopics = tester.getRect(inboxTopics);
    await tester.drag(
      find.byKey(ConversationListKey.scrollable),
      const Offset(0, -350),
    );
    await tester.pumpAndSettle();
    expect(tester.getRect(inboxTopics), initialInboxTopics);
    await _captureSuggestions(binding, 'conversation-list', 'general-scrolled');

    final compose = find.byKey(ConversationListKey.composeButton);
    await tester.ensureVisible(compose);
    await tester.tap(compose);
    await tester.pumpAndSettle();

    expect(find.byKey(ConversationDetailKey.screen), findsOneWidget);
    expect(find.byKey(ConversationComposeKey.content), findsOneWidget);
    _expectCenteredCategorySeparators(tester);
    final topics = find.byKey(ConversationComposeKey.topics);
    final initialTopics = tester.getRect(topics);
    await tester.drag(
      find.byKey(ConversationComposeKey.suggestionsScrollable),
      const Offset(0, -350),
    );
    await tester.pumpAndSettle();
    expect(tester.getRect(topics), initialTopics);
    await _captureSuggestions(
      binding,
      'conversation-draft',
      'general-scrolled',
    );
    await tester.tap(find.byKey(ConversationComposeKey.topic('love')));
    await tester.pump();
    expect(
      tester
          .widget<Text>(
            find.byKey(ConversationComposeKey.suggestionText('love.deepLove')),
          )
          .data,
      'What season of my life is most open to finding deep love?',
    );
    expect(
      tester
          .widget<Text>(
            find.byKey(ConversationComposeKey.suggestionText('love.deepLove')),
          )
          .style!
          .decoration,
      TextDecoration.none,
    );
    final underline = tester.widget<Container>(
      find.byKey(ConversationComposeKey.suggestionUnderline('love.deepLove')),
    );
    final border = (underline.decoration! as BoxDecoration).border! as Border;
    expect(border.bottom.style, BorderStyle.solid);
    final field = tester.getRect(
      find.byKey(ConversationComposeKey.questionField),
    );
    final send = tester.getRect(find.byKey(ConversationComposeKey.sendSurface));
    expect(send.height, lessThan(field.height));
    expect(send.center.dy, closeTo(field.center.dy, 0.5));
    await _captureSuggestions(binding, 'conversation-draft', 'love');
  });
}

Future<void> _captureSuggestions(
  IntegrationTestWidgetsFlutterBinding binding,
  String screen,
  String state,
) async {
  const revision = String.fromEnvironment(
    'EVIDENCE_STATE',
    defaultValue: 'after',
  );
  final timestamp = DateTime.now().toIso8601String().replaceAll(
    RegExp(r'[^0-9]'),
    '',
  );
  await binding.takeScreenshot(
    '$screen--$revision-$state--lifelight-qa-iphone-14-pro-max--en--vedic--$timestamp',
  );
}

void _expectCenteredCategorySeparators(WidgetTester tester) {
  const topics = ['general', 'self', 'love', 'social', 'work'];
  for (var index = 0; index < topics.length - 1; index++) {
    final before = tester.getRect(
      find.byKey(ConversationComposeKey.topicText(topics[index])),
    );
    final after = tester.getRect(
      find.byKey(ConversationComposeKey.topicText(topics[index + 1])),
    );
    final separator = tester.getRect(
      find.byKey(ConversationComposeKey.topicSeparator(topics[index])),
    );
    expect(
      separator.center.dx,
      closeTo((before.right + after.left) / 2, 0.5),
      reason: 'Separator after ${topics[index]} must bisect the label gap',
    );
  }
}

final class _EmptyConversationRepository
    with ConversationRepositoryTestStubs
    implements IConversationRepository {
  @override
  Future<ConversationPage> getConversations({
    String? after,
    int limit = 20,
  }) async => const ConversationPage(
    conversations: [],
    endCursor: null,
    hasNextPage: false,
  );

  @override
  Future<SendMessageResult> createConversation(CreateConversationInput input) =>
      throw UnimplementedError();
}

final class _NotificationRepository
    with NoopDeviceTokenRegistration
    implements INotificationRepository {
  @override
  Future<int> getUnreadCount() async => 0;

  @override
  Future<NotificationPageEntity> getFeed({
    int page = 1,
    int limit = INotificationRepository.defaultPageSize,
  }) => throw UnimplementedError();

  @override
  Future<void> markRead(String notificationId) => throw UnimplementedError();
}

final class _ConversationListCache implements IConversationCache {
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
  }) async => const [];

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

final class _LocationManager implements ILocationManager {
  @override
  Future<LocationCoordinate?> getLocationForMessage({
    String? ownerUserId,
  }) async => null;

  @override
  Future<LocationPermissionState> checkLocationPermission() async =>
      LocationPermissionState.whileInUse;

  @override
  Future<LocationPermissionState> ensureLocationPermission() async =>
      LocationPermissionState.whileInUse;

  @override
  Future<void> openLocationSettings() async {}

  @override
  Stream<LocationCoordinate> get positionUpdates => const Stream.empty();

  @override
  Future<void> dispose() async {}
}

final class _ClientMessageIdGenerator implements IClientMessageIdGenerator {
  const _ClientMessageIdGenerator();

  @override
  String generate() => '550e8400-e29b-41d4-a716-446655440000';
}
