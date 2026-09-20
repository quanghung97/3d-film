import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/common/widgets/keys/app_loading_key.dart';
import 'package:lifelight/common/widgets/loading/app_loading.dart';
import 'package:lifelight/core/theme/app_theme.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/common/widgets/loading/widgets/app_circular_progress_painter.dart';

void main() {
  testWidgets('renders the circular progress indicator', (tester) async {
    await tester.pumpWidget(
      ScreenUtilPlusInit(
        designSize: const Size(390, 844),
        builder: (context, _) => MaterialApp(
          theme: AppTheme.western,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const Scaffold(
            body: SizedBox(width: 200, height: 200, child: AppLoading()),
          ),
        ),
      ),
    );
    await tester.pump();

    expect(find.byType(AppCircularProgress), findsOneWidget);
    expect(find.byKey(AppLoadingKey.hideButton), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('uses a bright near-white default progress color', (
    tester,
  ) async {
    await tester.pumpWidget(
      ScreenUtilPlusInit(
        designSize: const Size(390, 844),
        builder: (context, _) => MaterialApp(
          theme: AppTheme.western,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const Scaffold(
            body: SizedBox(width: 200, height: 200, child: AppLoading()),
          ),
        ),
      ),
    );
    await tester.pump();

    final painter =
        tester
                .widget<CustomPaint>(
                  find.byWidgetPredicate(
                    (widget) =>
                        widget is CustomPaint &&
                        widget.painter is AppCircularProgressPainter,
                  ),
                )
                .painter!
            as AppCircularProgressPainter;
    final colors = AppTheme.western.extension<AppColors>()!;
    final expected = Color.lerp(
      colors.action.link,
      colors.text.base.white,
      0.65,
    )!;

    expect(painter.progressColors.first, expected.withValues(alpha: 0.2));
    expect(painter.progressColors.last, expected);
    expect(painter.glowColor, expected);
  });
}
