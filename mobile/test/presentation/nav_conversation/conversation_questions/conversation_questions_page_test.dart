import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/core/theme/app_theme.dart';
import 'package:lifelight/gen/assets.gen.dart';

import '../../../visual/ui_evidence_capture.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/nav_conversation/conversation_compose/keys/conversation_compose_key.dart';
import 'package:lifelight/presentation/nav_conversation/conversation_questions/conversation_questions_page.dart';

void main() {
  setUpAll(loadUiEvidenceFonts);
  for (final narrow in [false, true]) {
    testWidgets(
      'captures suggestions ${narrow ? 'narrow VI large' : 'reference'}',
      (tester) async {
        tester.view
          ..physicalSize = narrow ? const Size(320, 568) : const Size(390, 844)
          ..devicePixelRatio = 1;
        tester.view.padding = const FakeViewPadding(top: 44, bottom: 21);
        addTearDown(tester.view.reset);
        await tester.pumpWidget(
          ScreenUtilPlusInit(
            designSize: const Size(390, 844),
            minTextAdapt: true,
            autoRebuild: false,
            builder: (_, _) => MaterialApp(
              theme: AppTheme.vedic,
              locale: Locale(narrow ? 'vi' : 'en'),
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              builder: (context, child) => MediaQuery(
                data: MediaQuery.of(
                  context,
                ).copyWith(textScaler: TextScaler.linear(narrow ? 1.6 : 1)),
                child: child!,
              ),
              home: RepaintBoundary(
                key: ConversationComposeKey.questionsEvidence,
                child: ConversationQuestionsPage(
                  onQuestionSelected: (_) {},
                  onBack: () {},
                ),
              ),
            ),
          ),
        );
        final context = tester.element(
          find.byKey(ConversationComposeKey.questionsScreen),
        );
        await tester.runAsync(
          () => precacheImage(
            Assets.images.conversationBackground.provider(),
            context,
          ),
        );
        await tester.pump();
        await tester.runAsync(
          () => captureUiEvidence(
            tester,
            ConversationComposeKey.questionsEvidence,
            screen: 'ask-questions',
            state: narrow ? 'general-large-text' : 'general',
            locale: narrow ? 'vi' : 'en',
            theme: 'vedic',
          ),
        );
        expect(tester.takeException(), isNull);
      },
    );
  }
  testWidgets('reuses topic questions and selects without a composer', (
    tester,
  ) async {
    tester.view
      ..physicalSize = const Size(390, 844)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final selected = <String>[];
    var backs = 0;
    await tester.pumpWidget(
      ScreenUtilPlusInit(
        designSize: const Size(390, 844),
        builder: (_, _) => MaterialApp(
          theme: AppTheme.vedic,
          locale: const Locale('en'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: ConversationQuestionsPage(
            onQuestionSelected: selected.add,
            onBack: () => backs++,
          ),
        ),
      ),
    );
    final question = find.byKey(
      ConversationComposeKey.suggestion('general.weeklyTheme'),
    );
    expect(question, findsOneWidget);
    final background = tester.widget<Image>(
      find.byKey(ConversationComposeKey.questionsBackground),
    );
    expect(
      (background.image as AssetImage).assetName,
      'assets/images/conversation_background.webp',
    );
    expect(find.byKey(ConversationComposeKey.inputBar), findsNothing);
    expect(find.byKey(ConversationComposeKey.askQuestionField), findsNothing);
    await tester.tap(question);
    expect(selected, [
      AppLocalizations.of(
        tester.element(question),
      )!.conversationSuggestionGeneralWeeklyTheme,
    ]);
    await tester.tap(find.byKey(ConversationComposeKey.questionsBack));
    expect(backs, 1);
  });
}
