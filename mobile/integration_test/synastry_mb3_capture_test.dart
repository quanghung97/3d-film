import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:lifelight/core/theme/app_theme.dart';
import 'package:lifelight/core/theme/app_theme_assets.dart';
import 'package:lifelight/domain/astrology/entities/astrology_mode.dart';
import 'package:lifelight/domain/astrology/entities/astrology_planet.dart';
import 'package:lifelight/domain/astrology/entities/zodiac_sign.dart';
import 'package:lifelight/domain/onboarding/entities/birth_place_entity.dart';
import 'package:lifelight/domain/onboarding/i_birth_place_repository.dart';
import 'package:lifelight/domain/synastry/entities/enums/koota_factor_enum.dart';
import 'package:lifelight/domain/synastry/entities/synastry_profile.dart';
import 'package:lifelight/domain/synastry/entities/synastry_stream_event.dart';
import 'package:lifelight/domain/synastry/entities/synastry_turn.dart';
import 'package:lifelight/domain/synastry/entities/synastry_turn_page.dart';
import 'package:lifelight/domain/synastry/entities/synastry_wallet.dart';
import 'package:lifelight/domain/synastry/i_synastry_repository.dart';
import 'package:lifelight/gen/assets.gen.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/onboarding/bloc/address_search_bloc/address_search_bloc.dart';
import 'package:lifelight/presentation/synastry/bloc/synastry_letters_bloc.dart';
import 'package:lifelight/presentation/synastry/bloc/synastry_reading_flow_bloc.dart';
import 'package:lifelight/presentation/synastry/bloc/synastry_workflow_bloc.dart';
import 'package:lifelight/presentation/synastry/keys/synastry_key.dart';
import 'package:lifelight/presentation/synastry/synastry_letters_screen.dart';
import 'package:lifelight/presentation/synastry/synastry_pending_screen.dart';
import 'package:lifelight/presentation/synastry/synastry_reading_screen.dart';
import 'package:lifelight/presentation/synastry/synastry_sealed_envelope_screen.dart';

/// Captures the MB-3 states on a real device so they can be read against the
/// cached Flow F frames. Every value is a fixed fixture: no network, no
/// clock-dependent copy, no animation left running.
void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('captures F-05, the inbox, F-06 and F-07', (tester) async {
    await _pump(
      tester,
      BlocProvider<SynastryWorkflowBloc>(
        create: (_) => SynastryWorkflowBloc(_Repository()),
        child: const SynastryPendingScreen(),
      ),
    );
    await binding.takeScreenshot('synastry_f05_pending');

    await _pump(
      tester,
      BlocProvider<SynastryLettersBloc>(
        create: (_) =>
            SynastryLettersBloc(_Repository())
              ..add(const SynastryLettersEvent.started()),
        child: const SynastryLettersScreen(),
      ),
    );
    await binding.takeScreenshot('synastry_s1002_inbox');

    await _pump(
      tester,
      BlocProvider<SynastryReadingFlowBloc>(
        create: (_) => SynastryReadingFlowBloc(_Repository()),
        child: const SynastrySealedEnvelopeScreen(turnId: 't-sealed'),
      ),
    );
    await binding.takeScreenshot('synastry_f06_sealed');

    await _pump(
      tester,
      SynastryReadingScreen(turn: _fullTurn, partnerName: 'Thanh Ha'),
    );
    await binding.takeScreenshot('synastry_f07_full');

    // F-07a is 1459pt tall, so one viewport cannot show it. Capture it at
    // each of Figma's own section offsets instead of guessing where the
    // fold lands. Offsets are the section tops from node 878:8836,
    // relative to the frame.
    await _pump(
      tester,
      SynastryReadingScreen(turn: _fullTurn, partnerName: 'Thanh Ha'),
    );
    for (final offset in <double>[0, 362, 662, 1011]) {
      await _scrollTo(tester, offset);
      await binding.takeScreenshot('synastry_f07_at_${offset.toInt()}');
    }
  });
}

/// Scrolls the reading to [offset] logical pixels from the top, so a capture
/// lines up with the Figma section that starts there.
Future<void> _scrollTo(WidgetTester tester, double offset) async {
  if (offset == 0) return;
  final scrollable = find.descendant(
    of: find.byKey(SynastryKey.readingScroll),
    matching: find.byType(Scrollable),
  );
  await tester.drag(scrollable.first, Offset(0, -offset));
  await tester.pumpAndSettle();
}

const _precacheAnchor = ValueKey<String>('capture.precacheAnchor');

