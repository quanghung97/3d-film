import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:lifelight/app/router/routes.dart';
import 'package:lifelight/core/network/api_exception.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/data/core/api_response.dart';
import 'package:lifelight/core/bloc/auth/auth_bloc.dart';
import 'package:lifelight/core/theme/app_theme.dart';
import 'package:lifelight/domain/astrology/entities/astrology_mode.dart';
import 'package:lifelight/domain/onboarding/entities/birth_place_entity.dart';
import 'package:lifelight/domain/onboarding/i_birth_place_repository.dart';
import 'package:lifelight/domain/payment/entities/payment_state_snapshot_entity.dart';
import 'package:lifelight/domain/paywall/entities/paywall_result.dart';
import 'package:lifelight/domain/synastry/entities/synastry_profile.dart';
import 'package:lifelight/domain/synastry/entities/synastry_stream_event.dart';
import 'package:lifelight/domain/synastry/entities/synastry_turn.dart';
import 'package:lifelight/domain/synastry/entities/synastry_turn_page.dart';
import 'package:lifelight/domain/synastry/entities/synastry_wallet.dart';
import 'package:lifelight/domain/synastry/i_synastry_repository.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/onboarding/bloc/address_search_bloc/address_search_bloc.dart';
import 'package:lifelight/presentation/synastry/bloc/synastry_workflow_bloc.dart';
import 'package:lifelight/presentation/synastry/keys/synastry_key.dart';
import 'package:lifelight/presentation/synastry/synastry_screen.dart';

import 'support/synastry_auth_bloc.dart';

