import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:lifelight/app/router/routes.dart';
import 'package:lifelight/common/scaffold/app_scaffold.dart';
import 'package:lifelight/core/analytics/event_tracking_manager.dart';
import 'package:lifelight/core/analytics/noop_analytics_service.dart';
import 'package:lifelight/core/bloc/auth/auth_bloc.dart';
import 'package:lifelight/core/identifiers/client_message_id_generator.dart';
import 'package:lifelight/core/theme/app_theme.dart';
import 'package:lifelight/data/notification/models/responses/notification_response.dart';
import 'package:lifelight/domain/astrology/entities/astrology_mode.dart';
import 'package:lifelight/domain/auth/entities/user_entity.dart';
import 'package:lifelight/domain/conversation/entities/conversation_cache_entry.dart';
import 'package:lifelight/domain/conversation/entities/conversation_page.dart';
import 'package:lifelight/domain/conversation/entities/conversation_summary.dart';
import 'package:lifelight/domain/conversation/entities/create_conversation_input.dart';
import 'package:lifelight/domain/conversation/entities/send_message_result.dart';
import 'package:lifelight/domain/conversation/i_conversation_cache.dart';
import 'package:lifelight/domain/conversation/i_conversation_repository.dart';
import 'package:lifelight/domain/notification/entities/notification_entity.dart';
import 'package:lifelight/domain/notification/entities/notification_page_entity.dart';
import 'package:lifelight/domain/notification/i_notification_repository.dart';
import 'package:lifelight/domain/core/failures/app_failure.dart';
import 'package:lifelight/domain/core/failures/app_failure_reason.dart';
import 'package:lifelight/domain/payment/entities/payment_state_snapshot_entity.dart';
import 'package:lifelight/domain/payment/i_payment_repository.dart';
import 'package:lifelight/domain/synastry/entities/synastry_profile.dart';
import 'package:lifelight/domain/synastry/entities/synastry_stream_event.dart';
import 'package:lifelight/domain/synastry/entities/synastry_turn.dart';
import 'package:lifelight/domain/synastry/entities/synastry_turn_page.dart';
import 'package:lifelight/domain/synastry/i_synastry_repository.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/nav_conversation/conversation_detail/bloc/conversation_detail_bloc.dart';
import 'package:lifelight/presentation/nav_conversation/conversation_detail/conversation_detail_screen.dart';
import 'package:lifelight/presentation/nav_conversation/conversation_detail/conversation_draft_args.dart';
import 'package:lifelight/presentation/nav_conversation/conversation_list/bloc/conversation_list_bloc.dart';
import 'package:lifelight/presentation/nav_conversation/conversation_list/conversation_list_arrival.dart';
import 'package:lifelight/presentation/nav_conversation/conversation_list/conversation_list_screen.dart';
import 'package:lifelight/presentation/nav_home/keys/home_key.dart';
import 'package:lifelight/presentation/notification/notification_navigation_service.dart';
import 'package:lifelight/presentation/notification/bloc/notification_list_bloc.dart';
import 'package:lifelight/presentation/notification/notification_screen.dart';
import 'package:lifelight/presentation/synastry/bloc/synastry_letters_bloc.dart';
import 'package:lifelight/presentation/synastry/bloc/synastry_reading_flow_bloc.dart';
import 'package:lifelight/presentation/synastry/cubit/synastry_reading_tab_cubit.dart';
import 'package:lifelight/presentation/synastry/synastry_reading_screen.dart';
import 'package:lifelight/presentation/synastry/synastry_sealed_envelope_screen.dart';
import 'package:lifelight/presentation/synastry/synastry_letters_screen.dart';

import 'conversation_location_test_doubles.dart';
import 'conversation_repository_test_stubs.dart';
import 'fake_transit_api.dart';
import 'test_auth_bloc.dart';

