import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/domain/core/failures/app_failure.dart';
import 'package:lifelight/domain/core/failures/app_failure_reason.dart';
import 'package:lifelight/common/widgets/keys/app_bar_wrapper_key.dart';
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
import 'package:lifelight/presentation/synastry/keys/synastry_key.dart';
import 'package:lifelight/presentation/synastry/synastry_sealed_envelope_screen.dart';

/// S-10-02 slice 2 (F-06): the sealed envelope never leaks reading content,
/// opens exactly once per deliberate tap, and stays sealed/retryable on
/// failure.
void main() {
  testWidgets('renders the sealed envelope, sealed for a tap', (tester) async {
    await _mount(tester, _Repository());

    expect(find.byKey(SynastryKey.sealedScreen), findsOneWidget);
    expect(find.byKey(SynastryKey.sealedEnvelope), findsOneWidget);
    expect(find.byKey(SynastryKey.sealedLoading), findsNothing);
    expect(find.byKey(SynastryKey.sealedError), findsNothing);
  });

  testWidgets(
    'never renders reading content even when the opened turn carries it',
    (tester) async {
      final repository = _Repository(
        resultText: 'SECRET REVEAL: 87% compatible',
      );
      await _mount(tester, repository);

      await tester.tap(find.byKey(SynastryKey.sealedEnvelope));
      await tester.pumpAndSettle();

      expect(
        find.text('SECRET REVEAL: 87% compatible'),
        findsNothing,
        reason: 'F-06 never renders resultText; F-07 owns that',
      );
    },
  );

  testWidgets('a tap calls openTurn exactly once', (tester) async {
    final repository = _Repository();
    await _mount(tester, repository);

    await tester.tap(find.byKey(SynastryKey.sealedEnvelope));
    await tester.pumpAndSettle();

    expect(repository.openCalls, ['t1']);
  });

  testWidgets('a second rapid tap while a request is in flight does not call '
      'openTurn again', (tester) async {
    final gate = Completer<SynastryTurn>();
    final repository = _Repository(gate: gate);
    await _mount(tester, repository);

    await tester.tap(find.byKey(SynastryKey.sealedEnvelope));
    await tester.pump();
    expect(find.byKey(SynastryKey.sealedLoading), findsOneWidget);

    // Rapid re-entry while the first request is still in flight.
    await tester.tap(find.byKey(SynastryKey.sealedEnvelope));
    await tester.pump();

    expect(repository.openCalls, ['t1']);

    gate.complete(_turn(status: SynastryTurnStatus.answeredOpened));
    await tester.pumpAndSettle();
  });

  testWidgets('renders the loading state while opening', (tester) async {
    final gate = Completer<SynastryTurn>();
    await _mount(tester, _Repository(gate: gate));

    await tester.tap(find.byKey(SynastryKey.sealedEnvelope));
    await tester.pump();

    expect(find.byKey(SynastryKey.sealedLoading), findsOneWidget);

    gate.complete(_turn(status: SynastryTurnStatus.answeredOpened));
    await tester.pumpAndSettle();
  });

  testWidgets(
    'a failed open renders the error+retry state and leaves the envelope '
    'sealed',
    (tester) async {
      final repository = _Repository.error();
      await _mount(tester, repository);

      await tester.tap(find.byKey(SynastryKey.sealedEnvelope));
      await tester.pumpAndSettle();

      expect(find.byKey(SynastryKey.sealedError), findsOneWidget);
      expect(find.byKey(SynastryKey.sealedRetryButton), findsOneWidget);
      expect(
        find.byKey(SynastryKey.sealedEnvelope),
        findsNothing,
        reason: 'the error state replaces the tap target until retried',
      );
    },
  );

  testWidgets('retrying after a failure calls openTurn again and can '
      'succeed', (tester) async {
    final repository = _Repository.error();
    await _mount(tester, repository);

    await tester.tap(find.byKey(SynastryKey.sealedEnvelope));
    await tester.pumpAndSettle();
    expect(find.byKey(SynastryKey.sealedError), findsOneWidget);

    repository.stopFailing();
    await tester.tap(find.byKey(SynastryKey.sealedRetryButton));
    await tester.pumpAndSettle();

    expect(find.byKey(SynastryKey.sealedError), findsNothing);
    expect(repository.openCalls, ['t1', 't1']);
  });

  testWidgets('a successful open invokes onOpened exactly once', (
    tester,
  ) async {
    final repository = _Repository();
    var openedCount = 0;
    String? openedTurnId;
    await _mount(
      tester,
      repository,
      onOpened: (turn) {
        openedCount++;
        openedTurnId = turn.id;
      },
    );

    await tester.tap(find.byKey(SynastryKey.sealedEnvelope));
    await tester.pumpAndSettle();

    expect(openedCount, 1);
    expect(openedTurnId, 't1');
  });

  testWidgets('repeated successful opens consume the handoff only once', (
    tester,
  ) async {
    final repository = _Repository();
    var openedCount = 0;
    await _mount(tester, repository, onOpened: (_) => openedCount++);

    await tester.tap(find.byKey(SynastryKey.sealedEnvelope));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(SynastryKey.sealedEnvelope));
    await tester.pumpAndSettle();
    expect(openedCount, 1);
  });

  testWidgets('a failed open does not consume the successful retry handoff', (
    tester,
  ) async {
    final repository = _Repository.error();
    var openedCount = 0;
    await _mount(tester, repository, onOpened: (_) => openedCount++);
    await tester.tap(find.byKey(SynastryKey.sealedEnvelope));
    await tester.pumpAndSettle();
    expect(openedCount, 0);

    repository.stopFailing();
    await tester.tap(find.byKey(SynastryKey.sealedRetryButton));
    await tester.pumpAndSettle();
    expect(openedCount, 1);
    expect(repository.openCalls, ['t1', 't1']);
  });

  testWidgets(
    'exposes the partner/intent metadata via the envelope semantics, not '
    'a visible text row (Figma 424:8023 has none)',
    (tester) async {
      final handle = tester.ensureSemantics();
      await _mount(
        tester,
        _Repository(),
        relationshipIntent: SynastryRelationshipIntent.love,
        partnerName: 'Anjali',
      );

      final semantics = tester.getSemantics(
        find.byKey(SynastryKey.sealedEnvelope),
      );
      expect(semantics.label, contains('Anjali'));
      expect(semantics.label, contains('Love'));
      expect(find.text('Anjali'), findsNothing);
      handle.dispose();
    },
  );

  testWidgets('tapping back returns without opening', (tester) async {
    final repository = _Repository();
    await _mount(tester, repository, wrapInNavigator: true);

    await tester.tap(find.byKey(AppBarWrapperKey.backButton));
    await tester.pumpAndSettle();

    expect(find.byKey(SynastryKey.sealedScreen), findsNothing);
    expect(repository.openCalls, isEmpty);
  });
}

