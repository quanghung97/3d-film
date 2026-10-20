import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/presentation/app_language/keys/app_language_key.dart';

import '../../integration_test/app_language_restart_journey_test.dart'
    as journey;
import 'ui_evidence_capture.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(loadUiEvidenceFonts);
  var configuredViewport = false;

  journey.registerLanguageRestartJourney(
    capture: (tester, screen, language) async {
      if (!configuredViewport) {
        addTearDown(tester.view.reset);
        configuredViewport = true;
      }
      tester.view
        ..physicalSize = const Size(780, 1688)
        ..devicePixelRatio = 2;
      await tester.pump();
      final root = tester.element(find.byKey(AppLanguageKey.evidenceBoundary));
      final images = <ImageProvider>[];
      void visit(Element element) {
        final widget = element.widget;
        if (widget is Image) images.add(widget.image);
        element.visitChildren(visit);
      }

      visit(root);
      await tester.runAsync(() async {
        for (final image in images) {
          await precacheImage(image, root);
        }
      });
      await tester.pump();
      await tester.runAsync(
        () => captureUiEvidence(
          tester,
          AppLanguageKey.evidenceBoundary,
          screen: screen,
          state: 'current-language-api-reload',
          locale: language,
          theme: 'western',
        ),
      );
    },
  );
}
