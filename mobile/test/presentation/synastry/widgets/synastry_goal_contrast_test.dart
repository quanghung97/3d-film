import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/common/widgets/keys/app_chip_key.dart';
import 'package:lifelight/core/theme/app_colors.dart';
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

import '../support/synastry_auth_bloc.dart';

/// The goal chips sit on the tab's dark background, where Figma gives them
/// white (unselected) and gold (selected) labels. The chip's own default is
/// the dark-blue it uses on light sheets, which would be unreadable here.
void main() {
  testWidgets('the goal chips stay legible on the dark tab', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final bloc = SynastryWorkflowBloc(_Repository());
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
    await tester.tap(find.byKey(SynastryKey.profile('p1')));
    await tester.pumpAndSettle();

    final context = tester.element(find.byKey(SynastryKey.title));
    final onDark = context.appColors.text.base.white;
    final labels = tester
        .widgetList<Text>(
          find.descendant(
            of: find.byKey(SynastryKey.intent('friendship')),
            matching: find.byKey(AppChipKey.label),
          ),
        )
        .toList();

    expect(labels, hasLength(1));
    expect(
      labels.single.style?.color,
      onDark,
      reason: 'an unselected goal reads white on the dark tab, as in F-04',
    );
  });
}

SynastryProfile get _profile => SynastryProfile(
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

final class _Repository implements ISynastryRepository {
  @override
  Future<List<SynastryProfile>> getProfiles() async => [_profile];

  @override
  Future<SynastryWallet> getWallet() async => const SynastryWallet(
    turnsRemaining: 3,
    turnGrant: 4,
    profilesUsed: 1,
    profileCap: 4,
    tier: SynastryTier.pro,
    canCreateProfile: true,
    contentLocked: false,
  );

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
