import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/common/widgets/keys/app_button_key.dart';
import 'package:lifelight/core/theme/app_theme.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/synastry/keys/synastry_key.dart';
import 'package:lifelight/presentation/synastry/widgets/synastry_locked_remainder.dart';

/// F-06/F-07 Free-tier sell block: a blurred mock passage below the real
/// teaser text, with a sell button that opens the paywall. The block is
/// deliberately fake filler — there is nothing hidden to reveal, so this
/// widget must not offer any way to inject real narrative.
void main() {
  testWidgets('renders the lead-in, button and supporting copy', (
    tester,
  ) async {
    await _pump(tester);

    expect(
      tester.widget<Text>(find.byKey(SynastryKey.lockedLeadIn)).data,
      'The rest of this letter is still sealed',
    );
    expect(
      tester.widget<Text>(find.byKey(AppButtonKey.label)).data,
      'Unlock the full letter',
    );
    expect(
      tester.widget<Text>(find.byKey(SynastryKey.lockedSupportingLine)).data,
      'Upgrade to Pro to read the whole compatibility reading',
    );
  });

  testWidgets('tapping the button invokes the callback exactly once', (
    tester,
  ) async {
    var tapCount = 0;
    await _pump(tester, onUpgrade: () => tapCount++);

    await tester.tap(find.byKey(SynastryKey.lockedUnlockButton));
    await tester.pump();

    expect(tapCount, 1);
  });

  testWidgets('a real blur filter is applied to the mock passage', (
    tester,
  ) async {
    await _pump(tester);

    final passage = tester.widget<ImageFiltered>(
      find.byKey(SynastryKey.lockedMockPassage),
    );

    // Illegible-strength blur; must not be a no-op filter.
    expect(passage.imageFilter, ImageFilter.blur(sigmaX: 16, sigmaY: 16));
  });

  testWidgets('the mock filler is not presented as reading content', (
    tester,
  ) async {
    // The widget only exposes an `onUpgrade` callback: there is no
    // constructor parameter to inject real narrative text, so no matter
    // what the caller passes, only the fixed localized filler renders.
    await _pump(tester);

    expect(
      find.text('SECRET REVEAL: 87% compatible'),
      findsNothing,
      reason: 'this block never renders text supplied from outside itself',
    );
    expect(
      tester.widget<Text>(find.byKey(SynastryKey.lockedMockText)).data,
      'The alignment of distant planets continues to shift in patterns '
      'that ancient charts have long described in general terms. Such '
      'movements are often associated with themes of growth, timing, '
      'and connection between two people. Readers have traditionally '
      'used this kind of passage to reflect on the broader rhythms '
      'shaping a relationship.',
    );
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
          body: SynastryLockedRemainder(onUpgrade: onUpgrade ?? () {}),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}
