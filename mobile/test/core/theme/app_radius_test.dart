import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/core/design_system/tokens/generated/app_token_radius.g.dart';
import 'package:lifelight/core/theme/app_radius.dart';

void main() {
  testWidgets('exposes the small button radius through context', (
    tester,
  ) async {
    late double radius;

    await tester.pumpWidget(
      ScreenUtilPlusInit(
        designSize: const Size(390, 844),
        builder: (context, _) => Builder(
          builder: (context) {
            radius = context.radius.small;
            return const SizedBox.shrink();
          },
        ),
      ),
    );

    expect(radius, AppTokenRadius.buttonRadiusSmall);
  });
}
