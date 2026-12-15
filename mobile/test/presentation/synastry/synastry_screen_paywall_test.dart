import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:astara/app/router/routes.dart';
import 'package:astara/app/router/app_router.dart';
import 'package:astara/common/failures/app_failure_display.dart';
import 'package:astara/common/widgets/keys/app_toast_key.dart';
import 'package:astara/domain/core/failures/app_failure.dart';
import 'package:astara/domain/core/failures/app_failure_reason.dart';
import 'package:astara/core/bloc/auth/auth_bloc.dart';
import 'package:astara/core/theme/app_theme.dart';
import 'package:astara/domain/astrology/entities/astrology_mode.dart';
import 'package:astara/domain/onboarding/entities/birth_place_entity.dart';
import 'package:astara/domain/onboarding/i_birth_place_repository.dart';
import 'package:astara/domain/payment/entities/payment_state_snapshot_entity.dart';
import 'package:astara/domain/paywall/entities/paywall_result.dart';
import 'package:astara/domain/synastry/entities/synastry_profile.dart';
import 'package:astara/domain/synastry/entities/synastry_stream_event.dart';
import 'package:astara/domain/synastry/entities/synastry_turn.dart';
import 'package:astara/domain/synastry/entities/synastry_turn_page.dart';
import 'package:astara/domain/synastry/entities/synastry_wallet.dart';
import 'package:astara/domain/synastry/i_synastry_repository.dart';
import 'package:astara/l10n/app_localizations.dart';
import 'package:astara/presentation/onboarding/bloc/address_search_bloc/address_search_bloc.dart';
import 'package:astara/presentation/synastry/bloc/synastry_workflow_bloc.dart';
import 'package:astara/presentation/synastry/keys/synastry_key.dart';
import 'package:astara/presentation/synastry/synastry_screen.dart';

import 'support/synastry_auth_bloc.dart';

void main() {
  for (final reason in [
    AppFailureReason.quotaExceeded,
    AppFailureReason.network,
    AppFailureReason.validationFailed,
  ]) {
    testWidgets('tapping a saved partner submits once and explains $reason', (
      tester,
    ) async {
      final repository = _Repository()
        ..withProfiles = true
        ..submitFailure = AppFailure(reason);
      await _mount(tester, repository);
      await tester.tap(find.byKey(SynastryKey.profile('p1')));
      await tester.pumpAndSettle();

      expect(repository.submittedProfiles, ['p1']);
      final message = find.byKey(AppToastKey.message);
      expect(message, findsOneWidget);
      final l10n = AppLocalizations.of(tester.element(message))!;
      expect(
        tester.widget<Text>(message).data,
        AppFailure(reason).displayMessageOrGeneric(l10n),
      );
      expect(find.byKey(_fakePaywallKey), findsNothing);
      await tester.pump(const Duration(seconds: 4));
    });
  }

  group('profile cap', () {
    testWidgets('a Free cap offers a way to the paywall', (tester) async {
      final repository = _Repository()
        ..withProfiles = true
        ..capReached = true
        ..tier = SynastryTier.free;
      await _mount(tester, repository);

      expect(find.byKey(SynastryKey.profileCapUpgrade), findsOneWidget);
      await tester.dragUntilVisible(
        find.byKey(SynastryKey.profileCapUpgrade),
        find.byKey(SynastryKey.screen),
        const Offset(0, -200),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(SynastryKey.profileCapUpgrade));
      await tester.pumpAndSettle();

      expect(find.byKey(_fakePaywallKey), findsOneWidget);
      expect(repository.getWalletCalls, 1);
      await tester.tap(find.byKey(_verifyKey));
      await tester.pumpAndSettle();
      expect(repository.getWalletCalls, 2);
    });

    testWidgets('a Pro cap offers nothing to buy', (tester) async {
      final repository = _Repository()
        ..withProfiles = true
        ..capReached = true
        ..tier = SynastryTier.pro;
      await _mount(tester, repository);

      expect(find.byKey(SynastryKey.profileCapUpgrade), findsNothing);
    });
  });
}