/// F-04/F-10 wiring: a way to the paywall for an exhausted turn pool and a
/// reached Free profile cap, and differentiated affordances for the tab's
/// own workflow errors (quota -> paywall, network -> retry, validation ->
/// text only).
void main() {
  group('zero turns', () {
    testWidgets('disables the CTA but keeps the paywall reachable', (
      tester,
    ) async {
      final repository = _Repository()
        ..withProfiles = true
        ..walletTurnsRemaining = 0;
      await _mount(tester, repository);

      await tester.tap(find.byKey(SynastryKey.profile('p1')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(SynastryKey.intent('love')));
      await tester.pumpAndSettle();
      await _revealSubmit(tester);

      expect(
        tester.widget<InkWell>(find.byKey(SynastryKey.submit)).onTap,
        isNull,
        reason: 'no turns left, so the CTA stays disabled',
      );

      await tester.dragUntilVisible(
        find.byKey(SynastryKey.walletPaywallCta),
        find.byKey(SynastryKey.screen),
        const Offset(0, -200),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(SynastryKey.walletPaywallCta));
      await tester.pumpAndSettle();

      expect(find.byKey(_fakePaywallKey), findsOneWidget);
    });

    testWidgets('offers no paywall entry while turns remain', (tester) async {
      final repository = _Repository()..walletTurnsRemaining = 3;
      await _mount(tester, repository);

      expect(find.byKey(SynastryKey.walletPaywallCta), findsNothing);
    });

    testWidgets('the upgrade label reads legibly on the dark tab', (
      tester,
    ) async {
      final repository = _Repository()..walletTurnsRemaining = 0;
      await _mount(tester, repository);

      final context = tester.element(find.byKey(SynastryKey.title));
      final onDark = context.appColors.text.accent;
      final label = tester.widget<Text>(
        find.descendant(
          of: find.byKey(SynastryKey.walletPaywallCta),
          matching: find.byType(Text),
        ),
      );

      expect(
        label.style?.color,
        onDark,
        reason: 'the dark-on-light secondary token is illegible on this ground',
      );
    });

    testWidgets('a verified purchase refreshes the stale wallet', (
      tester,
    ) async {
      final repository = _Repository()
        ..walletTurnsRemaining = 0
        ..refreshedTurnsRemaining = 5;
      await _mount(tester, repository);

      await tester.dragUntilVisible(
        find.byKey(SynastryKey.walletPaywallCta),
        find.byKey(SynastryKey.screen),
        const Offset(0, -200),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(SynastryKey.walletPaywallCta));
      await tester.pumpAndSettle();

      expect(repository.getWalletCalls, 1);
      await tester.tap(find.byKey(_verifyKey));
      await tester.pumpAndSettle();

      expect(
        repository.getWalletCalls,
        2,
        reason: 'a verified purchase must refresh the wallet',
      );
      expect(
        find.byKey(SynastryKey.walletPaywallCta),
        findsNothing,
        reason: 'the refreshed wallet has turns again',
      );
    });

    testWidgets('a cancelled purchase leaves the wallet untouched', (
      tester,
    ) async {
      final repository = _Repository()..walletTurnsRemaining = 0;
      await _mount(tester, repository);

      await tester.dragUntilVisible(
        find.byKey(SynastryKey.walletPaywallCta),
        find.byKey(SynastryKey.screen),
        const Offset(0, -200),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(SynastryKey.walletPaywallCta));
      await tester.pumpAndSettle();

      expect(repository.getWalletCalls, 1);
      await tester.tap(find.byKey(_cancelKey));
      await tester.pumpAndSettle();

      expect(
        repository.getWalletCalls,
        1,
        reason: 'a cancelled purchase must not trigger a refresh',
      );
    });
  });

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

  group('differentiated workflow errors', () {
    testWidgets('a quota failure offers the paywall, not retry', (
      tester,
    ) async {
      final repository = _Repository()
        ..nextLoadError = ApiException.fromResponse(
          const ApiResponse<dynamic>(
            success: false,
            message: '',
            error: ApiError(code: 'QUOTA-001'),
          ),
        );
      await _mount(tester, repository);

      expect(find.byKey(SynastryKey.errorPaywallCta), findsOneWidget);
      expect(find.byKey(SynastryKey.errorRetry), findsNothing);

      await tester.tap(find.byKey(SynastryKey.errorPaywallCta));
      await tester.pumpAndSettle();

      expect(find.byKey(_fakePaywallKey), findsOneWidget);
    });

    testWidgets('a network failure offers retry, not the paywall', (
      tester,
    ) async {
      final repository = _Repository()
        ..nextLoadError = ApiException.error(
          DioException(
            requestOptions: RequestOptions(path: '/synastry/profiles'),
            type: DioExceptionType.connectionError,
          ),
        );
      await _mount(tester, repository);

      expect(find.byKey(SynastryKey.errorRetry), findsOneWidget);
      expect(find.byKey(SynastryKey.errorPaywallCta), findsNothing);
      expect(repository.getProfilesCalls, 1);

      await tester.tap(find.byKey(SynastryKey.errorRetry));
      await tester.pump();
      await tester.pumpAndSettle();

      expect(
        repository.getProfilesCalls,
        2,
        reason: 'retry must actually re-issue the load request',
      );
      expect(find.byKey(SynastryKey.error), findsNothing);
    });

    testWidgets('a validation failure only explains itself', (tester) async {
      final repository = _Repository()
        ..nextLoadError = ApiException.error(
          DioException(
            requestOptions: RequestOptions(path: '/synastry/profiles'),
            type: DioExceptionType.badResponse,
            response: Response<dynamic>(
              requestOptions: RequestOptions(path: '/synastry/profiles'),
              statusCode: 422,
            ),
          ),
        );
      await _mount(tester, repository);

      expect(find.byKey(SynastryKey.error), findsOneWidget);
      expect(find.byKey(SynastryKey.errorRetry), findsNothing);
      expect(find.byKey(SynastryKey.errorPaywallCta), findsNothing);
    });
  });
}

const _fakePaywallKey = ValueKey<String>('test.fakePaywall');
const _verifyKey = ValueKey<String>('test.verifyPurchase');
const _cancelKey = ValueKey<String>('test.cancelPurchase');

Future<void> _revealSubmit(WidgetTester tester) async {
  await tester.dragUntilVisible(
    find.byKey(SynastryKey.submit),
    find.byKey(SynastryKey.screen),
    const Offset(0, -200),
  );
  await tester.pumpAndSettle();
}

Future<void> _mount(WidgetTester tester, _Repository repository) async {
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final bloc = SynastryWorkflowBloc(repository);
  final search = AddressSearchBloc(_BirthPlaces());
  addTearDown(bloc.close);
  addTearDown(search.close);

  final router = GoRouter(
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
              TextButton(
                key: _cancelKey,
                onPressed: () => context.pop(
                  const PaywallResult.cancelled(PaywallTrigger.ordinary),
                ),
                child: const Text('cancel'),
              ),
            ],
          ),
        ),
      ),
    ],
  );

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
  int walletTurnsRemaining = 3;

  /// Reported by [getWallet] starting from its second call, so tests can
  /// assert a post-purchase refresh actually reads a changed balance.
  int refreshedTurnsRemaining = 0;

  int getProfilesCalls = 0;
  int getWalletCalls = 0;

  /// Thrown by the next [getProfiles] call, then cleared, so a retry that
  /// follows succeeds.
  ApiException? nextLoadError;

  @override
  Future<List<SynastryProfile>> getProfiles() async {
    getProfilesCalls++;
    final error = nextLoadError;
    if (error != null) {
      nextLoadError = null;
      throw error;
    }
    return withProfiles ? [_profile('p1', 'Anjali')] : const [];
  }

  @override
  Future<SynastryWallet> getWallet() async {
    getWalletCalls++;
    final remaining = getWalletCalls >= 2
        ? refreshedTurnsRemaining
        : walletTurnsRemaining;
    return SynastryWallet(
      turnsRemaining: remaining,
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
  }) => throw UnimplementedError();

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
