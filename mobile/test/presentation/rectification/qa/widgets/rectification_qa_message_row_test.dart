import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/common/widgets/keys/app_message_bubble_key.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_theme.dart';
import 'package:lifelight/domain/rectification/entities/rectification_message.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/rectification/keys/rectification_key.dart';
import 'package:lifelight/presentation/rectification/qa/widgets/rectification_qa_message_row.dart';

/// Guards the Figma `2174:25036` restyle: the conversation moved off the
/// light `AppDialogBg` card onto the dark app background, so the bubbles and
/// their author captions must read light-on-dark.
void main() {
  setUp(() {
    final view =
        TestWidgetsFlutterBinding.instance.platformDispatcher.views.first;
    view.devicePixelRatio = 1;
    view.physicalSize = const Size(390, 844);
    addTearDown(() {
      view.resetPhysicalSize();
      view.resetDevicePixelRatio();
    });
  });

  testWidgets('the assistant bubble uses the dark fill and gold stroke', (
    tester,
  ) async {
    await tester.pumpWidget(_harness(_message(id: 'm1', isAssistant: true)));
    await tester.pumpAndSettle();

    final decoration =
        tester
                .widget<DecoratedBox>(find.byKey(AppMessageBubbleKey.bubble))
                .decoration
            as BoxDecoration;

    expect(decoration.color, AppColors.rectificationBubbleFill);
    expect(decoration.border, isNotNull);
  });

  testWidgets('the user bubble uses the opaque cream fill and no stroke', (
    tester,
  ) async {
    await tester.pumpWidget(_harness(_message(id: 'm2', isAssistant: false)));
    await tester.pumpAndSettle();

    final context = tester.element(find.byKey(AppMessageBubbleKey.bubble));
    final decoration =
        tester
                .widget<DecoratedBox>(find.byKey(AppMessageBubbleKey.bubble))
                .decoration
            as BoxDecoration;

    expect(decoration.color, context.appColors.surface.frame);
    expect(decoration.border, isNull);
  });

  testWidgets('each row carries its own author caption, keyed by message id', (
    tester,
  ) async {
    await tester.pumpWidget(_harness(_message(id: 'm3', isAssistant: true)));
    await tester.pumpAndSettle();

    final label = find.byKey(RectificationKey.qaMessageAuthorLabel('m3'));
    expect(label, findsOneWidget);

    final text = tester.widget<Text>(label);
    final context = tester.element(label);
    expect(text.data, 'The Priest');
    expect(text.style!.color, context.appColors.text.base.white);
  });

  testWidgets('the user row labels itself and keeps its own key', (
    tester,
  ) async {
    await tester.pumpWidget(_harness(_message(id: 'm4', isAssistant: false)));
    await tester.pumpAndSettle();

    final label = find.byKey(RectificationKey.qaMessageAuthorLabel('m4'));
    expect(label, findsOneWidget);
    expect(tester.widget<Text>(label).data, 'You');
    expect(
      find.byKey(RectificationKey.qaMessageAuthorLabel('m3')),
      findsNothing,
    );
  });
}

RectificationMessage _message({required String id, required bool isAssistant}) {
  return RectificationMessage(
    id: id,
    author: isAssistant
        ? RectificationMessageAuthor.assistant
        : RectificationMessageAuthor.user,
    content: 'Nhóm D',
    createdAt: DateTime.utc(2026, 10, 5, 14, 23),
  );
}

Widget _harness(RectificationMessage message) => ScreenUtilPlusInit(
  designSize: const Size(390, 844),
  builder: (context, _) => MaterialApp(
    theme: AppTheme.western,
    locale: const Locale('en'),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: Scaffold(body: RectificationQaMessageRow(message: message)),
  ),
);
