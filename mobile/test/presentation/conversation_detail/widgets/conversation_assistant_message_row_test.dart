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

  for (final (width, height, scale, locale) in [
    (320.0, 700.0, 1.5, 'vi'),
    (390.0, 844.0, 1.0, 'vi'),
    (844.0, 390.0, 1.0, 'en'),
    (1024.0, 768.0, 1.0, 'en'),
  ]) {
    testWidgets(
      'waiting copy wraps at ${width}x$height, $locale, scale $scale',
      (tester) async {
        tester.view.physicalSize = Size(width, height);
        await tester.pumpWidget(
          _harness(
            _message(
              content: '',
              status: ConversationMessageStatus.generating,
              isComplete: false,
            ),
            locale: Locale(locale),
            textScale: scale,
          ),
        );
        for (final (state, seconds) in [
          ('general', 0),
          ('chart', 11),
          ('answer', 15),
        ]) {
          for (var tick = 0; tick < seconds * 2; tick++) {
            await tester.pump(const Duration(milliseconds: 500));
          }
          expect(
            find.byKey(AppStreamingMarkdownV2Key.waitingLabel),
            findsOneWidget,
          );
          expect(tester.takeException(), isNull);
          await tester.pump(const Duration(milliseconds: 100));
          await tester.runAsync(
            () => captureUiEvidence(
              tester,
              _conversationMarkdownEvidence,
              screen: 'conversation-waiting',
              state: '$state-text-scale-$scale',
              locale: locale,
              theme: 'western',
            ),
          );
        }
        await tester.pumpWidget(const SizedBox.shrink());
      },
    );
  }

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

    testWidgets(
      'starts with general waiting copy and rotates after 3.5–5.5 seconds',
      (tester) async {
        final message = _message(
          content: '',
          status: ConversationMessageStatus.queued,
          isComplete: false,
        );
        await tester.pumpWidget(_harness(message, locale: const Locale('vi')));
        await tester.pump();

        final label = find.byKey(AppStreamingMarkdownV2Key.waitingLabel);
        String copy() => tester.widget<Text>(label).textSpan!.toPlainText();
        final initial = copy();
        expect(_generalWaitingCopy.any(initial.contains), isTrue);
        await tester.pump(const Duration(milliseconds: 3499));
        expect(copy(), initial);
        await tester.pump(const Duration(milliseconds: 2001));
        expect(copy(), isNot(initial));
        expect(_generalWaitingCopy.any(copy().contains), isTrue);
        await tester.pumpWidget(const SizedBox.shrink());
      },
    );

    testWidgets(
      'moves through chart and answer copy without consecutive repeats',
      (tester) async {
        await tester.pumpWidget(
          _harness(
            _message(
              content: '',
              status: ConversationMessageStatus.queued,
              isComplete: false,
            ),
            locale: const Locale('vi'),
          ),
        );
        final label = find.byKey(AppStreamingMarkdownV2Key.waitingLabel);
        String copy() => tester.widget<Text>(label).textSpan!.toPlainText();
        for (var tick = 0; tick < 28; tick++) {
          await tester.pump(const Duration(milliseconds: 500));
          if (_chartWaitingCopy.any(copy().contains)) break;
        }
        expect(_chartWaitingCopy.any(copy().contains), isTrue);
        for (var tick = 0; tick < 44; tick++) {
          await tester.pump(const Duration(milliseconds: 500));
          if (_answerWaitingCopy.any(copy().contains)) break;
        }
        expect(_answerWaitingCopy.any(copy().contains), isTrue);
        var previous = copy();
        final seen = <String>{previous};
        for (var tick = 0; tick < 140; tick++) {
          await tester.pump(const Duration(milliseconds: 500));
          final current = copy();
          if (current == previous) continue;
          expect(_answerWaitingCopy.any(current.contains), isTrue);
          if (seen.length < _answerWaitingCopy.length) {
            expect(seen.add(current), isTrue);
          }
          previous = current;
        }
        expect(seen, hasLength(_answerWaitingCopy.length));
        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pump(const Duration(seconds: 6));
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'preserves the waiting session across queued-to-generating updates',
      (tester) async {
        final queued = _message(
          content: '',
          status: ConversationMessageStatus.queued,
          isComplete: false,
        );
        await tester.pumpWidget(_harness(queued, locale: const Locale('vi')));
        await tester.pump(const Duration(seconds: 3));
        final label = find.byKey(AppStreamingMarkdownV2Key.waitingLabel);
        final initial = tester.widget<Text>(label).textSpan!.toPlainText();
        await tester.pumpWidget(
          _harness(
            queued.copyWith(status: ConversationMessageStatus.generating),
            locale: const Locale('vi'),
          ),
        );
        expect(tester.widget<Text>(label).textSpan!.toPlainText(), initial);
        await tester.pump(const Duration(milliseconds: 2500));
        expect(
          tester.widget<Text>(label).textSpan!.toPlainText(),
          isNot(initial),
        );
        await tester.pumpWidget(const SizedBox.shrink());
      },
    );

    testWidgets(
      'stops waiting immediately on text, failure, completion, and retry',
      (tester) async {
        final queued = _message(
          content: '',
          status: ConversationMessageStatus.queued,
          isComplete: false,
        );
        final label = find.byKey(AppStreamingMarkdownV2Key.waitingLabel);
        for (final next in [
          queued.copyWith(
            content: 'A streamed answer',
            status: ConversationMessageStatus.generating,
          ),
          queued.copyWith(status: ConversationMessageStatus.failed),
          queued.copyWith(
            status: ConversationMessageStatus.completed,
            isComplete: true,
          ),
        ]) {
          await tester.pumpWidget(_harness(queued));
          expect(label, findsOneWidget);
          await tester.pumpWidget(_harness(next));
          expect(label, findsNothing);
          await tester.pump(const Duration(seconds: 6));
          expect(label, findsNothing);
          expect(tester.takeException(), isNull);
        }
        await tester.pumpWidget(_harness(queued, locale: const Locale('vi')));
        expect(
          _generalWaitingCopy.any(
            tester.widget<Text>(label).textSpan!.toPlainText().contains,
          ),
          isTrue,
        );
        await tester.pumpWidget(const SizedBox.shrink());
      },
    );

    testWidgets('updates waiting copy when the app locale changes', (
      tester,
    ) async {
      final queued = _message(
        content: '',
        status: ConversationMessageStatus.queued,
        isComplete: false,
      );
      await tester.pumpWidget(_harness(queued));
      final label = find.byKey(AppStreamingMarkdownV2Key.waitingLabel);
      final english = tester.widget<Text>(label).textSpan!.toPlainText();
      await tester.pumpWidget(_harness(queued, locale: const Locale('vi')));
      final vietnamese = tester.widget<Text>(label).textSpan!.toPlainText();
      expect(vietnamese, isNot(english));
      expect(_generalWaitingCopy.any(vietnamese.contains), isTrue);
      await tester.pumpWidget(const SizedBox.shrink());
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

const _generalWaitingCopy = [
  'Đang xem kỹ điều bạn vừa chia sẻ',
  'Đang tìm hiểu điều bạn quan tâm',
  'Đang kết nối những thông tin bạn cung cấp',
  'Đang cân nhắc các góc nhìn cho câu hỏi của bạn',
  'Đang tổng hợp những điểm đáng chú ý',
  'Đang chuẩn bị câu trả lời dành cho bạn',
];

const _chartWaitingCopy = [
  'Đang đọc bản đồ sao của bạn',
  'Đang xem câu hỏi trong bối cảnh lá số',
  'Đang kết nối các yếu tố trong bản đồ sao',
  'Đang tìm những điểm liên quan trong lá số',
  'Đang khám phá các chủ đề nổi bật trong bản đồ sao',
  'Đang kết nối lá số với điều bạn quan tâm',
  'Đang tìm thêm góc nhìn từ bản đồ sao của bạn',
  'Đang xem lá số để gợi mở những điều bạn có thể cân nhắc',
];

const _answerWaitingCopy = [
  'Đang chắt lọc những điều hữu ích với bạn',
  'Đang kết nối các góc nhìn với bối cảnh của bạn',
  'Đang tìm cách diễn giải rõ ràng và gần gũi',
  'Đang tổng hợp góc nhìn và gợi ý dành cho bạn',
  'Đang cân nhắc những gợi ý phù hợp với điều bạn chia sẻ',
  'Đang sắp xếp những ý chính cho câu trả lời',
];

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
  Locale locale = const Locale('en'),
  double textScale = 1,
}) => ScreenUtilPlusInit(
  designSize: const Size(390, 844),
  builder: (context, _) => MaterialApp(
    theme: western ? AppTheme.western : AppTheme.vedic,
    locale: locale,
    builder: (context, child) => MediaQuery(
      data: MediaQuery.of(
        context,
      ).copyWith(textScaler: TextScaler.linear(textScale)),
      child: child!,
    ),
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
