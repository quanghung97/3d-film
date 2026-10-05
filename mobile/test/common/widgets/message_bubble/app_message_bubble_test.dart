import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/common/widgets/keys/app_message_bubble_key.dart';
import 'package:lifelight/common/widgets/message_bubble/app_message_bubble.dart';
import 'package:lifelight/common/widgets/message_bubble/app_message_bubble_alignment.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_radius.dart';
import 'package:lifelight/core/theme/app_theme.dart';

void main() {
  testWidgets('renders the arbitrary child it is given', (tester) async {
    await tester.pumpWidget(
      _harness(
        const AppMessageBubble(
          alignment: AppMessageBubbleAlignment.assistant,
          child: Text('Hello there'),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Hello there'), findsOneWidget);
    expect(find.byKey(AppMessageBubbleKey.bubble), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'assistant bubble has a flat top-left corner, the dark fill and a stroke',
    (tester) async {
      await tester.pumpWidget(
        _harness(
          const AppMessageBubble(
            alignment: AppMessageBubbleAlignment.assistant,
            child: Text('Hello'),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final decoration = _decorationOf(tester);
      final radius = decoration.borderRadius! as BorderRadius;

      expect(radius.topLeft, Radius.circular(AppRadius.xs));
      expect(radius.topRight, Radius.circular(AppRadius.lg));
      expect(radius.bottomRight, Radius.circular(AppRadius.lg));
      expect(radius.bottomLeft, Radius.circular(AppRadius.lg));
      // Figma `2174:25039` moved this bubble onto the dark app background:
      // an opaque `#242428` fill behind a 30% `bt-primary` stroke, replacing
      // the 50%-white wash it carried on the old light card.
      expect(decoration.color, AppColors.rectificationBubbleFill);
      expect(decoration.border, isNotNull);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'user bubble has a flat top-right corner and the opaque cream fill',
    (tester) async {
      await tester.pumpWidget(
        _harness(
          const AppMessageBubble(
            alignment: AppMessageBubbleAlignment.user,
            child: Text('Hi'),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final decoration = _decorationOf(tester);
      final radius = decoration.borderRadius! as BorderRadius;
      final colors = tester
          .element(find.byKey(AppMessageBubbleKey.bubble))
          .appColors;

      expect(radius.topLeft, Radius.circular(AppRadius.lg));
      expect(radius.topRight, Radius.circular(AppRadius.xs));
      expect(radius.bottomRight, Radius.circular(AppRadius.lg));
      expect(radius.bottomLeft, Radius.circular(AppRadius.lg));
      // Figma `2174:25276`: the opaque `bg-card2` cream, with no stroke.
      expect(decoration.color, colors.surface.frame);
      expect(decoration.border, isNull);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('shows the timestamp only when given', (tester) async {
    await tester.pumpWidget(
      _harness(
        const AppMessageBubble(
          alignment: AppMessageBubbleAlignment.assistant,
          timestamp: '14:23',
          child: Text('Hello'),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      tester.widget<Text>(find.byKey(AppMessageBubbleKey.timestamp)).data,
      '14:23',
    );

    await tester.pumpWidget(
      _harness(
        const AppMessageBubble(
          alignment: AppMessageBubbleAlignment.assistant,
          child: Text('Hello'),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(AppMessageBubbleKey.timestamp), findsNothing);
    expect(tester.takeException(), isNull);
  });
}

BoxDecoration _decorationOf(WidgetTester tester) =>
    tester
            .widget<DecoratedBox>(find.byKey(AppMessageBubbleKey.bubble))
            .decoration
        as BoxDecoration;

Widget _harness(Widget child) => ScreenUtilPlusInit(
  designSize: const Size(390, 844),
  builder: (context, _) => MaterialApp(
    theme: AppTheme.western,
    home: Scaffold(
      body: Padding(padding: const EdgeInsets.all(16), child: child),
    ),
  ),
);
