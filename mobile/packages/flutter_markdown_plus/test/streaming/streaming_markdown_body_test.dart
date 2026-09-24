import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_markdown_plus/flutter_markdown_plus.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const contentKey = ValueKey<String>('streamingMarkdownBody.content');

  Widget harness(Widget child) => MaterialApp(home: Scaffold(body: child));

  MarkdownBody markdownBody(WidgetTester tester) => tester.widget<MarkdownBody>(find.byKey(contentKey));

  group('StreamingMarkdownBody', () {
    testWidgets('renders growing text progressively', (tester) async {
      await tester.pumpWidget(
        harness(
          const StreamingMarkdownBody(
            text: 'hello world',
            contentKey: contentKey,
            tickInterval: Duration(milliseconds: 20),
            charsPerTick: 5,
          ),
        ),
      );

      await tester.pump(const Duration(milliseconds: 20));
      expect(markdownBody(tester).data, 'hello');

      await tester.pump(const Duration(milliseconds: 20));
      expect(markdownBody(tester).data, 'hello worl');
    });

    testWidgets('renders markdown formatting once the syntax closes', (tester) async {
      await tester.pumpWidget(
        harness(
          const StreamingMarkdownBody(
            text: '**bold**',
            contentKey: contentKey,
            tickInterval: Duration(milliseconds: 20),
            charsPerTick: 100,
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 20));

      final RichText rendered = tester.widget<RichText>(find.byType(RichText).first);
      final TextSpan span = rendered.text as TextSpan;
      expect(span.toPlainText(), 'bold');
      expect(span.children?.first.style?.fontWeight ?? span.style?.fontWeight, FontWeight.bold);
    });

    testWidgets('hides an unclosed emphasis marker while the source is open', (tester) async {
      await tester.pumpWidget(
        harness(
          const StreamingMarkdownBody(
            text: 'Lời khuyên **quan tr',
            contentKey: contentKey,
            isStreaming: true,
            tickInterval: Duration(milliseconds: 20),
            charsPerTick: 100,
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 20));

      expect(markdownBody(tester).data, 'Lời khuyên quan tr');
    });

    testWidgets('preserves literal and incomplete markdown after a text source completes', (tester) async {
      await tester.pumpWidget(
        harness(
          const StreamingMarkdownBody(
            text: '2 * 3 = 6; user_name; see [draft',
            contentKey: contentKey,
            tickInterval: Duration(milliseconds: 20),
            charsPerTick: 100,
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 20));

      expect(markdownBody(tester).data, '2 * 3 = 6; user_name; see [draft');
    });

    testWidgets('restores incomplete markdown after a chunk stream closes', (tester) async {
      final chunks = StreamController<String>();
      await tester.pumpWidget(
        harness(
          StreamingMarkdownBody(
            stream: chunks.stream,
            contentKey: contentKey,
            tickInterval: const Duration(milliseconds: 20),
            charsPerTick: 100,
          ),
        ),
      );

      chunks.add('see [draft');
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 20));
      expect(markdownBody(tester).data, 'see ');

      await chunks.close();
      await tester.pump();
      expect(markdownBody(tester).data, 'see [draft');
    });

    testWidgets('appends only the delta when text grows', (tester) async {
      Widget build(String text) => harness(
            StreamingMarkdownBody(
              text: text,
              contentKey: contentKey,
              tickInterval: const Duration(milliseconds: 20),
              charsPerTick: 100,
            ),
          );

      await tester.pumpWidget(build('hello'));
      await tester.pump(const Duration(milliseconds: 20));
      expect(markdownBody(tester).data, 'hello');

      await tester.pumpWidget(build('hello world'));
      await tester.pump(const Duration(milliseconds: 20));
      expect(markdownBody(tester).data, 'hello world');
    });

    testWidgets('consumes a chunk stream', (tester) async {
      final chunks = StreamController<String>();
      await tester.pumpWidget(
        harness(
          StreamingMarkdownBody(
            stream: chunks.stream,
            contentKey: contentKey,
            tickInterval: const Duration(milliseconds: 20),
            charsPerTick: 100,
          ),
        ),
      );

      chunks.add('hello ');
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 20));
      expect(markdownBody(tester).data, 'hello ');

      chunks.add('world');
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 20));
      expect(markdownBody(tester).data, 'hello world');

      await chunks.close();
      await tester.pump(const Duration(milliseconds: 20));
    });

    testWidgets('keeps its stream subscription and pending text when pacing changes', (tester) async {
      final chunks = StreamController<String>();
      Widget build({required int charsPerTick}) => harness(
            StreamingMarkdownBody(
              stream: chunks.stream,
              contentKey: contentKey,
              tickInterval: const Duration(milliseconds: 20),
              charsPerTick: charsPerTick,
            ),
          );

      await tester.pumpWidget(build(charsPerTick: 2));
      chunks.add('abcdef');
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 20));
      expect(markdownBody(tester).data.length, greaterThan(0));
      expect(markdownBody(tester).data.length, lessThan('abcdef'.length));

      await tester.pumpWidget(build(charsPerTick: 3));
      chunks.add('ghi');
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));

      expect(markdownBody(tester).data, 'abcdefghi');
      expect(tester.takeException(), isNull);
      await chunks.close();
    });

    testWidgets('starts a new message when the stream source changes', (tester) async {
      final first = StreamController<String>.broadcast();
      final second = StreamController<String>.broadcast();
      Widget build(Stream<String> stream) => harness(
            StreamingMarkdownBody(
              stream: stream,
              contentKey: contentKey,
              tickInterval: const Duration(milliseconds: 20),
              charsPerTick: 100,
            ),
          );

      await tester.pumpWidget(build(first.stream));
      first.add('first answer');
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 20));
      expect(markdownBody(tester).data, 'first answer');

      await tester.pumpWidget(build(second.stream));
      await tester.pump();
      expect(markdownBody(tester).data, '');

      second.add('second answer');
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 20));
      expect(markdownBody(tester).data, 'second answer');
      expect(tester.takeException(), isNull);

      await first.close();
      await second.close();
    });

    testWidgets('tapping reveals the remaining text immediately', (tester) async {
      await tester.pumpWidget(
        harness(
          const StreamingMarkdownBody(
            text: 'hello world',
            contentKey: contentKey,
            tickInterval: Duration(milliseconds: 20),
            charsPerTick: 1,
            tapToSkip: true,
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 20));

      await tester.tap(find.byType(StreamingMarkdownBody));
      await tester.pump();

      expect(markdownBody(tester).data, 'hello world');
    });

    testWidgets('reports completion once all text is revealed', (tester) async {
      var completed = 0;
      await tester.pumpWidget(
        harness(
          StreamingMarkdownBody(
            text: 'hello',
            contentKey: contentKey,
            tickInterval: const Duration(milliseconds: 20),
            charsPerTick: 100,
            onCompleted: () => completed++,
          ),
        ),
      );

      expect(completed, 0);
      await tester.pump(const Duration(milliseconds: 20));
      expect(completed, 1);

      await tester.pump(const Duration(milliseconds: 60));
      expect(completed, 1, reason: 'completion fires once per message, not per frame');
    });

    testWidgets('shows a finished message in full without replaying it', (tester) async {
      await tester.pumpWidget(
        harness(
          const StreamingMarkdownBody(
            text: 'a already finished answer',
            contentKey: contentKey,
            revealText: false,
            tickInterval: Duration(milliseconds: 20),
            charsPerTick: 1,
          ),
        ),
      );

      expect(
        markdownBody(tester).data,
        'a already finished answer',
        reason: 'reopening a completed message must not retype it',
      );
    });

    testWidgets('animates a fresh answer that starts after restored history', (tester) async {
      Widget body(String text, {required bool reveal}) => harness(
            StreamingMarkdownBody(
              text: text,
              contentKey: contentKey,
              revealText: reveal,
              isStreaming: reveal,
              tickInterval: const Duration(milliseconds: 20),
              charsPerTick: 5,
            ),
          );

      // Restored history is shown whole.
      await tester.pumpWidget(body('restored', reveal: false));
      expect(markdownBody(tester).data, 'restored');

      // A new generation starts, so its tail must type itself out.
      await tester.pumpWidget(body('restored then streamed', reveal: true));
      expect(
        markdownBody(tester).data,
        'restored',
        reason: 'the new tail must animate instead of appearing at once',
      );

      await tester.pump(const Duration(milliseconds: 20));
      expect(markdownBody(tester).data, 'restored then');
    });

    testWidgets('does not replay a message that finished while it was open', (tester) async {
      Widget body(String text, {required bool reveal}) => harness(
            StreamingMarkdownBody(
              text: text,
              contentKey: contentKey,
              revealText: reveal,
              isStreaming: reveal,
              tickInterval: const Duration(milliseconds: 20),
              charsPerTick: 5,
            ),
          );

      await tester.pumpWidget(body('hello wor', reveal: true));
      await tester.pump(const Duration(milliseconds: 20));
      expect(markdownBody(tester).data, 'hello');

      // The stream ends and the server's canonical text replaces the deltas,
      // which does not extend what was revealed so far.
      await tester.pumpWidget(body('Hello world!', reveal: false));

      expect(
        markdownBody(tester).data,
        'Hello world!',
        reason: 'a finished message must not retype itself from the start',
      );
    });

    testWidgets('places the streaming indicator immediately after short markdown text', (tester) async {
      await tester.pumpWidget(
        harness(
          const SizedBox(
            width: 320,
            child: StreamingMarkdownBody(
              text: 'hello',
              contentKey: contentKey,
              isStreaming: true,
              showStreamingIndicator: true,
              tickInterval: Duration(milliseconds: 20),
              charsPerTick: 100,
            ),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 20));

      expect(markdownBody(tester).data, 'hello');
      final content = find.byKey(contentKey);
      final caret = find.byKey(StreamingMarkdownBody.caretKey);
      expect(caret, findsOneWidget);
      expect(tester.getTopLeft(caret).dx, lessThan(tester.getTopLeft(content).dx + 100));
    });

    testWidgets('wraps a trailing indicator with the final markdown line', (tester) async {
      await tester.pumpWidget(
        harness(
          const SizedBox(
            width: 115,
            child: StreamingMarkdownBody(
              text: '**hello world** hi',
              contentKey: contentKey,
              isStreaming: true,
              showStreamingIndicator: true,
              tickInterval: Duration(milliseconds: 20),
              charsPerTick: 100,
            ),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 20));

      final content = find.byKey(contentKey);
      final caret = find.byKey(StreamingMarkdownBody.caretKey);
      expect(markdownBody(tester).data, '**hello world** hi');
      expect(tester.getTopLeft(caret).dx, lessThan(tester.getTopLeft(content).dx + 85));
      expect(tester.getTopLeft(caret).dy, greaterThan(tester.getTopLeft(content).dy + 10));
    });

    for (final source in <String>['hello **world**', 'hello [world](https://example.test)', 'first\n\nlast']) {
      testWidgets('places the indicator after the final formatted run: $source', (tester) async {
        await tester.pumpWidget(
          harness(
            SizedBox(
              width: 320,
              child: StreamingMarkdownBody(
                text: source,
                contentKey: contentKey,
                isStreaming: true,
                showStreamingIndicator: true,
                tickInterval: const Duration(milliseconds: 20),
                charsPerTick: 100,
              ),
            ),
          ),
        );
        await tester.pump(const Duration(milliseconds: 20));

        final caret = find.byKey(StreamingMarkdownBody.caretKey);
        expect(markdownBody(tester).data, source);
        expect(caret, findsOneWidget);
        expect(tester.getTopLeft(caret).dx, lessThan(tester.getTopLeft(find.byKey(contentKey)).dx + 190));
        expect(tester.takeException(), isNull);
      });
    }

    for (final source in <String>['```\nhello\n```', '---', 'hello\n\n---']) {
      testWidgets('keeps the indicator visible after a non-prose block: $source', (tester) async {
        await tester.pumpWidget(
          harness(
            StreamingMarkdownBody(
              text: source,
              contentKey: contentKey,
              isStreaming: true,
              showStreamingIndicator: true,
              tickInterval: const Duration(milliseconds: 20),
              charsPerTick: 100,
            ),
          ),
        );
        await tester.pump(const Duration(milliseconds: 20));

        expect(markdownBody(tester).data, source);
        final caret = find.byKey(StreamingMarkdownBody.caretKey);
        expect(caret, findsOneWidget);
        if (source == 'hello\n\n---') {
          expect(tester.getTopLeft(caret).dy, greaterThan(tester.getTopLeft(find.byKey(contentKey)).dy + 25));
        }
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('shows a caret while streaming and removes it when done', (tester) async {
      await tester.pumpWidget(
        harness(
          const StreamingMarkdownBody(
            text: 'hello world',
            contentKey: contentKey,
            tickInterval: Duration(milliseconds: 20),
            charsPerTick: 2,
            showStreamingIndicator: true,
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 20));
      expect(find.byKey(StreamingMarkdownBody.caretKey), findsOneWidget);

      await tester.pump(const Duration(milliseconds: 200));
      expect(find.byKey(StreamingMarkdownBody.caretKey), findsNothing);
    });

    testWidgets('waits for a text source to finish before removing the caret and completing', (tester) async {
      var completed = 0;
      Widget build(bool isStreaming) => harness(
            StreamingMarkdownBody(
              text: 'hello',
              contentKey: contentKey,
              isStreaming: isStreaming,
              tickInterval: const Duration(milliseconds: 20),
              charsPerTick: 100,
              showStreamingIndicator: true,
              onCompleted: () => completed++,
            ),
          );

      await tester.pumpWidget(build(true));
      await tester.pump(const Duration(milliseconds: 20));

      expect(markdownBody(tester).data, 'hello');
      expect(find.byKey(StreamingMarkdownBody.caretKey), findsOneWidget);
      expect(completed, 0);

      await tester.pumpWidget(build(false));
      await tester.pump();

      expect(find.byKey(StreamingMarkdownBody.caretKey), findsNothing);
      expect(completed, 1);
    });

    testWidgets('waits for a chunk stream to close before removing the caret and completing', (tester) async {
      final chunks = StreamController<String>();
      var completed = 0;
      await tester.pumpWidget(
        harness(
          StreamingMarkdownBody(
            stream: chunks.stream,
            contentKey: contentKey,
            tickInterval: const Duration(milliseconds: 20),
            charsPerTick: 100,
            showStreamingIndicator: true,
            onCompleted: () => completed++,
          ),
        ),
      );

      chunks.add('hello');
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 20));

      expect(markdownBody(tester).data, 'hello');
      expect(find.byKey(StreamingMarkdownBody.caretKey), findsOneWidget);
      expect(completed, 0);

      await chunks.close();
      await tester.pump();

      expect(find.byKey(StreamingMarkdownBody.caretKey), findsNothing);
      expect(completed, 1);
    });

    testWidgets('disposes cleanly mid-stream', (tester) async {
      await tester.pumpWidget(
        harness(
          const StreamingMarkdownBody(
            text: 'hello world',
            contentKey: contentKey,
            tickInterval: Duration(milliseconds: 20),
            charsPerTick: 1,
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 20));

      await tester.pumpWidget(harness(const SizedBox.shrink()));
      await tester.pump(const Duration(milliseconds: 40));

      expect(tester.takeException(), isNull);
    });
  });
}
