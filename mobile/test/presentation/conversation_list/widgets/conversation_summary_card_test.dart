import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:astara/core/theme/app_theme.dart';
import 'package:astara/domain/conversation/entities/conversation_summary.dart';
import 'package:astara/l10n/app_localizations.dart';
import 'package:astara/presentation/nav_conversation/conversation_list/keys/conversation_list_key.dart';
import 'package:astara/presentation/nav_conversation/conversation_list/widgets/conversation_summary_card.dart';
import 'package:astara_markdown/astara_markdown.dart';

import '../../../visual/ui_evidence_capture.dart';

const _captureBoundary = ValueKey<String>('conversationSummaryCard.evidence');

void main() {
  setUpAll(loadUiEvidenceFonts);

  group('ConversationSummaryCard preview', () {
    testWidgets('keeps AM/PM in a Vietnamese conversation timestamp', (
      tester,
    ) async {
      tester.view
        ..physicalSize = const Size(390, 844)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        _harness(
          _card('A read answer.', createdAt: DateTime(2026, 9, 17, 13, 5)),
          locale: const Locale('vi'),
        ),
      );

      expect(
        tester
            .widget<Text>(
              find.byKey(ConversationListKey.conversationTime('c1')),
            )
            .data,
        '01:05 PM',
      );
      await tester.runAsync(
        () => captureUiEvidence(
          tester,
          _captureBoundary,
          screen: 'conversation-list',
          state: 'vietnamese-timestamp',
          locale: 'vi',
          theme: 'vedic',
        ),
      );
    });

    testWidgets('unread history keeps its preview and shows a sealed icon', (
      tester,
    ) async {
      var taps = 0;

      await tester.pumpWidget(
        _harness(
          ConversationSummaryCard(
            conversation: _conversation(
              preview: 'A new answer is waiting.',
              hasUnreadReply: true,
            ),
            onTap: () => taps++,
          ),
        ),
      );

      final unread = find.byKey(ConversationListKey.unreadConversation('c1'));
      expect(unread, findsOneWidget);
      expect(
        find.byKey(ConversationListKey.conversationPreview('c1')),
        findsOneWidget,
      );
      expect(
        find.byKey(ConversationListKey.conversationTime('c1')),
        findsOneWidget,
      );
      expect(find.byKey(ConversationListKey.openedItem('c1')), findsNothing);

      await tester.tap(unread);
      expect(taps, 1);
    });

    testWidgets('keeps the opened card for a read conversation', (
      tester,
    ) async {
      await tester.pumpWidget(_harness(_card('A read answer.')));

      expect(find.byKey(ConversationListKey.openedItem('c1')), findsOneWidget);
      expect(
        find.byKey(ConversationListKey.unreadConversation('c1')),
        findsNothing,
      );
    });

    testWidgets('renders the preview as markdown rather than raw syntax', (
      tester,
    ) async {
      await tester.pumpWidget(
        _harness(_card('The **moon** is in _Leo_ tonight')),
      );

      final styles = _previewStyles(tester);

      expect(
        _previewText(tester),
        startsWith('The moon is in Leo tonight'),
        reason: 'markdown markers must not reach the reader',
      );
      expect(
        styles.any((style) => style.fontWeight == FontWeight.bold),
        isTrue,
        reason: '**moon** must render bold',
      );
      expect(
        styles.any((style) => style.fontStyle == FontStyle.italic),
        isTrue,
        reason: '_Leo_ must render italic',
      );
    });

    testWidgets('keeps the preview clamped to one ellipsized line', (
      tester,
    ) async {
      await tester.pumpWidget(_harness(_card('A very long answer. ' * 40)));

      final preview = tester.widget<AstaraMarkdown>(
        find.byKey(ConversationListKey.conversationPreview('c1')),
      );

      expect(preview.maxLines, 1);
      expect(preview.overflow, TextOverflow.ellipsis);
    });

    testWidgets('inline code pairs readable ink with its dark card fill', (
      tester,
    ) async {
      await tester.pumpWidget(
        _harness(_card('A `code` preview'), theme: AppTheme.western),
      );
      final markdown = tester.widget<AstaraMarkdown>(
        find.byKey(ConversationListKey.conversationPreview('c1')),
      );
      final context = tester.element(
        find.byKey(ConversationListKey.conversationPreview('c1')),
      );
      final code = markdown.inlineCodeStyle!.resolve(
        Theme.of(context).colorScheme,
      );
      const card = Color(0xFF363636);
      final background = Color.alphaBlend(code.backgroundColor!, card);
      final foreground = Color.alphaBlend(code.color!, background);
      final lighter = foreground.computeLuminance();
      final darker = background.computeLuminance();
      expect((lighter + 0.05) / (darker + 0.05), greaterThanOrEqualTo(4.5));
    });

    testWidgets('dims every markdown style, not just the plain text', (
      tester,
    ) async {
      await tester.pumpWidget(
        _harness(_card('Plain **bold** and `code` and _italic_')),
      );

      final colored = _previewStyles(
        tester,
      ).where((style) => style.color != null).toList();
      expect(colored, isNotEmpty);
      for (final style in colored) {
        expect(
          style.color!.a,
          closeTo(0.8, 0.001),
          reason: 'bold/code spans must stay as dimmed as the plain text',
        );
      }
    });
  });
}

/// Every style applied inside the rendered preview span tree.
List<TextStyle> _previewStyles(WidgetTester tester) {
  final rendered = tester.widgetList<RichText>(
    find.descendant(
      of: find.byType(AstaraMarkdown),
      matching: find.byWidgetPredicate((widget) => widget is RichText),
    ),
  );
  return rendered
      .expand((richText) => _flatten(richText.text as TextSpan))
      .whereType<TextStyle>()
      .toList();
}

String _previewText(WidgetTester tester) {
  final rendered = tester.widgetList<RichText>(
    find.descendant(
      of: find.byType(AstaraMarkdown),
      matching: find.byWidgetPredicate((widget) => widget is RichText),
    ),
  );
  return rendered
      .map((richText) => (richText.text as TextSpan).toPlainText())
      .join();
}

List<TextStyle?> _flatten(TextSpan span, [TextStyle? inherited]) {
  final effectiveStyle = inherited?.merge(span.style) ?? span.style;
  return [
    if (span.text?.isNotEmpty == true) effectiveStyle,
    for (final child in span.children ?? const <InlineSpan>[])
      if (child is TextSpan) ..._flatten(child, effectiveStyle),
  ];
}

Widget _card(String preview, {DateTime? createdAt}) => ConversationSummaryCard(
  conversation: _conversation(preview: preview, createdAt: createdAt),
  onTap: () {},
);

ConversationSummary _conversation({
  required String preview,
  bool hasUnreadReply = false,
  DateTime? createdAt,
}) => ConversationSummary(
  id: 'c1',
  title: 'Tonight',
  latestMessagePreview: preview,
  latestGenerationStatus: ConversationGenerationStatus.completed,
  hasUnreadReply: hasUnreadReply,
  lastMessageAt: DateTime.utc(2026, 9, 17),
  createdAt: createdAt ?? DateTime.utc(2026, 9, 17),
);

Widget _harness(
  Widget child, {
  Locale locale = const Locale('en'),
  ThemeData? theme,
}) => ScreenUtilPlusInit(
  designSize: const Size(390, 844),
  builder: (context, _) => MaterialApp(
    theme: theme ?? AppTheme.vedic,
    locale: locale,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: RepaintBoundary(
      key: _captureBoundary,
      child: Scaffold(body: child),
    ),
  ),
);
