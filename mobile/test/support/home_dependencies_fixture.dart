import 'package:flutter/material.dart';
import 'package:astara/domain/user/entities/app_language_choice.dart';
import 'package:astara/core/analytics/noop_analytics_service.dart';
import 'package:astara/core/bloc/user_profile/user_profile_bloc.dart';
import 'package:astara/domain/astrology/entities/astrology_mode.dart';
import 'package:astara/domain/auth/entities/interpretation_preferences.dart';
import 'package:astara/domain/auth/entities/user_entity.dart';
import 'package:astara/domain/interpretation/entities/interpretation.dart';
import 'package:astara/domain/interpretation/entities/interpretation_stream_event.dart';
import 'package:astara/domain/interpretation/i_interpretation_repository.dart';
import 'package:astara/domain/auth/entities/social_auth_provider.dart';
import 'package:astara/domain/journal/entities/journal_calendar_day.dart';
import 'package:astara/domain/journal/entities/journal_entry.dart';
import 'package:astara/domain/journal/entities/journal_entry_page.dart';
import 'package:astara/domain/journal/entities/journal_pin_status.dart';
import 'package:astara/domain/journal/i_journal_repository.dart';
import 'package:astara/domain/astrology/i_life_map_chart_repository.dart';
import 'package:astara/domain/calendar/i_calendar_repository.dart';
import 'package:astara/domain/notification/entities/notification_page_entity.dart';
import 'package:astara/domain/notification/entities/notification_permission_state.dart';
import 'package:astara/domain/notification/i_notification_permission_manager.dart';
import 'package:astara/domain/notification/i_notification_repository.dart';
import 'package:astara/domain/onboarding/entities/birth_place_entity.dart';
import 'package:astara/domain/onboarding/entities/onboarding_options.dart';
import 'package:astara/domain/onboarding/i_birth_place_repository.dart';
import 'package:astara/domain/rectification/i_rectification_repository.dart';
import 'package:astara/domain/synastry/entities/synastry_profile.dart';
import 'package:astara/domain/synastry/entities/synastry_stream_event.dart';
import 'package:astara/domain/synastry/entities/synastry_turn.dart';
import 'package:astara/domain/synastry/entities/synastry_turn_page.dart';
import 'package:astara/domain/synastry/entities/synastry_wallet.dart';
import 'package:astara/domain/synastry/i_synastry_repository.dart';
import 'package:astara/domain/transit/i_transit_repository.dart';
import 'package:astara/domain/transit/i_upcoming_transit_cache.dart';
import 'package:astara/domain/user/i_interpretation_preferences_repository.dart';
import 'package:astara/domain/user/i_user_repository.dart';
import 'package:astara/presentation/home_dependencies.dart';
import 'package:astara/presentation/astara_3d/astara_3d_screen.dart';
import 'package:astara/presentation/astara_3d/model/astara_3d_chart.dart';
import 'package:astara/presentation/astara_3d/model/astara_3d_timeline.dart';
import 'package:astara/domain/conversation/i_conversation_repository.dart';
import 'package:astara/domain/conversation/entities/conversation_page.dart';
import 'package:astara/domain/conversation/entities/create_conversation_input.dart';
import 'package:astara/domain/conversation/entities/send_message_result.dart';
import 'package:astara/domain/location/i_location_manager.dart';
import 'package:astara/presentation/nav_conversation/conversation_ask/cubit/conversation_ask_cubit.dart';
import 'package:astara/presentation/nav_calendar/cubit/calendar_muhurta_cubit.dart';
import 'package:astara/presentation/nav_calendar/cubit/calendar_month_cubit.dart';
import 'package:astara/presentation/nav_home/cubit/home_upcoming_transits_cubit.dart';
import 'package:astara/presentation/nav_home/bloc/interpretation_deep_dive/interpretation_deep_dive_bloc.dart';
import 'package:astara/presentation/nav_home/bloc/lifemap_chart_bloc/lifemap_chart_bloc.dart';
import 'package:astara/presentation/nav_profile/widgets/settings/bloc/interpretation_preferences_bloc.dart';
import 'package:astara/presentation/notification/cubit/notification_status_cubit.dart';
import 'package:astara/presentation/onboarding/bloc/address_search_bloc/address_search_bloc.dart';
import 'package:astara/presentation/rectification/bloc/rectification_entry_cubit/rectification_entry_cubit.dart';
import 'package:astara/presentation/synastry/bloc/synastry_workflow_bloc.dart';

import 'conversation_location_test_doubles.dart';
import 'conversation_repository_test_stubs.dart';
import 'fake_calendar_repository.dart';
import 'fake_rectification_repository.dart';
import 'fake_lifemap_chart_repository.dart';
import 'fake_transit_repository.dart';
import 'fake_upcoming_transit_cache.dart';
import 'notification_repository_test_stubs.dart';

