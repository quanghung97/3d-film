import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:integration_test/integration_test.dart';
import 'package:lifelight/app/router/routes.dart';
import 'package:lifelight/core/bloc/auth/auth_bloc.dart';
import 'package:lifelight/core/theme/app_theme.dart';
import 'package:lifelight/domain/astrology/entities/astrology_mode.dart';
import 'package:lifelight/domain/onboarding/entities/birth_place_entity.dart';
import 'package:lifelight/domain/onboarding/i_birth_place_repository.dart';
import 'package:lifelight/domain/synastry/entities/synastry_profile.dart';
import 'package:lifelight/domain/synastry/entities/synastry_stream_event.dart';
import 'package:lifelight/domain/synastry/entities/synastry_turn.dart';
import 'package:lifelight/domain/synastry/entities/synastry_turn_page.dart';
import 'package:lifelight/domain/synastry/entities/synastry_wallet.dart';
import 'package:lifelight/domain/synastry/i_synastry_repository.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/onboarding/bloc/address_search_bloc/address_search_bloc.dart';
import 'package:lifelight/presentation/synastry/bloc/synastry_reading_flow_bloc.dart';
import 'package:lifelight/presentation/synastry/bloc/synastry_workflow_bloc.dart';
import 'package:lifelight/presentation/synastry/keys/synastry_key.dart';
import 'package:lifelight/presentation/synastry/synastry_screen.dart';
import 'package:lifelight/presentation/synastry/synastry_sealed_envelope_screen.dart';

import '../test/presentation/synastry/support/synastry_auth_bloc.dart';

/// Tapping a saved partner must reveal an immediately sealed response instead
/// of leaving the user on a pending screen that waits for a transition that
/// already happened on the server.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('sealed profile response opens the envelope route', (
    tester,
  ) async {
    final repository = _Repository();
    final workflow = SynastryWorkflowBloc(repository);
    final search = AddressSearchBloc(_BirthPlaces());
    final auth = SynastryAuthBloc();
    final router = GoRouter(
      initialLocation: Routes.home,
      routes: [
        GoRoute(
          path: Routes.home,
          builder: (_, _) => MultiBlocProvider(
            providers: [
              BlocProvider<AuthBloc>.value(value: auth),
              BlocProvider<SynastryWorkflowBloc>.value(value: workflow),
              BlocProvider<AddressSearchBloc>.value(value: search),
            ],
            child: const Scaffold(body: SynastryScreen()),
          ),
        ),
        GoRoute(
          path: Routes.synastryResult,
          builder: (_, state) => BlocProvider(
            create: (_) => SynastryReadingFlowBloc(repository),
            child: SynastrySealedEnvelopeScreen(
              turnId: state.pathParameters['turnId']!,
            ),
          ),
        ),
      ],
    );
    addTearDown(router.dispose);
    addTearDown(workflow.close);
    addTearDown(search.close);
    addTearDown(auth.close);

    await tester.pumpWidget(
      ScreenUtilPlusInit(
        designSize: const Size(390, 844),
        builder: (_, _) => MaterialApp.router(
          theme: AppTheme.western,
          locale: const Locale('en'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          routerConfig: router,
        ),
      ),
    );
    workflow.add(const SynastryWorkflowEvent.started());
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(SynastryKey.profile('p1')));
    await tester.pump();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.byKey(SynastryKey.sealedScreen), findsOneWidget);
    expect(find.byKey(SynastryKey.pendingScreen), findsNothing);
    expect(repository.submitCount, 1);

    workflow.add(const SynastryWorkflowEvent.submissionHandled());
    await tester.pump();
  });
}

final class _Repository implements ISynastryRepository {
  int submitCount = 0;

  @override
  Future<List<SynastryProfile>> getProfiles() async => [_profile];

  @override
  Future<SynastryWallet> getWallet() async => const SynastryWallet(
    turnsRemaining: 1,
    turnGrant: 1,
    profilesUsed: 1,
    profileCap: 1,
    tier: SynastryTier.free,
    canCreateProfile: false,
    contentLocked: false,
  );

  @override
  Future<SynastryTurnPage> getTurns({int page = 1, int limit = 20}) async =>
      const SynastryTurnPage(turns: [], hasNextPage: false);

  @override
  Future<SynastryTurn> submitTurn({
    required String profileId,
    required SynastryRelationshipIntent relationshipIntent,
    AstrologyMode astrologyMode = AstrologyMode.western,
    SynastryWindowPreset windowPreset = SynastryWindowPreset.threeYears,
  }) async {
    submitCount++;
    return SynastryTurn(
      id: 't-sealed',
      profileId: profileId,
      relationshipIntent: relationshipIntent,
      astrologyMode: astrologyMode,
      dashaWindowPreset: windowPreset,
      status: SynastryTurnStatus.answeredSealed,
      createdAt: DateTime.utc(2026, 9, 25),
      contentAccess: SynastryContentAccess.sealed,
    );
  }

  @override
  Future<SynastryProfile> createProfile(CreateSynastryProfile input) =>
      throw UnimplementedError();

  @override
  Stream<SynastryStreamEvent> streamTurn(String turnId, {int after = 0}) =>
      throw UnimplementedError();

  @override
  Future<SynastryTurn> getTurn(String turnId) => throw UnimplementedError();

  @override
  Future<SynastryTurn> openTurn(String turnId) => throw UnimplementedError();
}

final SynastryProfile _profile = SynastryProfile(
  id: 'p1',
  name: 'Anjali',
  birthDate: '1992-04-18',
  birthTime: '07:30:00',
  birthCity: 'Hanoi',
  timezone: 'Asia/Ho_Chi_Minh',
  latitude: 21.0285,
  longitude: 105.8542,
  gender: SynastryProfileGender.female,
  status: SynastryProfileStatus.active,
  createdAt: DateTime.utc(2026, 9, 23),
);

final class _BirthPlaces implements IBirthPlaceRepository {
  @override
  Future<List<BirthPlaceEntity>> searchCities(String query) async => const [];
}
