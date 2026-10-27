import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:astara/app/router/app_router.dart';
import 'package:astara/core/i18n/l10n.dart';
import 'package:astara/l10n/app_localizations.dart';

void main() {
  for (final locale in AppLocalizations.supportedLocales) {
    test('uses Astara branding for ${locale.languageCode}', () async {
      final messages = await AppLocalizations.delegate.load(locale);
      expect(messages.appTitle, 'Astara');
      expect(messages.welcomeToPro, contains('Astara Pro'));
      expect(messages.onboardingConsentDescription, startsWith('Astara'));
    });
  }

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
