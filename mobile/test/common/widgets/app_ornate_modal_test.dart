import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/common/widgets/app_ornate_modal.dart';
import 'package:lifelight/common/widgets/button/app_button.dart';
import 'package:lifelight/core/theme/app_theme.dart';

const _titleKey = ValueKey<String>('test.modalTitle');
const _descriptionKey = ValueKey<String>('test.modalDescription');
const _primaryKey = ValueKey<String>('test.primaryCta');
const _secondaryKey = ValueKey<String>('test.secondaryCta');

Widget _wrap(Widget child) {
  return ScreenUtilPlusInit(
    designSize: const Size(390, 844),
    builder: (context, _) => MaterialApp(
      theme: AppTheme.western,
      home: Scaffold(body: child),
    ),
  );
}

void main() {
  testWidgets('single-action layout renders one CTA (G-20 delete-confirm)', (
    tester,
  ) async {
    var tapped = false;
    await tester.pumpWidget(
      _wrap(
        AppOrnateModal(
          titleKey: _titleKey,
          descriptionKey: _descriptionKey,
          title: 'Delete this entry?',
          description: "This can't be undone.",
          actions: [
            AppOrnateModalAction(
              actionKey: _primaryKey,
              label: 'Delete',
              onPressed: () => tapped = true,
            ),
          ],
        ),
      ),
    );

    expect(find.byKey(_titleKey), findsOneWidget);
    expect(find.byKey(_descriptionKey), findsOneWidget);
    expect(find.byKey(_primaryKey), findsOneWidget);
    expect(find.byKey(_secondaryKey), findsNothing);

    await tester.tap(find.byKey(_primaryKey));
    await tester.pump();
    expect(tapped, isTrue);
  });

  testWidgets('dual-action layout stacks two CTAs vertically (G-21/G-22)', (
    tester,
  ) async {
    var primaryTapped = false;
    var secondaryTapped = false;
    await tester.pumpWidget(
      _wrap(
        AppOrnateModal(
          titleKey: _titleKey,
          descriptionKey: _descriptionKey,
          title: 'Save your journal?',
          description: "Keep this entry so it isn't lost.",
          actions: [
            AppOrnateModalAction(
              actionKey: _primaryKey,
              label: 'Save',
              onPressed: () => primaryTapped = true,
            ),
            AppOrnateModalAction(
              actionKey: _secondaryKey,
              label: 'Discard',
              variant: AppButtonVariant.secondary,
              onPressed: () => secondaryTapped = true,
            ),
          ],
        ),
      ),
    );

    expect(find.byKey(_primaryKey), findsOneWidget);
    expect(find.byKey(_secondaryKey), findsOneWidget);

    final primaryTopLeft = tester.getTopLeft(find.byKey(_primaryKey));
    final secondaryTopLeft = tester.getTopLeft(find.byKey(_secondaryKey));
    expect(
      secondaryTopLeft.dy,
      greaterThan(primaryTopLeft.dy),
      reason: 'the two CTAs stack vertically, primary first',
    );

    await tester.tap(find.byKey(_secondaryKey));
    await tester.pump();
    expect(secondaryTapped, isTrue);
    expect(primaryTapped, isFalse);
  });
}
