import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/core/theme/app_theme.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/nav_profile/keys/nav_profile_key.dart';
import 'package:lifelight/presentation/nav_profile/widgets/journal_ai_optin_consent_content.dart';

/// N-LEGAL-02 (REQ-JOUR-003). Consent has to be an explicit, reversible act:
/// accepting and declining must be distinguishable by the caller, because the
/// difference decides whether the opt-in request is sent at all.
void main() {
  setUp(() {
    final view =
        TestWidgetsFlutterBinding.instance.platformDispatcher.views.first;
    view.devicePixelRatio = 1.0;
    view.physicalSize = const Size(390, 1200);
    addTearDown(() {
      view.resetPhysicalSize();
      view.resetDevicePixelRatio();
    });
  });

  testWidgets('renders the SRS consent copy', (tester) async {
    await _pump(tester);

    final l10n = AppLocalizations.of(
      tester.element(find.byKey(NavProfileKey.aiOptinConsentAccept)),
    )!;
    // The wording is a legal commitment, not decoration — it promises the user
    // they can turn this off again.
    expect(find.text(l10n.journalAiOptinConsentDescription), findsOneWidget);
    expect(
      l10n.journalAiOptinConsentDescription.toLowerCase(),
      contains('any time'),
    );
  });

  testWidgets('accept and decline are reported separately', (tester) async {
    var accepted = 0;
    var declined = 0;
    await _pump(
      tester,
      onAccept: () => accepted++,
      onDecline: () => declined++,
    );

    await tester.tap(find.byKey(NavProfileKey.aiOptinConsentAccept));
    await tester.pump();
    expect(accepted, 1);
    expect(declined, 0);

    await tester.tap(find.byKey(NavProfileKey.aiOptinConsentDecline));
    await tester.pump();
    expect(declined, 1);
    expect(accepted, 1);
  });
}

Future<void> _pump(
  WidgetTester tester, {
  VoidCallback? onAccept,
  VoidCallback? onDecline,
}) async {
  await tester.pumpWidget(
    ScreenUtilPlusInit(
      designSize: const Size(390, 844),
      builder: (context, _) => MaterialApp(
        theme: AppTheme.western,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: SingleChildScrollView(
            child: JournalAiOptinConsentContent(
              onAccept: onAccept ?? () {},
              onDecline: onDecline ?? () {},
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pump();
}
