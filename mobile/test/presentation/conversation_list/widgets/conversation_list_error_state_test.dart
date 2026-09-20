import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/core/theme/app_theme.dart';
import 'package:lifelight/presentation/nav_conversation/conversation_list/keys/conversation_list_key.dart';
import 'package:lifelight/presentation/nav_conversation/conversation_list/widgets/conversation_list_error_state.dart';

void main() {
  testWidgets('renders error copy and invokes retry when tapped', (
    tester,
  ) async {
    var retries = 0;
    await tester.pumpWidget(
      _harness(
        ConversationListErrorState(
          title: 'Unable to load conversations.',
          description: 'Check your connection and try again.',
          retryLabel: 'Try again',
          onRetry: () => retries++,
        ),
      ),
    );

    expect(find.byKey(ConversationListKey.errorState), findsOneWidget);
    expect(find.byKey(ConversationListKey.errorTitle), findsOneWidget);
    expect(find.byKey(ConversationListKey.errorDescription), findsOneWidget);
    final retry = find.byKey(ConversationListKey.retryButton);
    expect(retry, findsOneWidget);
    expect(
      tester.widget<Text>(find.byKey(ConversationListKey.errorTitle)).data,
      'Unable to load conversations.',
    );
    expect(
      tester
          .widget<Text>(find.byKey(ConversationListKey.errorDescription))
          .data,
      'Check your connection and try again.',
    );
    expect(tester.getSemantics(retry).label, 'Try again');

    await tester.tap(retry);
    await tester.pump();

    expect(retries, 1);
  });

  testWidgets('keeps error state usable at narrow width and large text', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 700);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      _harness(
        MediaQuery(
          data: const MediaQueryData(textScaler: TextScaler.linear(1.5)),
          child: ConversationListErrorState(
            title: 'Unable to load conversations right now.',
            description:
                'Check your internet connection and try again when you are ready.',
            retryLabel: 'Try loading conversations again',
            onRetry: () {},
          ),
        ),
      ),
    );

    expect(find.byKey(ConversationListKey.errorState), findsOneWidget);
    expect(find.byKey(ConversationListKey.errorTitle), findsOneWidget);
    expect(find.byKey(ConversationListKey.errorDescription), findsOneWidget);
    expect(find.byKey(ConversationListKey.retryButton), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}

Widget _harness(Widget child) => ScreenUtilPlusInit(
  designSize: const Size(390, 844),
  builder: (context, _) => MaterialApp(
    theme: AppTheme.vedic,
    home: Scaffold(body: child),
  ),
);
