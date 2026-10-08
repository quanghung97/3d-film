import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:lifelight/common/widgets/keys/app_time_picker_key.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:integration_test/integration_test.dart';
import 'package:lifelight/app/di/injection.dart';
import 'package:lifelight/app/router/app_router.dart';
import 'package:lifelight/app/router/routes.dart';
import 'package:lifelight/common/widgets/toast/app_toast.dart';
import 'package:lifelight/core/analytics/noop_analytics_service.dart';
import 'package:lifelight/core/bloc/auth/auth_bloc.dart';
import 'package:lifelight/core/storage/secure_store.dart';
import 'package:lifelight/core/theme/app_theme.dart';
import 'package:lifelight/data/auth/datasources/local_auth_session_store.dart';
import 'package:lifelight/domain/auth/entities/social_auth_provider.dart';
import 'package:lifelight/domain/auth/entities/user_entity.dart';
import 'package:lifelight/domain/auth/i_auth_repository.dart';
import 'package:lifelight/domain/conversation/entities/conversation_cache_entry.dart';
import 'package:lifelight/domain/conversation/entities/conversation_page.dart';
import 'package:lifelight/domain/conversation/entities/conversation_summary.dart';
import 'package:lifelight/domain/conversation/entities/conversation_accepted_seed.dart';
import 'package:lifelight/domain/conversation/entities/create_conversation_input.dart';
import 'package:lifelight/domain/conversation/entities/send_message_result.dart';
import 'package:lifelight/domain/conversation/i_conversation_cache.dart';
import 'package:lifelight/domain/conversation/i_conversation_repository.dart';
import 'package:lifelight/domain/notification/entities/notification_page_entity.dart';
import 'package:lifelight/domain/notification/i_notification_repository.dart';
import 'package:lifelight/domain/payment/entities/payment_state_snapshot_entity.dart';
import 'package:lifelight/domain/payment/i_payment_repository.dart';
import 'package:lifelight/domain/rectification/rectification_constants.dart';
import 'package:lifelight/domain/user/i_user_repository.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/nav_conversation/conversation_list/bloc/conversation_list_bloc.dart';
import 'package:lifelight/presentation/notification/cubit/notification_badge_cubit.dart';
import 'package:lifelight/presentation/rectification/bloc/rectification_qa_bloc/rectification_qa_bloc.dart';
import 'package:lifelight/presentation/rectification/bloc/rectification_screening_bloc/rectification_screening_bloc.dart';
import 'package:lifelight/presentation/rectification/bloc/rectification_swap_bloc/rectification_swap_bloc.dart';
import 'package:lifelight/presentation/rectification/keys/rectification_key.dart';

import '../test/support/conversation_repository_test_stubs.dart';
import '../test/support/fake_rectification_repository.dart';
import '../test/support/notification_repository_test_stubs.dart';