/// Builds the [HomeDependencies] a test mounts `HomePageView` with, standing
/// in for `app_router.dart`'s composition boundary.
///
/// Every repository defaults to an inert stand-in, so a suite supplies only
/// the ones it asserts on. This is what replaces registering the same eight
/// types into the one global `GetIt` and resetting it between tests: the
/// dependencies belong to the widget under test, not to the process.
HomeDependencies homeDependenciesFixture({
  /// Required: Home holds the journal lease across the whole visit, so a
  /// suite that mounts it has to say which repository answers keepalive/lock.
  required IJournalRepository journalRepository,
  IRectificationRepository? rectificationRepository,
  ITransitRepository? transitRepository,
  IInterpretationRepository? interpretationRepository,
  INotificationRepository? notificationRepository,
  INotificationPermissionManager? notificationPermissionManager,
  IUserRepository? userRepository,
  ISynastryRepository? synastryRepository,
  IBirthPlaceRepository? birthPlaceRepository,
  IInterpretationPreferencesRepository? preferencesRepository,
  ILifeMapChartRepository? lifeMapChartRepository,
  IUpcomingTransitCache? upcomingTransitCache,
  ICalendarRepository? calendarRepository,
  IConversationRepository? conversationRepository,
  ILocationManager? locationManager,
  bool forceLocalizedRefresh = false,
  Astara3dSceneBuilder? astara3dSceneBuilder,
}) {
  final notifications = notificationRepository ?? InertNotificationRepository();
  final transits = transitRepository ?? FakeTransitRepository();
  final interpretations =
      interpretationRepository ?? InertInterpretationRepository();

  return HomeDependencies(
    createConversationAsk: () => ConversationAskCubit(
      conversationRepository ?? _InertConversationRepository(),
      locationManager ?? FakeLocationManager(testCoordinate()),
    ),
    createNotificationStatus: () => NotificationStatusCubit(
      notificationPermissionManager ?? GrantedNotificationPermissionManager(),
      notifications,
    ),
    createUpcomingTransits: () => HomeUpcomingTransitsCubit(
      transits,
      upcomingTransitCache ?? FakeUpcomingTransitCache(),
    ),
    createCalendarMonth: () =>
        CalendarMonthCubit(calendarRepository ?? FakeCalendarRepository()),
    createCalendarMuhurta: () => CalendarMuhurtaCubit(
      calendarRepository ?? FakeCalendarRepository(),
      FakeLocationManager(testCoordinate()),
    ),
    createDeepDive: (domain) => InterpretationDeepDiveBloc(
      interpretations,
      domain,
      const NoopAnalyticsService(),
    ),
    createRectificationEntry: () => RectificationEntryCubit(
      rectificationRepository ?? FakeRectificationRepository(),
    ),
    createSynastryWorkflow: () =>
        SynastryWorkflowBloc(synastryRepository ?? InertSynastryRepository()),
    createAddressSearch: () =>
        AddressSearchBloc(birthPlaceRepository ?? InertBirthPlaceRepository()),
    createUserProfile: () =>
        UserProfileBloc(userRepository ?? InertUserRepository()),
    createInterpretationPreferences: () => InterpretationPreferencesBloc(
      preferencesRepository ?? InertPreferencesRepository(),
      const NoopAnalyticsService(),
    ),
    createLifeMapChart: () => LifeMapChartBloc(
      lifeMapChartRepository ?? FakeLifeMapChartRepository(),
    ),
    astara3dSceneBuilder: astara3dSceneBuilder ?? _testAstara3dSceneBuilder,
    journalRepository: journalRepository,
    forceLocalizedRefresh: forceLocalizedRefresh,
  );
}

Widget _testAstara3dSceneBuilder(
  BuildContext context, {
  required bool isActive,
  required bool isExploring,
  required Astara3dChart chart,
  required Astara3dTimeline timeline,
  required int positionMilliseconds,
  required String? selectedTargetId,
  required ValueChanged<String> onSelection,
  required ValueChanged<Object> onError,
}) => const ColoredBox(color: Color(0xff080b16));

final class _InertConversationRepository
    with ConversationRepositoryTestStubs
    implements IConversationRepository {
  @override
  Future<ConversationPage> getConversations({String? after, int limit = 20}) =>
      throw UnimplementedError();

  @override
  Future<SendMessageResult> createConversation(CreateConversationInput input) =>
      throw UnimplementedError();
}

final class InertNotificationRepository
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

final class GrantedNotificationPermissionManager
    implements INotificationPermissionManager {
  @override
  Future<NotificationPermissionState> getNotificationPermission() async =>
      NotificationPermissionState.authorized;

  @override
  Future<NotificationPermissionState> requestNotificationPermission() async =>
      NotificationPermissionState.authorized;

  @override
  Future<void> openNotificationSettings() async {}
}

final class InertInterpretationRepository implements IInterpretationRepository {
  @override
  Future<Interpretation> getDeepDive({
    required InterpretationDomain domain,
    required UserEntity user,
  }) => throw UnimplementedError();

