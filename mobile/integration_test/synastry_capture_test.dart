import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:lifelight/common/scaffold/home_scaffold.dart';
import 'package:lifelight/common/widgets/bottom_nav/app_bottom_nav.dart';
import 'package:lifelight/core/bloc/auth/auth_bloc.dart';
import 'package:lifelight/core/theme/app_theme.dart';
import 'package:lifelight/core/theme/app_theme_assets.dart';
import 'package:lifelight/domain/astrology/entities/astrology_mode.dart';
import 'package:lifelight/gen/assets.gen.dart';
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
import 'package:lifelight/presentation/synastry/bloc/synastry_workflow_bloc.dart';
import 'package:lifelight/presentation/synastry/keys/synastry_key.dart';
import 'package:lifelight/presentation/synastry/synastry_screen.dart';

import '../test/presentation/synastry/support/synastry_auth_bloc.dart';

/// Captures the Synastry tab states on a real device so they can be compared
/// against the cached Flow F frames. Every value is a fixed fixture: no
/// network, no clock-dependent copy, no animation left running.
void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('captures F-01, F-03 and F-04', (tester) async {
    await _pump(tester, _Repository());
    await binding.takeScreenshot('synastry_f01_empty');

    await _pump(tester, _Repository()..withProfiles = true);
    await binding.takeScreenshot('synastry_f03_profiles');

    await tester.tap(find.byKey(SynastryKey.profile('p1')));
    await tester.pumpAndSettle();
    await binding.takeScreenshot('synastry_f04_ready');

    // F-02a: the one-step sheet over the empty tab.
    await _pump(tester, _Repository());
    await tester.tap(find.byKey(SynastryKey.addProfile));
    await tester.pumpAndSettle();
    await binding.takeScreenshot('synastry_f02a_sheet');
  });

  testWidgets('keeps the focused profile field above the keyboard inset', (
    tester,
  ) async {
    await _pump(tester, _Repository());
    await tester.tap(find.byKey(SynastryKey.addProfile));
    await tester.pumpAndSettle();

    final field = find.byKey(SynastryKey.profileBirthCity);
    await tester.tap(field);

    final view = tester.view;
    const keyboardHeight = 300.0;
    view.viewInsets = FakeViewPadding(
      bottom: keyboardHeight * view.devicePixelRatio,
    );
    addTearDown(view.resetViewInsets);
    await tester.pump(const Duration(milliseconds: 250));
    await tester.pump(const Duration(milliseconds: 150));

    final keyboardInset = view.viewInsets.bottom / view.devicePixelRatio;
    final screenHeight = view.physicalSize.height / view.devicePixelRatio;
    expect(
      tester.getRect(field).bottom,
      lessThanOrEqualTo(screenHeight - keyboardInset + 1),
      reason: 'the focused field must remain above the keyboard inset',
    );
  });
}

Future<void> _pump(WidgetTester tester, _Repository repository) async {
  final bloc = SynastryWorkflowBloc(repository);
  final search = AddressSearchBloc(_BirthPlaces());
  final auth = SynastryAuthBloc();
  addTearDown(bloc.close);
  addTearDown(search.close);
  addTearDown(auth.close);
  await tester.pumpWidget(
    ScreenUtilPlusInit(
      designSize: const Size(390, 844),
      builder: (_, _) => MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: AppTheme.western,
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: MultiBlocProvider(
          providers: [
            BlocProvider<AuthBloc>.value(value: auth),
            BlocProvider.value(value: bloc),
            BlocProvider.value(value: search),
          ],
          child: HomeScaffold(
            selectedIndex: AppBottomNavDestination.synastry.index,
            onNavigationTap: (_) {},
            body: const SynastryScreen(),
          ),
        ),
      ),
    ),
  );
  bloc.add(const SynastryWorkflowEvent.started());
  await tester.pumpAndSettle();
  // `pumpAndSettle` returns before asset images decode, so the first capture
  // would otherwise miss the gold ring and illustrations entirely.
  await _precache(tester);
}

/// Decode every image this screen draws before capturing it.
Future<void> _precache(WidgetTester tester) async {
  final context = tester.element(find.byType(SynastryScreen));
  await tester.runAsync(() async {
    for (final image in <ImageProvider<Object>>[
      Assets.images.synastry.imageSynastryAvatarRing.provider(),
      Assets.images.synastry.imageSynastryBird.provider(),
      Assets.images.synastry.iconSynastryQuill.provider(),
      context.appThemeAssets.backgroundImage.provider(),
    ]) {
      await precacheImage(image, context);
    }
  });
  await tester.pumpAndSettle();
}

SynastryProfile _profile(String id, String name, String birthDate) =>
    SynastryProfile(
      id: id,
      name: name,
      birthDate: birthDate,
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

  @override
  Future<List<SynastryProfile>> getProfiles() async => withProfiles
      ? [
          _profile('p1', 'Thanh Ha', '1999-04-12'),
          _profile('p2', 'Minh Ha', '1995-10-08'),
          _profile('p3', 'Thu Ha', '1993-06-06'),
        ]
      : const [];

  @override
  Future<SynastryWallet> getWallet() async => SynastryWallet(
    turnsRemaining: 3,
    turnGrant: 4,
    profilesUsed: withProfiles ? 3 : 0,
    profileCap: 4,
    tier: SynastryTier.pro,
    canCreateProfile: true,
    contentLocked: false,
  );

  @override
  Future<SynastryTurnPage> getTurns({int page = 1, int limit = 20}) async {
    if (!withProfiles) {
      return const SynastryTurnPage(turns: [], hasNextPage: false);
    }
    return SynastryTurnPage(
      turns: [
        _turn(
          't1',
          'p1',
          SynastryTurnStatus.pending,
          DateTime.utc(2026, 9, 22),
        ),
        _turn(
          't2',
          'p2',
          SynastryTurnStatus.answeredOpened,
          DateTime.utc(2026, 8, 10),
        ),
      ],
      hasNextPage: false,
    );
  }

  @override
  Future<SynastryProfile> createProfile(CreateSynastryProfile input) async =>
      _profile('p-new', input.name, input.birthDate);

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

SynastryTurn _turn(
  String id,
  String profileId,
  SynastryTurnStatus status,
  DateTime createdAt,
) => SynastryTurn(
  id: id,
  profileId: profileId,
  relationshipIntent: SynastryRelationshipIntent.love,
  astrologyMode: AstrologyMode.western,
  dashaWindowPreset: SynastryWindowPreset.threeYears,
  status: status,
  createdAt: createdAt,
);

final class _BirthPlaces implements IBirthPlaceRepository {
  @override
  Future<List<BirthPlaceEntity>> searchCities(String query) async => const [
    BirthPlaceEntity(
      placeId: 7,
      displayName: 'Hanoi, Vietnam',
      latitude: 21.0285,
      longitude: 105.8542,
      city: 'Hanoi',
      country: 'Vietnam',
      timezone: 'Asia/Ho_Chi_Minh',
    ),
  ];
}