/// One deterministic fixture reused by widget, device and render journeys.
NotificationEntity notificationActionFixture(
  NotificationType type,
  String locale,
  AstrologyMode mode,
) {
  final planet = locale == 'vi'
      ? mode == AstrologyMode.vedic
            ? 'Mộc Tinh'
            : 'Sao Mộc'
      : mode == AstrologyMode.vedic
      ? 'Guru'
      : 'Jupiter';
  final question = locale == 'vi'
      ? 'Tôi nên chuẩn bị gì cho giai đoạn $planet sắp tới?'
      : 'How can I prepare for my upcoming $planet period?';
  final card = FakeTransitApi.upcomingCardJson()
    ..['title'] = locale == 'vi'
        ? 'Sự ổn định trong công việc'
        : 'Steady work, lasting results'
    ..['narrative'] = locale == 'vi'
        ? 'Hãy tập trung vào những thay đổi nhỏ trong công việc và chăm sóc bản thân. Sự kiên nhẫn giúp bạn xây dựng một nền tảng bền vững.'
        : 'Focus on small changes at work and take care of yourself. Patience helps you build a lasting foundation.'
    ..['astroNote'] = locale == 'vi'
        ? 'Thổ Tinh đi qua nhà thứ mười hai trong giai đoạn Mặt Trăng–Thổ Tinh của bạn.'
        : 'Saturn transits your 12th house in Pisces during your Moon–Saturn period.'
    ..['chatQuestions'] = [question]
    ..['narrativeWindow'] = {
      'startAtUtc': '2026-12-02T00:00:00Z',
      'startAtLocal': '2026-12-02T07:00:00+07:00',
      'endAtUtc': '2026-12-09T00:00:00Z',
      'endAtLocal': '2026-12-09T07:00:00+07:00',
      'precision': 'computed-transition',
      'role': 'transition',
    };
  final action = switch (type) {
    NotificationType.askAnswered => {
      'type': 'letters',
      'conversationId': 'sealed-ask',
    },
    NotificationType.synastryAnswered => {
      'type': 'synastry_letters',
      'turnId': 'sealed-synastry',
    },
    NotificationType.dashaUpcoming => {
      'type': 'ask_prefill',
      'question': question,
      'mode': mode.wireValue,
    },
    NotificationType.upcomingEvent => {
      'type': 'transit_detail',
      'mode': mode.wireValue,
      'transitSnapshot': card,
    },
    _ => throw ArgumentError.value(type),
  };
  return NotificationResponse.fromJson({
    'id': 'fixture-notification',
    'type': type.wireValue,
    'title': 'Controlled notice',
    'body': 'Controlled fixture',
    'created_at': '2026-10-13T00:00:00Z',
    'data': {
      'action': {'version': 1, ...action},
    },
  }).toEntity();
}

