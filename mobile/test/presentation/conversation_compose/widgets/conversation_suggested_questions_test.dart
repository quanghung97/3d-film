import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/core/theme/app_theme.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/nav_conversation/conversation_compose/keys/conversation_compose_key.dart';
import 'package:lifelight/presentation/nav_conversation/conversation_compose/widgets/conversation_suggested_questions.dart';

import '../../../visual/ui_evidence_capture.dart';

void main() {
  setUpAll(loadUiEvidenceFonts);

  testWidgets('pins topics while questions scroll and resets on topic change', (
    tester,
  ) async {
    await _pumpSuggestions(tester);
    final topics = find.byKey(ConversationComposeKey.topics);
    final initialTopics = tester.getRect(topics);
    final question = find.byKey(
      ConversationComposeKey.suggestion('general.unexpectedTurns'),
    );
    final initialQuestion = tester.getTopLeft(question);
    await tester.drag(
      find.byKey(ConversationComposeKey.suggestionsScrollable),
      const Offset(0, -350),
    );
    await tester.pumpAndSettle();
    expect(tester.getRect(topics), initialTopics);
    expect(tester.getTopLeft(question).dy, lessThan(initialQuestion.dy));
    await tester.tap(find.byKey(ConversationComposeKey.topic('love')));
    await tester.pump();
    expect(tester.getRect(topics), initialTopics);
    expect(
      find
          .byKey(ConversationComposeKey.suggestion('love.deepLove'))
          .hitTestable(),
      findsOneWidget,
    );
  });

  testWidgets(
    'distributes centered category actions across the content width',
    (tester) async {
      await _pumpSuggestions(tester);
      final topics = tester.getRect(find.byKey(ConversationComposeKey.topics));
      final actions = [
        for (final id in ['general', 'self', 'love', 'social', 'work'])
          tester.getRect(find.byKey(ConversationComposeKey.topic(id))),
      ];
      expect(actions.map((rect) => rect.center.dy).toSet(), hasLength(1));
      expect(
        actions.first.left - topics.left,
        closeTo(topics.right - actions.last.right, 1),
      );
      expect(
        actions.last.right - actions.first.left,
        greaterThan(topics.width * 0.9),
      );
      for (final id in ['general', 'self', 'love', 'social', 'work']) {
        final action = tester.getRect(
          find.byKey(ConversationComposeKey.topic(id)),
        );
        final label = tester.getRect(
          find.byKey(ConversationComposeKey.topicText(id)),
        );
        expect(label.center.dx, closeTo(action.center.dx, 0.5));
      }
    },
  );

  testWidgets('draws the question underline below the whole text block', (
    tester,
  ) async {
    await _pumpSuggestions(tester, locale: 'vi', size: const Size(320, 568));
    const id = 'general.unexpectedTurns';
    final textFinder = find.byKey(ConversationComposeKey.suggestionText(id));
    final text = tester.widget<Text>(textFinder);
    expect(text.style!.decoration, TextDecoration.none);
    final underlineFinder = find.byKey(
      ConversationComposeKey.suggestionUnderline(id),
    );
    final underline = tester.widget<Container>(underlineFinder);
    final border = (underline.decoration! as BoxDecoration).border! as Border;
    expect(border.bottom.style, BorderStyle.solid);
    final textRect = tester.getRect(textFinder);
    final underlineRect = tester.getRect(underlineFinder);
    expect(underlineRect.left, closeTo(textRect.left, 0.01));
    expect(underlineRect.right, closeTo(textRect.right, 0.01));
    expect(
      underlineRect.bottom - border.bottom.width,
      greaterThan(textRect.bottom),
    );
  });

  testWidgets('keeps separators centered when the mounted layout resizes', (
    tester,
  ) async {
    await _pumpSuggestions(tester);
    await tester.tap(find.byKey(ConversationComposeKey.topic('work')));
    await tester.pump();
    final content = tester.element(find.byKey(ConversationComposeKey.content));
    for (final size in const [
      Size(430, 932),
      Size(320, 568),
      Size(844, 390),
      Size(390, 844),
    ]) {
      tester.view.physicalSize = size;
      await tester.pumpAndSettle();
      _expectCenteredSeparators(tester);
      expect(
        tester.element(find.byKey(ConversationComposeKey.content)),
        same(content),
      );
      expect(
        find.byKey(ConversationComposeKey.suggestion('work.careerGrowth')),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
    }
  });

  for (final scenario in const [
    (Size(320, 568), 1.5, 'vi'),
    (Size(390, 844), 1.0, 'en'),
    (Size(390, 844), 1.0, 'vi'),
    (Size(430, 932), 1.0, 'en'),
    (Size(844, 390), 1.0, 'en'),
    (Size(768, 1024), 1.0, 'vi'),
  ]) {
    testWidgets(
      'keeps categories usable at ${scenario.$1} scale ${scenario.$2} ${scenario.$3}',
      (tester) async {
        String? selected;
        await _pumpSuggestions(
          tester,
          size: scenario.$1,
          textScale: scenario.$2,
          locale: scenario.$3,
          onSelected: (question) => selected = question,
        );
        _expectCenteredSeparators(tester);
        final topics = find.byKey(ConversationComposeKey.topics);
        final initialTopics = tester.getRect(topics);
        await tester.drag(
          find.byKey(ConversationComposeKey.suggestionsScrollable),
          const Offset(0, -350),
        );
        await tester.pumpAndSettle();
        expect(tester.getRect(topics), initialTopics);
        await tester.tap(find.byKey(ConversationComposeKey.topic('work')));
        await tester.pump();
        final question = find.byKey(
          ConversationComposeKey.suggestion('work.careerGrowth'),
        );
        expect(question.hitTestable(), findsOneWidget);
        await tester.tap(question);
        expect(selected, isNotEmpty);
        expect(tester.takeException(), isNull);
        await tester.runAsync(
          () => captureUiEvidence(
            tester,
            ConversationComposeKey.evidence,
            screen: 'conversation-suggestions',
            state: 'work-pinned-scale-${scenario.$2}',
            locale: scenario.$3,
            theme: 'western',
          ),
        );
      },
    );
  }
}

void _expectCenteredSeparators(WidgetTester tester) {
  const topics = ['general', 'self', 'love', 'social', 'work'];
  for (var index = 0; index < topics.length - 1; index++) {
    final before = tester.getRect(
      find.byKey(ConversationComposeKey.topicText(topics[index])),
    );
    final after = tester.getRect(
      find.byKey(ConversationComposeKey.topicText(topics[index + 1])),
    );
    final separator = tester.getRect(
      find.byKey(ConversationComposeKey.topicSeparator(topics[index])),
    );
    expect(
      separator.center.dx,
      closeTo((before.right + after.left) / 2, 0.5),
      reason: 'Separator after ${topics[index]} must bisect the label gap',
    );
    final row = tester.getRect(find.byKey(ConversationComposeKey.topics));
    expect(separator.center.dy, closeTo(row.center.dy, 0.5));
    final context = tester.element(
      find.byKey(ConversationComposeKey.topicSeparator(topics[index])),
    );
    expect(separator.width, closeTo(context.r(3), 0.01));
    expect(separator.height, closeTo(context.r(3), 0.01));
  }
}

Future<void> _pumpSuggestions(
  WidgetTester tester, {
  Size size = const Size(390, 844),
  double textScale = 1,
  String locale = 'en',
  ValueChanged<String>? onSelected,
}) async {
  tester.view
    ..physicalSize = size
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ScreenUtilPlusInit(
      designSize: const Size(390, 844),
      minTextAdapt: true,
      autoRebuild: false,
      builder: (_, _) => MaterialApp(
        theme: AppTheme.western,
        locale: Locale(locale),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(
            context,
          ).copyWith(textScaler: TextScaler.linear(textScale)),
          child: child!,
        ),
        home: RepaintBoundary(
          key: ConversationComposeKey.evidence,
          child: Scaffold(
            backgroundColor: Colors.black,
            body: ConversationSuggestedQuestions(
              onQuestionSelected: onSelected ?? (_) {},
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}
