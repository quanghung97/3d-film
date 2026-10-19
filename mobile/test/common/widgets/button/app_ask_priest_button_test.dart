import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/common/widgets/button/app_ask_priest_button.dart';
import 'package:lifelight/common/widgets/keys/app_ask_priest_button_key.dart';
import 'package:lifelight/core/theme/app_theme.dart';

void main() {
  const action = AppAskPriestButtonKey.action;
  const art = AppAskPriestButtonKey.art;
  const title = AppAskPriestButtonKey.title;

  Future<void> pump(
    WidgetTester tester,
    String label,
    VoidCallback onTap, {
    double width = 320,
  }) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: SizedBox(
              width: width,
              child: AppAskPriestButton(
                label: label,
                onPressed: onTap,
                actionKey: action,
                artKey: art,
                titleKey: title,
              ),
            ),
          ),
        ),
      ),
    );
  }

  testWidgets('taps through keyed action with accessible size', (tester) async {
    var taps = 0;
    await pump(tester, 'Ask the priest', () => taps++);
    expect(find.byKey(art), findsOneWidget);
    expect(tester.widget<Text>(find.byKey(title)).data, 'Ask the priest');
    expect(tester.getSize(find.byKey(action)).height, greaterThanOrEqualTo(48));
    await tester.tap(find.byKey(action));
    expect(taps, 1);
  });

  testWidgets('exposes a single labelled tappable button semantic', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await pump(tester, 'Ask the priest', () {});
    final data = tester.getSemantics(find.byKey(action)).getSemanticsData();
    expect(data.label, 'Ask the priest');
    expect(data.flagsCollection.isButton, isTrue);
    expect(data.hasAction(SemanticsAction.tap), isTrue);
    handle.dispose();
  });

  for (final (width, scale) in [(358.0, 1.0), (280.0, 1.5)]) {
    testWidgets('guidance keeps caption separate at $width text $scale', (
      tester,
    ) async {
      var taps = 0;
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.western,
          home: Scaffold(
            body: MediaQuery(
              data: MediaQueryData(textScaler: TextScaler.linear(scale)),
              child: Center(
                child: SizedBox(
                  width: width,
                  child: AppAskPriestButton.guidance(
                    label: 'Ask The Priest',
                    description:
                        'Ask about House 1 in your chart and receive '
                        'guidance from the Priest',
                    actionKey: action,
                    artKey: art,
                    titleKey: title,
                    descriptionKey: AppAskPriestButtonKey.description,
                    onPressed: () => taps++,
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      expect(tester.getSize(find.byKey(action)).width, width - 16);
      expect(
        tester.getSize(find.byKey(action)).height,
        greaterThanOrEqualTo(52),
      );
      expect(
        tester.getTopLeft(find.byKey(AppAskPriestButtonKey.description)).dy,
        greaterThanOrEqualTo(tester.getBottomLeft(find.byKey(action)).dy + 8),
      );
      await tester.tap(find.byKey(action));
      expect(taps, 1);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('wraps long text without overflow', (tester) async {
    await pump(
      tester,
      'Ask the priest about this very long localized label ' * 3,
      () {},
      width: 220,
    );
    expect(tester.takeException(), isNull);
    expect(tester.getSize(find.byKey(action)).width, lessThanOrEqualTo(220));
  });
}