  @override
  Stream<InterpretationStreamEvent> streamDeepDive({
    required InterpretationDomain domain,
    required UserEntity user,
  }) => const Stream<InterpretationStreamEvent>.empty();
}

final class InertUserRepository implements IUserRepository {
  @override
  Future<UserEntity> updateLanguage(
    AppLanguageChoice language, {
    bool Function()? isSessionCurrent,
  }) async => (await fetchMe()).copyWith(language: language.code);

  @override
  Future<UserEntity> fetchMe() async => const UserEntity(
    id: 'test-user',
    isNewUser: false,
    hasCompletedOnboarding: true,
    language: 'en',
  );

  @override
  Future<UserEntity> updateTimezone(
    String timezone, {
    bool Function()? isSessionCurrent,
  }) => throw UnimplementedError();

  @override
  Future<void> deleteAccount() async {}
}

final class InertBirthPlaceRepository implements IBirthPlaceRepository {
  @override
  Future<List<BirthPlaceEntity>> searchCities(String query) async => const [];
}

final class InertPreferencesRepository
    implements IInterpretationPreferencesRepository {
  @override
  Future<UserEntity> updateAstrologyMode(AstrologyMode mode) =>
      throw UnimplementedError();

  @override
  Future<UserEntity> updateReadingDepth(ReadingDepthEnum readingDepth) =>
      throw UnimplementedError();

  @override
  Future<UserEntity> updateReadingVoice(ReadingVoiceEnum readingVoice) =>
      throw UnimplementedError();
}

final class InertSynastryRepository implements ISynastryRepository {
  @override
  Future<List<SynastryProfile>> getProfiles() async => const [];

  @override
  Future<SynastryWallet> getWallet() async => const SynastryWallet(
    turnsRemaining: 0,
    turnGrant: 0,
    profilesUsed: 0,
    profileCap: 0,
    tier: SynastryTier.free,
    canCreateProfile: false,
    contentLocked: true,
  );

  @override
  Future<SynastryTurnPage> getTurns({int page = 1, int limit = 20}) async =>
      const SynastryTurnPage(turns: [], hasNextPage: false);

  @override
  Future<SynastryProfile> createProfile(CreateSynastryProfile input) =>
      throw UnimplementedError();

  @override
  Future<SynastryTurn> getTurn(String turnId) => throw UnimplementedError();

  @override
  Future<SynastryTurn> openTurn(String turnId) => throw UnimplementedError();

  @override
  Stream<SynastryStreamEvent> streamTurn(String turnId, {int after = 0}) =>
      throw UnimplementedError();

  @override
  Future<SynastryTurn> submitTurn({
    required String profileId,
    required SynastryRelationshipIntent relationshipIntent,
    AstrologyMode astrologyMode = AstrologyMode.western,
    SynastryWindowPreset windowPreset = SynastryWindowPreset.threeYears,
  }) => throw UnimplementedError();
}

/// A journal repository that answers only the calls a never-entered journal
/// tab makes: the gate's status probe, and the lease teardown on a tab
/// change. Everything else throws, so a suite that actually exercises the
/// journal has to supply a repository that models it.
final class InertJournalRepository implements IJournalRepository {
  @override
  Future<JournalPinStatus> getPinStatus() async =>
      const JournalPinStatus(set: false, unlocked: false);

  @override
  void clearLease() {}

  @override
  Future<void> lock() async {}

  @override
  Future<DateTime> keepalive() => throw UnimplementedError();

  @override
  Future<void> unlock({required String pin}) => throw UnimplementedError();

  @override
  Future<void> setPin({required String pin, required String confirmPin}) =>
      throw UnimplementedError();

  @override
  Future<void> changePin({
    required String currentPin,
    required String newPin,
    required String confirmNewPin,
  }) => throw UnimplementedError();

  @override
  Future<void> resetPin({
    required String pin,
    required String confirmPin,
    required String resetToken,
  }) => throw UnimplementedError();

  @override
  Future<String> reauthenticatePin({
    required SocialAuthProvider provider,
    required String idToken,
  }) => throw UnimplementedError();

  @override
  Future<JournalEntryPage> getEntries({
    int page = 1,
    int limit = IJournalRepository.defaultPageSize,
    String? day,
  }) => throw UnimplementedError();

  @override
  Future<List<JournalCalendarDay>> getCalendarMonth(String month) =>
      throw UnimplementedError();

  @override
  Future<JournalEntry> createEntry({required String body, String? title}) =>
      throw UnimplementedError();

  @override
  Future<JournalEntry> updateEntry(
    String id, {
    required String body,
    String? title,
  }) => throw UnimplementedError();

  @override
  Future<void> deleteEntry(String id) => throw UnimplementedError();

  @override
  Future<bool> setAiOptin({required bool enabled}) =>
      throw UnimplementedError();
}
