import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/common/widgets/dialog_bottom_sheet/app_dialog_wrapper.dart';
import 'package:lifelight/core/theme/app_theme.dart';
import 'package:lifelight/gen/assets.gen.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/nav_profile/keys/nav_profile_key.dart';
import 'package:lifelight/presentation/nav_profile/widgets/delete_account_content.dart';

import '../../../visual/ui_evidence_capture.dart';

void main() {
  setUpAll(loadUiEvidenceFonts);
  for (final (width, locale, scale) in [
    (390.0, 'en', 1.0),
    (320.0, 'vi', 1.3),
  ]) {
    testWidgets('deletion explains the recovery window at $width $locale', (
      tester,
    ) async {
      tester.view
        ..physicalSize = Size(width, 844)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      var confirmed = false;
      await tester.pumpWidget(
        ScreenUtilPlusInit(
          designSize: const Size(390, 844),
          builder: (_, _) => RepaintBoundary(
            key: NavProfileKey.deleteAccountCapture,
            child: MaterialApp(
              theme: AppTheme.western,
              locale: Locale(locale),
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              builder: (context, child) => MediaQuery(
                data: MediaQuery.of(
                  context,
                ).copyWith(textScaler: TextScaler.linear(scale)),
                child: child!,
              ),
              home: Scaffold(
                body: Center(
                  child: OrnamentalDialog(
                    content: DeleteAccountContent(
                      onDeleteConfirmed: () => confirmed = true,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.runAsync(
        () => precacheImage(
          Assets.images.ornamentalDialogBackground.provider(),
          tester.element(find.byKey(NavProfileKey.deleteAccountDialog)),
        ),
      );
      await tester.pump();
      expect(tester.takeException(), isNull);
      expect(
        tester
            .widget<Text>(find.byKey(NavProfileKey.deleteAccountDescription))
            .data,
        contains('30'),
      );
      await tester.runAsync(
        () => captureUiEvidence(
          tester,
          NavProfileKey.deleteAccountCapture,
          screen: 'delete-account',
          state: 'after-30-day-description-text${scale}x',
          locale: locale,
          theme: 'western',
        ),
      );
      await tester.ensureVisible(
        find.byKey(NavProfileKey.deleteAccountConfirm),
      );
      await tester.tap(find.byKey(NavProfileKey.deleteAccountConfirm));
      expect(confirmed, isTrue);
      await tester.ensureVisible(find.byKey(NavProfileKey.deleteAccountCancel));
      final bounds = tester.getRect(
        find.byKey(NavProfileKey.deleteAccountDialog),
      );
      expect(
        bounds.contains(
          tester.getCenter(find.byKey(NavProfileKey.deleteAccountCancel)),
        ),
        isTrue,
      );
      expect(tester.takeException(), isNull);
    });
  }
}
