import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:lifelight/app/router/routes.dart';
import 'package:lifelight/core/theme/app_theme.dart';
import 'package:lifelight/core/bloc/auth/auth_bloc.dart';
import 'package:lifelight/gen/assets.gen.dart';
import 'package:lifelight/presentation/synastry/cubit/synastry_reading_tab_cubit.dart';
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
import 'package:lifelight/presentation/synastry/synastry_reading_screen.dart';
import 'package:lifelight/presentation/synastry/synastry_sealed_envelope_screen.dart';

import 'support/synastry_auth_bloc.dart';

/// The reason F-06 and F-07 share one bloc: the envelope opens the reading and
/// starts its narrative stream, then *replaces* itself with F-07. A per-route
/// bloc would be closed by that replacement and the stream cancelled.
void main() {
  testWidgets(
    'the narrative keeps streaming across the envelope → reading replacement',
    (tester) async {
      final repository = _SynastryRepository();
      await _pumpFlow(tester, repository);

      // F-06: open the envelope.
      await tester.tap(find.byKey(SynastryKey.sealedEnvelope));
      for (var frame = 0; frame < 12; frame++) {
        await tester.pump(const Duration(milliseconds: 50));
      }

      // F-07 replaced it, and the envelope is gone rather than stacked behind.
      expect(find.byKey(SynastryKey.readingScreen), findsOneWidget);
      expect(find.byKey(SynastryKey.sealedScreen), findsNothing);

      // The subscription opened before the replacement is still live: a frame
      // emitted now must still reach the reading screen's bloc.
      expect(repository.streamCancelled, isFalse);
      repository.emit(
        const SynastryTextDeltaStreamEvent(
          sequence: 1,
          turnId: 't1',
          content: 'arrived after the replacement',
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      final bloc = tester
          .element(find.byKey(SynastryKey.readingScreen))
          .read<SynastryReadingFlowBloc>();
      expect(bloc.state.streamedText, 'arrived after the replacement');
      expect(bloc.state.isStreaming, isTrue);

      await repository.close();
    },
  );

  testWidgets('leaving the flow entirely cancels the stream', (tester) async {
    final repository = _SynastryRepository();
    await _pumpFlow(tester, repository);

    await tester.tap(find.byKey(SynastryKey.sealedEnvelope));
    for (var frame = 0; frame < 12; frame++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
    expect(repository.streamCancelled, isFalse);

    // Back out of the reading flow: the shell goes with it, and so must the
    // subscription — nothing should keep streaming behind a screen that is no
    // longer on the stack.
    tester
        .element(find.byKey(SynastryKey.readingScreen))
        .go(Routes.synastryLetters);
    await tester.pumpAndSettle();

    expect(repository.streamCancelled, isTrue);
    await repository.close();
  });
}

/// Mounts a router shaped like the app's reading `ShellRoute`: one
/// [SynastryReadingFlowBloc] provided above both routes.
Future<void> _pumpFlow(
  WidgetTester tester,
  _SynastryRepository repository,
) async {
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);

  final router = GoRouter(
    initialLocation: '/synastry/letters/t1',
    routes: [
      GoRoute(
        path: Routes.synastryLetters,
        builder: (_, _) => const Scaffold(body: SizedBox.shrink()),
      ),
      ShellRoute(
        builder: (_, _, child) => MultiBlocProvider(
          providers: [
            BlocProvider<AuthBloc>(create: (_) => SynastryAuthBloc()),
            BlocProvider<SynastryReadingFlowBloc>(
              create: (_) => SynastryReadingFlowBloc(repository),
            ),
          ],
          child: child,
        ),
        routes: [
          GoRoute(
            path: Routes.synastryResult,
            builder: (context, state) => SynastrySealedEnvelopeScreen(
              turnId: state.pathParameters['turnId']!,
              onOpened: (turn) => context.pushReplacement(
                Routes.synastryReading,
                extra: SynastryReadingArgs(turn: turn),
              ),
            ),
          ),
          GoRoute(
            path: Routes.synastryReading,
            builder: (context, state) => BlocProvider(
              create: (_) => SynastryReadingTabCubit(),
              child: SynastryReadingScreen(
                turn: (state.extra! as SynastryReadingArgs).turn,
              ),
            ),
          ),
        ],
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
      ),
    ),
  );
  await tester.pumpAndSettle();
  final context = tester.element(find.byKey(SynastryKey.sealedScreen));
  await tester.runAsync(
    () => Future.wait([
      precacheImage(
        Assets.images.ornamentalDialogBackground.provider(),
        context,
      ),
      precacheImage(
        Assets.images.synastry.imageSynastryEnvelopeFlap.provider(),
        context,
      ),
    ]),
  );
  await tester.pumpAndSettle();
}

final class _SynastryRepository implements ISynastryRepository {
  final _controller = StreamController<SynastryStreamEvent>.broadcast();
  bool streamCancelled = false;

  void emit(SynastryStreamEvent event) => _controller.add(event);

  Future<void> close() => _controller.close();

  @override
  Future<SynastryTurn> openTurn(String turnId) async => SynastryTurn(
    id: 't1',
    profileId: 'p1',
    relationshipIntent: SynastryRelationshipIntent.love,
    astrologyMode: AstrologyMode.western,
    dashaWindowPreset: SynastryWindowPreset.threeYears,
    status: SynastryTurnStatus.answeredOpened,
    createdAt: DateTime.utc(2026, 9, 23),
    contentAccess: SynastryContentAccess.full,
    resultText: 'the settled reading',
  );

  @override
  Stream<SynastryStreamEvent> streamTurn(String turnId, {int after = 0}) {
    // A plain `.stream` would report no cancellation, which is the very thing
    // these tests assert on.
    late StreamController<SynastryStreamEvent> proxy;
    StreamSubscription<SynastryStreamEvent>? subscription;
    proxy = StreamController<SynastryStreamEvent>(
      onListen: () => subscription = _controller.stream.listen(proxy.add),
      onCancel: () async {
        streamCancelled = true;
        await subscription?.cancel();
        await proxy.close();
      },
    );
    return proxy.stream;
  }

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
