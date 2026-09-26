import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_markdown_plus/flutter_markdown_plus.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/common/widgets/keys/app_streaming_markdown_key.dart';
import 'package:lifelight/common/widgets/markdown/app_streaming_markdown.dart';
import 'package:lifelight/core/theme/app_theme.dart';
import 'package:lifelight/l10n/app_localizations.dart';

void main() {
  MarkdownBody markdownBody(WidgetTester tester) =>
      tester.widget<MarkdownBody>(find.byKey(AppStreamingMarkdownKey.body));

  group('AppStreamingMarkdown', () {
    testWidgets('reveals growing text progressively', (tester) async {
      await tester.pumpWidget(
        _harness(
          const AppStreamingMarkdown(
            text: 'hello world',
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

    testWidgets('renders a keyed body for test lookups', (tester) async {
      await tester.pumpWidget(
        _harness(
          const AppStreamingMarkdown(
            text: 'hello',
            tickInterval: Duration(milliseconds: 20),
            charsPerTick: 100,
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 20));

      expect(find.byKey(AppStreamingMarkdownKey.body), findsOneWidget);
    });

    testWidgets('hides an unclosed marker while streaming', (tester) async {
      await tester.pumpWidget(
        _harness(
          const AppStreamingMarkdown(
            text: 'Lời khuyên **quan tr',
            isStreaming: true,
            tickInterval: Duration(milliseconds: 20),
            charsPerTick: 100,
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 20));

      expect(markdownBody(tester).data, 'Lời khuyên quan tr');
    });

    testWidgets('consumes a chunk stream', (tester) async {
      final chunks = StreamController<String>();
      await tester.pumpWidget(
        _harness(
          AppStreamingMarkdown(
            stream: chunks.stream,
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

    testWidgets(
      'animated dots trail the last revealed word in a wide paragraph',
      (tester) async {
        await tester.pumpWidget(
          _harness(
            const SizedBox(
              width: 320,
              child: AppStreamingMarkdown(
                text: 'hello',
                isStreaming: true,
                tickInterval: Duration(milliseconds: 20),
                charsPerTick: 100,
              ),
            ),
          ),
        );
        await tester.pump(const Duration(milliseconds: 20));

        final body = find.byKey(AppStreamingMarkdownKey.body);
        final dots = find.byKey(AppStreamingMarkdownKey.caret);
        expect(markdownBody(tester).data, 'hello');
        expect(dots, findsOneWidget);
        expect(
          tester.getTopLeft(dots).dx,
          lessThan(tester.getTopRight(body).dx - 40),
        );
        await tester.pump(const Duration(milliseconds: 250));
        expect(dots, findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets('shows the caret only while streaming', (tester) async {
      await tester.pumpWidget(
        _harness(
          const AppStreamingMarkdown(
            text: 'hello world',
            tickInterval: Duration(milliseconds: 20),
            // Stated explicitly: this test's timing depends on the reveal rate.
            // ignore: avoid_redundant_argument_values
            charsPerTick: 2,
          ),
        ),
      );

      await tester.pump(const Duration(milliseconds: 20));
      expect(find.byKey(AppStreamingMarkdownKey.caret), findsOneWidget);

      await tester.pump(const Duration(milliseconds: 200));
      expect(find.byKey(AppStreamingMarkdownKey.caret), findsNothing);
    });

    testWidgets(
      'keeps its caret until a BLoC-driven answer reports completion',
      (tester) async {
        Widget build(bool isStreaming) => _harness(
          AppStreamingMarkdown(
            text: 'hello',
            isStreaming: isStreaming,
            tickInterval: const Duration(milliseconds: 20),
            charsPerTick: 100,
          ),
        );

        await tester.pumpWidget(build(true));
        await tester.pump(const Duration(milliseconds: 20));
        expect(find.byKey(AppStreamingMarkdownKey.caret), findsOneWidget);

        await tester.pumpWidget(build(false));
        await tester.pump();
        expect(find.byKey(AppStreamingMarkdownKey.caret), findsNothing);
      },
    );

    testWidgets('tapping skips to the end of the message', (tester) async {
      await tester.pumpWidget(
        _harness(
          const AppStreamingMarkdown(
            text: 'hello world',
            tickInterval: Duration(milliseconds: 20),
            charsPerTick: 1,
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 20));

      await tester.tap(find.byKey(AppStreamingMarkdownKey.body));
      await tester.pump();

      expect(markdownBody(tester).data, 'hello world');
    });

    testWidgets('applies the supplied style sheet', (tester) async {
      await tester.pumpWidget(
        _harness(
          Builder(
            builder: (context) => AppStreamingMarkdown(
              text: 'hello',
              tickInterval: const Duration(milliseconds: 20),
              charsPerTick: 100,
              styleSheet: MarkdownStyleSheet(
                p: const TextStyle(fontSize: 42, color: Color(0xFF00FF00)),
              ),
            ),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 20));

      final sheet = markdownBody(tester).styleSheet!;
      expect(sheet.p?.fontSize, 42);
      expect(sheet.p?.color, const Color(0xFF00FF00));
    });

    testWidgets('renders the light error surface and invokes retry', (
      tester,
    ) async {
      var retries = 0;
      await tester.pumpWidget(
        _harness(
          AppStreamingMarkdown(
            isError: true,
            onRetryWhenError: () => retries++,
          ),
        ),
      );

      expect(find.byKey(AppStreamingMarkdownKey.error), findsOneWidget);
      final retry = find.byKey(AppStreamingMarkdownKey.errorRetry);
      expect(retry, findsOneWidget);

      await tester.tap(retry);
      expect(retries, 1);
    });

    testWidgets('disposes cleanly mid-stream', (tester) async {
      await tester.pumpWidget(
        _harness(
          const AppStreamingMarkdown(
            text: 'hello world',
            tickInterval: Duration(milliseconds: 20),
            charsPerTick: 1,
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 20));

      await tester.pumpWidget(_harness(const SizedBox.shrink()));
      await tester.pump(const Duration(milliseconds: 40));

      expect(tester.takeException(), isNull);
    });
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
