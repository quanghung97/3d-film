import 'package:astara/app/router/app_router.dart' show rootNavigatorKey;
import 'package:astara/common/widgets/markdown/app_markdown.dart';
import 'package:astara/common/widgets/toast/app_toast.dart';
import 'package:astara/common/widgets/toast/app_toast_type.dart';
import 'package:astara/core/theme/app_spacing.dart';
import 'package:astara/core/theme/app_theme.dart';
import 'package:astara/l10n/app_localizations.dart';
import 'package:astara/presentation/film/film_screen/widgets/film_chrome.dart';
import 'package:astara/presentation/film/keys/film_key.dart';
import 'package:astara/presentation/film/model/film_ui_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../visual/ui_evidence_capture.dart';

const _replayEvidence = ValueKey('film-replay-evidence');
const _errorEvidence = ValueKey('film-error-evidence');
const _readingDockEvidence = ValueKey('film-reading-dock-evidence');
const _waitingEvidence = ValueKey('film-waiting-evidence');

void main() {
  setUpAll(loadUiEvidenceFonts);
  testWidgets('Film generation toast leaves the Retry control visible', (
    tester,
  ) async {
    tester.view
      ..physicalSize = const Size(390, 844)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final ui = ValueNotifier<FilmUiState?>(
      const FilmUiState({
        'view': 'overview',
        'active': true,
        'playStatus': 'failed',
        'labels': {'retry': 'Thử tạo phim lại'},
      }),
    );
    addTearDown(ui.dispose);
    final commands = <FilmAction>[];
    await tester.pumpWidget(
      ScreenUtilPlusInit(
        designSize: const Size(390, 844),
        builder: (_, _) => RepaintBoundary(
          key: _errorEvidence,
          child: MaterialApp(
            navigatorKey: rootNavigatorKey,
            debugShowCheckedModeBanner: false,
            theme: AppTheme.western,
            locale: const Locale('vi'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: Scaffold(
              backgroundColor: Colors.black,
              body: FilmChrome(
                ui: ui,
                action: (action, [_]) => commands.add(action),
              ),
            ),
          ),
        ),
      ),
    );
    final retry = find.byKey(FilmKey.play);
    final message = AppLocalizations.of(
      tester.element(retry),
    )!.filmGenerationFailed;
    AppToast.show(
      message: message,
      type: AppToastType.error,
      messageKey: FilmKey.generationErrorToast,
    );
    await tester.pump();
    expect(find.byKey(FilmKey.generationErrorToast), findsOneWidget);
    expect(retry.hitTestable(), findsOneWidget);
    await tester.runAsync(
      () => captureUiEvidence(
        tester,
        _errorEvidence,
        screen: 'film',
        state: 'generation-error-toast',
        locale: 'vi',
        theme: 'western',
      ),
    );
    await tester.tap(retry);
    expect(commands, contains(FilmAction.retryFilm));
    await tester.pump(const Duration(seconds: 4));
    expect(find.byKey(FilmKey.generationErrorToast), findsNothing);
  });
  testWidgets('event detail dispatches the selected topic to Ask and Play', (
    tester,
  ) async {
    const lead = 'Make time for a conversation at work.';
    const story = '$lead\n\nStart with a specific question.';
    tester.view
      ..physicalSize = const Size(390, 844)
      ..devicePixelRatio = 1;
    tester.view
      ..padding = const FakeViewPadding(top: 44, bottom: 34)
      ..viewPadding = const FakeViewPadding(top: 44, bottom: 34);
    addTearDown(tester.view.reset);
    final ui = ValueNotifier<FilmUiState?>(
      const FilmUiState({
        'view': 'upcoming',
        'active': true,
        'upcoming': {
          'topicId': 'work',
          'card': {
            'title': 'Moon in Libra',
            'at': '2026-10-09T09:41:00Z',
            'scenes': [
              {'id': 'event'},
            ],
            'topics': [
              {
                'topicId': 'work',
                'label': 'Work',
                'title': 'Work and commitment',
                'narrative': story,
                'canAsk': true,
              },
            ],
          },
        },
      }),
    );
    addTearDown(ui.dispose);
    final commands = <FilmAction>[];
    await tester.pumpWidget(
      ScreenUtilPlusInit(
        designSize: const Size(390, 844),
        builder: (_, _) => MaterialApp(
          theme: AppTheme.western,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: FilmChrome(
              ui: ui,
              action: (action, [_]) => commands.add(action),
              onCloseUpcoming: () {},
            ),
          ),
        ),
      ),
    );

    final play = find.byKey(FilmKey.eventDetailPlay);
    final ask = find.byKey(FilmKey.eventDetailAsk);
    final preview = find.byKey(FilmKey.eventDetailPreview);
    final reading = find.byKey(FilmKey.eventDetailStory);
    final surface = find.byKey(FilmKey.eventDetailSurface);
    void expectTopBorderOnly() {
      final decoration =
          tester.widget<DecoratedBox>(surface).decoration as BoxDecoration;
      expect(
        decoration.border,
        const Border(top: BorderSide(color: Color(0x80FFFFFF))),
      );
      expect(
        decoration.borderRadius,
        const BorderRadius.vertical(top: Radius.circular(24)),
      );
    }

    expectTopBorderOnly();
    expect(tester.widget<AppMarkdown>(preview).data, 'Moon in Libra: $lead');
    expect(reading, findsNothing);
    expect(tester.getRect(play), const Rect.fromLTWH(24, 775, 342, 44));
    expect(tester.getRect(ask), const Rect.fromLTWH(334, 575, 32, 32));
    await tester.tap(ask);
    await tester.tap(find.byKey(FilmKey.eventDetailPlay));
    expect(commands, [FilmAction.ask, FilmAction.eventPlay]);

    await tester.tap(find.byKey(FilmKey.eventDetailToggle));
    await tester.pump();
    await tester.pumpAndSettle();

    expectTopBorderOnly();
    expect(preview, findsNothing);
    expect(tester.widget<AppMarkdown>(reading).data, story);
    expect(
      tester.getTopLeft(reading).dy,
      greaterThan(
        tester.getBottomLeft(find.byKey(FilmKey.eventDetailTopic('work'))).dy,
      ),
    );
    expect(tester.getRect(play), const Rect.fromLTWH(80, 781, 230, 44));
    expect(tester.getRect(ask), const Rect.fromLTWH(334, 303, 32, 32));
    tester.view.physicalSize = const Size(320, 568);
    await tester.pumpAndSettle();
    expect(find.byKey(FilmKey.eventDetailStory), findsOneWidget);
    expect(tester.takeException(), isNull);
  }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));

  testWidgets(
    'Film toggles chart aspects on Your Sky without opening Explore',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(390, 844);
      addTearDown(tester.view.reset);
      const overview = {'view': 'overview', 'active': true, 'hasAspects': true};
      final ui = ValueNotifier<FilmUiState?>(const FilmUiState(overview));
      final semantics = tester.ensureSemantics();
      addTearDown(ui.dispose);
      final commands = <FilmAction>[];
      await tester.pumpWidget(
        ScreenUtilPlusInit(
          designSize: const Size(390, 844),
          builder: (_, _) => MaterialApp(
            theme: AppTheme.western,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: Scaffold(
              body: FilmChrome(
                ui: ui,
                action: (action, [_]) {
                  if (action != FilmAction.frame) commands.add(action);
                },
              ),
            ),
          ),
        ),
      );
      final toggle = find.byKey(FilmKey.aspectToggle);
      await tester.tap(toggle);
      expect(commands, [FilmAction.aspects]);
      expect(tester.getSemantics(toggle).label, 'View Aspect');
      ui.value = const FilmUiState({...overview, 'showAspects': true});
      await tester.pump();
      expect(tester.getSemantics(toggle).label, 'Hide aspect');
      semantics.dispose();
      await tester.tap(toggle);
      expect(commands, [FilmAction.aspects, FilmAction.aspects]);
      expect(find.byKey(FilmKey.exploreSheet), findsNothing);
      final panel = find.byKey(FilmKey.overview);
      expect(tester.getRect(panel).bottomRight, const Offset(390, 844));
      expect(tester.getRect(panel).left, 0);
    },
  );

  testWidgets('Film reading hugs a short caption and scrolls for long copy', (
    tester,
  ) async {
    const shortCaption = 'El cielo está listo para ti.';
    FilmUiState reading(String caption, {bool playing = true, String? text}) =>
        FilmUiState({
          'view': 'reading',
          'active': true,
          'playing': playing,
          'locked': playing,
          'playStatus': 'ready',
          'playLabel': playing ? 'Pause' : 'Play',
          'reading': {
            'id': 'opening',
            'title': 'Apertura',
            'caption': caption,
            'text': text ?? caption,
            'paced': true,
          },
          'labels': {'replay': 'Repetir lectura'},
        });
    final transcript = List.filled(30, shortCaption).join(' ');
    final ui = ValueNotifier<FilmUiState?>(
      reading(shortCaption, text: transcript),
    );
    addTearDown(ui.dispose);
    addTearDown(tester.view.reset);
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 844);
    tester.view
      ..padding = const FakeViewPadding(bottom: 34)
      ..viewPadding = const FakeViewPadding(bottom: 34);
    final frames = <List<double>>[];
    await tester.pumpWidget(
      ScreenUtilPlusInit(
        designSize: const Size(390, 844),
        autoRebuild: false,
        builder: (_, _) => MaterialApp(
          theme: AppTheme.western,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: RepaintBoundary(
            key: _readingDockEvidence,
            child: Scaffold(
              backgroundColor: Colors.black,
              body: FilmChrome(
                ui: ui,
                action: (action, [data]) {
                  if (action == FilmAction.frame) {
                    frames.add(data! as List<double>);
                  }
                },
              ),
            ),
          ),
        ),
      ),
    );
    final sheet = find.byKey(FilmKey.reading);
    final credits = find.byKey(FilmKey.imageInformation);
    final shortHeight = tester.getSize(sheet).height;
    expect(shortHeight, lessThan(844 * .56));
    expect(tester.getBottomLeft(sheet), const Offset(0, 844));
    expect(tester.getBottomRight(sheet), const Offset(390, 844));
    final decoration =
        tester
                .widget<DecoratedBox>(find.byKey(FilmKey.readingSurface))
                .decoration
            as BoxDecoration;
    expect(
      decoration.border,
      const Border(top: BorderSide(color: Color(0x80FFFFFF))),
    );
    expect(
      decoration.borderRadius,
      const BorderRadius.vertical(top: Radius.circular(24)),
    );
    expect(tester.getBottomLeft(credits).dy, lessThanOrEqualTo(844 - 34));
    expect(find.byKey(FilmKey.viewOverview).hitTestable(), findsOneWidget);
    expect(frames.last[3], tester.getTopLeft(sheet).dy);
    final creditLabel = tester.widget<Text>(
      find.byKey(FilmKey.imageInformationLabel),
    );
    expect(creditLabel.style!.fontSize, lessThan(10));
    expect(tester.widget<TextButton>(credits).onPressed, isNotNull);
    await tester.runAsync(
      () => captureUiEvidence(
        tester,
        _readingDockEvidence,
        screen: 'film',
        state: 'reading-docked',
        locale: 'en',
        theme: 'western',
      ),
    );

    final sheetBeforePause = tester.getRect(sheet);
    final ask = find.byKey(FilmKey.ask);
    final askBeforePause = tester.getRect(ask);
    final overview = find.byKey(FilmKey.viewOverview);
    final overviewBeforePause = tester.getRect(overview);
    final frameCount = frames.length;
    ui.value = reading(shortCaption, playing: false, text: transcript);
    await tester.pump();
    expect(tester.getRect(sheet), sheetBeforePause);
    expect(tester.getRect(ask), askBeforePause);
    expect(tester.getRect(overview), overviewBeforePause);
    expect(frames.length, frameCount);
    expect(
      tester.widget<Text>(find.byKey(FilmKey.readingCaption)).data,
      shortCaption,
    );

    ui.value = reading(shortCaption, text: transcript);
    await tester.pump();
    expect(tester.getRect(sheet), sheetBeforePause);
    expect(tester.getRect(overview), overviewBeforePause);

    ui.value = reading(transcript);
    await tester.pump();
    expect(tester.getSize(sheet).height, shortHeight);
    await tester.pumpAndSettle();
    expect(tester.getSize(sheet).height, greaterThan(shortHeight));
    expect(tester.getTopLeft(sheet).dy, greaterThan(0));
    expect(credits.hitTestable(), findsNothing);
    await tester.ensureVisible(credits);
    await tester.pump();
    expect(credits.hitTestable(), findsOneWidget);

    tester.view.physicalSize = const Size(320, 600);
    tester.view
      ..padding = const FakeViewPadding()
      ..viewPadding = const FakeViewPadding();
    ui.value = reading(shortCaption);
    await tester.pumpAndSettle();
    expect(tester.getSize(sheet).height, lessThan(shortHeight));
    expect(credits.hitTestable(), findsOneWidget);
    expect(tester.getBottomLeft(sheet), const Offset(0, 600));
    expect(frames.last[3], tester.getTopLeft(sheet).dy);

    ui.value = reading(shortCaption, playing: false);
    await tester.pump();
    expect(find.byKey(FilmKey.viewOverview).hitTestable(), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'Film reading uses its main Play control without a replay button',
    (tester) async {
      tester.view
        ..devicePixelRatio = 1
        ..physicalSize = const Size(390, 844);
      addTearDown(tester.view.reset);
      final commands = <FilmAction>[];
      final ui = ValueNotifier<FilmUiState?>(
        const FilmUiState({
          'view': 'reading',
          'active': true,
          'playStatus': 'ready',
          'reading': {
            'id': 'intro',
            'title': 'Tổng quan lá số',
            'text': 'Đây là bầu trời vào thời điểm bạn sinh ra.',
          },
          'labels': {'replay': 'Đọc lại'},
        }),
      );
      addTearDown(ui.dispose);
      await tester.pumpWidget(
        ScreenUtilPlusInit(
          designSize: const Size(390, 844),
          builder: (_, _) => RepaintBoundary(
            key: _replayEvidence,
            child: MaterialApp(
              theme: AppTheme.western,
              locale: const Locale('vi'),
              debugShowCheckedModeBanner: false,
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: Scaffold(
                backgroundColor: Colors.black,
                body: FilmChrome(
                  ui: ui,
                  action: (action, [_]) => commands.add(action),
                ),
              ),
            ),
          ),
        ),
      );
      expect(find.byKey(FilmKey.replayReading), findsNothing);
      expect(
        find.byKey(FilmKey.imageInformation).hitTestable(),
        findsOneWidget,
      );
      await tester.runAsync(
        () => captureUiEvidence(
          tester,
          _replayEvidence,
          screen: 'film-reading',
          state: 'without-replay',
          locale: 'vi',
          theme: 'western',
        ),
      );
      await tester.tap(find.byKey(FilmKey.play));
      expect(commands, contains(FilmAction.play));
      final reading = ui.value!;
      // A reading never plays silently: failures retry instead of playing.
      for (final (status, command) in [
        ('failed', FilmAction.retryFilm),
        ('voiceFailed', FilmAction.retryNarration),
        ('unavailable', FilmAction.play),
      ]) {
        ui.value = FilmUiState({...reading.data, 'playStatus': status});
        await tester.pump();
        commands.clear();
        await tester.tap(find.byKey(FilmKey.play));
        expect(commands, [command], reason: status);
      }
    },
  );

  testWidgets('Film voice settings are only in the dedicated settings route', (
    tester,
  ) async {
    final ui = ValueNotifier<FilmUiState?>(
      const FilmUiState({
        'view': 'overview',
        'active': true,
        'drawer': true,
        'voiceEnabled': true,
        'skyEnabled': true,
        'labels': {'controls': 'Settings', 'sky': 'Sky', 'voice': 'Voice'},
      }),
    );
    addTearDown(ui.dispose);
    await tester.pumpWidget(
      ScreenUtilPlusInit(
        designSize: const Size(390, 844),
        builder: (_, _) => MaterialApp(
          theme: AppTheme.western,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: FilmChrome(
              ui: ui,
              action: (action, [value]) {
                if (action == FilmAction.readings) {
                  ui.value = FilmUiState({...ui.value!.data, 'drawer': value});
                }
              },
            ),
          ),
        ),
      ),
    );
    expect(find.byKey(FilmKey.exploreSheet).hitTestable(), findsOneWidget);
    expect(find.byKey(FilmKey.exploreTools), findsNothing);
    await tester.tap(find.byKey(FilmKey.exploreClose));
    await tester.pumpAndSettle();
    expect(find.byKey(FilmKey.exploreSheet), findsNothing);
    await tester.tap(find.byKey(FilmKey.tools));
    await tester.pumpAndSettle();
    expect(find.byKey(FilmKey.settings), findsOneWidget);
    expect(find.byKey(FilmKey.settingsVoice), findsOneWidget);
    expect(find.byKey(FilmKey.settingsStyle), findsOneWidget);
  });

  testWidgets('Film accepts Play during preparation and shows its status', (
    tester,
  ) async {
    tester.view
      ..devicePixelRatio = 1
      ..physicalSize = const Size(390, 844);
    addTearDown(tester.view.reset);
    const overview = {
      'view': 'overview',
      'active': true,
      'playLabel': 'Play film',
      'labels': {
        'pending': 'Preparing film…',
        'preparing': 'Preparing narration…',
        'unavailable': 'Film requires a verified chart.',
        'retry': 'Retry film',
        'englishStory': 'Story and narration in English',
      },
    };
    final ui = ValueNotifier<FilmUiState?>(
      const FilmUiState({...overview, 'playStatus': 'pending'}),
    );
    addTearDown(ui.dispose);
    final narrationProgress = ValueNotifier<double?>(null);
    addTearDown(narrationProgress.dispose);
    final commands = <FilmAction>[];
    await tester.pumpWidget(
      ScreenUtilPlusInit(
        designSize: const Size(390, 844),
        builder: (_, _) => MaterialApp(
          theme: AppTheme.western,
          locale: const Locale('vi'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            backgroundColor: Colors.black,
            body: RepaintBoundary(
              key: _waitingEvidence,
              child: ColoredBox(
                color: Colors.black,
                child: FilmChrome(
                  ui: ui,
                  narrationProgress: narrationProgress,
                  action: (action, [_]) {
                    if (action != FilmAction.frame) commands.add(action);
                  },
                ),
              ),
            ),
          ),
        ),
      ),
    );

    final play = find.byKey(FilmKey.play);
    final status = find.byKey(FilmKey.playStatus);
    final loading = find.byKey(FilmKey.playLoading);
    final progress = find.byKey(FilmKey.playProgress);
    double? progressValue() =>
        tester.widget<LinearProgressIndicator>(progress).value;
    await tester.tap(play);
    expect(commands, [FilmAction.play]);
    expect(tester.widget<Text>(status).data, 'Preparing film…');
    // Core reports no completion fraction, so generation stays indeterminate.
    expect(loading, findsOneWidget);
    expect(progressValue(), isNull);
    expect(
      tester.getTopLeft(progress).dy,
      greaterThanOrEqualTo(tester.getBottomLeft(status).dy),
    );
    await tester.runAsync(
      () => captureUiEvidence(
        tester,
        _waitingEvidence,
        screen: 'film-overview',
        state: 'generation-pending-progress',
        locale: 'vi',
        theme: 'western',
      ),
    );

    ui.value = const FilmUiState({...overview, 'playStatus': 'preparing'});
    await tester.pump();
    await tester.tap(play);
    expect(commands, [FilmAction.play, FilmAction.play]);
    expect(tester.widget<Text>(status).data, 'Preparing narration…');
    expect(loading, findsOneWidget);
    expect(progressValue(), isNull);
    narrationProgress.value = 0.5;
    await tester.pump();
    expect(progressValue(), 0.5);
    await tester.runAsync(
      () => captureUiEvidence(
        tester,
        _waitingEvidence,
        screen: 'film-overview',
        state: 'narration-preparing-half',
        locale: 'vi',
        theme: 'western',
      ),
    );

    final fallback = find.byKey(FilmKey.englishFallback);
    expect(fallback, findsNothing);
    ui.value = const FilmUiState({
      ...overview,
      'playStatus': 'ready',
      'englishFallback': true,
    });
    await tester.pump();
    expect(
      tester.widget<Text>(fallback).data,
      'Story and narration in English',
    );
    expect(loading, findsNothing);
    expect(progress, findsNothing);

    ui.value = const FilmUiState({...overview, 'playStatus': 'failed'});
    await tester.pump();
    await tester.tap(play);
    expect(commands.last, FilmAction.retryFilm);
    expect(tester.widget<Text>(status).data, 'Retry film');
    expect(loading, findsNothing);
    expect(progress, findsNothing);

    ui.value = const FilmUiState({...overview, 'playStatus': 'unavailable'});
    tester.view.physicalSize = const Size(320, 568);
    await tester.pump();
    // Play stays tappable so the screen can explain why Film is unavailable.
    await tester.tap(play);
    expect(commands.last, FilmAction.play);
    expect(tester.widget<Text>(status).data, 'Film requires a verified chart.');
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'Film keeps native controls and reframes the same scene on resize',
    (tester) async {
      final ui = ValueNotifier<FilmUiState?>(
        const FilmUiState({
          'view': 'overview',
          'active': true,
          'playStatus': 'ready',
          'playLabel': 'Play film',
          'labels': {'gestures': 'Drag to rotate · Pinch to zoom'},
        }),
      );
      addTearDown(ui.dispose);
      addTearDown(tester.view.reset);
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(390, 844);
      final commands = <(FilmAction, Object?)>[];
      await tester.pumpWidget(
        ScreenUtilPlusInit(
          designSize: const Size(390, 844),
          autoRebuild: false,
          builder: (_, _) => MaterialApp(
            theme: AppTheme.western,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: Scaffold(
              body: FilmChrome(
                ui: ui,
                action: (action, [data]) => commands.add((action, data)),
              ),
            ),
          ),
        ),
      );
      expect(find.byKey(FilmKey.overview), findsOneWidget);
      expect((commands.last.$2! as List<double>).first, 390);

      await tester.tap(find.byKey(FilmKey.play));
      expect(commands.last.$1, FilmAction.play);

      final overview = ui.value!;
      ui.value = FilmUiState({
        ...overview.data,
        'view': 'closing',
        'playing': true,
      });
      await tester.pump();
      final play = find.byKey(FilmKey.play);
      expect(tester.getSize(play).height, 44);
      expect(tester.getTopLeft(play).dx, greaterThan(AppSpacing.xl));
      expect(play.hitTestable(), findsOneWidget);
      ui.value = overview;
      await tester.pump();
      tester.view.physicalSize = const Size(320, 600);
      await tester.pump();
      final (action, size) = commands.last;
      expect(action, FilmAction.frame);
      expect((size! as List<double>).take(2), [320, 600]);
      expect(find.byKey(FilmKey.overview), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );
}
