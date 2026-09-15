import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/core/theme/app_theme.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/ask_priest/keys/ask_priest_key.dart';
import 'package:lifelight/presentation/ask_priest/widgets/ask_processing_overlay.dart';

void main() {
  testWidgets('matches the processing overlay Figma geometry and typography', (
    tester,
  ) async {
    _setFigmaViewport(tester);
    await tester.pumpWidget(
      _harness(const AskProcessingOverlay(onBackToList: _noop)),
    );
    await tester.pumpAndSettle();

    expect(
      tester.getSize(find.byKey(AskPriestKey.processingOverlay)),
      const Size(368, 484),
    );
    final frameSize = tester.getSize(
      find.byKey(AskPriestKey.processingLetterArtwork),
    );
    expect(frameSize.width, closeTo(398.4, 0.01));
    expect(frameSize.height, closeTo(488.8, 0.01));
    expect(
      tester.widget<Text>(find.byKey(AskPriestKey.processingTitle)).data,
      'The Priest is reading\nyour letter...',
    );
    expect(
      tester
          .widget<Text>(find.byKey(AskPriestKey.processingTitle))
          .style!
          .fontSize,
      20,
    );
    expect(
      tester
          .widget<Text>(find.byKey(AskPriestKey.processingDescription))
          .style!
          .fontSize,
      14,
    );
    expect(
      tester
          .widget<Text>(find.byKey(AskPriestKey.processingDescription))
          .style!
          .height,
      17.92 / 14,
    );
    expect(
      tester.getSize(find.byKey(AskPriestKey.backToListButton)),
      const Size(346, 52),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('calls back to the list when the action is tapped', (
    tester,
  ) async {
    _setFigmaViewport(tester);
    var tapped = false;
    await tester.pumpWidget(
      _harness(AskProcessingOverlay(onBackToList: () => tapped = true)),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(AskPriestKey.backToListButton));
    await tester.pump();

    expect(tapped, isTrue);
    expect(tester.takeException(), isNull);
  });
}

void _noop() {}

void _setFigmaViewport(WidgetTester tester) {
  tester.view
    ..physicalSize = const Size(390, 844)
    ..devicePixelRatio = 1;
  addTearDown(() {
    tester.view
      ..physicalSize = const Size(800, 600)
      ..devicePixelRatio = 1;
  });
}

Widget _harness(Widget child) => ScreenUtilPlusInit(
  designSize: const Size(390, 844),
  builder: (context, _) => MaterialApp(
    theme: AppTheme.light,
    locale: const Locale('en'),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: Scaffold(body: child),
  ),
);
