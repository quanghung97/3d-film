import 'package:astara/core/theme/app_theme.dart';
import 'package:astara/l10n/app_localizations.dart';
import 'package:astara/presentation/privacy/keys/ads_consent_key.dart';
import 'package:astara/presentation/privacy/widgets/ads_consent_dialog.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../visual/ui_evidence_capture.dart';

const _evidence = ValueKey('ads-consent-evidence');

void main() {
  setUpAll(loadUiEvidenceFonts);
  registerAdsConsentJourney(
    capture: (tester) async {
      await tester.runAsync(
        () => captureUiEvidence(
          tester,
          _evidence,
          screen: 'ad-measurement',
          state: 'choice',
          locale: 'vi',
          theme: 'western',
        ),
      );
    },
  );
}

void registerAdsConsentJourney({Future<void> Function(WidgetTester)? capture}) {
  testWidgets('ad measurement can be declined or granted explicitly', (
    tester,
  ) async {
    tester.view
      ..devicePixelRatio = 1
      ..physicalSize = const Size(390, 844);
    addTearDown(tester.view.reset);
    bool? decision;
    await tester.pumpWidget(
      RepaintBoundary(
        key: _evidence,
        child: ScreenUtilPlusInit(
          designSize: const Size(390, 844),
          builder: (_, _) => MaterialApp(
            theme: AppTheme.western,
            locale: const Locale('vi'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: Scaffold(
              body: Builder(
                builder: (context) => TextButton(
                  key: AdsConsentKey.settings,
                  onPressed: () async =>
                      decision = await AdsConsentDialog.show(context),
                  child: const Text('Mở cài đặt đo lường'),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    final trigger = find.byKey(AdsConsentKey.settings);
    await tester.tap(trigger);
    await tester.pumpAndSettle();
    expect(find.byKey(AdsConsentKey.dialog), findsOneWidget);
    expect(decision, isNull);
    await capture?.call(tester);
    final decline = find.byKey(AdsConsentKey.decline);
    await tester.ensureVisible(decline);
    await tester.tap(decline);
    await tester.pumpAndSettle();
    expect(decision, isFalse);
    await tester.tap(trigger);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(AdsConsentKey.allow));
    await tester.pumpAndSettle();
    expect(decision, isTrue);
    expect(find.byKey(AdsConsentKey.dialog), findsNothing);
  });
}
