import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:astara/core/theme/app_theme.dart';
import 'package:astara/l10n/app_localizations.dart';
import 'package:astara/presentation/nav_conversation/conversation_compose/keys/conversation_compose_key.dart';
import 'package:astara/presentation/nav_conversation/conversation_compose/widgets/conversation_compose_input_bar.dart';

import '../../../visual/ui_evidence_capture.dart';

void main() {
  setUpAll(loadUiEvidenceFonts);
  testWidgets('keeps send disabled while the question is empty', (
    tester,
  ) async {
    _setFigmaViewport(tester);
    final controller = TextEditingController();
    addTearDown(controller.dispose);

    await tester.pumpWidget(
      _harness(
        ConversationComposeInputBar(
          controller: controller,
          onChanged: (_) {},
          onSend: () => true,
          placeholder: 'Enter your question...',
        ),
      ),
    );

    final send = find.byKey(ConversationComposeKey.sendAction);
    expect(send, findsOneWidget);
    expect(tester.widget<IconButton>(send).onPressed, isNull);
    expect(
      tester.getSize(find.byKey(ConversationComposeKey.inputBar)).height,
      closeTo(
        tester
                .getSize(find.byKey(ConversationComposeKey.questionField))
                .height +
            33,
        0.001,
      ),
    );
  });

  testWidgets(
    'keeps the send surface smaller than the field with a full tap target',
    (tester) async {
      _setFigmaViewport(tester);
      final controller = TextEditingController();
      addTearDown(controller.dispose);

      await tester.pumpWidget(
        _harness(
          ConversationComposeInputBar(
            controller: controller,
            onChanged: (_) {},
            onSend: () => true,
            placeholder: 'Enter your question...',
          ),
        ),
      );

      final field = tester.getSize(
        find.byKey(ConversationComposeKey.questionField),
      );
      final send = tester.getSize(
        find.byKey(ConversationComposeKey.sendAction),
      );
      expect(field.height, greaterThanOrEqualTo(48));
      expect(send.height, 48);
      expect(send.width, closeTo(send.height, 0.001));
      final surface = find.byKey(ConversationComposeKey.sendSurface);
      expect(tester.getSize(surface), const Size(40, 40));
      expect(
        tester.getCenter(surface).dy,
        closeTo(
          tester.getCenter(find.byKey(ConversationComposeKey.questionField)).dy,
          0.001,
        ),
      );
    },
  );

  testWidgets('still grows the field as the question wraps', (tester) async {
    _setFigmaViewport(tester);
    final controller = TextEditingController();
    addTearDown(controller.dispose);

    await tester.pumpWidget(
      _harness(
        RepaintBoundary(
          key: ConversationComposeKey.evidence,
          child: ConversationComposeInputBar(
            controller: controller,
            onChanged: (_) {},
            onSend: () => true,
            placeholder: 'Enter your question...',
          ),
        ),
      ),
    );

    final field = find.byKey(ConversationComposeKey.questionField);
    final collapsed = tester.getSize(field).height;
    await tester.enterText(field, 'What does my chart say? ' * 12);
    await tester.pump();

    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pumpAndSettle();
    expect(tester.getSize(field).height, greaterThan(collapsed));
    await tester.runAsync(
      () => captureUiEvidence(
        tester,
        ConversationComposeKey.evidence,
        screen: 'conversation-composer',
        state: const String.fromEnvironment(
          'BODY_TEXT_4_EVIDENCE_STATE',
          defaultValue: 'after-multiline',
        ),
        locale: 'en',
        theme: 'western',
      ),
    );
  });

  testWidgets('enables and invokes send after text is entered', (tester) async {
    _setFigmaViewport(tester);
    final controller = TextEditingController();
    addTearDown(controller.dispose);
    var sendCount = 0;

    await tester.pumpWidget(
      _harness(
        ConversationComposeInputBar(
          controller: controller,
          onChanged: (_) {},
          onSend: () {
            sendCount++;
            return true;
          },
          placeholder: 'Enter your question...',
        ),
      ),
    );

    final field = find.byKey(ConversationComposeKey.questionField);
    final send = find.byKey(ConversationComposeKey.sendAction);
    await tester.enterText(field, 'What does my chart say?');
    await tester.pump();

    expect(tester.widget<IconButton>(send).onPressed, isNotNull);
    await tester.tap(send);
    expect(sendCount, 1);
  });

  testWidgets('disables the field and send action while sending', (
    tester,
  ) async {
    _setFigmaViewport(tester);
    final controller = TextEditingController(text: 'A pending question');
    addTearDown(controller.dispose);

    await tester.pumpWidget(
      _harness(
        ConversationComposeInputBar(
          controller: controller,
          onChanged: (_) {},
          onSend: () => true,
          placeholder: 'Enter your question...',
          isSending: true,
        ),
      ),
    );

    final field = find.byKey(ConversationComposeKey.questionField);
    final send = find.byKey(ConversationComposeKey.sendAction);
    expect(tester.widget<TextField>(field).enabled, isFalse);
    expect(tester.widget<IconButton>(send).onPressed, isNull);
  });

  testWidgets('shows a spinner in place of the send icon while disabled', (
    tester,
  ) async {
    _setFigmaViewport(tester);
    final controller = TextEditingController(text: 'A question');
    addTearDown(controller.dispose);

    await tester.pumpWidget(
      _harness(
        ConversationComposeInputBar(
          controller: controller,
          onChanged: (_) {},
          onSend: () => true,
          placeholder: 'Enter your question...',
          isLoading: true,
        ),
      ),
    );

    expect(find.byKey(ConversationComposeKey.sendLoading), findsOneWidget);
    expect(
      tester
          .widget<IconButton>(find.byKey(ConversationComposeKey.sendAction))
          .onPressed,
      isNull,
      reason: 'a loading composer must not accept a submit',
    );
  });

  testWidgets('shows no spinner once the composer is usable', (tester) async {
    _setFigmaViewport(tester);
    final controller = TextEditingController(text: 'A question');
    addTearDown(controller.dispose);

    await tester.pumpWidget(
      _harness(
        ConversationComposeInputBar(
          controller: controller,
          onChanged: (_) {},
          onSend: () => true,
          placeholder: 'Enter your question...',
        ),
      ),
    );

    expect(find.byKey(ConversationComposeKey.sendLoading), findsNothing);
  });
}

void _setFigmaViewport(WidgetTester tester) {
  tester.view
    ..physicalSize = const Size(390, 844)
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

Widget _harness(Widget child) => ScreenUtilPlusInit(
  designSize: const Size(390, 844),
  builder: (context, _) => MaterialApp(
    theme: AppTheme.western,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    home: Scaffold(bottomNavigationBar: child),
  ),
);
