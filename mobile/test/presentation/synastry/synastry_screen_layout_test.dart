import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_test/flutter_test.dart';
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
import 'package:lifelight/presentation/synastry/bloc/synastry_workflow_bloc.dart';
import 'package:lifelight/presentation/synastry/keys/synastry_key.dart';
import 'package:lifelight/presentation/synastry/synastry_screen.dart';

import 'support/synastry_auth_bloc.dart';

/// Flow F frames F-01 (empty), F-03 (saved partners) and F-04 (ready).
void main() {
  group('F-01 empty state', () {
    testWidgets('introduces the pair of charts and what a reading covers', (
      tester,
    ) async {
      await _mount(tester, _Repository());

      expect(find.byKey(SynastryKey.title), findsOneWidget);
      expect(find.byKey(SynastryKey.subtitle), findsOneWidget);
      expect(find.byKey(SynastryKey.ownChart), findsOneWidget);
      expect(find.byKey(SynastryKey.partnerChart), findsOneWidget);
      expect(find.byKey(SynastryKey.featurePanel), findsOneWidget);
      expect(find.byKey(SynastryKey.profileList), findsNothing);
    });

    testWidgets('the empty partner cell offers to add one', (tester) async {
      await _mount(tester, _Repository());

      await tester.tap(find.byKey(SynastryKey.addProfile));
      await tester.pumpAndSettle();

      expect(find.byKey(SynastryKey.profileSheet), findsOneWidget);
    });

    testWidgets('leaves the Figma top-bar gap above the title', (tester) async {
      await _mount(tester, _Repository());

      final screen = tester.getRect(find.byKey(SynastryKey.screen));
      final title = tester.getRect(find.byKey(SynastryKey.title));

      // Figma stacks a 44pt status bar and a 63pt top bar above the content
      // frame's own 12pt padding. SafeArea covers the status bar, so the top
      // bar's 63pt has to be spacing the screen supplies itself.
      expect(
        title.top - screen.top,
        greaterThanOrEqualTo(70),
        reason: 'the title must clear the Figma top-bar band',
      );
    });
  });

  group('F-03 saved partners', () {
    testWidgets('lists each partner with the state of their newest letter', (
      tester,
    ) async {
      await _mount(tester, _Repository()..withProfiles = true);

      expect(find.byKey(SynastryKey.profileList), findsOneWidget);
      expect(find.byKey(SynastryKey.profileListHeading), findsOneWidget);
      for (final id in ['p1', 'p2', 'p3']) {
        expect(find.byKey(SynastryKey.profile(id)), findsOneWidget);
      }

      final pending = tester.widget<Text>(
        find.byKey(SynastryKey.profileStatus('p2')),
      );
      expect(pending.data, contains('Analyzing'));
      final dated = tester.widget<Text>(
        find.byKey(SynastryKey.profileStatus('p1')),
      );
      expect(dated.data, isNot(contains('Analyzing')));
      expect(
        find.byKey(SynastryKey.profileStatus('p3')),
        findsNothing,
        reason: 'a partner with no letter yet shows no letter state',
      );
    });

    testWidgets('a reached Pro cap explains itself without offering a slot', (
      tester,
    ) async {
      await _mount(
        tester,
        _Repository()
          ..withProfiles = true
          ..capReached = true,
      );

      final banner = tester.widget<Text>(
        find.byKey(SynastryKey.profileCapBanner),
      );
      expect(banner.data, contains('4'));
      expect(banner.data, contains('Pro'));
      expect(banner.data!.toLowerCase(), isNot(contains('upgrade')));
      expect(find.byKey(SynastryKey.addProfile), findsNothing);
    });

    testWidgets('a reached Free cap points at the upgrade', (tester) async {
      await _mount(
        tester,
        _Repository()
          ..withProfiles = true
          ..capReached = true
          ..tier = SynastryTier.free,
      );

      final banner = tester.widget<Text>(
        find.byKey(SynastryKey.profileCapBanner),
      );
      expect(banner.data!.toLowerCase(), contains('upgrade'));
    });
  });

  group('F-04 ready to submit', () {
    testWidgets('a chosen partner fills their chart cell', (tester) async {
      await _mount(tester, _Repository()..withProfiles = true);

      await tester.tap(find.byKey(SynastryKey.profile('p1')));
      await tester.pumpAndSettle();

      final partnerCell = tester.widget<Text>(
        find.byKey(SynastryKey.partnerChart),
      );
      expect(partnerCell.data, 'Anjali');
    });

    testWidgets('the goal chips appear only once a partner is selected', (
      tester,
    ) async {
      await _mount(tester, _Repository()..withProfiles = true);

      expect(
        find.byKey(SynastryKey.intent('love')),
        findsNothing,
        reason: 'no partner is selected yet, so there is nothing to aim at',
      );

      await tester.tap(find.byKey(SynastryKey.profile('p1')));
      await tester.pumpAndSettle();

      expect(find.byKey(SynastryKey.intent('love')), findsOneWidget);
    });

    testWidgets('a selected partner puts the CTA above the saved list', (
      tester,
    ) async {
      await _mount(tester, _Repository()..withProfiles = true);
      await tester.tap(find.byKey(SynastryKey.profile('p1')));
      await tester.pumpAndSettle();

      // F-04 runs chart pair -> goal -> CTA, with the saved list below it.
      final cta = tester.getRect(find.byKey(SynastryKey.submit));
      final list = tester.getRect(find.byKey(SynastryKey.profileListHeading));

      expect(cta.top, lessThan(list.top));
    });

    testWidgets('the reading starts only once a partner and intent are set', (
      tester,
    ) async {
      await _mount(tester, _Repository()..withProfiles = true);

      expect(
        find.byKey(SynastryKey.submit),
        findsNothing,
        reason: 'the CTA arrives with the goal, once a partner is selected',
      );

      await tester.tap(find.byKey(SynastryKey.profile('p1')));
      await tester.pumpAndSettle();
      await _revealSubmit(tester);
      expect(
        tester.widget<InkWell>(find.byKey(SynastryKey.submit)).onTap,
        isNull,
        reason: 'a partner without a goal cannot start a reading',
      );

      await tester.tap(find.byKey(SynastryKey.intent('love')));
      await tester.pumpAndSettle();
      await _revealSubmit(tester);

      expect(
        tester.widget<InkWell>(find.byKey(SynastryKey.submit)).onTap,
        isNotNull,
      );
    });
  });
}

