import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:astara/common/widgets/app_dialog_bg.dart';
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
      await tester.tap(
        find.byKey(const ValueKey<String>('test.openLanguageSheet')),
      );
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
    await tester.tap(
      find.byKey(const ValueKey<String>('test.openLanguageSheet')),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(NavProfileKey.languageOption('en')));
    await tester.pumpAndSettle();

    expect(selectedLanguage, 'en');
    expect(find.byKey(NavProfileKey.languageSheet), findsNothing);
    expect(tester.takeException(), isNull);
  });
}

Widget _harness({
  required AppLanguageBloc languageBloc,
  ValueChanged<String>? onChanged,
}) => ScreenUtilPlusInit(
  designSize: const Size(390, 844),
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
              key: const ValueKey<String>('test.openLanguageSheet'),
              onPressed: () => showModalBottomSheet<void>(
                context: context,
                backgroundColor: Colors.transparent,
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
      builder: (context, child) => child!,
    ),
  ),
);

Color? _surfaceColor(WidgetTester tester, Finder finder) {
  final surface = tester.widget<Container>(finder);
  return (surface.decoration! as BoxDecoration).color;
}