/// Mounts real feature screens and BLoCs; external repositories stay controlled.
Future<NotificationActionJourneyHarness> pumpNotificationActionJourney(
  WidgetTester tester, {
  required NotificationType type,
  String locale = 'en',
  AstrologyMode mode = AstrologyMode.vedic,
  AstrologyMode? currentMode,
  Key? captureKey,
  bool lookupFailure = false,
  bool showFeed = false,
  SynastryTurnStatus? synastryStatus,
  bool synastryOpenFailure = false,
}) async {
  tester.view
    ..physicalSize = const Size(430, 932)
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  var original = notificationActionFixture(type, locale, mode);
  if (synastryStatus != null) {
    original = original.copyWith(data: {'status': synastryStatus.wireValue});
  }
  final now = DateTime.now();
  final notice = showFeed
      ? original.copyWith(
          title: locale == 'vi'
              ? 'Giai đoạn mới đang tới'
              : 'A new period is approaching',
          body: original.action!.question!,
          createdAt: now.subtract(const Duration(days: 7)),
          sentAt: now.subtract(const Duration(hours: 1)),
          readAt: now,
        )
      : original;
  final notifications = _Notifications(notice, lookupFailure: lookupFailure);
  final conversations = JourneyConversations();
  final synastry = JourneySynastry(mode)
    ..openFailure = synastryOpenFailure
    ..status = synastryStatus ?? SynastryTurnStatus.answeredSealed;
  final cache = _Cache();
  final auth = TestAuthBloc(
    user: UserEntity(
      id: 'test-user',
      isNewUser: false,
      hasCompletedOnboarding: true,
      language: 'en',
      timezone: 'Asia/Ho_Chi_Minh',
      mode: currentMode,
    ),
    paymentState: _quota,
    paymentRepository: _Payments(),
  );
  final list = ConversationListBloc(conversations, cache, 'fixture-owner')
    ..add(const ConversationListEvent.started());
  final router = GoRouter(
    initialLocation: showFeed ? Routes.notifications : Routes.home,
    routes: [
      ShellRoute(
        builder: (_, _, child) => MultiBlocProvider(
          providers: [
            BlocProvider<AuthBloc>.value(value: auth),
            BlocProvider<ConversationListBloc>.value(value: list),
          ],
          child: child,
        ),
        routes: [
          GoRoute(
            path: Routes.notifications,
            builder: (_, _) => BlocProvider(
              create: (_) =>
                  NotificationListBloc(notifications)
                    ..add(const NotificationListEvent.started()),
              child: const NotificationScreen(),
            ),
          ),
          GoRoute(
            path: Routes.home,
            builder: (_, _) => const Scaffold(key: HomeKey.screen),
          ),
          GoRoute(
            path: Routes.conversationHistory,
            builder: (_, state) => RefreshConversationListOnArrival(
              arrival: state.extra is ConversationListArrival
                  ? state.extra! as ConversationListArrival
                  : null,
              child: const AppScaffold(
                title: '',
                hasAppBar: false,
                paddingAll: EdgeInsets.zero,
                body: ConversationListScreen(),
              ),
            ),
          ),
          GoRoute(
            path: Routes.conversationDetail,
            builder: (_, state) {
              final args = state.extra is ConversationDraftArgs
                  ? state.extra! as ConversationDraftArgs
                  : const ConversationDraftArgs();
              return BlocProvider(
                create: (_) =>
                    ConversationDetailBloc(
                      conversations,
                      cache,
                      FakeLocationManager(testCoordinate()),
                      testLanguageManager(locale),
                      const UuidClientMessageIdGenerator(),
                      EventTrackingManager(const NoopAnalyticsService()),
                      'fixture-owner',
                    )..add(
                      ConversationDetailEvent.draftStarted(
                        transit: args.transit,
                        quote: args.quote,
                        mode: args.mode,
                      ),
                    ),
                child: ConversationDetailScreen(initialMessage: args.question),
              );
            },
          ),
          ShellRoute(
            builder: (_, _, child) => BlocProvider(
              create: (_) => SynastryReadingFlowBloc(synastry),
              child: child,
            ),
            routes: [
              GoRoute(
                path: Routes.synastryResult,
                builder: (context, state) => SynastrySealedEnvelopeScreen(
                  turnId: state.pathParameters['turnId']!,
                  onOpened: (turn) => context.pushReplacement(
                    Routes.synastryReading,
                    extra: SynastryReadingArgs(turn: turn),
                  ),
                ),
              ),
              GoRoute(
                path: Routes.synastryReadingLaunch,
                builder: (_, state) => SynastryReadingLaunchScreen(
                  turnId: state.pathParameters['turnId']!,
                  loadTurn: synastry.getTurn,
                ),
              ),
              GoRoute(
                path: Routes.synastryReading,
                builder: (_, state) => BlocProvider(
                  create: (_) => SynastryReadingTabCubit(),
                  child: SynastryReadingScreen(
                    turn: (state.extra! as SynastryReadingArgs).turn,
                  ),
                ),
              ),
            ],
          ),
          GoRoute(
            path: Routes.synastryLetters,
            builder: (_, state) => BlocProvider(
              create: (_) => SynastryLettersBloc(synastry)
                ..add(
                  SynastryLettersEvent.started(
                    turnId: state.uri.queryParameters['turnId'],
                  ),
                ),
              child: const SynastryLettersScreen(),
            ),
          ),
        ],
      ),
    ],
  );
  addTearDown(() async {
    router.dispose();
    await list.close();
    await auth.close();
  });
  await tester.pumpWidget(
    ScreenUtilPlusInit(
      designSize: const Size(390, 844),
      builder: (_, _) => MaterialApp.router(
        debugShowCheckedModeBanner: false,
        theme: (currentMode ?? mode) == AstrologyMode.vedic
            ? AppTheme.vedic
            : AppTheme.western,
        locale: Locale(locale),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        routerConfig: router,
        builder: captureKey == null
            ? null
            : (_, child) => RepaintBoundary(key: captureKey, child: child),
      ),
    ),
  );
  await tester.pumpAndSettle();
  final navigation = NotificationNavigationService(notifications);
  final returned = Completer<void>();
  if (!showFeed) {
    final following = navigation
        .followPushData(tester.element(find.byKey(HomeKey.screen)), {
          'type': type.wireValue,
          'notificationId': notice.id,
        })
        .whenComplete(returned.complete);
    if (lookupFailure || type == NotificationType.synastryAnswered) {
      unawaited(following);
    } else {
      await following;
    }
  }
  await tester.pumpAndSettle();
  return NotificationActionJourneyHarness(
    router,
    navigation,
    notice,
    conversations,
    synastry,
    auth,
    returned,
  );
}

final class NotificationActionJourneyHarness {
  NotificationActionJourneyHarness(
    this.router,
    this.navigation,
    this.notice,
    this.conversations,
    this.synastry,
    this.auth,
    this.returned,
  );
  final GoRouter router;
  final NotificationNavigationService navigation;
  final NotificationEntity notice;
  final JourneyConversations conversations;
  final JourneySynastry synastry;
  final TestAuthBloc auth;
  final Completer<void> returned;
}

final class _Notifications implements INotificationRepository {
  _Notifications(this.notice, {this.lookupFailure = false});
  final NotificationEntity notice;
  final bool lookupFailure;
  @override
  Future<NotificationEntity> getNotification(String notificationId) async {
    if (lookupFailure) {
      throw const AppFailure(AppFailureReason.resourceNotFound);
    }
    return notice;
  }

