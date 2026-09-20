import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/common/widgets/app_search_icon.dart';
import 'package:lifelight/common/widgets/keys/app_search_icon_key.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_theme.dart';

void main() {
  testWidgets('renders an SvgPicture tinted with icon.secondary', (
    tester,
  ) async {
    await tester.pumpWidget(_harness(const AppSearchIcon()));
    await tester.pumpAndSettle();

    final svg = tester.widget<SvgPicture>(find.byKey(AppSearchIconKey.icon));
    final expectedTint = ColorFilter.mode(
      tester
          .element(find.byKey(AppSearchIconKey.icon))
          .appColors
          .icon
          .secondary,
      BlendMode.srcIn,
    );
    expect(svg.colorFilter, expectedTint);
    expect(tester.takeException(), isNull);
  });
}

Widget _harness(Widget child) => ScreenUtilPlusInit(
  designSize: const Size(390, 844),
  builder: (context, _) => MaterialApp(
    theme: AppTheme.western,
    home: Scaffold(body: child),
  ),
);
