import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/common/widgets/loading/app_loading.dart';
import 'package:lifelight/core/theme/app_theme.dart';

void main() {
  testWidgets('renders the circular progress indicator', (tester) async {
    await tester.pumpWidget(
      ScreenUtilPlusInit(
        designSize: const Size(390, 844),
        builder: (context, _) => MaterialApp(
          theme: AppTheme.light,
          home: const Scaffold(
            body: SizedBox(width: 200, height: 200, child: AppLoading()),
          ),
        ),
      ),
    );
    await tester.pump();

    expect(find.byType(AppCircularPropgress), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
