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

    testWidgets('keeps the focused profile field above the keyboard', (
      tester,
    ) async {
      await _mount(tester, _Repository());

      await tester.tap(find.byKey(SynastryKey.addProfile));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(SynastryKey.profileBirthCity));

      tester.view.viewInsets = const FakeViewPadding(bottom: 300);
      await tester.pump(const Duration(milliseconds: 250));
      await tester.pump(const Duration(milliseconds: 150));

      final field = tester.getRect(find.byKey(SynastryKey.profileBirthCity));
      expect(
        field.bottom,
        lessThanOrEqualTo(tester.view.physicalSize.height - 300),
        reason: 'the focused field must remain above the keyboard',
      );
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

  group('F-04 opening a partner', () {
    testWidgets('tapping a partner starts their reading straight away', (
      tester,
    ) async {
      final repository = _Repository()..withProfiles = true;
      final bloc = await _mount(tester, repository);

      expect(
        find.byKey(SynastryKey.intent('love')),
        findsNothing,
        reason: 'the goal is no longer chosen on the tab',
      );
      expect(find.byKey(SynastryKey.submit), findsNothing);

      await tester.tap(find.byKey(SynastryKey.profile('p1')));
      await tester.pump();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));

      expect(find.byKey(SynastryKey.pendingScreen), findsOneWidget);
      expect(repository.submitCount, 1);

      // An accepted turn leaves the bloc polling on a periodic timer, and
      // `flutter_test` fails a test that finishes with one pending. The
      // teardown runs too late, so stop it here.
      bloc.add(const SynastryWorkflowEvent.submissionHandled());
      await tester.pump();
    });
  });
}

Future<SynastryWorkflowBloc> _mount(
  WidgetTester tester,
  _Repository repository,
) async {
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
  return bloc;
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

  int submitCount = 0;

  @override
  Future<SynastryTurn> submitTurn({
    required String profileId,
    required SynastryRelationshipIntent relationshipIntent,
    AstrologyMode astrologyMode = AstrologyMode.western,
    SynastryWindowPreset windowPreset = SynastryWindowPreset.threeYears,
  }) async {
    submitCount++;
    return _turn(
      't-new',
      profileId,
      SynastryTurnStatus.pending,
      DateTime.utc(2026, 9, 23),
    );
  }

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
