import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:astara/gen/assets.gen.dart';
import 'package:astara/common/widgets/app_dialog_bg.dart';
import 'package:astara/common/widgets/keys/app_card_bg_key.dart';
import 'package:astara/common/widgets/keys/app_dialog_bg_key.dart';
import 'package:astara/core/theme/app_theme.dart';

void main() {
  for (final isLighter in [false, true]) {
    testWidgets(
      'renders with ${isLighter ? 'lighter' : 'normal'} state without exception',
      (tester) async {
        await tester.pumpWidget(
          _harness(
            SizedBox(
              width: 358,
              height: 110,
              child: AppDialogBg(isLighter: isLighter),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byKey(AppDialogBgKey.frame), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );
  }

  testWidgets('normal and lighter render their matching assets', (
    tester,
  ) async {
    await tester.pumpWidget(
      _harness(
        const SizedBox(
          width: 358,
          height: 110,
          child: AppDialogBg(isLighter: true),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final lighterAsset = _assetName(tester, AppDialogBgKey.frame);

    await tester.pumpWidget(
      _harness(const SizedBox(width: 358, height: 110, child: AppDialogBg())),
    );
    await tester.pumpAndSettle();
    final normalAsset = _assetName(tester, AppDialogBgKey.frame);

    expect(lighterAsset, Assets.images.imageDialogBgLighter.path);
    expect(normalAsset, Assets.images.dialogBgDefault.path);
    expect(lighterAsset, isNot(normalAsset));
    expect(tester.takeException(), isNull);
  });

  testWidgets('lays out at the size its parent gives it', (tester) async {
    await tester.pumpWidget(
      _harness(
        const SizedBox(
          width: 300,
          height: 90,
          child: AppDialogBg(isLighter: true),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final size = tester.getSize(find.byKey(AppDialogBgKey.surface));
    expect(size.width, 300);
    expect(size.height, 90);
    expect(tester.takeException(), isNull);
  });

  testWidgets('keeps the corner slices fixed in a tall frame', (tester) async {
    await tester.pumpWidget(
      _harness(const SizedBox(width: 360, height: 500, child: AppDialogBg())),
    );
    await tester.pumpAndSettle();

    expect(
      tester.getSize(find.byKey(AppDialogBgKey.topSlice)),
      const Size(360, 16),
    );
    expect(
      tester.getSize(find.byKey(AppDialogBgKey.middleSlice)),
      const Size(360, 468),
    );
    expect(
      tester.getSize(find.byKey(AppDialogBgKey.bottomSlice)),
      const Size(360, 16),
    );
    expect(tester.takeException(), isNull);
  });

  for (final isLighter in [false, true]) {
    testWidgets('excludes stretched corners from the middle ($isLighter)', (
      tester,
    ) async {
      await tester.pumpWidget(
        _harness(
          SingleChildScrollView(
            child: SizedBox(
              width: 360,
              height: 6000,
              child: AppDialogBg(isLighter: isLighter),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final frame = find.byKey(AppDialogBgKey.frame);
      final middle = find.byKey(AppDialogBgKey.middleSlice);
      final sourceHeight = isLighter ? 307.0 : 392.0;
      final scale = tester.getSize(frame).height / sourceHeight;
      // The source's first/last 16 pixels contain the decorative corners.
      expect(
        tester.getTopLeft(frame).dy + 16 * scale,
        closeTo(tester.getTopLeft(middle).dy, 0.001),
      );
      expect(
        tester.getBottomRight(frame).dy - 16 * scale,
        closeTo(tester.getBottomRight(middle).dy, 0.001),
      );
      expect(tester.takeException(), isNull);
    });
  }

  for (final isActive in [false, true]) {
    testWidgets(
      'renders with ${isActive ? 'active' : 'deactive'} state without exception',
      (tester) async {
        await tester.pumpWidget(
          _harness(
            SizedBox(
              width: 358,
              height: 80,
              child: AppCardBg(isActive: isActive),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byKey(AppCardBgKey.frame), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );
  }

  testWidgets('active and deactive render their matching assets', (
    tester,
  ) async {
    await tester.pumpWidget(
      _harness(const SizedBox(width: 358, height: 80, child: AppCardBg())),
    );
    await tester.pumpAndSettle();
    final activeAsset = _assetName(tester, AppCardBgKey.frame);

    await tester.pumpWidget(
      _harness(
        const SizedBox(
          width: 358,
          height: 80,
          child: AppCardBg(isActive: false),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final deactiveAsset = _assetName(tester, AppCardBgKey.frame);

    expect(activeAsset, Assets.images.cardBgActive.path);
    expect(deactiveAsset, Assets.images.imageCardDeactive.path);
    expect(activeAsset, isNot(deactiveAsset));
    expect(tester.takeException(), isNull);
  });
}

String _assetName(WidgetTester tester, Key key) =>
    (tester.widget<SvgPicture>(find.byKey(key)).bytesLoader as SvgAssetLoader)
        .assetName;

Widget _harness(Widget child) => ScreenUtilPlusInit(
  designSize: const Size(390, 844),
  builder: (context, _) => MaterialApp(
    theme: AppTheme.western,
    home: Scaffold(body: Center(child: child)),
  ),
);