/// End-to-end Flow E journey: intro → screening → Q&A → apply → swap, driven
/// through the real `buildAppRouter`/DI graph against the same
/// [FakeRectificationRepository] instance every route's bloc resolves via
/// `sl`, exactly as `onboarding_address_journey_test.dart` does for
/// onboarding. The Home CTA into Screen E1 does not exist yet (`G-13`), so
/// the journey enters by pushing [Routes.rectification] directly, as the
/// rectification-plan Task 7 brief calls out.
void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  late FakeRectificationRepository repository;

  setUp(() async {
    repository = FakeRectificationRepository();
    await sl.reset();
    sl.registerFactory<RectificationScreeningBloc>(
      RectificationScreeningBloc.new,
    );
    sl.registerFactory<RectificationQaBloc>(
      () => RectificationQaBloc(repository, const NoopAnalyticsService()),
    );
    sl.registerFactory<RectificationSwapBloc>(
      () => RectificationSwapBloc(repository, const NoopAnalyticsService()),
    );
    // The applied session's success path routes to the recommendation/swap
    // screen, so its bloc is resolved by the full router below.
    sl.registerFactoryParam<ConversationListBloc, String, void>(
      (ownerUserId, _) => ConversationListBloc(
        _EmptyConversationRepository(),
        _EmptyConversationListCache(),
        ownerUserId,
      ),
    );
    sl.registerFactory<NotificationBadgeCubit>(
      () => NotificationBadgeCubit(_EmptyNotificationRepository()),
    );
  });

  tearDown(sl.reset);

  testWidgets(
    'screens through screening, Q&A, apply, then swaps within the free '
    'window on re-entry',
    (tester) async {
      final authBloc = _JourneyAuthBloc();
      final router = buildAppRouter(authBloc);
      addTearDown(authBloc.close);
      addTearDown(router.dispose);
      // `_JourneyAuthBloc` is already authenticated at construction, before
      // `buildAppRouter`'s `GoRouterRefreshStream` ever subscribes to its
      // stream, so this `go` resolves synchronously with no redirect race
      // against a later stream notification — mirrors
      // `onboarding_aha_paywall_journey_test.dart`'s `router.push` calls,
      // which likewise run against an already-settled `AuthState`. Entering
      // by route is correct here: the Home CTA into Screen E1 does not
      // exist yet (`G-13`).
      router.go(Routes.rectification);

      await tester.pumpWidget(_routerHarness(authBloc, router));
      await _settle(tester);

      // --- E1 intro -------------------------------------------------------
      expect(find.byKey(RectificationKey.introScreen), findsOneWidget);
      await tester.tap(find.byKey(RectificationKey.introStartButton));
      await _settle(tester);

      // --- E2 screening: a 06:00-09:00 range + a note -------------------
      expect(find.byKey(RectificationKey.screeningScreen), findsOneWidget);
      for (final field in [
        RectificationKey.screeningRangeStartField,
        RectificationKey.screeningRangeEndField,
      ]) {
        await tester.tap(find.byKey(field));
        await _settle(tester);
        final hourWheel = tester.widget<CupertinoPicker>(
          find.byKey(AppTimePickerKey.hourWheel),
        );
        expect(
          (hourWheel.childDelegate as ListWheelChildBuilderDelegate).childCount,
          24,
        );
        expect(find.byKey(AppTimePickerKey.amOption), findsNothing);
        expect(find.byKey(AppTimePickerKey.pmOption), findsNothing);
        if (const bool.fromEnvironment('CAPTURE_TIME_UI') &&
            field == RectificationKey.screeningRangeStartField) {
          await _captureTime(
            binding,
            tester,
            'rectification-time--after-24h-wheel',
          );
        }
        await tester.tap(
          find.byKey(RectificationKey.screeningTimeSheetSaveButton),
        );
        await _settle(tester);
        expect(
          tester.widget<TextField>(find.byKey(field)).controller!.text,
          field == RectificationKey.screeningRangeStartField
              ? '06:00 AM'
              : '09:00 AM',
        );
      }
      final screening = tester
          .element(find.byKey(RectificationKey.screeningScreen))
          .read<RectificationScreeningBloc>()
          .state;
      expect(screening.rangeStart, const TimeOfDay(hour: 6, minute: 0));
      expect(screening.rangeEnd, const TimeOfDay(hour: 9, minute: 0));
      if (const bool.fromEnvironment('CAPTURE_TIME_UI')) {
        await _captureTime(
          binding,
          tester,
          'rectification-screening--after-am-pm-range-fields',
        );
      }
      await tester.tap(find.byKey(RectificationKey.screeningNoteToggle));
      await tester.pump();
      await tester.enterText(
        find.byKey(RectificationKey.screeningNoteInput),
        'Sinh vào buổi sáng, trời còn se lạnh.',
      );
      await tester.pump();

      final continueButton = tester.widget<InkWell>(
        find.byKey(RectificationKey.screeningContinueButton),
      );
      expect(
        continueButton.onTap,
        isNotNull,
        reason: 'a valid From/To range must enable Continue',
      );
      await tester.tap(find.byKey(RectificationKey.screeningContinueButton));
      await _settle(tester);

      // --- E3 Q&A: answer turns until the terminal result card ----------
      expect(find.byKey(RectificationKey.qaScreen), findsOneWidget);
      // The session now starts here, not on E2, so the user's own screening
      // recap is already on screen alongside The Priest's opening turn.
      expect(
        find.byKey(
          RectificationKey.qaMessageBubble(
            RectificationQaBloc.localScreeningSummaryId,
          ),
        ),
        findsOneWidget,
        reason: 'E3 opens with the user\'s recap, not an empty spinner',
      );
      expect(
        tester.widget<Text>(find.byKey(RectificationKey.qaStepLabel)).data,
        contains('0/${RectificationConstants.maxQuestions}'),
        reason: 'REQ-RECT-05: the eyebrow renders the n/14 counter',
      );

      // The fake repository's scripted script reaches the terminal
      // proposed-times turn after 4 answer turns (3 scripted follow-ups +
      // 1 terminal) — see `FakeRectificationRepository`'s class doc. Driving
      // the composer all the way to the 14-turn lock is disproportionate for
      // this journey (would need 14 real round trips); that state is already
      // covered by the focused widget test
      // `test/presentation/rectification/qa/rectification_qa_screen_test.dart`.
      for (final answer in [
        'Mùa hè',
        'Sáng sớm',
        'Không có gì đặc biệt',
        'Xong',
      ]) {
        // A real device's text-input connection is not automatically
        // refocused after the previous turn's send button tap unfocuses the
        // field (`onTapOutside`), so `enterText` alone silently no-ops on
        // every turn after the first — an explicit tap re-establishes it.
        await tester.tap(find.byKey(RectificationKey.qaComposerField));
        await tester.pump();
        await tester.enterText(
          find.byKey(RectificationKey.qaComposerField),
          answer,
        );
        await tester.pump();
        await tester.tap(find.byKey(RectificationKey.qaComposerSendButton));
        await _settle(tester);
      }

      expect(find.byKey(RectificationKey.qaResultCard), findsOneWidget);
      expect(find.byKey(RectificationKey.qaComposerField), findsNothing);

      // --- E7 apply confirm sheet -----------------------------------------
      await tester.tap(find.byKey(RectificationKey.qaResultCardApplyButton));
      await _settle(tester);

      expect(find.byKey(RectificationKey.applySheet), findsOneWidget);
      await tester.tap(find.byKey(RectificationKey.applySheetConfirmButton));
      await _settle(tester);

      expect(find.byKey(RectificationKey.applySheet), findsNothing);
      expect(find.byType(AppToast), findsOneWidget);
      expect(
        router.routeInformationProvider.value.uri.path,
        Routes.rectificationSwap,
      );
      expect(find.byKey(RectificationKey.swapScreen), findsOneWidget);
      // Let the toast's auto-dismiss timer fire before navigating on.
      await tester.pump(const Duration(seconds: 3));

      // --- E8 swap list: already opened after apply ----------------------
      expect(
        find.byKey(RectificationKey.swapTimeOption('proposal-2')),
        findsOneWidget,
      );
      await tester.tap(
        find.byKey(RectificationKey.swapTimeOption('proposal-2')),
      );
      await _settle(tester);
      await tester.tap(find.byKey(RectificationKey.swapApplyNewOptionButton));
      await _settle(tester);

      expect(find.byType(AppToast), findsNothing);
      expect(find.byKey(RectificationKey.swapScreen), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );
}

Future<void> _captureTime(
  IntegrationTestWidgetsFlutterBinding binding,
  WidgetTester tester,
  String state,
) async {
  final context = tester.element(find.byKey(RectificationKey.screeningScreen));
  final viewport = MediaQuery.sizeOf(context);
  final locale = Localizations.localeOf(context).languageCode;
  final timestamp = DateTime.now()
      .toUtc()
      .toIso8601String()
      .substring(0, 19)
      .replaceAll('-', '')
      .replaceAll(':', '')
      .replaceAll('T', '-');
  await binding.takeScreenshot(
    '$state--${viewport.width.round()}x${viewport.height.round()}--$locale--western--$timestamp',
  );
}

/// A bounded `pumpAndSettle` — the default 10-minute live-binding timeout
/// turns a genuine unsettled-animation defect into a multi-minute stall
/// instead of a fast, diagnosable failure.
Future<void> _settle(WidgetTester tester) => tester.pumpAndSettle(
  const Duration(milliseconds: 100),
  EnginePhase.sendSemanticsUpdate,
  const Duration(seconds: 20),
);

Widget _routerHarness(AuthBloc authBloc, GoRouter router) => ScreenUtilPlusInit(
  designSize: const Size(390, 844),
  builder: (context, _) => BlocProvider<AuthBloc>.value(
    value: authBloc,
    child: MaterialApp.router(
      theme: AppTheme.western,
      locale: const Locale('vi'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      routerConfig: router,
    ),
  ),
);

const _user = UserEntity(
  id: 'journey-user',
  isNewUser: false,
  hasCompletedOnboarding: true,
  language: 'vi',
);

/// Emits [AuthState.authenticated] synchronously in the constructor, before
/// the router or any widget is pumped — mirrors
/// `onboarding_address_journey_test.dart`'s `_JourneyAuthBloc`.
final class _JourneyAuthBloc extends AuthBloc {
  _JourneyAuthBloc()
    : super(
        _UnusedAuthRepository(),
        LocalAuthSessionStore(_NoopSecureStore()),
        _UnusedUserRepository(),
        _UnusedPaymentRepository(),
      ) {
    emit(const AuthState.authenticated(_user));
  }
}

final class _NoopSecureStore implements SecureStore {
  @override
  Future<void> delete(String key) async {}

  @override
  Future<String?> read(String key) async => null;

  @override
  Future<void> write(String key, String value) async {}
}

final class _UnusedAuthRepository implements IAuthRepository {
  @override
  Future<UserEntity> loginWithSocial({
    required SocialAuthProvider provider,
    required String idToken,
    required String language,
    String? timezone,
    String? authorizationCode,
    String? fullName,
  }) => throw UnimplementedError();

  @override
  Future<void> logout() => throw UnimplementedError();
}

final class _UnusedUserRepository implements IUserRepository {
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

/// Empty stand-ins for `_homeRoute`'s dependencies (Home is only ever a
/// pass-through page on this journey's apply-success redirect), mirroring
/// `home_navigation_journey_test.dart`'s fakes.
final class _EmptyConversationRepository
    with ConversationRepositoryTestStubs
    implements IConversationRepository {
  @override
  Future<ConversationPage> getConversations({String? after, int limit = 20}) =>
      Future.value(
        const ConversationPage(
          conversations: [],
          endCursor: null,
          hasNextPage: false,
        ),
      );

  @override
  Future<SendMessageResult> createConversation(CreateConversationInput input) =>
      throw UnimplementedError();
}

final class _EmptyConversationListCache implements IConversationCache {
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

final class _EmptyNotificationRepository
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
