import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/core/bloc/auth/auth_bloc.dart';
import 'package:lifelight/core/theme/app_theme.dart';
import 'package:lifelight/domain/astrology/entities/astrology_mode.dart';
import 'package:lifelight/domain/synastry/entities/synastry_profile.dart';
import 'package:lifelight/domain/synastry/entities/synastry_stream_event.dart';
import 'package:lifelight/domain/synastry/entities/synastry_turn.dart';
import 'package:lifelight/domain/synastry/entities/synastry_turn_page.dart';
import 'package:lifelight/domain/synastry/entities/synastry_wallet.dart';
import 'package:lifelight/domain/synastry/i_synastry_repository.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/synastry/bloc/synastry_reading_flow_bloc.dart';
import 'package:lifelight/presentation/synastry/cubit/synastry_reading_tab_cubit.dart';
import 'package:lifelight/presentation/synastry/keys/synastry_key.dart';
import 'package:lifelight/presentation/synastry/synastry_reading_screen.dart';

import 'support/synastry_auth_bloc.dart';

void main() {
  testWidgets('screen keeps shimmer until the stream emits done', (
    tester,
  ) async {
    final events = StreamController<SynastryStreamEvent>.broadcast();
    final bloc = SynastryReadingFlowBloc(_Repository(events));
    addTearDown(() async {
      await bloc.close();
      await events.close();
    });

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
              BlocProvider<SynastryReadingFlowBloc>.value(value: bloc),
              BlocProvider<SynastryReadingTabCubit>(
                create: (_) => SynastryReadingTabCubit(),
              ),
            ],
            child: SynastryReadingScreen(turn: _turn),
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump();

    expect(find.byKey(SynastryKey.readingShimmer), findsOneWidget);

    events.add(const SynastryDoneStreamEvent(sequence: 1, turnId: 't1'));
    await tester.pump();
    await tester.pump();

    expect(find.byKey(SynastryKey.readingShimmer), findsNothing);
    expect(find.byKey(SynastryKey.readingNarrative), findsOneWidget);
  });

  testWidgets(
    'renders the opened data immediately while the stream is still running',
    (tester) async {
      final events = StreamController<SynastryStreamEvent>.broadcast();
      final openGate = Completer<SynastryTurn>();
      final bloc = SynastryReadingFlowBloc(
        _Repository(events, openGate: openGate),
      );
      addTearDown(() async {
        await bloc.close();
        await events.close();
      });

      await _pumpScreen(tester, bloc);
      expect(find.byKey(SynastryKey.readingSkeleton), findsOneWidget);

      openGate.complete(_loadedTurn);
      await tester.pump();
      await tester.pump();

      expect(find.text('Loaded narrative.'), findsOneWidget);
      expect(find.byKey(SynastryKey.readingShimmer), findsOneWidget);
    },
  );
}

Future<void> _pumpScreen(
  WidgetTester tester,
  SynastryReadingFlowBloc bloc,
) async {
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
            BlocProvider<SynastryReadingFlowBloc>.value(value: bloc),
            BlocProvider<SynastryReadingTabCubit>(
              create: (_) => SynastryReadingTabCubit(),
            ),
          ],
          child: SynastryReadingScreen(turn: _turn),
        ),
      ),
    ),
  );
  await tester.pump();
  await tester.pump();
}

final _turn = SynastryTurn(
  id: 't1',
  profileId: 'p1',
  relationshipIntent: SynastryRelationshipIntent.love,
  astrologyMode: AstrologyMode.western,
  dashaWindowPreset: SynastryWindowPreset.threeYears,
  status: SynastryTurnStatus.answeredOpened,
  createdAt: DateTime.utc(2026, 9, 25),
  contentAccess: SynastryContentAccess.full,
);

final _loadedTurn = SynastryTurn(
  id: 't1',
  profileId: 'p1',
  relationshipIntent: SynastryRelationshipIntent.love,
  astrologyMode: AstrologyMode.western,
  dashaWindowPreset: SynastryWindowPreset.threeYears,
  status: SynastryTurnStatus.answeredOpened,
  createdAt: DateTime.utc(2026, 9, 25),
  contentAccess: SynastryContentAccess.full,
  resultText: 'Loaded narrative.',
);

final class _Repository implements ISynastryRepository {
  _Repository(this.events, {this.openGate});

  final StreamController<SynastryStreamEvent> events;
  final Completer<SynastryTurn>? openGate;

  @override
  Future<SynastryTurn> openTurn(String turnId) =>
      openGate?.future ?? Future.value(_turn);

  @override
  Stream<SynastryStreamEvent> streamTurn(String turnId, {int after = 0}) =>
      events.stream;

  @override
  Future<List<SynastryProfile>> getProfiles() => throw UnimplementedError();

  @override
  Future<SynastryProfile> createProfile(CreateSynastryProfile input) =>
      throw UnimplementedError();

  @override
  Future<SynastryWallet> getWallet() => throw UnimplementedError();

  @override
  Future<SynastryTurnPage> getTurns({int page = 1, int limit = 20}) =>
      throw UnimplementedError();

  @override
  Future<SynastryTurn> getTurn(String turnId) => throw UnimplementedError();

  @override
  Future<SynastryTurn> submitTurn({
    required String profileId,
    required SynastryRelationshipIntent relationshipIntent,
    AstrologyMode astrologyMode = AstrologyMode.western,
    SynastryWindowPreset windowPreset = SynastryWindowPreset.threeYears,
  }) => throw UnimplementedError();
}