SynastryTurn _turn({required SynastryTurnStatus status, String? resultText}) =>
    SynastryTurn(
      id: 't1',
      profileId: 'p1',
      relationshipIntent: SynastryRelationshipIntent.love,
      astrologyMode: AstrologyMode.western,
      dashaWindowPreset: SynastryWindowPreset.threeYears,
      status: status,
      createdAt: DateTime.utc(2026, 9, 20),
      resultText: resultText,
    );

Future<void> _mount(
  WidgetTester tester,
  _Repository repository, {
  ValueChanged<SynastryTurn>? onOpened,
  bool wrapInNavigator = false,
  SynastryRelationshipIntent? relationshipIntent,
  String? partnerName,
}) async {
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final bloc = SynastryReadingFlowBloc(repository);
  addTearDown(bloc.close);

  final screen = BlocProvider<SynastryReadingFlowBloc>.value(
    value: bloc,
    child: SynastrySealedEnvelopeScreen(
      turnId: 't1',
      onOpened: onOpened,
      relationshipIntent: relationshipIntent,
      partnerName: partnerName,
    ),
  );

  await tester.pumpWidget(
    ScreenUtilPlusInit(
      designSize: const Size(390, 844),
      builder: (_, _) => MaterialApp(
        theme: AppTheme.western,
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: wrapInNavigator
            ? Navigator(
                onGenerateRoute: (_) =>
                    MaterialPageRoute<void>(builder: (_) => screen),
              )
            : screen,
      ),
    ),
  );
  await tester.pumpAndSettle();
}

final class _Repository implements ISynastryRepository {
  _Repository({this.resultText, this.gate}) : _error = null;
  _Repository.error()
    : resultText = null,
      gate = null,
      _error = const AppFailure(AppFailureReason.network);

  final String? resultText;
  final Completer<SynastryTurn>? gate;
  AppFailure? _error;
  final openCalls = <String>[];

  void stopFailing() => _error = null;

  @override
  Stream<SynastryStreamEvent> streamTurn(String turnId, {int after = 0}) =>
      const Stream.empty();

  @override
  Future<SynastryTurn> getTurn(String turnId) => throw UnimplementedError();

  @override
  Future<SynastryTurn> openTurn(String turnId) async {
    openCalls.add(turnId);
    if (_error case final error?) throw error;
    final gateFuture = gate;
    if (gateFuture != null) return gateFuture.future;
    return _turn(
      status: SynastryTurnStatus.answeredOpened,
      resultText: resultText,
    );
  }

  @override
  Future<List<SynastryProfile>> getProfiles() async => const [];

  @override
  Future<SynastryProfile> createProfile(CreateSynastryProfile input) =>
      throw UnimplementedError();

  @override
  Future<SynastryWallet> getWallet() => throw UnimplementedError();

  @override
  Future<SynastryTurnPage> getTurns({int page = 1, int limit = 20}) =>
      throw UnimplementedError();

  @override
  Future<SynastryTurn> submitTurn({
    required String profileId,
    required SynastryRelationshipIntent relationshipIntent,
    AstrologyMode astrologyMode = AstrologyMode.western,
    SynastryWindowPreset windowPreset = SynastryWindowPreset.threeYears,
  }) => throw UnimplementedError();
}
