import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/core/theme/app_theme.dart';
import 'package:lifelight/presentation/nav_conversation/conversation_compose/keys/conversation_compose_key.dart';
import 'package:lifelight/presentation/nav_conversation/conversation_compose/widgets/conversation_compose_empty_state.dart';

void main() {
  testWidgets('shows the supplied description in the empty content region', (
    tester,
  ) async {
    _setFigmaViewport(tester);
    await tester.pumpWidget(
      _harness(
        const ConversationComposeEmptyState(
          illustration: SizedBox(width: 143, height: 254),
          description: 'Share what you are wondering about.',
        ),
      ),
    );

    final content = find.byKey(ConversationComposeKey.content);
    final description = find.byKey(ConversationComposeKey.description);

    expect(content, findsOneWidget);
    expect(description, findsOneWidget);
    expect(
      tester.widget<Text>(description).data,
      'Share what you are wondering about.',
    );
    // The content box only clamps width; its height fills the viewport.
    expect(tester.getSize(content).width, 358);
  });

  testWidgets('keeps the description usable at narrow width and large text', (
    tester,
  ) async {
    tester.view
      ..physicalSize = const Size(320, 700)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      _harness(
        const MediaQuery(
          data: MediaQueryData(textScaler: TextScaler.linear(1.5)),
          child: ConversationComposeEmptyState(
            illustration: SizedBox(width: 143, height: 254),
            description:
                'Every meaningful question deserves thoughtful reflection.',
          ),
        ),
      ),
    );

    expect(find.byKey(ConversationComposeKey.content), findsOneWidget);
    expect(find.byKey(ConversationComposeKey.description), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}

void _setFigmaViewport(WidgetTester tester) {
  tester.view
    ..physicalSize = const Size(390, 844)
    ..devicePixelRatio = 1;
  addTearDown(() {
    tester.view
      ..physicalSize = const Size(800, 600)
      ..devicePixelRatio = 1;
  });
}

Widget _harness(Widget child) => ScreenUtilPlusInit(
  designSize: const Size(390, 844),
  builder: (context, _) => MaterialApp(
    theme: AppTheme.western,
    home: Scaffold(body: child),
  ),
);
