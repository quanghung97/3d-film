import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/core/theme/app_theme.dart';
import 'package:lifelight/presentation/nav_conversation/conversation_list/keys/conversation_list_key.dart';
import 'package:lifelight/presentation/nav_conversation/conversation_list/widgets/conversation_list_empty_state.dart';

void main() {
  testWidgets('renders empty-state copy without a Start Asking action', (
    tester,
  ) async {
    // Matches the harness designSize; the 800x600 default is too short for
    // this column and overflows by 27px.
    tester.view
      ..physicalSize = const Size(390, 844)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      _harness(
        const ConversationListEmptyState(
          illustration: SizedBox.expand(),
          title: 'Your mailbox is quiet.',
          description: 'Send your first question.',
        ),
      ),
    );

    expect(
      tester.widget<Text>(find.byKey(ConversationListKey.emptyTitle)).data,
      'Your mailbox is quiet.',
    );
    expect(
      tester
          .widget<Text>(find.byKey(ConversationListKey.emptyDescription))
          .data,
      'Send your first question.',
    );
    expect(find.byKey(ConversationListKey.startAskingButton), findsNothing);
  });

  testWidgets('keeps the copy readable at narrow width and large text', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 700);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      _harness(
        const MediaQuery(
          data: MediaQueryData(textScaler: TextScaler.linear(1.5)),
          child: ConversationListEmptyState(
            illustration: SizedBox.expand(),
            title: 'Your mailbox is quiet.',
            description:
                'Every meaningful question deserves thoughtful reflection.',
          ),
        ),
      ),
    );

    expect(find.byKey(ConversationListKey.emptyTitle), findsOneWidget);
    expect(find.byKey(ConversationListKey.emptyDescription), findsOneWidget);
    expect(find.byKey(ConversationListKey.startAskingButton), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('preserves the artwork dimensions at the design size', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      _harness(
        const ConversationListEmptyState(
          illustration: SizedBox.expand(),
          title: 'Your mailbox is quiet.',
          description: 'Send your first question.',
        ),
      ),
    );

    final illustrationSize = tester.getSize(
      find.byKey(ConversationListKey.emptyIllustration),
    );
    expect(illustrationSize.width, closeTo(140, 0.001));
    expect(illustrationSize.height, closeTo(170.545455, 0.001));

    expect(find.byKey(ConversationListKey.startAskingButton), findsNothing);
  });
}

Widget _harness(Widget child) => ScreenUtilPlusInit(
  designSize: const Size(390, 844),
  builder: (context, _) => MaterialApp(
    theme: AppTheme.vedic,
    home: Scaffold(body: child),
  ),
);