/// The CTA sits below the fold on a 390x844 viewport, so bring it into the
/// tree before asserting on it.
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
  await tester.pumpWidget(
    ScreenUtilPlusInit(
      designSize: const Size(390, 844),
      builder: (_, _) => MaterialApp(
        theme: AppTheme.western,
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: MultiBlocProvider(
          providers: [
            BlocProvider<AuthBloc>(create: (_) => SynastryAuthBloc()),
            BlocProvider.value(value: bloc),
            BlocProvider.value(value: search),
          ],
          child: const Scaffold(body: SynastryScreen()),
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

  @override
  Future<List<SynastryProfile>> getProfiles() async => withProfiles
      ? [
          _profile('p1', 'Anjali'),
          _profile('p2', 'Minh Ha'),
          _profile('p3', 'Thu Ha'),
        ]
      : const [];

  @override
  Future<SynastryWallet> getWallet() async => SynastryWallet(
    turnsRemaining: 3,
    turnGrant: 4,
    profilesUsed: withProfiles ? 3 : 0,
    profileCap: 4,
    tier: tier,
    canCreateProfile: !capReached,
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
          SynastryTurnStatus.answeredOpened,
          DateTime.utc(2026, 8, 10),
        ),
        _turn(
          't2',
          'p2',
          SynastryTurnStatus.pending,
          DateTime.utc(2026, 9, 22),
        ),
      ],
      hasNextPage: false,
    );
  }

  @override
  Future<SynastryProfile> createProfile(CreateSynastryProfile input) async =>
      _profile('p-new', input.name);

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
      displayName: 'Paris, France',
      latitude: 48.8566,
      longitude: 2.3522,
      city: 'Paris',
      country: 'France',
      timezone: 'Europe/Paris',
    ),
  ];
}
