import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/common/widgets/dialog_bottom_sheet/app_dialog_wrapper.dart';
import 'package:lifelight/core/theme/app_theme.dart';
import 'package:lifelight/common/widgets/keys/app_ornamental_dialog_key.dart';
import 'package:lifelight/gen/assets.gen.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/nav_profile/keys/nav_profile_key.dart';
import 'package:lifelight/presentation/nav_profile/widgets/delete_account_content.dart';

import '../../../visual/ui_evidence_capture.dart';

void main() {
  setUpAll(loadUiEvidenceFonts);
  for (final (viewport, locale, scale) in [
    (const Size(390, 844), 'en', 1.0),
    (const Size(369, 800), 'vi', 1.0),
    (const Size(320, 700), 'vi', 1.3),
    (const Size(844, 390), 'vi', 1.0),
    (const Size(768, 1024), 'vi', 1.0),
    (const Size(320, 568), 'vi', 2.0),
  ]) {
    testWidgets(
      'deletion explains the recovery window at $viewport $locale text $scale',
      (tester) async {
        tester.view
          ..physicalSize = viewport
          ..devicePixelRatio = 1
          ..padding = const FakeViewPadding()
          ..viewPadding = const FakeViewPadding();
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
                      fitContent: true,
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
            state: 'after-separated-header-top-text${scale}x',
            locale: locale,
            theme: 'western',
          ),
        );
        final card = tester.getRect(find.byKey(AppOrnamentalDialogKey.surface));
        final dividerY = card.top + 252 * card.width / 712;
        final title = tester.getRect(
          find.byKey(NavProfileKey.deleteAccountDialogTitle),
        );
        final titleViewport = tester.getRect(
          find.byKey(NavProfileKey.deleteAccountTitleViewport),
        );
        expect(title.top, greaterThanOrEqualTo(titleViewport.top));
        expect(title.bottom, lessThanOrEqualTo(titleViewport.bottom));
        expect(title.bottom, lessThanOrEqualTo(dividerY - 8));
        expect(card.top, greaterThanOrEqualTo(16));
        expect(card.bottom, lessThanOrEqualTo(viewport.height - 16));
        expect(
          tester
              .getTopLeft(find.byKey(NavProfileKey.deleteAccountDescription))
              .dy,
          greaterThanOrEqualTo(dividerY + 16),
          reason: 'The description must start below the artwork separator',
        );
        final descriptionStyle = tester
            .widget<Text>(find.byKey(NavProfileKey.deleteAccountDescription))
            .style!;
        expect(descriptionStyle.height, greaterThanOrEqualTo(1.25));
        await tester.ensureVisible(
          find.byKey(NavProfileKey.deleteAccountConfirm),
        );
        await tester.tap(find.byKey(NavProfileKey.deleteAccountConfirm));
        expect(confirmed, isTrue);
        await tester.ensureVisible(
          find.byKey(NavProfileKey.deleteAccountCancel),
        );
        await tester.pumpAndSettle();
        final fixedTitle = tester.getRect(
          find.byKey(NavProfileKey.deleteAccountDialogTitle),
        );
        expect(
          fixedTitle,
          title,
          reason: 'Scrolling body content must not move the header',
        );
        await tester.runAsync(
          () => captureUiEvidence(
            tester,
            NavProfileKey.deleteAccountCapture,
            screen: 'delete-account',
            state: 'after-separated-header-actions-text${scale}x',
            locale: locale,
            theme: 'western',
          ),
        );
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
      },
    );
  }
}
