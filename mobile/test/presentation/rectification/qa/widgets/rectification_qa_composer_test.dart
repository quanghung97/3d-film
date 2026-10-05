import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/core/theme/app_theme.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/rectification/keys/rectification_key.dart';
import 'package:lifelight/presentation/rectification/qa/widgets/rectification_qa_composer.dart';

void main() {
  testWidgets('centers the single-line field inside its 52-high wrapper', (
    tester,
  ) async {
    _setFigmaViewport(tester);
    final controller = TextEditingController();
    addTearDown(controller.dispose);

    await tester.pumpWidget(_harness(controller));

    final wrapper = tester.getRect(
      find.byKey(RectificationKey.qaComposerFieldWrapper),
    );
    // `isCollapsed: true` leaves the `InputDecorator` stretching to fill the
    // wrapper, so the keyed `TextField`'s own rect proves nothing — the text
    // line inside it is what must be centred.
    final line = tester.getRect(
      find.descendant(
        of: find.byKey(RectificationKey.qaComposerField),
        matching: find.byType(EditableText),
      ),
    );

    expect(
      wrapper.height,
      greaterThanOrEqualTo(52.0),
      reason:
          "Figma `2174:25044`'s 52 min height must survive the centering fix",
    );
    expect(
      line.center.dy,
      closeTo(wrapper.center.dy, 0.5),
      reason:
          'the collapsed placeholder must sit on the wrapper centre line, not '
          'at its top edge',
    );
  });

  testWidgets(
    'grows with the answer and keeps the send action bottom-aligned',
    (tester) async {
      _setFigmaViewport(tester);
      final controller = TextEditingController();
      addTearDown(controller.dispose);

      await tester.pumpWidget(_harness(controller));
      await tester.enterText(
        find.byKey(RectificationKey.qaComposerField),
        List<String>.filled(4, 'answer line').join('\n'),
      );
      await tester.pump();

      final wrapper = tester.getRect(
        find.byKey(RectificationKey.qaComposerFieldWrapper),
      );
      final send = tester.getRect(
        find.byKey(RectificationKey.qaComposerSendButton),
      );

      expect(wrapper.height, greaterThan(44.0));
      expect(
        send.bottom,
        closeTo(wrapper.bottom, 1.0),
        reason:
            'Row(crossAxisAlignment: end) keeps the send action on the '
            "grown field's baseline",
      );
    },
  );

  testWidgets('stops growing past the four-line maximum', (tester) async {
    _setFigmaViewport(tester);
    final controller = TextEditingController();
    addTearDown(controller.dispose);

    await tester.pumpWidget(_harness(controller));
    final field = find.byKey(RectificationKey.qaComposerField);

    await tester.enterText(
      field,
      List<String>.filled(4, 'answer line').join('\n'),
    );
    await tester.pump();
    final fourLines = tester
        .getRect(find.byKey(RectificationKey.qaComposerFieldWrapper))
        .height;

    await tester.enterText(
      field,
      List<String>.filled(8, 'answer line').join('\n'),
    );
    await tester.pump();
    final eightLines = tester
        .getRect(find.byKey(RectificationKey.qaComposerFieldWrapper))
        .height;

    expect(eightLines, closeTo(fourLines, 0.5));
  });
}

void _setFigmaViewport(WidgetTester tester) {
  tester.view
    ..physicalSize = const Size(390, 844)
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

Widget _harness(TextEditingController controller) => ScreenUtilPlusInit(
  designSize: const Size(390, 844),
  builder: (context, _) => MaterialApp(
    theme: AppTheme.western,
    locale: const Locale('en'),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: Scaffold(
      bottomNavigationBar: RectificationQaComposer(
        controller: controller,
        enabled: true,
        isSending: false,
        onSend: (_) {},
      ),
    ),
  ),
);
