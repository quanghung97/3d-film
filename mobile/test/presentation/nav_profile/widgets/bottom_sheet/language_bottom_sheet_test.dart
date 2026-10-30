import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:astara/common/widgets/app_dialog_bg.dart';
import 'package:astara/common/widgets/dialog_bottom_sheet/app_bottom_sheet.dart';
import 'package:astara/common/widgets/keys/app_dialog_bg_key.dart';
import 'package:astara/core/bloc/app_language/app_language_bloc.dart';
import 'package:astara/core/i18n/app_language_manager.dart';
import 'package:astara/core/theme/app_colors.dart';
import 'package:astara/core/theme/app_theme.dart';
import 'package:astara/l10n/app_localizations.dart';
import 'package:astara/presentation/nav_profile/keys/nav_profile_key.dart';
import 'package:astara/presentation/nav_profile/widgets/bottom_sheet/language_bottom_sheet.dart';

import '../../../../support/test_auth_bloc.dart';

void main() {
  setUp(() {
    TestWidgetsFlutterBinding.instance.platformDispatcher.localesTestValue =
        const [Locale('vi', 'VN')];
    addTearDown(
      TestWidgetsFlutterBinding
          .instance
          .platformDispatcher
          .clearLocalesTestValue,
    );
    final view =
        TestWidgetsFlutterBinding.instance.platformDispatcher.views.first;
    view.devicePixelRatio = 1;
    view.physicalSize = const Size(390, 844);
    addTearDown(() {
      view.resetPhysicalSize();
      view.resetDevicePixelRatio();
    });
  });

  testWidgets(
    'uses the design-system sheet frame and selected option treatment',
    (tester) async {
      final languageBloc = testAppLanguageBloc()
        ..add(const AppLanguageEvent.initialRequested());
      addTearDown(languageBloc.close);

      await tester.pumpWidget(_harness(languageBloc: languageBloc));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(NavProfileKey.languagePreferenceTile));
      await tester.pumpAndSettle();

      final sheet = find.byKey(NavProfileKey.languageSheet);
      final selectedSurface = find.byKey(
        NavProfileKey.languageSurface(AppLanguageManager.defaultLanguageCode),
      );
      final unselectedSurface = find.byKey(NavProfileKey.languageSurface('en'));

      expect(sheet, findsOneWidget);
      expect(find.byKey(AppDialogBgKey.surface), findsOneWidget);
      expect(
        find.descendant(of: sheet, matching: find.byType(AppDialogBg)),
        findsOneWidget,
      );
      expect(
        _surfaceColor(tester, selectedSurface),
        tester.element(selectedSurface).appColors.bg.unactive,
      );
      expect(_surfaceColor(tester, unselectedSurface), Colors.transparent);
      expect(
        find.byKey(
          NavProfileKey.languageSelectionIndicator(
            AppLanguageManager.defaultLanguageCode,
          ),
        ),
        findsOneWidget,
      );
      expect(
        find.byKey(NavProfileKey.languageSelectionIndicator('en')),
        findsNothing,
      );
      expect(tester.getSize(sheet).width, 390);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('offers every supported language without overflowing', (
    tester,
  ) async {
    final languageBloc = testAppLanguageBloc()
      ..add(const AppLanguageEvent.initialRequested());
    addTearDown(languageBloc.close);
    await tester.pumpWidget(_harness(languageBloc: languageBloc));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(NavProfileKey.languagePreferenceTile));
    await tester.pumpAndSettle();
    expect(AppLanguageManager.supportedLanguages, [
      'en',
      'es',
      'fr',
      'zh',
      'ja',
      'ko',
      'vi',
    ]);
    expect(find.byKey(NavProfileKey.languageOption('de')), findsNothing);
    for (final code in AppLanguageManager.supportedLanguages) {
      final option = find.byKey(NavProfileKey.languageOption(code));
      expect(option, findsOneWidget);
      await tester.ensureVisible(option);
      await tester.pump();
      expect(tester.takeException(), isNull);
    }
    tester.view.physicalSize = const Size(844, 390);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('selecting a language reports it and closes the sheet', (
    tester,
  ) async {
    final languageBloc = testAppLanguageBloc()
      ..add(const AppLanguageEvent.initialRequested());
    addTearDown(languageBloc.close);
    String? selectedLanguage;

    await tester.pumpWidget(
      _harness(
        languageBloc: languageBloc,
        onChanged: (code) => selectedLanguage = code,
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(NavProfileKey.languagePreferenceTile));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(NavProfileKey.languageOption('en')));
    await tester.pumpAndSettle();

    expect(selectedLanguage, 'en');
    expect(find.byKey(NavProfileKey.languageSheet), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'centers fixed square flags beside labels across viewport changes',
    (tester) async {
      final languageBloc = testAppLanguageBloc()
        ..add(const AppLanguageEvent.initialRequested());
      addTearDown(languageBloc.close);
      final textScale = ValueNotifier<double>(1);
      addTearDown(textScale.dispose);
      await tester.pumpWidget(
        _harness(languageBloc: languageBloc, textScale: textScale),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(NavProfileKey.languagePreferenceTile));
      await tester.pumpAndSettle();

      for (final scenario in const [
        (size: Size(390, 844), textScale: 1.0),
        (size: Size(320, 640), textScale: 2.0),
        (size: Size(844, 390), textScale: 1.0),
      ]) {
        tester.view.physicalSize = scenario.size;
        textScale.value = scenario.textScale;
        await tester.pumpAndSettle();
        for (final code in AppLanguageManager.supportedLanguages) {
          await tester.ensureVisible(
            find.byKey(NavProfileKey.languageOption(code)),
          );
          await tester.pumpAndSettle();
          final flag = find.byKey(NavProfileKey.languageFlag(code));
          final label = find.byKey(NavProfileKey.languageLabel(code));
          expect(
            tester.getSize(flag),
            Size.square(24.r),
            reason: '$code ${scenario.size}',
          );
          expect(
            tester.getCenter(flag).dy,
            closeTo(tester.getCenter(label).dy, 0.5),
          );
          expect(tester.takeException(), isNull);
        }
      }
    },
  );

  testWidgets(
    'caps height at 80 percent and shrink wraps after mounted resize',
    (tester) async {
      final languageBloc = testAppLanguageBloc()
        ..add(const AppLanguageEvent.initialRequested());
      addTearDown(languageBloc.close);
      final textScale = ValueNotifier<double>(1);
      addTearDown(textScale.dispose);
      await tester.pumpWidget(
        _harness(languageBloc: languageBloc, textScale: textScale),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(NavProfileKey.languagePreferenceTile));
      await tester.pumpAndSettle();
      final sheet = find.byKey(NavProfileKey.languageSheet);
      expect(tester.getSize(sheet).height, greaterThan(844 * 9 / 16));
      expect(tester.getSize(sheet).height, lessThan(844 * 0.8));

      tester.view.physicalSize = const Size(320, 640);
      textScale.value = 2;
      await tester.pumpAndSettle();
      expect(tester.getSize(sheet).height, lessThanOrEqualTo(640 * 0.8));
      final narrowHeight = tester.getSize(sheet).height;

      tester.view.physicalSize = const Size(844, 390);
      textScale.value = 1;
      await tester.pumpAndSettle();
      final landscapeHeight = tester.getSize(sheet).height;
      expect(landscapeHeight, lessThanOrEqualTo(390 * 0.8));
      expect(landscapeHeight, lessThan(narrowHeight));

      tester.view.physicalSize = const Size(390, 844);
      await tester.pumpAndSettle();
      expect(tester.getSize(sheet).height, greaterThan(landscapeHeight));
      expect(tester.getSize(sheet).height, lessThan(844 * 0.8));
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'pins the title and clips scrolling below the decorative border',
    (tester) async {
      tester.view.physicalSize = const Size(320, 640);
      final languageBloc = testAppLanguageBloc()
        ..add(const AppLanguageEvent.initialRequested());
      addTearDown(languageBloc.close);
      final textScale = ValueNotifier<double>(4);
      addTearDown(textScale.dispose);
      await tester.pumpWidget(
        _harness(languageBloc: languageBloc, textScale: textScale),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(NavProfileKey.languagePreferenceTile));
      await tester.pumpAndSettle();
      final title = find.byKey(NavProfileKey.languageSheetTitle);
      final border = find.byKey(AppDialogBgKey.topSlice);
      final scroll = find.byKey(NavProfileKey.languageScrollView);
      final titleBefore = tester.getRect(title);
      final borderBefore = tester.getRect(border);
      await tester.drag(scroll, const Offset(0, -300));
      await tester.pumpAndSettle();
      expect(tester.getRect(title), titleBefore);
      expect(tester.getRect(border), borderBefore);
      expect(
        tester.getRect(scroll).top,
        greaterThanOrEqualTo(borderBefore.bottom),
      );
      expect(
        tester.getRect(scroll).top,
        greaterThanOrEqualTo(titleBefore.bottom),
      );
      expect(
        tester.getSize(find.byKey(NavProfileKey.languageSheet)).height,
        lessThanOrEqualTo(640 * 0.8),
      );
      expect(tester.takeException(), isNull);
    },
  );
}

Widget _harness({
  required AppLanguageBloc languageBloc,
  ValueChanged<String>? onChanged,
  ValueNotifier<double>? textScale,
}) => ScreenUtilPlusInit(
  designSize: const Size(390, 844),
  minTextAdapt: true,
  autoRebuild: false,
  builder: (context, _) => BlocProvider<AppLanguageBloc>.value(
    value: languageBloc,
    child: MaterialApp(
      theme: AppTheme.western,
      locale: const Locale('en'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(
        body: Builder(
          builder: (context) => Center(
            child: FilledButton(
              key: NavProfileKey.languagePreferenceTile,
              onPressed: () => AppBottomSheet.show<void>(
                context: context,
                builder: (_) => BlocProvider<AppLanguageBloc>.value(
                  value: languageBloc,
                  child: LanguageBottomSheet(onChanged: onChanged ?? (_) {}),
                ),
              ),
              child: const Text('Open'),
            ),
          ),
        ),
      ),
      builder: (context, child) => ValueListenableBuilder<double>(
        valueListenable: textScale ?? const AlwaysStoppedAnimation<double>(1),
        builder: (context, scale, _) => MediaQuery(
          data: MediaQuery.of(
            context,
          ).copyWith(textScaler: TextScaler.linear(scale)),
          child: child!,
        ),
      ),
    ),
  ),
);

Color? _surfaceColor(WidgetTester tester, Finder finder) {
  final surface = tester.widget<Container>(finder);
  return (surface.decoration! as BoxDecoration).color;
}
