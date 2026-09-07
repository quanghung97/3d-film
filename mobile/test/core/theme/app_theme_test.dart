import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/common/scaffold/app_scaffold.dart';
import 'package:lifelight/common/widgets/app_button.dart';
import 'package:lifelight/common/widgets/app_loading.dart';
import 'package:lifelight/common/widgets/toast/app_toast.dart';
import 'package:lifelight/common/widgets/toast/app_toast_type.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_typography.dart';
import 'package:lifelight/core/theme/app_theme.dart';

void main() {
  testWidgets('composition retains the full Material typography scale', (
    tester,
  ) async {
    await tester.pumpWidget(
      _harness(
        Scaffold(
          appBar: AppBar(title: const Text('Page title')),
          body: const AlertDialog(
            title: Text('Dialog title'),
            content: Text('Dialog body'),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(AppTheme.light.textTheme.titleLarge, isNotNull);
    expect(AppTheme.dark.textTheme.headlineSmall, isNotNull);
    final textTheme = Theme.of(
      tester.element(find.text('Page title')),
    ).textTheme;
    expect(textTheme.titleLarge, isNotNull);
    expect(textTheme.headlineSmall, isNotNull);
    expect(textTheme.labelMedium, isNotNull);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'system brightness updates existing content and Material colors',
    (tester) async {
      addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
      tester.platformDispatcher.platformBrightnessTestValue = Brightness.light;
      await tester.pumpWidget(_harness(const _Content()));
      await tester.pumpAndSettle();

      final lightContext = tester.element(find.text('Heading'));
      final lightTheme = Theme.of(lightContext);
      expect(lightTheme.brightness, Brightness.light);
      expect(
        lightContext.appColors.text.primary,
        lightTheme.colorScheme.onSurface,
      );
      expect(
        tester.widget<Text>(find.text('Heading')).style!.color,
        lightTheme.colorScheme.onSurface,
      );

      tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
      await tester.pumpAndSettle();
      final darkContext = tester.element(find.text('Heading'));
      final darkTheme = Theme.of(darkContext);
      expect(darkTheme.brightness, Brightness.dark);
      expect(
        darkContext.appColors.text.primary,
        darkTheme.colorScheme.onSurface,
      );
      expect(
        tester.widget<Text>(find.text('Heading')).style!.color,
        darkTheme.colorScheme.onSurface,
      );
      expect(
        darkTheme.colorScheme.onSurface,
        isNot(lightTheme.colorScheme.onSurface),
      );
      expect(
        darkTheme.scaffoldBackgroundColor,
        isNot(lightTheme.scaffoldBackgroundColor),
      );
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'buttons and text honor a local theme override and disabled state',
    (tester) async {
      var taps = 0;
      const customFill = Color(0xFFABCDEF);
      const customText = Color(0xFF123456);
      await tester.pumpWidget(
        _harness(
          Builder(
            builder: (context) => Theme(
              data: Theme.of(context).copyWith(
                extensions: [
                  context.appColors.copyWith(
                    action: context.appColors.action.copyWith(
                      primary: customFill,
                    ),
                  ),
                ],
                textTheme: Theme.of(context).textTheme.copyWith(
                  displayLarge: const TextStyle(
                    color: customText,
                    fontSize: 28,
                  ),
                ),
              ),
              child: Builder(
                builder: (context) => AppScaffold(
                  body: Column(
                    children: [
                      Text(
                        'Local',
                        style: AppTypography.of(context).title.display,
                      ),
                      AppButton(label: 'Enabled', onPressed: () => taps++),
                      AppButton(
                        label: 'Disabled',
                        enabled: false,
                        onPressed: () => taps++,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(tester.widget<Text>(find.text('Local')).style!.color, customText);
      final buttons = tester
          .widgetList<FilledButton>(find.byType(FilledButton))
          .toList();
      expect(buttons.first.style!.backgroundColor!.resolve({}), customFill);
      expect(buttons.last.onPressed, isNull);
      expect(
        tester.widget<Text>(find.text('Disabled')).style!.color,
        Theme.of(
          tester.element(find.text('Disabled')),
        ).colorScheme.onSurface.withValues(alpha: 0.38),
      );
      await tester.tap(find.text('Enabled'));
      await tester.tap(find.text('Disabled'));
      expect(taps, 1);
      expect(tester.takeException(), isNull);
    },
  );

  for (final mode in [ThemeMode.light, ThemeMode.dark]) {
    testWidgets('feedback and progress render with $mode', (tester) async {
      await tester.pumpWidget(
        _harness(
          const AppScaffold(
            body: Column(
              children: [
                AppCircularPropgress(progress: 1),
                AppToast(message: 'Success'),
                AppToast(message: 'Error', type: AppToastType.error),
              ],
            ),
          ),
          mode: mode,
        ),
      );
      await tester.pumpAndSettle();
      final context = tester.element(find.text('Success'));
      expect(
        tester.widget<Icon>(find.byIcon(Icons.check_circle)).color,
        context.appColors.status.success,
      );
      expect(
        tester.widget<Icon>(find.byIcon(Icons.error)).color,
        context.appColors.status.error,
      );
      expect(tester.takeException(), isNull);
    });
  }
}

Widget _harness(Widget child, {ThemeMode mode = ThemeMode.system}) =>
    ScreenUtilPlusInit(
      designSize: const Size(390, 844),
      builder: (context, _) => MaterialApp(
        theme: AppTheme.light,
        darkTheme: AppTheme.dark,
        themeMode: mode,
        home: child,
      ),
    );

class _Content extends StatelessWidget {
  const _Content();

  @override
  Widget build(BuildContext context) => AppScaffold(
    body: Text('Heading', style: AppTypography.of(context).title.display),
  );
}
