import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/common/widgets/keys/app_streaming_markdown_v2_key.dart';
import 'package:lifelight/common/widgets/markdown/app_streaming_markdown_v2.dart';
import 'package:lifelight/core/theme/app_theme.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight_markdown/lifelight_markdown.dart';

import '../../support/markdown_contrast.dart';

void main() {
  testWidgets(
    'white reading body keeps links quotes tables and code readable',
    (tester) async {
      const background = Color(0xFF111118);
      await tester.pumpWidget(
        _harness(
          const ColoredBox(
            color: background,
            child: AppStreamingMarkdownV2(
              surface: AppMarkdownSurface.dark,
              text:
                  'Bodytoken [Linktoken](https://example.com)\n\n'
                  '> Quotetoken\n\n'
                  '| Headtoken |\n| --- |\n| Celltoken |\n\n'
                  '```dart\n// Commenttoken\nfinal value = 7;\n```',
              revealText: false,
              bodyStyle: TextStyle(color: Colors.white, fontSize: 16),
            ),
          ),
        ),
      );
      expectMarkdownContrast(
        tester,
        AppStreamingMarkdownV2Key.body,
        background: background,
        expectedTokens: const [
          'Bodytoken',
          'Linktoken',
          'Quotetoken',
          'Headtoken',
          'Celltoken',
          'Commenttoken',
        ],
      );
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('shows waiting copy and animated dots before the first chunk', (
    tester,
  ) async {
    await tester.pumpWidget(
      _harness(
        const AppStreamingMarkdownV2(
          text: '',
          isStreaming: true,
          waitingLabel: 'Reading your chart',
        ),
      ),
    );

    expect(find.byKey(AppStreamingMarkdownV2Key.waitingLabel), findsOneWidget);
    expect(find.byKey(AppStreamingMarkdownV2Key.caret), findsOneWidget);
    expect(find.byKey(AppStreamingMarkdownV2Key.body), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'renders streamed Markdown with the Lifelight renderer and dots',
    (tester) async {
      const text = 'Your **Life Map** reveals a grounded direction.';
      await tester.pumpWidget(
        _harness(const AppStreamingMarkdownV2(text: text, isStreaming: true)),
      );
      await tester.pump(const Duration(milliseconds: 100));

      final body = find.byKey(AppStreamingMarkdownV2Key.body);
      expect(body, findsOneWidget);
      expect(tester.widget<LifelightMarkdown>(body).data, text);
      expect(find.byKey(AppStreamingMarkdownV2Key.caret), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('hides unfinished Markdown markers while a reply streams', (
    tester,
  ) async {
    await tester.pumpWidget(
      _harness(
        const AppStreamingMarkdownV2(
          text: 'Lời khuyên **quan tr',
          isStreaming: true,
          revealText: false,
        ),
      ),
    );

    final markdown = tester.widget<LifelightMarkdown>(
      find.byKey(AppStreamingMarkdownV2Key.body),
    );
    expect(markdown.data, 'Lời khuyên quan tr');
    expect(tester.takeException(), isNull);
  });

  testWidgets('holds an unfinished ATX heading marker while streaming', (
    tester,
  ) async {
    await tester.pumpWidget(
      _harness(
        const AppStreamingMarkdownV2(
          text: '##',
          isStreaming: true,
          revealText: false,
          waitingLabel: 'Thinking',
        ),
      ),
    );

    expect(find.byKey(AppStreamingMarkdownV2Key.body), findsNothing);
    expect(find.byKey(AppStreamingMarkdownV2Key.caret), findsOneWidget);
    expect(find.byKey(AppStreamingMarkdownV2Key.waitingLabel), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('renders settled headings without Markdown markers', (
    tester,
  ) async {
    const text =
        'Về mặt kiến trúc, có thể tóm gọn:\n\n'
        '- Trục chính của cuộc đời — House 10.\n'
        '- Trục cảm xúc — Moon ở House 6.\n'
        '---\n'
        '## Sự nghiệp và vị thế xã hội — nơi dòng chảy hội tụ\n\n'
        'House 10 của bạn không chỉ **mạnh**.';

    Widget build(bool isStreaming) => _harness(
      AppStreamingMarkdownV2(
        text: text,
        isStreaming: isStreaming,
        revealText: isStreaming,
      ),
    );

    await tester.pumpWidget(build(true));
    await tester.pumpWidget(build(false));

    final body = tester.element(find.byKey(AppStreamingMarkdownV2Key.body));
    final renderedText = StringBuffer();
    void collectRichText(Element element) {
      final widget = element.widget;
      if (widget is RichText) {
        renderedText.write(widget.text.toPlainText(includePlaceholders: false));
      }
      element.visitChildren(collectRichText);
    }

    collectRichText(body);
    expect(renderedText.toString(), contains('Sự nghiệp và vị thế xã hội'));
    expect(renderedText.toString(), isNot(contains('##')));
    expect(tester.takeException(), isNull);
  });

  testWidgets('keeps animated dots beside the end of a streaming answer', (
    tester,
  ) async {
    await tester.pumpWidget(
      _harness(
        const SizedBox(
          width: 320,
          child: AppStreamingMarkdownV2(
            text: 'hello',
            isStreaming: true,
            revealText: false,
          ),
        ),
      ),
    );

    final body = find.byKey(AppStreamingMarkdownV2Key.body);
    final dots = find.byKey(AppStreamingMarkdownV2Key.caret);
    expect(dots, findsOneWidget);
    expect(
      tester.getTopLeft(dots).dx,
      lessThan(tester.getTopRight(body).dx - 40),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('applies custom body and Markdown styles', (tester) async {
    const bodyStyle = TextStyle(fontSize: 42, color: Color(0xFF00FF00));
    await tester.pumpWidget(
      _harness(
        const AppStreamingMarkdownV2(
          text: 'A custom styled answer.',
          revealText: false,
          bodyStyle: bodyStyle,
          styleSheet: LifelightMarkdownStyleSheet(blockSpacing: 0),
        ),
      ),
    );

    final markdown = tester.widget<LifelightMarkdown>(
      find.byKey(AppStreamingMarkdownV2Key.body),
    );
    expect(markdown.style?.fontSize, bodyStyle.fontSize);
    expect(markdown.style?.color, bodyStyle.color);
    expect(markdown.styleSheet?.blockSpacing, 0);
    expect(tester.takeException(), isNull);
  });

  testWidgets('renders the app error surface with a retry action', (
    tester,
  ) async {
    var retries = 0;
    await tester.pumpWidget(
      _harness(
        AppStreamingMarkdownV2(
          text: 'partial response',
          isError: true,
          onRetryWhenError: () => retries++,
        ),
      ),
    );

    final error = find.byKey(AppStreamingMarkdownV2Key.error);
    final retry = find.byKey(AppStreamingMarkdownV2Key.errorRetry);
    expect(error, findsOneWidget);
    expect(retry, findsOneWidget);

    await tester.tap(retry);
    expect(retries, 1);
    expect(tester.takeException(), isNull);
  });

  testWidgets('appends streamed chunks and hides dots when reveal completes', (
    tester,
  ) async {
    final chunks = StreamController<String>();
    addTearDown(() async {
      if (!chunks.isClosed) {
        await chunks.close();
      }
    });
    await tester.pumpWidget(
      _harness(AppStreamingMarkdownV2(stream: chunks.stream)),
    );

    expect(find.byKey(AppStreamingMarkdownV2Key.caret), findsOneWidget);
    chunks.add('A streamed answer');
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    final body = find.byKey(AppStreamingMarkdownV2Key.body);
    expect(tester.widget<LifelightMarkdown>(body).data, 'A streamed answer');
    expect(find.byKey(AppStreamingMarkdownV2Key.caret), findsOneWidget);
    await chunks.close();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(tester.widget<LifelightMarkdown>(body).isStreaming, isFalse);
    expect(find.byKey(AppStreamingMarkdownV2Key.caret), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('tap skips the reveal and reports completion once', (
    tester,
  ) async {
    var completed = 0;
    const text = 'The answer is already available.';
    Widget build(bool isStreaming) => _harness(
      AppStreamingMarkdownV2(
        text: text,
        isStreaming: isStreaming,
        charsPerTick: 1,
        tickInterval: const Duration(seconds: 1),
        onCompleted: () => completed++,
      ),
    );

    await tester.pumpWidget(build(true));
    await tester.pump(const Duration(seconds: 1));
    await tester.tap(find.byKey(AppStreamingMarkdownV2Key.body));
    await tester.pump();
    await tester.pumpWidget(build(false));
    await tester.pump();

    expect(completed, 1);
    await tester.pump(const Duration(seconds: 2));
    expect(completed, 1);
    expect(tester.takeException(), isNull);
  });
}

Widget _harness(Widget child) => ScreenUtilPlusInit(
  designSize: const Size(390, 844),
  builder: (context, _) => MaterialApp(
    theme: AppTheme.western,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: Scaffold(body: child),
  ),
);
