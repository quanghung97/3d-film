import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:astara/core/theme/app_theme.dart';
import 'package:astara/l10n/app_localizations.dart';
import 'package:astara/presentation/nav_profile/keys/nav_profile_key.dart';
import 'package:astara/presentation/nav_profile/widgets/delete_account_content.dart';
import 'package:astara/presentation/nav_profile/widgets/logout_confirm_content.dart';
import 'package:astara/common/widgets/dialog_bottom_sheet/account_confirmation_dialog.dart';

import '../../../visual/ui_evidence_capture.dart';

void main() {
  setUpAll(loadUiEvidenceFonts);
  testWidgets('the logout dialog keeps Stay separate from Log out', (
    tester,
  ) async {
    tester.view
      ..physicalSize = const Size(390, 844)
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
            locale: const Locale('en'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: Scaffold(
              body: Builder(
                builder: (context) => TextButton(
                  key: NavProfileKey.logoutTile,
                  onPressed: () => AccountConfirmationDialog.show<void>(
                    context,
                    (_) => LogoutConfirmContent(
                      onLogoutConfirmed: () => confirmed = true,
                    ),
                  ),
                  child: Text(
                    AppLocalizations.of(context)!.settingsLogoutTitle,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    final trigger = find.byKey(NavProfileKey.logoutTile);
    await tester.tap(trigger);
    await tester.pumpAndSettle();
    final close = find.byKey(NavProfileKey.logoutClose).hitTestable();
    expect(close, findsOneWidget);
    expect(
      tester.widget<IconButton>(close).icon,
      isA<SvgPicture>(),
      reason: 'The close mark must render even without the Material icon font.',
    );
    await tester.runAsync(
      () => captureUiEvidence(
        tester,
        NavProfileKey.deleteAccountCapture,
        screen: 'logout',
        state: 'after-confirmation',
        locale: 'en',
        theme: 'western',
      ),
    );
    await tester.tap(find.byKey(NavProfileKey.logoutStay));
    await tester.pumpAndSettle();
    expect(find.byKey(NavProfileKey.logoutDialog), findsNothing);
    expect(confirmed, isFalse);
    await tester.tap(trigger);
    await tester.pumpAndSettle();
    await tester.tap(close);
    await tester.pumpAndSettle();
    expect(find.byKey(NavProfileKey.logoutDialog), findsNothing);
    expect(confirmed, isFalse);
    await tester.tap(trigger);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(NavProfileKey.logoutConfirm));
    expect(confirmed, isTrue);
  });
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
                    child: DeleteAccountContent(
                      onDeleteConfirmed: () => confirmed = true,
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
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
            state: 'after-compact-top-text${scale}x',
            locale: locale,
            theme: 'western',
          ),
        );
        final card = tester.getRect(
          find.byKey(NavProfileKey.deleteAccountDialog),
        );
        final title = tester.getRect(
          find.byKey(NavProfileKey.deleteAccountDialogTitle),
        );
        expect(
          find.byKey(NavProfileKey.deleteAccountClose).hitTestable(),
          findsOneWidget,
        );
        expect(card.top, greaterThanOrEqualTo(0));
        expect(card.bottom, lessThanOrEqualTo(viewport.height));
        expect(
          tester
              .getTopLeft(find.byKey(NavProfileKey.deleteAccountDescription))
              .dy,
          greaterThanOrEqualTo(title.bottom),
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
            state: 'after-compact-actions-text${scale}x',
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
