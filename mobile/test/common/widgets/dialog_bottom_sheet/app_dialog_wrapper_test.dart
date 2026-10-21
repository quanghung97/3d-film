import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/common/widgets/dialog_bottom_sheet/app_dialog_wrapper.dart';
import 'package:lifelight/common/widgets/keys/app_ornamental_dialog_key.dart';
import 'package:lifelight/core/theme/app_theme.dart';

void main() {
  setUp(() {
    final view =
        TestWidgetsFlutterBinding.instance.platformDispatcher.views.first;
    view.physicalSize = const Size(390, 844);
    view.devicePixelRatio = 1;
    addTearDown(view.reset);
  });

  testWidgets('content fitting grows only the straight-sided artwork body', (
    tester,
  ) async {
    await tester.pumpWidget(_harness(contentHeight: 360, fitContent: true));
    final compact = tester.getSize(find.byKey(AppOrnamentalDialogKey.surface));
    await tester.pumpWidget(_harness(contentHeight: 560, fitContent: true));
    final expanded = tester.getSize(find.byKey(AppOrnamentalDialogKey.surface));

    expect(expanded.height - compact.height, closeTo(200, 0.1));
    expect(expanded.width, compact.width);
    final artwork = tester.widget<Image>(
      find.byKey(AppOrnamentalDialogKey.artwork),
    );
    expect(artwork.centerSlice, const Rect.fromLTRB(0, 280, 712, 730));
    expect(artwork.fit, BoxFit.fill);
    expect(artwork.excludeFromSemantics, isTrue);
    expect(tester.takeException(), isNull);
  });

  testWidgets('existing ornamental dialogs retain their fixed size', (
    tester,
  ) async {
    await tester.pumpWidget(_harness(contentHeight: 120));
    final size = tester.getSize(find.byKey(AppOrnamentalDialogKey.surface));
    expect(size.width, closeTo(353, 0.1));
    expect(size.height, closeTo(450, 0.1));
    expect(
      tester
          .widget<Image>(find.byKey(AppOrnamentalDialogKey.artwork))
          .centerSlice,
      isNull,
    );
  });
}

Widget _harness({required double contentHeight, bool fitContent = false}) =>
    ScreenUtilPlusInit(
      designSize: const Size(390, 844),
      builder: (_, _) => MaterialApp(
        theme: AppTheme.western,
        home: Scaffold(
          body: Center(
            child: OrnamentalDialog(
              fitContent: fitContent,
              content: SizedBox(width: double.infinity, height: contentHeight),
            ),
          ),
        ),
      ),
    );
