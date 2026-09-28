import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:integration_test/integration_test.dart';
import 'package:lifelight/app/di/injection.dart';
import 'package:lifelight/app/router/app_router.dart';
import 'package:lifelight/app/router/routes.dart';
import 'package:lifelight/core/analytics/noop_analytics_service.dart';
import 'package:lifelight/core/bloc/auth/auth_bloc.dart';
import 'package:lifelight/core/storage/secure_store.dart';
import 'package:lifelight/core/theme/app_theme.dart';
import 'package:lifelight/data/auth/datasources/local_auth_session_store.dart';
import 'package:lifelight/domain/auth/entities/interpretation_preferences.dart';
import 'package:lifelight/domain/auth/entities/social_auth_provider.dart';
import 'package:lifelight/domain/auth/entities/user_entity.dart';
import 'package:lifelight/domain/auth/i_auth_repository.dart';
import 'package:lifelight/domain/payment/entities/payment_state_snapshot_entity.dart';
import 'package:lifelight/domain/payment/i_payment_repository.dart';
import 'package:lifelight/domain/onboarding/entities/birth_place_entity.dart';
import 'package:lifelight/domain/onboarding/entities/onboarding_checkpoint.dart';
import 'package:lifelight/domain/onboarding/entities/onboarding_checkpoint_submission.dart';
import 'package:lifelight/domain/onboarding/entities/onboarding_options.dart';
import 'package:lifelight/domain/onboarding/entities/onboarding_submit_result.dart';
import 'package:lifelight/domain/onboarding/i_birth_place_repository.dart';
import 'package:lifelight/domain/onboarding/i_onboarding_repository.dart';
import 'package:lifelight/domain/user/i_user_repository.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/onboarding/bloc/address_search_bloc/address_search_bloc.dart';
import 'package:lifelight/presentation/onboarding/bloc/onboarding_bloc/onboarding_bloc.dart';
import 'package:lifelight/presentation/onboarding/keys/onboarding_key.dart';
import 'package:lifelight/presentation/onboarding/onboarding_screen.dart';
import 'package:lifelight/presentation/aha_moment/keys/aha_moment_key.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets(
    'submits an unknown exact-time picker choice only on Continue and reaches interests',
    (tester) async {
      final sessionStore = _TrackingLocalAuthSessionStore();
      final resumedUser = _incompleteUser(
        name: 'Linh',
        birthDate: DateTime(1996, 9, 14),
        birthCity: 'Hanoi',
        birthTimezone: 'Asia/Ho_Chi_Minh',
        birthTimeKnowledge: BirthTimeKnowledge.known,
        nextRequiredCheckpoint: OnboardingCheckpoint.birthTime,
      );
      final authBloc = _JourneyAuthBloc(
        sessionStore: sessionStore,
        initialUser: resumedUser,
        isColdStartSession: true,
      );
      final onboardingRepository = _ScriptedOnboardingRepository({
        OnboardingCheckpoint.birthTimeKnowledge:
            OnboardingSubmitResult.intermediate(
              _incompleteUser(
                name: 'Linh',
                birthCity: 'Hanoi',
                birthTimezone: 'Asia/Ho_Chi_Minh',
                birthTimeKnowledge: BirthTimeKnowledge.unknown,
                nextRequiredCheckpoint: OnboardingCheckpoint.preferences,
              ),
            ),
      });
      final onboardingBloc = OnboardingBloc(
        onboardingRepository,
        const NoopAnalyticsService(),
      );
      addTearDown(() async {
        await onboardingBloc.close();
        await authBloc.close();
      });

      await tester.pumpWidget(
        _harness(
          authBloc: authBloc,
          onboardingBloc: onboardingBloc,
          birthPlaceRepository: const _FakeBirthPlaceRepository([]),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(OnboardingKey.carousel), findsNothing);
      expect(find.byKey(OnboardingKey.birthTimePickerCard), findsOneWidget);

      await tester.tap(find.byKey(OnboardingKey.birthTimePickerUnknownChip));
      await tester.pump();

      expect(onboardingRepository.submissions, isEmpty);
      expect(
        tester.widget<InkWell>(find.byKey(OnboardingKey.continueButton)).onTap,
        isNotNull,
      );
      await _continue(tester);

      expect(onboardingRepository.submissions, hasLength(1));
      expect(
        onboardingRepository.submissions.single.checkpoint,
        OnboardingCheckpoint.birthTimeKnowledge,
      );
      expect(
        onboardingRepository.submissions.single.birthTimeKnowledge,
        BirthTimeKnowledge.unknown,
      );
      expect(find.byKey(OnboardingKey.interestsCard), findsOneWidget);
      expect(find.byKey(OnboardingKey.birthTimePickerCard), findsNothing);

      await tester.tap(find.byKey(OnboardingKey.interestOption('health')));
      await tester.pump();
      await _continue(tester);

      expect(onboardingRepository.submissions, hasLength(1));
      expect(find.byKey(OnboardingKey.readingVoiceScrollView), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'selecting an unknown birth time advances without tapping Continue',
    (tester) async {
      final resumedUser = _incompleteUser(
        name: 'Linh',
        birthDate: DateTime(1996, 9, 14),
        birthCity: 'Hanoi',
        birthTimezone: 'Asia/Ho_Chi_Minh',
        nextRequiredCheckpoint: OnboardingCheckpoint.birthTimeKnowledge,
      );
      final authBloc = _JourneyAuthBloc(
        sessionStore: _TrackingLocalAuthSessionStore(),
        initialUser: resumedUser,
        isColdStartSession: true,
      );
      final onboardingRepository = _ScriptedOnboardingRepository({
        OnboardingCheckpoint.birthTimeKnowledge:
            OnboardingSubmitResult.intermediate(
              _incompleteUser(
                name: 'Linh',
                birthDate: DateTime(1996, 9, 14),
                birthCity: 'Hanoi',
                birthTimezone: 'Asia/Ho_Chi_Minh',
                birthTimeKnowledge: BirthTimeKnowledge.unknown,
                nextRequiredCheckpoint: OnboardingCheckpoint.preferences,
              ),
            ),
      });
      final onboardingBloc = OnboardingBloc(
        onboardingRepository,
        const NoopAnalyticsService(),
      );
      addTearDown(() async {
        await onboardingBloc.close();
        await authBloc.close();
      });

      await tester.pumpWidget(
        _harness(
          authBloc: authBloc,
          onboardingBloc: onboardingBloc,
          birthPlaceRepository: const _FakeBirthPlaceRepository([]),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(OnboardingKey.birthTimeNoOption));
      await tester.pumpAndSettle();

      expect(onboardingRepository.submissions, hasLength(1));
      expect(
        onboardingRepository.submissions.single.birthTimeKnowledge,
        BirthTimeKnowledge.unknown,
      );
      expect(onboardingRepository.submissions.single.birthTime, isNull);
      expect(find.byKey(OnboardingKey.interestsCard), findsOneWidget);
      expect(find.byKey(OnboardingKey.birthTimeCard), findsNothing);
    },
  );

  testWidgets(
    'submits profile through consent with local interests and authenticates after the final session',
    (tester) async {
      const hanoi = BirthPlaceEntity(
        placeId: 13,
        displayName: 'Hanoi, Vietnam',
        latitude: 21.0278,
        longitude: 105.8342,
        city: 'Hanoi',
        country: 'Vietnam',
      );
      final birthday = DateTime(1996, 9, 14);
      final sessionStore = _TrackingLocalAuthSessionStore();
      final authBloc = _JourneyAuthBloc(
        sessionStore: sessionStore,
        initialUser: _incompleteUser(
          nextRequiredCheckpoint: OnboardingCheckpoint.profile,
        ),
      );
      final onboardingRepository = _ScriptedOnboardingRepository({
        OnboardingCheckpoint.profile: OnboardingSubmitResult.intermediate(
          _incompleteUser(
            name: 'Linh',
            birthDate: birthday,
            nextRequiredCheckpoint: OnboardingCheckpoint.birthDate,
          ),
        ),
        OnboardingCheckpoint.birthDate: OnboardingSubmitResult.intermediate(
          _incompleteUser(
            name: 'Linh',
            birthDate: birthday,
            nextRequiredCheckpoint: OnboardingCheckpoint.birthPlace,
          ),
        ),
        OnboardingCheckpoint.birthPlace: OnboardingSubmitResult.intermediate(
          _incompleteUser(
            name: 'Linh',
            birthDate: birthday,
            birthCity: hanoi.city,
            birthTimezone: 'Asia/Ho_Chi_Minh',
            birthLatitude: hanoi.latitude,
            birthLongitude: hanoi.longitude,
            nextRequiredCheckpoint: OnboardingCheckpoint.birthTimeKnowledge,
          ),
        ),
        OnboardingCheckpoint.birthTimeKnowledge:
            OnboardingSubmitResult.intermediate(
              _incompleteUser(
                name: 'Linh',
                birthDate: birthday,
                birthCity: hanoi.city,
                birthTimezone: 'Asia/Ho_Chi_Minh',
                birthLatitude: hanoi.latitude,
                birthLongitude: hanoi.longitude,
                birthTimeKnowledge: BirthTimeKnowledge.known,
                birthHour: 4,
                birthMinute: 0,
                nextRequiredCheckpoint: OnboardingCheckpoint.birthTime,
              ),
            ),
        OnboardingCheckpoint.birthTime: OnboardingSubmitResult.intermediate(
          _incompleteUser(
            name: 'Linh',
            birthDate: birthday,
            birthCity: hanoi.city,
            birthTimezone: 'Asia/Ho_Chi_Minh',
            birthLatitude: hanoi.latitude,
            birthLongitude: hanoi.longitude,
            birthTimeKnowledge: BirthTimeKnowledge.known,
            birthHour: 4,
            birthMinute: 0,
            nextRequiredCheckpoint: OnboardingCheckpoint.preferences,
          ),
        ),
        OnboardingCheckpoint.preferences: OnboardingSubmitResult.intermediate(
          _incompleteUser(
            name: 'Linh',
            birthDate: birthday,
            birthCity: hanoi.city,
            birthTimezone: 'Asia/Ho_Chi_Minh',
            birthLatitude: hanoi.latitude,
            birthLongitude: hanoi.longitude,
            birthTimeKnowledge: BirthTimeKnowledge.known,
            birthHour: 4,
            birthMinute: 0,
            interests: const [InterpretationDomain.health],
            readingVoice: ReadingVoiceEnum.practicalCoach,
            nextRequiredCheckpoint: OnboardingCheckpoint.readingLength,
          ),
        ),
        OnboardingCheckpoint.readingLength: OnboardingSubmitResult.intermediate(
          _incompleteUser(
            name: 'Linh',
            birthDate: birthday,
            birthCity: hanoi.city,
            birthTimezone: 'Asia/Ho_Chi_Minh',
            birthLatitude: hanoi.latitude,
            birthLongitude: hanoi.longitude,
            birthTimeKnowledge: BirthTimeKnowledge.known,
            birthHour: 4,
            birthMinute: 0,
            interests: const [InterpretationDomain.health],
            readingVoice: ReadingVoiceEnum.practicalCoach,
            readingLength: ReadingDepthEnum.brief,
            nextRequiredCheckpoint: OnboardingCheckpoint.consent,
          ),
        ),
        OnboardingCheckpoint.consent: OnboardingSubmitResult.finalSession(
          _completedUser(),
        ),
      });
      final onboardingBloc = OnboardingBloc(
        onboardingRepository,
        const NoopAnalyticsService(),
      );
      const birthPlaceRepository = _FakeBirthPlaceRepository([hanoi]);
      await sl.reset();
      sl.registerFactory<OnboardingBloc>(() => onboardingBloc);
      sl.registerFactory<AddressSearchBloc>(
        () => AddressSearchBloc(birthPlaceRepository),
      );
      final router = buildAppRouter(authBloc);
      addTearDown(() async {
        router.dispose();
        await onboardingBloc.close();
        await sl.reset();
        await authBloc.close();
      });

      await tester.pumpWidget(
        _routerHarness(authBloc: authBloc, router: router),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(OnboardingKey.nameField), findsOneWidget);

      await tester.enterText(find.byKey(OnboardingKey.nameField), 'Linh');
      await tester.tap(find.byKey(OnboardingKey.genderOption('female')));
      await tester.tap(find.byKey(OnboardingKey.orientationOption('queer')));
      await tester.pump();
      await _continue(tester);
      expect(find.byKey(OnboardingKey.birthDateCard), findsOneWidget);

      await _continue(tester);
      expect(find.byKey(OnboardingKey.addressSearchField), findsOneWidget);

      await tester.enterText(
        find.byKey(OnboardingKey.addressSearchField),
        'Hanoi',
      );
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pumpAndSettle();
      expect(find.byKey(OnboardingKey.addressResults), findsOneWidget);
      expect(
        find.byKey(OnboardingKey.addressResult(hanoi.placeId)),
        findsOneWidget,
      );
      await tester.tap(find.byKey(OnboardingKey.addressResult(hanoi.placeId)));
      await tester.pump();
      expect(onboardingBloc.state.birthPlace, hanoi);

      await _continue(tester);
      expect(find.byKey(OnboardingKey.birthTimeCard), findsOneWidget);
      await tester.tap(find.byKey(OnboardingKey.birthTimeYesOption));
      await tester.pump();
      await _continue(tester);
      expect(find.byKey(OnboardingKey.birthTimePickerCard), findsOneWidget);

      await _continue(tester);
      expect(find.byKey(OnboardingKey.interestsCard), findsOneWidget);
      await tester.tap(find.byKey(OnboardingKey.interestOption('health')));
      await tester.pump();
      final submissionsBeforeLocalInterests =
          onboardingRepository.submissions.length;

      await _continue(tester);
      expect(
        onboardingRepository.submissions.length,
        submissionsBeforeLocalInterests,
      );
      expect(find.byKey(OnboardingKey.readingVoiceScrollView), findsOneWidget);

      final practicalCoach = find.byKey(
        OnboardingKey.readingVoiceOption('practicalCoach'),
      );
      await tester.ensureVisible(practicalCoach);
      await tester.tap(practicalCoach);
      await tester.pump();
      await _continue(tester);
      expect(find.byKey(OnboardingKey.readingLengthList), findsOneWidget);
      final preferencesSubmission = onboardingRepository.submissions.last;
      expect(
        preferencesSubmission.checkpoint,
        OnboardingCheckpoint.preferences,
      );
      expect(
        preferencesSubmission.selectedInterest,
        InterpretationDomain.health,
      );
      expect(
        preferencesSubmission.readingVoice,
        ReadingVoiceEnum.practicalCoach,
      );

      await tester.tap(find.byKey(OnboardingKey.readingLengthOption('brief')));
      await tester.pump();
      await _continue(tester);
      expect(find.byKey(OnboardingKey.consentCard), findsOneWidget);

      final consentCheckbox = find.byKey(OnboardingKey.consentCheckbox);
      await tester.ensureVisible(consentCheckbox);
      await tester.tap(consentCheckbox);
      await tester.pump();
      await _continue(tester);

      expect(
        onboardingRepository.submissions.map(
          (submission) => submission.checkpoint,
        ),
        [
          OnboardingCheckpoint.profile,
          OnboardingCheckpoint.birthDate,
          OnboardingCheckpoint.birthPlace,
          OnboardingCheckpoint.birthTimeKnowledge,
          OnboardingCheckpoint.birthTime,
          OnboardingCheckpoint.preferences,
          OnboardingCheckpoint.readingLength,
          OnboardingCheckpoint.consent,
        ],
      );
      expect(authBloc.state.isAuthenticated, isTrue);
      // The one-time Aha moment is pushed over the authenticated destination
      // after the redirect settles (F02: phát aha moment một lần). An
      // imperative push does not change the reported location, so assert on
      // the mounted screen and let that frame run first.
      await tester.pumpAndSettle();
      expect(router.routeInformationProvider.value.uri.path, Routes.home);
      expect(find.byKey(AhaMomentKey.screen), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );
}

Future<void> _continue(WidgetTester tester) async {
  await tester.tap(find.byKey(OnboardingKey.continueButton));
  await tester.pump();
  await tester.pumpAndSettle();
}

Widget _harness({
  required AuthBloc authBloc,
  required OnboardingBloc onboardingBloc,
  required IBirthPlaceRepository birthPlaceRepository,
}) => ScreenUtilPlusInit(
  designSize: const Size(390, 844),
  builder: (context, _) => MaterialApp(
    theme: AppTheme.western,
    locale: const Locale('en'),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: MultiBlocProvider(
      providers: [
        BlocProvider<AuthBloc>.value(value: authBloc),
        BlocProvider<OnboardingBloc>.value(value: onboardingBloc),
        BlocProvider<AddressSearchBloc>(
          create: (_) => AddressSearchBloc(birthPlaceRepository),
        ),
      ],
      child: const OnboardingScreen(),
    ),
  ),
);

Widget _routerHarness({required AuthBloc authBloc, required GoRouter router}) =>
    ScreenUtilPlusInit(
      designSize: const Size(390, 844),
      builder: (context, _) => BlocProvider<AuthBloc>.value(
        value: authBloc,
        child: MaterialApp.router(
          theme: AppTheme.western,
          locale: const Locale('en'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          routerConfig: router,
        ),
      ),
    );

UserEntity _incompleteUser({
  required OnboardingCheckpoint nextRequiredCheckpoint,
  String? name,
  DateTime? birthDate,
  String? birthCity,
  String? birthTimezone,
  double? birthLatitude,
  double? birthLongitude,
  BirthTimeKnowledge? birthTimeKnowledge,
  int? birthHour,
  int? birthMinute,
  List<InterpretationDomain>? interests,
  ReadingVoiceEnum? readingVoice,
  ReadingDepthEnum? readingLength,
}) {
  final isProfile = nextRequiredCheckpoint == OnboardingCheckpoint.profile;
  return UserEntity(
    id: 'user-1',
    isNewUser: false,
    hasCompletedOnboarding: false,
    language: 'en',
    name: name ?? (isProfile ? null : 'Linh'),
    gender: isProfile ? null : Gender.female,
    sexualOrientation: isProfile ? null : SexualOrientation.queer,
    profileSubmittedAt: isProfile ? null : DateTime.utc(2026, 9, 14),
    birthDate: birthDate,
    birthCity: birthCity,
    birthTimezone: birthTimezone,
    birthLatitude: birthLatitude,
    birthLongitude: birthLongitude,
    birthTimeKnowledge: birthTimeKnowledge,
    birthHour: birthHour,
    birthMinute: birthMinute,
    interests: interests,
    readingVoice: readingVoice,
    readingLength: readingLength,
    nextRequiredCheckpoint: nextRequiredCheckpoint,
  );
}

UserEntity _completedUser() {
  return const UserEntity(
    id: 'user-1',
    isNewUser: false,
    hasCompletedOnboarding: true,
    language: 'en',
    name: 'Linh',
    consentAccepted: true,
  );
}

final class _FakeBirthPlaceRepository implements IBirthPlaceRepository {
  const _FakeBirthPlaceRepository(this.suggestions);

  final List<BirthPlaceEntity> suggestions;

  @override
  Future<List<BirthPlaceEntity>> searchCities(String query) async =>
      query == 'Hanoi' ? suggestions : const [];
}

final class _ScriptedOnboardingRepository implements IOnboardingRepository {
  _ScriptedOnboardingRepository(
    Map<OnboardingCheckpoint, OnboardingSubmitResult> checkpointResults,
  ) : _checkpointResults = Map.of(checkpointResults);

  final Map<OnboardingCheckpoint, OnboardingSubmitResult> _checkpointResults;
  final submissions = <OnboardingCheckpointSubmission>[];

  @override
  Future<OnboardingSubmitResult> submit(
    OnboardingCheckpointSubmission submission,
  ) async {
    submissions.add(submission);
    final result = _checkpointResults.remove(submission.checkpoint);
    if (result == null) {
      throw StateError('Unexpected checkpoint: ${submission.checkpoint}');
    }
    return result;
  }
}

final class _JourneyAuthBloc extends AuthBloc {
  _JourneyAuthBloc({
    required LocalAuthSessionStore sessionStore,
    UserEntity? initialUser,
    bool isColdStartSession = false,
  }) : super(
         _UnusedAuthRepository(),
         sessionStore,
         _UnusedUserRepository(),
         _UnusedPaymentRepository(),
       ) {
    if (initialUser != null) {
      emit(
        AuthState.onboardingRequired(
          initialUser,
          isColdStartSession: isColdStartSession,
        ),
      );
    }
  }
}

final class _TrackingLocalAuthSessionStore extends LocalAuthSessionStore {
  _TrackingLocalAuthSessionStore() : super(_NoopSecureStore());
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
