import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/common/widgets/keys/app_streaming_markdown_v2_key.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_theme.dart';
import 'package:lifelight/domain/conversation/entities/conversation_message.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/nav_conversation/conversation_detail/keys/conversation_detail_key.dart';
import 'package:lifelight/presentation/nav_conversation/conversation_detail/widgets/conversation_assistant_message_row.dart';
import 'package:lifelight_markdown/lifelight_markdown.dart';

import '../../../support/markdown_contrast.dart';
import '../../../visual/ui_evidence_capture.dart';
import 'conversation_markdown_fixture.dart';

void main() {
  setUpAll(() async {
    await loadUiEvidenceFonts();
    if (!const bool.fromEnvironment('CAPTURE_UI_EVIDENCE')) return;
    for (final (family, asset) in const [
      (
        'packages/lifelight_markdown/JetBrainsMono',
        'packages/lifelight_markdown/lib/fonts/JetBrainsMono-Regular.ttf',
      ),
      ('MaterialIcons', 'fonts/MaterialIcons-Regular.otf'),
    ]) {
      await (FontLoader(family)..addFont(rootBundle.load(asset))).load();
    }
  });
  LifelightMarkdown markdown(WidgetTester tester) => tester
      .widget<LifelightMarkdown>(find.byKey(AppStreamingMarkdownV2Key.body));

  LifelightMarkdownStyleSheet sheet(WidgetTester tester) =>
      markdown(tester).styleSheet!;

  setUp(() {
    // Design-size viewport so `.r`-scaled spacing resolves to design pixels.
    final view =
        TestWidgetsFlutterBinding.instance.platformDispatcher.implicitView!
          ..physicalSize = const Size(390, 844)
          ..devicePixelRatio = 1;
    addTearDown(view.reset);
  });

  group('ConversationAssistantMessageRow markdown typography', () {
    testWidgets('renders headings and lists without a null padding crash', (
      tester,
    ) async {
      await tester.pumpWidget(
        _harness(
          _message(
            content: '## Lời khuyên\n\nMột đoạn văn.\n\n- Điểm một\n- Điểm hai',
          ),
        ),
      );
      await tester.pump();

      expect(tester.takeException(), isNull);
      expect(find.byKey(AppStreamingMarkdownV2Key.body), findsOneWidget);
    });

    testWidgets('gives body copy a long-form line height', (tester) async {
      await tester.pumpWidget(_harness(_message(content: 'Một đoạn văn dài.')));
      await tester.pump();

      final body = markdown(tester).style!;
      expect(
        body.height,
        inInclusiveRange(1.45, 1.55),
        reason: 'multi-paragraph answers need comfortable leading',
      );
    });

    testWidgets('separates paragraphs without collapsing them', (tester) async {
      await tester.pumpWidget(_harness(_message(content: 'Đoạn một.')));
      await tester.pump();

      expect(sheet(tester).blockSpacing, greaterThanOrEqualTo(8));
    });

    testWidgets('scales headings above body copy in size and weight', (
      tester,
    ) async {
      await tester.pumpWidget(_harness(_message(content: '# Tiêu đề')));
      await tester.pump();

      final style = sheet(tester);
      final body = markdown(tester).style!;
      final headings = style.heading!.levelTextStyles!;
      for (final heading in <TextStyle>[
        headings[1]!,
        headings[2]!,
        headings[3]!,
      ]) {
        expect(heading.fontWeight!.value, greaterThan(body.fontWeight!.value));
        expect(heading.color!.a, greaterThan(body.color!.a));
      }
      expect(headings[1]!.fontSize, greaterThan(headings[2]!.fontSize!));
      expect(headings[2]!.fontSize, greaterThan(headings[3]!.fontSize!));
      expect(headings[3]!.fontSize, greaterThanOrEqualTo(body.fontSize!));
    });

    testWidgets('leads headings with more space than it trails them', (
      tester,
    ) async {
      await tester.pumpWidget(_harness(_message(content: '## Tiêu đề')));
      await tester.pump();

      final style = sheet(tester);
      for (final padding in <EdgeInsets>[
        style.heading!.levelPaddings![1]!.resolve(TextDirection.ltr),
        style.heading!.levelPaddings![2]!.resolve(TextDirection.ltr),
        style.heading!.levelPaddings![3]!.resolve(TextDirection.ltr),
      ]) {
        expect(padding.top, greaterThan(padding.bottom));
      }
    });

    testWidgets('keeps bold readable without outsizing the paragraph', (
      tester,
    ) async {
      await tester.pumpWidget(
        _harness(_message(content: 'Một câu **quan trọng** ở đây.')),
      );
      await tester.pump();

      final style = sheet(tester);
      final strong = style.strongStyle!;
      expect(strong.fontWeight, FontWeight.bold);
      expect(
        strong.fontSize,
        anyOf(isNull, markdown(tester).style!.fontSize),
        reason: 'bold must not enlarge surrounding body copy',
      );
    });

    testWidgets('keeps lists compact relative to paragraph spacing', (
      tester,
    ) async {
      await tester.pumpWidget(
        _harness(_message(content: '- Điểm một\n- Điểm hai')),
      );
      await tester.pump();

      final style = sheet(tester);
      expect(
        style.list!.markerTextStyle!.height,
        markdown(tester).style!.height,
      );
      expect(style.list!.indent, lessThan(24));
    });

    testWidgets('styles blockquotes as secondary supporting copy', (
      tester,
    ) async {
      await tester.pumpWidget(_harness(_message(content: '> Một lời dẫn.')));
      await tester.pump();

      final style = sheet(tester);
      expect(style.blockQuote!.textStyle!.fontStyle, FontStyle.italic);
      expect(
        style.blockQuote!.textStyle!.height,
        markdown(tester).style!.height,
      );
      expect(style.blockQuote!.padding, isNotNull);
    });
  });

  for (final (mode, western) in [('western', true), ('vedic', false)]) {
    testWidgets(
      'Conversation rendered table and code contrast on $mode bubble',
      (tester) async {
        final message = _message(content: conversationContrastMarkdown);
        await tester.pumpWidget(_harness(message, western: western));
        await tester.pumpAndSettle();
        await tester.runAsync(
          () => captureUiEvidence(
            tester,
            _conversationMarkdownEvidence,
            screen: 'conversation-assistant',
            state: 'completed-nested-markdown',
            locale: 'en',
            theme: mode,
          ),
        );
        final root = ConversationDetailKey.messageContent(message.id);
        expect(find.byKey(root), findsOneWidget);
        final context = tester.element(find.byKey(root));
        // Western's Material theme is light, but the actual bubble is dark.
        if (mode == 'western') {
          expect(Theme.of(context).brightness, Brightness.light);
        }
        expectMarkdownContrast(
          tester,
          root,
          background: context.appColors.surface.assistantBubble,
          expectedTokens: conversationContrastVisibleText,
        );
        expect(tester.takeException(), isNull);
      },
    );
  }

  group('ConversationAssistantMessageRow generation status', () {
    testWidgets('shows the plain sender label for a completed answer', (
      tester,
    ) async {
      final message = _message(content: 'Đoạn văn.');
      await tester.pumpWidget(_harness(message));
      await tester.pump();

      final l10n = await AppLocalizations.delegate.load(const Locale('en'));
      expect(
        tester
            .widget<Text>(
              find.byKey(ConversationDetailKey.senderLabel(message.id)),
            )
            .data,
        l10n.conversationDetailPriestLabel,
      );
    });

    testWidgets('shows the reading sender label while generating', (
      tester,
    ) async {
      final message = _message(
        content: '',
        status: ConversationMessageStatus.generating,
        isComplete: false,
      );
      await tester.pumpWidget(_harness(message));
      await tester.pump();

      final l10n = await AppLocalizations.delegate.load(const Locale('en'));
      expect(
        tester
            .widget<Text>(
              find.byKey(ConversationDetailKey.senderLabel(message.id)),
            )
            .data,
        l10n.conversationDetailPriestReadingLabel,
      );
    });

    testWidgets('pairs the animated dots with a chart-guidance label before '
        'any answer text has arrived', (tester) async {
      final message = _message(
        content: '',
        status: ConversationMessageStatus.queued,
        isComplete: false,
      );
      await tester.pumpWidget(_harness(message));
      await tester.pump();

      final l10n = await AppLocalizations.delegate.load(const Locale('en'));
      final label = find.byKey(AppStreamingMarkdownV2Key.waitingLabel);
      expect(label, findsOneWidget);
      // The label and its trailing dots share one Text.rich so the dots wrap
      // with the copy, which puts the words in `textSpan`, not in `data`.
      expect(
        tester.widget<Text>(label).textSpan!.toPlainText(),
        contains(l10n.conversationDetailChartGuidanceLabel),
      );
    });

    testWidgets('drops the chart-guidance label once answer text streams in', (
      tester,
    ) async {
      final message = _message(
        content: 'Một đoạn văn.',
        status: ConversationMessageStatus.generating,
        isComplete: false,
      );
      await tester.pumpWidget(_harness(message));
      await tester.pump();

      final l10n = await AppLocalizations.delegate.load(const Locale('en'));
      expect(
        find.text(l10n.conversationDetailChartGuidanceLabel),
        findsNothing,
      );
      expect(find.byKey(AppStreamingMarkdownV2Key.waitingLabel), findsNothing);
    });

    testWidgets('styles an empty failed answer for the dark conversation', (
      tester,
    ) async {
      var retries = 0;
      final message = _message(
        content: '',
        status: ConversationMessageStatus.failed,
        isComplete: false,
      );

      await tester.pumpWidget(
        _harness(
          message,
          retryUserMessageId: 'user-1',
          onRetry: () => retries++,
        ),
      );
      await tester.pump();

      final failure = find.byKey(
        ConversationDetailKey.assistantFailure(message.id),
      );
      expect(failure, findsOneWidget);
      expect(find.byKey(AppStreamingMarkdownV2Key.error), findsOneWidget);
      final retry = find.byKey(AppStreamingMarkdownV2Key.errorRetry);
      expect(retry, findsOneWidget);

      await tester.tap(retry);
      expect(retries, 1);

      final decoration = tester.widget<DecoratedBox>(failure).decoration;
      final colors = AppTheme.western.extension<AppColors>()!;
      expect(
        (decoration as BoxDecoration).color,
        colors.surface.assistantBubble,
      );
      final errorSurface = tester.widget<DecoratedBox>(
        find.byKey(AppStreamingMarkdownV2Key.error),
      );
      expect(
        (errorSurface.decoration as BoxDecoration).color,
        Colors.transparent,
        reason:
            'the error copy should use its existing assistant bubble, not a '
            'second blue panel',
      );
    });

    testWidgets('keeps partial failed markdown and its incomplete footer', (
      tester,
    ) async {
      var retries = 0;
      final message = _message(
        content: 'A **partial** answer',
        status: ConversationMessageStatus.failed,
        isComplete: false,
      );

      await tester.pumpWidget(
        _harness(
          message,
          retryUserMessageId: 'user-1',
          onRetry: () => retries++,
        ),
      );
      await tester.pump();

      expect(find.byKey(AppStreamingMarkdownV2Key.body), findsOneWidget);
      expect(
        find.byKey(ConversationDetailKey.incompleteFooter(message.id)),
        findsOneWidget,
      );
      expect(
        find.byKey(ConversationDetailKey.assistantFailure(message.id)),
        findsNothing,
      );
      final retry = find.byKey(ConversationDetailKey.generationRetry('user-1'));
      expect(retry, findsOneWidget);

      await tester.tap(retry);
      expect(retries, 1);
    });
  });
}