const _fakePaywallKey = ValueKey<String>('test.fakePaywall');
const _verifyKey = ValueKey<String>('test.verifyPurchase');

Future<void> _mount(WidgetTester tester, _Repository repository) async {
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final bloc = SynastryWorkflowBloc(repository);
  final search = AddressSearchBloc(_BirthPlaces());
  addTearDown(bloc.close);
  addTearDown(search.close);

  final router = GoRouter(
    navigatorKey: rootNavigatorKey,
    initialLocation: '/',
    routes: [
      GoRoute(
        path: '/',
        builder: (_, _) => const Scaffold(body: SynastryScreen()),
      ),
      GoRoute(
        path: Routes.paywall,
        builder: (context, _) => Scaffold(
          key: _fakePaywallKey,
          body: Column(
            children: [
              TextButton(
                key: _verifyKey,
                onPressed: () => context.pop(
                  const PaywallResult.verified(
                    PaywallTrigger.ordinary,
                    PaymentStateSnapshotEntity(
                      entitlement: PaymentEntitlementEntity(
                        plan: PaymentPlan.pro,
                      ),
                    ),
                  ),
                ),
                child: const Text('verify'),
              ),
            ],
          ),
        ),
      ),
    ],
  );

  addTearDown(router.dispose);
  await tester.pumpWidget(
    ScreenUtilPlusInit(
      designSize: const Size(390, 844),
      builder: (_, _) => MaterialApp.router(
        theme: AppTheme.western,
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        routerConfig: router,
        builder: (context, child) => MultiBlocProvider(
          providers: [
            BlocProvider<AuthBloc>(create: (_) => SynastryAuthBloc()),
            BlocProvider<SynastryWorkflowBloc>.value(value: bloc),
            BlocProvider<AddressSearchBloc>.value(value: search),
          ],
          child: child!,
        ),
      ),
    ),
  );
  bloc.add(const SynastryWorkflowEvent.started());
  await tester.pumpAndSettle();
}

SynastryProfile _profile(String id, String name) => SynastryProfile(
  id: id,
  name: name,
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

final class _Repository implements ISynastryRepository {
  bool withProfiles = false;
  bool capReached = false;
  SynastryTier tier = SynastryTier.pro;
  int getWalletCalls = 0;
  AppFailure? submitFailure;
  final submittedProfiles = <String>[];

  @override
  Future<List<SynastryProfile>> getProfiles() async {
    return withProfiles ? [_profile('p1', 'Anjali')] : const [];
  }

  @override
  Future<SynastryWallet> getWallet() async {
    getWalletCalls++;
    return SynastryWallet(
      turnsRemaining: 3,
      turnGrant: 4,
      profilesUsed: capReached ? 4 : (withProfiles ? 1 : 0),
      profileCap: 4,
      tier: tier,
      canCreateProfile: !capReached,
      contentLocked: false,
    );
  }

  @override
  Future<SynastryTurnPage> getTurns({int page = 1, int limit = 20}) async =>
      const SynastryTurnPage(turns: [], hasNextPage: false);

  @override
  Future<SynastryProfile> createProfile(CreateSynastryProfile input) =>
      throw UnimplementedError();

  @override
  Future<SynastryTurn> submitTurn({
    required String profileId,
    required SynastryRelationshipIntent relationshipIntent,
    AstrologyMode astrologyMode = AstrologyMode.western,
    SynastryWindowPreset windowPreset = SynastryWindowPreset.threeYears,
  }) async {
    submittedProfiles.add(profileId);
    throw submitFailure ?? StateError('Unexpected Synastry submission');
  }

  @override
  Stream<SynastryStreamEvent> streamTurn(String turnId, {int after = 0}) =>
      throw UnimplementedError();

  @override
  Future<SynastryTurn> getTurn(String turnId) => throw UnimplementedError();

  @override
  Future<SynastryTurn> openTurn(String turnId) => throw UnimplementedError();
}

final class _BirthPlaces implements IBirthPlaceRepository {
  @override
  Future<List<BirthPlaceEntity>> searchCities(String query) async => const [];
}
