import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:astara/common/scaffold/app_scaffold.dart';
import 'package:astara/gen/assets.gen.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:astara/common/widgets/keys/app_bar_wrapper_key.dart';
import 'package:astara/core/bloc/auth/auth_bloc.dart';
import 'package:astara/core/theme/app_theme.dart';
import 'package:astara/domain/astrology/entities/astrology_mode.dart';
import 'package:astara/domain/onboarding/entities/birth_place_entity.dart';
import 'package:astara/domain/onboarding/i_birth_place_repository.dart';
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
import '../../visual/ui_evidence_capture.dart';
import 'package:astara/presentation/synastry/synastry_pending/widgets/synastry_pending_content.dart';

/// F-05: the full-screen "pending" view pushed once a reading is accepted.
void main() {
  setUpAll(loadUiEvidenceFonts);
  testWidgets(
    'descriptions stay selected across progress, rebuild and locale',
    (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final progress = ValueNotifier(0);
      final locale = ValueNotifier(const Locale('vi'));
      addTearDown(progress.dispose);
      addTearDown(locale.dispose);
      await tester.pumpWidget(
        ScreenUtilPlusInit(
          designSize: const Size(390, 844),
          builder: (_, _) => ValueListenableBuilder<Locale>(
            valueListenable: locale,
            builder: (_, value, _) => MaterialApp(
              theme: AppTheme.western,
              locale: value,
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: RepaintBoundary(
                key: SynastryKey.captureBoundary,
                child: AppScaffold(
                  title: '',
                  paddingAll: EdgeInsets.zero,
                  body: ValueListenableBuilder<int>(
                    valueListenable: progress,
                    builder: (_, value, _) =>
                        SynastryPendingContent(progressPercent: value),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pump();
      List<String> descriptions() => [
        for (var phase = 0; phase < 3; phase++)
          tester
              .widget<Text>(
                find.byKey(SynastryKey.pendingPhaseDescription(phase)),
              )
              .data!,
      ];
      final vi = await AppLocalizations.delegate.load(const Locale('vi'));
      final en = await AppLocalizations.delegate.load(const Locale('en'));
      List<List<String>> variants(AppLocalizations l10n) => [
        [
          l10n.synastryPendingPreparationDescription,
          l10n.synastryPendingPreparationDescription2,
          l10n.synastryPendingPreparationDescription3,
          l10n.synastryPendingPreparationDescription4,
        ],
        [
          l10n.synastryPendingNarrativeDescription,
          l10n.synastryPendingNarrativeDescription2,
          l10n.synastryPendingNarrativeDescription3,
          l10n.synastryPendingNarrativeDescription4,
        ],
      ];
      final captureContext = tester.element(
        find.byKey(SynastryKey.pendingScroll),
      );
      await tester.runAsync(() async {
        for (final image in [
          Assets.images.transitOrbit.backgroundMoon.provider(),
          Assets.images.synastry.imageSynastryHandsReaching1.provider(),
          Assets.images.synastry.imageSynastryHandsReaching2.provider(),
          const AssetImage('assets/images/synastry/pending_envelope.webp'),
          const AssetImage('assets/images/synastry/pending_magnifier.webp'),
        ]) {
          await precacheImage(image, captureContext);
        }
      });
      await tester.pump();
      final initial = descriptions();
      final selected = [
        for (var phase = 0; phase < 2; phase++)
          variants(vi)[phase].indexOf(initial[phase]),
      ];
      expect(selected, everyElement(inInclusiveRange(0, 3)));
      expect(initial[2], vi.synastryPendingFinalizationDescription);
      for (final value in [45, 90, 90, 0]) {
        progress.value = value;
        await tester.pump(const Duration(milliseconds: 350));
        expect(descriptions(), initial);
      }
      await tester.runAsync(
        () => captureUiEvidence(
          tester,
          SynastryKey.captureBoundary,
          screen: 'synastry-pending',
          state: 'selected-${selected.join('-')}',
          locale: 'vi',
          theme: 'western',
        ),
      );
      locale.value = const Locale('en');
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));
      expect(descriptions(), [
        for (var phase = 0; phase < 2; phase++)
          variants(en)[phase][selected[phase]],
        en.synastryPendingFinalizationDescription,
      ]);
      await tester.runAsync(
        () => captureUiEvidence(
          tester,
          SynastryKey.captureBoundary,
          screen: 'synastry-pending',
          state: 'selected-${selected.join('-')}',
          locale: 'en',
          theme: 'western',
        ),
      );
      locale.value = const Locale('vi');
      await tester.pump();
      await tester.pump();
      expect(descriptions(), initial);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox.shrink());
    },
  );
  testWidgets('mounted milestones fade without changing row geometry', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final progress = ValueNotifier(0);
    addTearDown(progress.dispose);
    await tester.pumpWidget(
      ScreenUtilPlusInit(
        designSize: const Size(390, 844),
        builder: (_, _) => MaterialApp(
          theme: AppTheme.western,
          locale: const Locale('vi'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: RepaintBoundary(
            key: SynastryKey.captureBoundary,
            child: AppScaffold(
              title: '',
              paddingAll: EdgeInsets.zero,
              body: ValueListenableBuilder<int>(
                valueListenable: progress,
                builder: (_, value, _) =>
                    SynastryPendingContent(progressPercent: value),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 300));
    List<Rect> geometry() => [
      for (var phase = 0; phase < 3; phase++)
        tester.getRect(find.byKey(SynastryKey.pendingPhase(phase))),
    ];
    final initial = geometry();
    await tester.runAsync(
      () => captureUiEvidence(
        tester,
        SynastryKey.captureBoundary,
        screen: 'synastry-pending',
        state: 'transition-initial-0',
        locale: 'vi',
        theme: 'western',
      ),
    );
    // The spinner must not consume the original 217.w text column.
    List<Size> textSizes() {
      final sizes = <Size>[];
      void visit(RenderObject object) {
        if (object is RenderParagraph) {
          sizes.add(Size(object.constraints.maxWidth, object.size.height));
        }
        object.visitChildren(visit);
      }

      for (var phase = 0; phase < 3; phase++) {
        visit(tester.renderObject(find.byKey(SynastryKey.pendingPhase(phase))));
      }
      return sizes;
    }

    final initialText = textSizes();
    expect(
      initialText.every((size) => (size.width - 217.w).abs() < 0.01),
      isTrue,
    );
    Offset titlePosition(int phase) {
      RenderParagraph? title;
      void visit(RenderObject object) {
        if (object is RenderParagraph) title ??= object;
        object.visitChildren(visit);
      }

      visit(tester.renderObject(find.byKey(SynastryKey.pendingPhase(phase))));
      return title!.localToGlobal(Offset.zero);
    }

    for (final milestone in [45, 90]) {
      progress.value = milestone;
      await tester.pump();
      final active = milestone == 45 ? 1 : 2;
      expect(
        tester.widget(find.byKey(SynastryKey.pendingPhase(active))),
        isA<AnimatedOpacity>(),
      );
      final row = tester.renderObject<RenderAnimatedOpacity>(
        find.byKey(SynastryKey.pendingPhase(active)),
      );
      expect(row.opacity.value, 0.5);
      final startTitle = titlePosition(active);
      Offset? middleTitle;
      for (var frame = 0; frame < 6; frame++) {
        await tester.pump(const Duration(milliseconds: 50));
        if (frame == 2) {
          expect(row.opacity.value, allOf(greaterThan(0.5), lessThan(1)));
          middleTitle = titlePosition(active);
          expect(middleTitle.dy, greaterThan(startTitle.dy));
        }
        expect(geometry(), initial);
        expect(textSizes(), initialText);
        await tester.runAsync(
          () => captureUiEvidence(
            tester,
            SynastryKey.captureBoundary,
            screen: 'synastry-pending',
            state: 'transition-to-$milestone-frame-$frame',
            locale: 'vi',
            theme: 'western',
          ),
        );
      }
      expect(row.opacity.value, 1);
      expect(titlePosition(active).dy, greaterThan(middleTitle!.dy));
      expect(titlePosition(active).dx, startTitle.dx);
      await tester.pump(const Duration(milliseconds: 1));
      await tester.pump();
      for (var phase = 0; phase < 3; phase++) {
        expect(
          find.byKey(SynastryKey.pendingIndicator(phase)),
          phase == active ? findsOneWidget : findsNothing,
        );
      }
    }
    await tester.pumpWidget(const SizedBox.shrink());
  });
  for (final progress in [0, 45, 90]) {
    testWidgets('phase $progress renders and survives mounted resizing', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      tester.view.padding = const FakeViewPadding(top: 44, bottom: 34);
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        ScreenUtilPlusInit(
          designSize: const Size(390, 844),
          builder: (_, _) => MaterialApp(
            theme: AppTheme.western,
            locale: const Locale('vi'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: RepaintBoundary(
              key: SynastryKey.captureBoundary,
              child: AppScaffold(
                title: '',
                paddingAppBar: EdgeInsets.symmetric(horizontal: 24.w),
                paddingAll: EdgeInsets.zero,
                body: SynastryPendingContent(progressPercent: progress),
              ),
            ),
          ),
        ),
      );
      final captureContext = tester.element(
        find.byKey(SynastryKey.pendingScroll),
      );
      await tester.runAsync(() async {
        await precacheImage(
          Assets.images.transitOrbit.backgroundMoon.provider(),
          captureContext,
        );
        await precacheImage(
          Assets.images.synastry.imageSynastryHandsReaching1.provider(),
          captureContext,
        );
        await precacheImage(
          Assets.images.synastry.imageSynastryHandsReaching2.provider(),
          captureContext,
        );
        await precacheImage(
          const AssetImage('assets/images/synastry/pending_envelope.webp'),
          captureContext,
        );
        await precacheImage(
          const AssetImage('assets/images/synastry/pending_magnifier.webp'),
          captureContext,
        );
      });
      await tester.pump();
      final active = progress >= 90 ? 2 : (progress >= 45 ? 1 : 0);
      for (var phase = 0; phase < 3; phase++) {
        expect(
          tester
              .widget<AnimatedOpacity>(
                find.byKey(SynastryKey.pendingPhase(phase)),
              )
              .opacity,
          phase <= active ? 1 : 0.5,
        );
      }
      expect(find.byKey(SynastryKey.pendingIndicator(active)), findsOneWidget);
      await tester.runAsync(
        () => captureUiEvidence(
          tester,
          SynastryKey.captureBoundary,
          screen: 'synastry-pending',
          state: 'milestone-$progress',
          locale: 'vi',
          theme: 'western',
        ),
      );
      if (const bool.fromEnvironment('CAPTURE_UI_ANIMATION')) {
        for (var frame = 0; frame < 24; frame++) {
          await tester.pump(const Duration(milliseconds: 100));
          await tester.runAsync(
            () => captureUiEvidence(
              tester,
              SynastryKey.captureBoundary,
              screen: 'synastry-pending',
              state:
                  'milestone-$progress-spinner-frame-${frame.toString().padLeft(3, '0')}',
              locale: 'vi',
              theme: 'western',
            ),
          );
        }
      }
      for (final size in [
        const Size(320, 568),
        const Size(844, 390),
        const Size(768, 1024),
      ]) {
        tester.view.physicalSize = size;
        await tester.pump();
        expect(tester.takeException(), isNull);
        expect(
          find.byKey(SynastryKey.pendingIndicator(active)),
          findsOneWidget,
        );
      }
      await tester.pumpWidget(const SizedBox.shrink());
    });
  }
  testWidgets('an accepted submission opens the pending screen', (
    tester,
  ) async {
    final harness = await _submit(tester);

    expect(find.byKey(SynastryKey.pendingScreen), findsOneWidget);
    expect(find.byKey(SynastryKey.pendingTitle), findsOneWidget);
    expect(find.byKey(SynastryKey.pendingPhase(0)), findsOneWidget);
    expect(find.byKey(SynastryKey.pendingPhase(1)), findsOneWidget);
    expect(find.byKey(SynastryKey.pendingPhase(2)), findsOneWidget);
    expect(
      tester
          .widget<AnimatedOpacity>(find.byKey(SynastryKey.pendingPhase(1)))
          .opacity,
      0.5,
    );
    expect(find.byKey(SynastryKey.pendingIndicator(0)), findsOneWidget);

    harness.stopPolling();
  });

  testWidgets('the pending screen shows no reading content', (tester) async {
    final harness = await _submit(
      tester,
      resultText: 'SECRET REVEAL: 87% compatible',
    );

    expect(find.byKey(SynastryKey.pendingScreen), findsOneWidget);
    expect(
      find.text('SECRET REVEAL: 87% compatible'),
      findsNothing,
      reason: 'F-06 owns the reveal; the pending view shows progress only',
    );

    harness.stopPolling();
  });

  testWidgets('tapping back dismisses the pending screen', (tester) async {
    final harness = await _submit(tester);

    // The back affordance is `AppScaffold`'s shared top bar, not a
    // feature-local button, so it carries the common key.
    await tester.tap(find.byKey(AppBarWrapperKey.backButton));
    // The tab's own indefinite spinner stays alive underneath, so only pump
    // the pop transition in bounded steps rather than `pumpAndSettle`.
    await _pumpUntilPopped(tester);

    expect(find.byKey(SynastryKey.pendingScreen), findsNothing);
    expect(find.byKey(SynastryKey.screen), findsOneWidget);

    harness.stopPolling();
  });

  testWidgets(
    'the pending screen dismisses itself once the turn is no longer pending',
    (tester) async {
      final harness = await _submit(tester);
      expect(
        find.byKey(SynastryKey.pendingScreen),
        findsOneWidget,
        reason: 'the dismiss has nothing to prove without the screen open',
      );

      // The workflow bloc polls the accepted turn on a periodic timer, so
      // `pumpAndSettle` never quiesces here — pump in bounded steps instead.
      harness.bloc.add(const SynastryWorkflowEvent.submissionHandled());
      await _pumpUntilPopped(tester);

      expect(find.byKey(SynastryKey.pendingScreen), findsNothing);
      expect(find.byKey(SynastryKey.screen), findsOneWidget);

      harness.stopPolling();
    },
  );
}

class _Harness {
  _Harness(this.bloc, this.search);
  final SynastryWorkflowBloc bloc;
  final AddressSearchBloc search;

  /// Ends the accepted turn's status poll.
  ///
  /// An accepted submission leaves the workflow bloc polling on a periodic
  /// timer, and `flutter_test` fails a test that finishes with one pending.
  /// The teardown is too late — that check runs first — so each test stops it
  /// once it has made its assertions.
  void stopPolling() =>
      bloc.add(const SynastryWorkflowEvent.submissionHandled());
}

/// Pumps in bounded steps until [SynastryKey.pendingScreen] leaves the tree
/// or a generous timeout elapses. The tab's own spinner keeps requesting
/// frames indefinitely, so `pumpAndSettle` never quiesces for this route's
/// pop transition.
Future<void> _pumpUntilPopped(WidgetTester tester) async {
  for (var i = 0; i < 20; i++) {
    await tester.pump(const Duration(milliseconds: 50));
    if (find.byKey(SynastryKey.pendingScreen).evaluate().isEmpty) return;
  }
}

/// Mounts the Synastry tab and taps the one saved partner, leaving the pushed
/// F-05 pending screen on top.
Future<_Harness> _submit(WidgetTester tester, {String? resultText}) async {
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final repository = _SynastryRepository()
    ..profiles.add(_profile)
    ..resultText = resultText;
  final bloc = SynastryWorkflowBloc(repository);
  final search = AddressSearchBloc(_BirthPlaces());
  // Closing a bloc under a live tree never completes here, so the teardown
  // drops them without awaiting it.
  addTearDown(() {
    unawaited(bloc.close());
    unawaited(search.close());
  });
  await tester.pumpWidget(_harness(bloc, search));
  bloc.add(const SynastryWorkflowEvent.started());
  await tester.pumpAndSettle();

  await tester.tap(find.byKey(SynastryKey.profile('p1')));
  // The tab keeps its own indefinite spinner alive underneath (`isSubmitting`
  // / `pendingTurn`), so `pumpAndSettle` never quiesces here; settle only the
  // pushed route's transition instead.
  await tester.pump();
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 400));

  return _Harness(bloc, search);
}

Widget _harness(SynastryWorkflowBloc bloc, AddressSearchBloc search) =>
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
            BlocProvider<SynastryWorkflowBloc>.value(value: bloc),
            BlocProvider<AddressSearchBloc>.value(value: search),
          ],
          child: const Scaffold(body: SynastryScreen()),
        ),
      ),
    );

final _profile = SynastryProfile(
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

final class _SynastryRepository implements ISynastryRepository {
  final profiles = <SynastryProfile>[];
  String? resultText;

  @override
  Future<List<SynastryProfile>> getProfiles() async => profiles;

  @override
  Future<SynastryWallet> getWallet() async => const SynastryWallet(
    turnsRemaining: 1,
    turnGrant: 1,
    profilesUsed: 0,
    profileCap: 1,
    tier: SynastryTier.free,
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
  }) async => SynastryTurn(
    id: 't1',
    profileId: profileId,
    relationshipIntent: relationshipIntent,
    astrologyMode: astrologyMode,
    dashaWindowPreset: windowPreset,
    status: SynastryTurnStatus.pending,
    createdAt: DateTime.utc(2026, 9, 23),
    resultText: resultText,
  );

  @override
  Stream<SynastryStreamEvent> streamTurn(String turnId, {int after = 0}) =>
      throw UnimplementedError();

  @override
  Future<SynastryTurn> getTurn(String turnId) async => SynastryTurn(
    id: turnId,
    profileId: 'p1',
    relationshipIntent: SynastryRelationshipIntent.love,
    astrologyMode: AstrologyMode.western,
    dashaWindowPreset: SynastryWindowPreset.threeYears,
    // Still generating: these tests are about the pending view itself, so the
    // poll must not resolve it out from under them.
    status: SynastryTurnStatus.pending,
    createdAt: DateTime.utc(2026, 9, 23),
  );

  @override
  Future<SynastryTurn> openTurn(String turnId) => throw UnimplementedError();
}

final class _BirthPlaces implements IBirthPlaceRepository {
  @override
  Future<List<BirthPlaceEntity>> searchCities(String query) async => [];
}
