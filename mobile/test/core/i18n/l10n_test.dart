import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/app/router/app_router.dart';
import 'package:lifelight/core/i18n/l10n.dart';
import 'package:lifelight/l10n/app_localizations.dart';

void main() {
  testWidgets('resolves l10n from the root navigator context', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        navigatorKey: rootNavigatorKey,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const SizedBox.shrink(),
      ),
    );

    expect(rootNavigatorKey.currentCtx, isNotNull);
    // Asserted against the bundle rather than a literal: this test is about the
    // global getter resolving off the root navigator's context, so pinning the
    // copy here would only break whenever the app's title is reworded.
    final expected = AppLocalizations.of(
      rootNavigatorKey.currentCtx,
    )!.appTitle;
    expect(l10n.appTitle, expected);
    expect(l10n.appTitle, isNotEmpty);
  });
}