  @override
  Future<NotificationPageEntity> getFeed({
    int page = 1,
    int limit = 20,
  }) async =>
      NotificationPageEntity(notifications: [notice], hasNextPage: false);
  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

final class JourneyConversations
    with ConversationRepositoryTestStubs
    implements IConversationRepository {
  int listCalls = 0;
  int creates = 0;
  final createdInputs = <CreateConversationInput>[];
  int reads = 0;
  @override
  Future<ConversationPage> getConversations({
    String? after,
    int limit = 20,
  }) async {
    listCalls++;
    return ConversationPage(
      conversations: [
        ConversationSummary(
          id: 'sealed-ask',
          title: 'How can I find my next direction?',
          latestMessagePreview: '',
          latestGenerationStatus: ConversationGenerationStatus.completed,
          hasUnreadReply: true,
          lastMessageAt: DateTime.utc(2026, 10, 13),
          createdAt: DateTime.utc(2026, 10, 12),
        ),
      ],
      endCursor: null,
      hasNextPage: false,
    );
  }

  @override
  Future<SendMessageResult> createConversation(CreateConversationInput input) {
    creates++;
    createdInputs.add(input);
    throw const AppFailure(AppFailureReason.network);
  }

  @override
  Future<void> markConversationRead(
    String conversationId,
    String assistantMessageId,
  ) async => reads++;
}

final class JourneySynastry implements ISynastryRepository {
  JourneySynastry(this.mode);
  final AstrologyMode mode;
  int opens = 0;
  int turnReads = 0;
  Completer<void>? turnGate;
  AppFailure? turnFailure;
  bool openFailure = false;
  SynastryTurnStatus status = SynastryTurnStatus.answeredSealed;
  @override
  Future<List<SynastryProfile>> getProfiles() async => [];
  @override
  Future<SynastryTurnPage> getTurns({int page = 1, int limit = 20}) async =>
      SynastryTurnPage(
        turns: [
          SynastryTurn(
            id: 'sealed-synastry',
            profileId: 'fixture-pair',
            relationshipIntent: SynastryRelationshipIntent.love,
            astrologyMode: mode,
            dashaWindowPreset: SynastryWindowPreset.threeYears,
            status: SynastryTurnStatus.answeredSealed,
            createdAt: DateTime.utc(2026, 10, 13),
          ),
        ],
        hasNextPage: false,
      );
  @override
  Future<SynastryTurn> getTurn(String turnId) async {
    turnReads++;
    if (turnGate case final gate?) await gate.future;
    if (turnFailure case final failure?) throw failure;
    return SynastryTurn(
      id: turnId,
      profileId: 'fixture-pair',
      relationshipIntent: SynastryRelationshipIntent.love,
      astrologyMode: mode,
      dashaWindowPreset: SynastryWindowPreset.threeYears,
      status: status,
      createdAt: DateTime.utc(2026, 10, 13),
    );
  }

  @override
  Future<SynastryTurn> openTurn(String turnId) async {
    opens++;
    if (openFailure) throw const AppFailure(AppFailureReason.network);
    return SynastryTurn(
      id: turnId,
      profileId: 'fixture-pair',
      relationshipIntent: SynastryRelationshipIntent.love,
      astrologyMode: mode,
      dashaWindowPreset: SynastryWindowPreset.threeYears,
      status: status,
      createdAt: DateTime.utc(2026, 10, 13),
      contentAccess: status == SynastryTurnStatus.answeredLocked
          ? SynastryContentAccess.locked
          : SynastryContentAccess.full,
      resultText: status == SynastryTurnStatus.answeredLocked
          ? null
          : 'A controlled reading that was already opened.',
    );
  }

  @override
  Stream<SynastryStreamEvent> streamTurn(String turnId, {int after = 0}) =>
      Stream.value(SynastryDoneStreamEvent(sequence: 1, turnId: turnId));

  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

final class _Cache implements IConversationCache {
  @override
  Future<List<ConversationCacheEntry>> readRecent({
    required String ownerUserId,
  }) async => [];
  @override
  Future<void> upsertSummaries({
    required String ownerUserId,
    required List<ConversationSummary> summaries,
  }) async {}
  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

const _quota = PaymentStateSnapshotEntity(
  entitlement: PaymentEntitlementEntity(plan: PaymentPlan.free),
  conversationQuota: ConversationQuotaEntity(remaining: 1, limit: 1),
);

final class _Payments implements IPaymentRepository {
  @override
  Future<PaymentStateSnapshotEntity> getEntitlement() async => _quota;

  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}
