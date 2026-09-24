import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/common/widgets/keys/app_button_key.dart';
import 'package:lifelight/core/theme/app_theme.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/synastry/keys/synastry_key.dart';
import 'package:lifelight/presentation/synastry/widgets/synastry_reading_locked_state.dart';

/// F-07's `locked` content-access state: no narrative, score or tabs — only
/// a message and an upgrade path, rendered directly on the tab's dark
/// ground.
void main() {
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
      'Upgrade to Pro to read this compatibility letter again.',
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

Future<void> _pump(WidgetTester tester, {VoidCallback? onUpgrade}) async {
  tester.view.physicalSize = const Size(1170, 2532);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ScreenUtilPlusInit(
      designSize: const Size(390, 844),
      builder: (_, _) => MaterialApp(
        theme: AppTheme.western,
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: SynastryReadingLockedState(onUpgrade: onUpgrade ?? () {}),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}
