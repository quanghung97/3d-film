import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/common/widgets/keys/app_streaming_markdown_v2_key.dart';
import 'package:lifelight/common/widgets/markdown/app_streaming_markdown_v2.dart';
import 'package:lifelight/core/theme/app_theme.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight_markdown/lifelight_markdown.dart';

void main() {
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