Future<void> _pump(WidgetTester tester, Widget child) async {
  final search = AddressSearchBloc(_BirthPlaces());
  addTearDown(search.close);
  await tester.pumpWidget(
    ScreenUtilPlusInit(
      designSize: const Size(390, 844),
      builder: (_, _) => MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: AppTheme.western,
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: BlocProvider<AddressSearchBloc>.value(
          value: search,
          // A keyed `Builder` gives `_precache` a context below
          // `MaterialApp`, so `Theme.of` reaches the theme this app supplies
          // rather than looking past it. The key matters: `ScreenUtilPlusInit`
          // builds its own `Builder` above the app.
          child: Builder(key: _precacheAnchor, builder: (_) => child),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  await _precache(tester);
}

/// Decode every image these screens draw before capturing them:
/// `pumpAndSettle` returns before an asset image finishes decoding, so an
/// un-precached capture shows the layout without its artwork.
Future<void> _precache(WidgetTester tester) async {
  final context = tester.element(find.byKey(_precacheAnchor));
  await tester.runAsync(() async {
    for (final image in <ImageProvider<Object>>[
      Assets.images.ornamentalDialogBackground.provider(),
      Assets.images.synastry.imageSynastryEnvelopeFlap.provider(),
      Assets.images.synastry.imageSynastryScoreBadge.provider(),
      Assets.images.synastry.imageSynastryPairConnector.provider(),
      Assets.images.synastry.imageSynastryHandsReaching1.provider(),
      Assets.images.synastry.imageSynastryHandsReaching2.provider(),
      context.appThemeAssets.backgroundImage.provider(),
    ]) {
      await precacheImage(image, context);
    }
  });
  await tester.pumpAndSettle();
}

const _narrative =
    '## Where you meet\n'
    'Your charts share a warm, steady axis: what one of you reaches for, '
    'the other tends to steady. The early months of a bond like this often '
    'feel unhurried, and that is the point rather than a shortcoming.\n\n'
    '## What asks for care\n'
    'The same steadiness can settle into habit.';

SynastryTurn _turn({
  required SynastryContentAccess access,
  String? resultText,
  SynastryCompatibilityResult? result,
}) => SynastryTurn(
  id: 't-1',
  profileId: 'p1',
  relationshipIntent: SynastryRelationshipIntent.love,
  astrologyMode: AstrologyMode.western,
  dashaWindowPreset: SynastryWindowPreset.threeYears,
  status: SynastryTurnStatus.answeredOpened,
  createdAt: DateTime.utc(2026, 9, 20),
  contentAccess: access,
  resultText: resultText,
  result: result,
);

final _fullTurn = _turn(
  access: SynastryContentAccess.full,
  resultText: _narrative,
  result: _result,
);

const _birth = SynastryBirthInfo(
  date: '1999-04-12',
  time: '07:30:00',
  place: 'Hanoi',
  latitude: 21.0285,
  longitude: 105.8542,
  timezone: 'Asia/Ho_Chi_Minh',
);

const _result = SynastryCompatibilityResult(
  mode: AstrologyMode.western,
  partnerA: SynastryPartnerInfo(birthInfo: _birth, ascSign: 'Leo'),
  partnerB: SynastryPartnerInfo(birthInfo: _birth, ascSign: 'Libra'),
  ashtaKoota: SynastryAshtaKoota(
    scores: [
      SynastryKootaScore(
        vedicFactor: KootaFactorEnum.varna,
        score: 1,
        maxScore: 1,
        detail: 'Compatible temperaments in work and duty.',
      ),
      SynastryKootaScore(
        vedicFactor: KootaFactorEnum.vashya,
        score: 2,
        maxScore: 2,
        detail: 'Mutual influence without either dominating.',
      ),
      SynastryKootaScore(
        vedicFactor: KootaFactorEnum.tara,
        score: 1.5,
        maxScore: 3,
        detail: 'Shared fortune is uneven across the years.',
      ),
      SynastryKootaScore(
        vedicFactor: KootaFactorEnum.yoni,
        score: 3,
        maxScore: 4,
        detail: 'Natural physical ease and lasting attachment.',
      ),
    ],
    total: 22,
    maxTotal: 36,
  ),
  synastry: SynastryFacts(
    lagnaComparison: SynastryLagnaComparison(
      signA: ZodiacSign.leo,
      signB: ZodiacSign.libra,
      sameSign: false,
      lordRelationship: SynastryLordRelationship.friend,
    ),
    houseOverlay: [],
    crossAspects: [],
    tightConjunctions: [
      SynastryTightConjunction(
        planetA: AstrologyPlanet.rahu,
        planetB: AstrologyPlanet.mars,
        sign: ZodiacSign.libra,
        orbDegrees: 1.3,
      ),
      SynastryTightConjunction(
        planetA: AstrologyPlanet.sun,
        planetB: AstrologyPlanet.venus,
        sign: ZodiacSign.leo,
        orbDegrees: 7.4,
      ),
      SynastryTightConjunction(
        planetA: AstrologyPlanet.jupiter,
        planetB: AstrologyPlanet.mars,
        sign: ZodiacSign.capricorn,
        orbDegrees: 2.5,
      ),
    ],
  ),
);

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
  @override
  Future<List<SynastryProfile>> getProfiles() async => [
    _profile('p1', 'Thanh Ha', '1999-04-12'),
    _profile('p2', 'Minh Ha', '1995-10-08'),
  ];

  @override
  Future<SynastryWallet> getWallet() async => const SynastryWallet(
    turnsRemaining: 3,
    turnGrant: 4,
    profilesUsed: 2,
    profileCap: 4,
    tier: SynastryTier.pro,
    canCreateProfile: true,
    contentLocked: false,
  );

  @override
  Future<SynastryTurnPage> getTurns({int page = 1, int limit = 20}) async =>
      SynastryTurnPage(
        turns: [
          _turn(access: SynastryContentAccess.sealed).copyOf('t-sealed', 'p1'),
          _turn(access: SynastryContentAccess.full).copyOf('t-opened', 'p2'),
        ],
        hasNextPage: false,
      );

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
  Future<SynastryTurn> openTurn(String turnId) async => _fullTurn;
}

extension on SynastryTurn {
  /// The fixtures differ only by id, owner and sealed/opened state.
  SynastryTurn copyOf(String newId, String newProfileId) => SynastryTurn(
    id: newId,
    profileId: newProfileId,
    relationshipIntent: relationshipIntent,
    astrologyMode: astrologyMode,
    dashaWindowPreset: dashaWindowPreset,
    status: contentAccess == SynastryContentAccess.sealed
        ? SynastryTurnStatus.answeredSealed
        : SynastryTurnStatus.answeredOpened,
    createdAt: createdAt,
    contentAccess: contentAccess,
  );
}

final class _BirthPlaces implements IBirthPlaceRepository {
  @override
  Future<List<BirthPlaceEntity>> searchCities(String query) async => const [];
}
