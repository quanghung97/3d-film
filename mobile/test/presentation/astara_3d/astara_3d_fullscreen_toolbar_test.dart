import 'dart:ui' show Tristate;

import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:astara/core/theme/app_theme.dart';
import 'package:astara/l10n/app_localizations.dart';
import 'package:astara/presentation/astara_3d/keys/astara_3d_key.dart';
import 'package:astara/presentation/astara_3d/widgets/astara_3d_fullscreen_toolbar.dart';

import '../../visual/ui_evidence_capture.dart';

void main() {
  setUpAll(loadUiEvidenceFonts);

  testWidgets('mode buttons expose the selected state to semantics', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(
      ScreenUtilPlusInit(
        designSize: const Size(390, 844),
        builder: (_, _) => MaterialApp(
          theme: AppTheme.western,
          locale: const Locale('vi'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: Astara3dFullscreenToolbar(
              selectedMode: 1,
              onModeChanged: (_) {},
              onBack: () {},
              onShowCredits: () {},
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      tester
          .getSemantics(find.byKey(Astara3dKey.filmMode))
          .flagsCollection
          .isSelected,
      Tristate.isFalse,
    );
    expect(
      tester
          .getSemantics(find.byKey(Astara3dKey.exploreMode))
          .flagsCollection
          .isSelected,
      Tristate.isTrue,
    );
    semantics.dispose();
  });

  testWidgets('uses a dark fading backdrop and keeps toolbar controls active', (
    tester,
  ) async {
    tester.view
      ..physicalSize = const Size(390, 844)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    var backCount = 0;
    var creditsCount = 0;
    var selectedMode = -1;

    await tester.pumpWidget(
      ScreenUtilPlusInit(
        designSize: const Size(390, 844),
        builder: (_, _) => MaterialApp(
          theme: AppTheme.western,
          locale: const Locale('vi'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            backgroundColor: const Color(0xff080b16),
            body: RepaintBoundary(
              key: Astara3dKey.uiEvidenceBoundary,
              child: Astara3dFullscreenToolbar(
                selectedMode: 0,
                onModeChanged: (mode) => selectedMode = mode,
                onBack: () => backCount++,
                onShowCredits: () => creditsCount++,
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final backdrop = tester.widget<DecoratedBox>(
      find.byKey(Astara3dKey.toolbarBackdrop),
    );
    final gradient = (backdrop.decoration as BoxDecoration).gradient!;
    expect(gradient, isA<LinearGradient>());
    final colors = (gradient as LinearGradient).colors;
    expect(colors.first.computeLuminance(), lessThan(0.02));
    expect(colors.first.a, greaterThan(0.8));
    expect(colors.last.a * 255, lessThanOrEqualTo(10));

    expect(find.byKey(Astara3dKey.back), findsOneWidget);
    expect(find.byKey(Astara3dKey.assetCreditsButton), findsOneWidget);
    expect(find.byKey(Astara3dKey.filmMode), findsOneWidget);
    expect(find.byKey(Astara3dKey.exploreMode), findsOneWidget);
    expect(tester.getSize(find.byKey(Astara3dKey.back)), const Size(48, 48));
    expect(
      tester
          .getSemantics(find.byKey(Astara3dKey.filmMode))
          .flagsCollection
          .isSelected,
      Tristate.isTrue,
    );
    expect(
      tester
          .getSemantics(find.byKey(Astara3dKey.exploreMode))
          .flagsCollection
          .isSelected,
      Tristate.isFalse,
    );
    await tester.tap(find.byKey(Astara3dKey.back));
    await tester.tap(find.byKey(Astara3dKey.assetCreditsButton));
    await tester.tap(find.byKey(Astara3dKey.exploreMode));
    expect(backCount, 1);
    expect(creditsCount, 1);
    expect(selectedMode, 1);
    await tester.pumpAndSettle();

    await tester.runAsync(
      () => captureUiEvidence(
        tester,
        Astara3dKey.uiEvidenceBoundary,
        screen: 'astara-3d-toolbar',
        state: 'fullscreen-dark-gradient',
        locale: 'vi',
        theme: 'western',
      ),
    );
    expect(tester.takeException(), isNull);
  });
}
