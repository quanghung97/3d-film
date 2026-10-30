import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:astara/common/widgets/keys/app_button_key.dart';
import 'package:astara/core/theme/app_theme.dart';
import 'package:astara/l10n/app_localizations.dart';
import 'package:astara/presentation/synastry/keys/synastry_key.dart';
import 'package:astara/presentation/synastry/widgets/synastry_reading_locked_state.dart';
import '../../../visual/ui_evidence_capture.dart';

final _captureBoundary = GlobalKey();

/// F-07's `locked` content-access state: no narrative, score or tabs — only
/// a message and an upgrade path, rendered directly on the tab's dark
/// ground.
void main() {
  for (final language in ['en', 'vi', 'ko', 'fr', 'es']) {
    testWidgets('localized locked access renders in $language', (tester) async {
      await tester.runAsync(loadUiEvidenceFonts);
      await _pump(tester, locale: Locale(language));
      final l10n = AppLocalizations.of(
        tester.element(find.byKey(SynastryKey.readingLockedDescription)),
      )!;
      expect(
        tester
            .widget<Text>(find.byKey(SynastryKey.readingLockedDescription))
            .data,
        l10n.synastryReadingLockedDescription,
      );
      expect(tester.takeException(), isNull);
      await tester.runAsync(
        () => captureUiEvidence(
          tester,
          _captureBoundary,
          screen: 'synastry-locked-letter',
          state: 'renew-reactivate',
          locale: language,
          theme: 'western',
        ),
      );
    });
  }
  testWidgets('renders the locked title, description and unlock button', (
    tester,
  ) async {
    await _pump(tester);

    expect(find.byKey(SynastryKey.readingLockedState), findsOneWidget);
    expect(
      tester.widget<Text>(find.byKey(SynastryKey.readingLockedTitle)).data,
      'This letter is locked',
    );
    expect(
      tester
          .widget<Text>(find.byKey(SynastryKey.readingLockedDescription))
          .data,
      'To read this compatibility letter again, renew or reactivate an eligible subscription.',
    );
    expect(
      tester.widget<Text>(find.byKey(AppButtonKey.label)).data,
      'Unlock the full letter',
    );
  });

  testWidgets('tapping the unlock button invokes the callback exactly once', (
    tester,
  ) async {
    var tapCount = 0;
    await _pump(tester, onUpgrade: () => tapCount++);

    await tester.tap(find.byKey(SynastryKey.readingLockedUnlockButton));
    await tester.pump();

    expect(tapCount, 1);
  });

  testWidgets('the title and description stay light on the dark tab '
      'ground', (tester) async {
    await _pump(tester);

    final title = tester.widget<Text>(
      find.byKey(SynastryKey.readingLockedTitle),
    );
    final description = tester.widget<Text>(
      find.byKey(SynastryKey.readingLockedDescription),
    );

    // This widget sits directly on the tab's dark ground (no card behind
    // it), so its text has to be light, unlike the koota/overview cards.
    for (final text in [title, description]) {
      expect(
        text.style!.color!.computeLuminance(),
        greaterThan(0.5),
        reason: 'the dark tab ground needs light text',
      );
    }
  });

  testWidgets('renders with no overflow at the narrow mobile viewport', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await _pump(tester);

    expect(tester.takeException(), isNull);
  });
}

Future<void> _pump(
  WidgetTester tester, {
  VoidCallback? onUpgrade,
  Locale locale = const Locale('en'),
}) async {
  tester.view.physicalSize = const Size(1170, 2532);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ScreenUtilPlusInit(
      designSize: const Size(390, 844),
      builder: (_, _) => MaterialApp(
        theme:
            const bool.fromEnvironment('CAPTURE_UI_EVIDENCE') &&
                const String.fromEnvironment(
                  'UI_EVIDENCE_FALLBACK_FONT',
                ).isNotEmpty
            ? AppTheme.western.copyWith(
                textTheme: AppTheme.western.textTheme.apply(
                  fontFamilyFallback: const ['UiEvidenceFallback'],
                ),
              )
            : AppTheme.western,
        locale: locale,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: RepaintBoundary(
            key: _captureBoundary,
            child: SynastryReadingLockedState(onUpgrade: onUpgrade ?? () {}),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}