const _conversationMarkdownEvidence = ValueKey<String>(
  'test.conversationMarkdownEvidence',
);

ConversationMessage _message({
  required String content,
  ConversationMessageStatus status = ConversationMessageStatus.completed,
  bool isComplete = true,
}) => ConversationMessage(
  id: 'assistant-1',
  role: ConversationMessageRole.assistant,
  content: content,
  status: status,
  isComplete: isComplete,
  createdAt: DateTime.utc(2026, 9, 19, 10, 30),
  latestEventSequence: 1,
);

Widget _harness(
  ConversationMessage message, {
  String? retryUserMessageId,
  VoidCallback? onRetry,
  bool western = true,
}) => ScreenUtilPlusInit(
  designSize: const Size(390, 844),
  builder: (context, _) => MaterialApp(
    theme: western ? AppTheme.western : AppTheme.vedic,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: RepaintBoundary(
      key: _conversationMarkdownEvidence,
      child: Scaffold(
        backgroundColor: (western ? AppTheme.western : AppTheme.vedic)
            .extension<AppColors>()!
            .bg
            .scaffold,
        body: SingleChildScrollView(
          child: ConversationAssistantMessageRow(
            message: message,
            retryUserMessageId: retryUserMessageId,
            onRetry: onRetry,
          ),
        ),
      ),
    ),
  ),
);
