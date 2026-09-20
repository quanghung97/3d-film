import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/core/theme/app_theme.dart';
import 'package:lifelight/presentation/nav_conversation/conversation_list/keys/conversation_list_key.dart';
import 'package:lifelight/presentation/nav_conversation/conversation_list/widgets/conversation_list_empty_state.dart';

void main() {
  testWidgets('renders empty-state copy and starts asking when tapped', (
    tester,
  ) async {
    // Matches the harness designSize; the 800x600 default is too short for
    // this column and overflows by 27px.
    tester.view
      ..physicalSize = const Size(390, 844)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    var taps = 0;
    await tester.pumpWidget(
      _harness(
        ConversationListEmptyState(
          illustration: const SizedBox.expand(),
          title: 'Your mailbox is quiet.',
          description: 'Send your first question.',
          startAskingLabel: 'Start Asking',
          onStartAsking: () => taps++,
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
    final action = find.byKey(ConversationListKey.startAskingButton);
    expect(action, findsOneWidget);
    expect(tester.getSemantics(action).label, 'Start Asking');

    await tester.ensureVisible(action);
    await tester.tap(action);
    await tester.pump();

    expect(taps, 1);
  });

  testWidgets(
    'keeps the copy and action usable at narrow width and large text',
    (tester) async {
      tester.view.physicalSize = const Size(320, 700);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        _harness(
          MediaQuery(
            data: const MediaQueryData(textScaler: TextScaler.linear(1.5)),
            child: ConversationListEmptyState(
              illustration: const SizedBox.expand(),
              title: 'Your mailbox is quiet.',
              description:
                  'Every meaningful question deserves thoughtful reflection.',
              startAskingLabel: 'Start Asking',
              onStartAsking: () {},
            ),
          ),
        ),
      );

      expect(find.byKey(ConversationListKey.emptyTitle), findsOneWidget);
      expect(find.byKey(ConversationListKey.emptyDescription), findsOneWidget);
      expect(find.byKey(ConversationListKey.startAskingButton), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'uses the Figma artwork and action dimensions at the design size',
    (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        _harness(
          ConversationListEmptyState(
            illustration: const SizedBox.expand(),
            title: 'Your mailbox is quiet.',
            description: 'Send your first question.',
            startAskingLabel: 'Start Asking',
            onStartAsking: () {},
          ),
        ),
      );

      final illustrationSize = tester.getSize(
        find.byKey(ConversationListKey.emptyIllustration),
      );
      expect(illustrationSize.width, closeTo(140, 0.001));
      expect(illustrationSize.height, closeTo(170.545455, 0.001));

      final buttonSize = tester.getSize(
        find.byKey(ConversationListKey.startAskingButton),
      );
      expect(buttonSize.width, closeTo(290, 0.001));
      expect(buttonSize.height, closeTo(52, 0.001));
    },
  );
}

Widget _harness(Widget child) => ScreenUtilPlusInit(
  designSize: const Size(390, 844),
  builder: (context, _) => MaterialApp(
    theme: AppTheme.vedic,
    home: Scaffold(body: child),
  ),
);
