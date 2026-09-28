import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/common/widgets/dialog_bottom_sheet/app_bottom_sheet.dart';
import 'package:lifelight/core/theme/app_theme.dart';
import 'package:lifelight/domain/astrology/entities/partner_chart_result.dart';
import 'package:lifelight/domain/astrology/i_life_map_chart_repository.dart';
import 'package:lifelight/domain/astrology/entities/zodiac_sign.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/nav_home/bloc/lifemap_chart_bloc/lifemap_chart_bloc.dart';
import 'package:lifelight/presentation/nav_home/keys/home_key.dart';
import 'package:lifelight/presentation/nav_home/widgets/lifemap_table_sheet/lifemap_table_sheet.dart';

import '../../support/fake_lifemap_chart_repository.dart';

void main() {
  testWidgets('barrier dismissal returns to the screen below the sheet', (
    tester,
  ) async {
    _viewport(tester);
    await tester.pumpWidget(
      ScreenUtilPlusInit(
        designSize: const Size(390, 844),
        builder: (context, _) => MaterialApp(
          theme: AppTheme.western,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Builder(
            builder: (context) => Scaffold(
              body: Center(
                child: ElevatedButton(
                  key: HomeKey.lifeMapCta,
                  onPressed: () => AppBottomSheet.show<void>(
                    context: context,
                    builder: (sheetContext) => LifemapTableSheet(
                      onClose: () => Navigator.of(sheetContext).pop(),
                      createChartBloc: _createChartBloc,
                    ),
                  ),
                  child: const Text('Open chart'),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.byKey(HomeKey.lifeMapCta));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byKey(HomeKey.lifeMapTableSheet), findsOneWidget);
    await tester.tapAt(const Offset(10, 10));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byKey(HomeKey.lifeMapTableSheet), findsNothing);
    expect(find.byKey(HomeKey.lifeMapCta), findsOneWidget);
  });

  testWidgets('shows the twelve chart houses and scrolls to the last', (
    tester,
  ) async {
    _viewport(tester);
    await tester.pumpWidget(_harness());
    await tester.pump();

    expect(find.byKey(HomeKey.lifeMapTableBanner), findsOneWidget);
    expect(find.byKey(HomeKey.lifeMapTable), findsOneWidget);
    expect(find.byKey(HomeKey.lifeMapHouse(1)), findsOneWidget);
    final scrollable = find.byKey(HomeKey.lifeMapTableScrollable);
    await tester.drag(scrollable, const Offset(0, -440));
    await tester.pump();
    expect(find.byKey(HomeKey.lifeMapHouse(12)), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('loads the backend chart when the sheet opens', (tester) async {
    final repository = FakeLifeMapChartRepository();
    _viewport(tester);
    await tester.pumpWidget(_harness(chartRepository: repository));
    await tester.pump();

    expect(repository.loadCallCount, 1);
    expect(
      tester.widget<Text>(find.byKey(HomeKey.lifeMapHouseThemes(1))).data,
      'Meaning 1',
    );
  });

  testWidgets('localizes a Western chart sign instead of using enum names', (
    tester,
  ) async {
    final repository = FakeLifeMapChartRepository(
      chart: const WesternPartnerChartResult(
        houses: [
          WesternPartnerChartHouse(
            house: 1,
            sign: ZodiacSign.leo,
            meaning: 'Self',
          ),
        ],
      ),
    );
    _viewport(tester);
    await tester.pumpWidget(_harness(chartRepository: repository));
    await tester.pump();

    final name = find.byKey(HomeKey.lifeMapHouseName(1));
    expect(tester.widget<Text>(name).data, 'Leo');
  });

  testWidgets('localizes the banner and close semantics in Vietnamese', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    _viewport(tester);
    await tester.pumpWidget(_harness(locale: const Locale('vi')));
    await tester.pump();
    final banner = find.byKey(HomeKey.lifeMapTableBanner);
    expect(tester.getSemantics(banner).label, 'Chi tiết lá số');
    expect(
      tester.getSemantics(find.byKey(HomeKey.lifeMapTableClose)).label,
      'Đóng',
    );
    handle.dispose();
  });

  testWidgets('large text keeps every house readable by scrolling', (
    tester,
  ) async {
    _viewport(tester, size: const Size(320, 600));
    await tester.pumpWidget(_harness(textScaler: const TextScaler.linear(1.5)));
    await tester.pump();

    final scrollable = find.byKey(HomeKey.lifeMapTableScrollable);
    expect(scrollable, findsOneWidget);
    expect(find.byKey(HomeKey.lifeMapHouseName(1)), findsOneWidget);
    await tester.drag(scrollable, const Offset(0, -900));
    await tester.pump();
    expect(find.byKey(HomeKey.lifeMapHouseThemes(12)), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'close requests dismissal and short/narrow layouts do not overflow',
    (tester) async {
      _viewport(tester, size: const Size(320, 600));
      var closes = 0;
      await tester.pumpWidget(_harness(onClose: () => closes++));
      await tester.pump();
      await tester.tap(find.byKey(HomeKey.lifeMapTableClose));
      await tester.pump();
      expect(closes, 1);
      expect(tester.takeException(), isNull);
    },
  );
}

Widget _harness({
  Locale locale = const Locale('en'),
  VoidCallback? onClose,
  TextScaler textScaler = TextScaler.noScaling,
  ILifeMapChartRepository? chartRepository,
}) => ScreenUtilPlusInit(
  designSize: const Size(390, 844),
  builder: (context, _) => MaterialApp(
    theme: AppTheme.western,
    locale: locale,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: MediaQuery(
      data: MediaQuery.of(context).copyWith(textScaler: textScaler),
      child: Scaffold(
        body: LifemapTableSheet(
          onClose: onClose ?? () {},
          createChartBloc: () =>
              LifeMapChartBloc(chartRepository ?? FakeLifeMapChartRepository()),
        ),
      ),
    ),
  ),
);

void _viewport(WidgetTester tester, {Size size = const Size(390, 844)}) {
  tester.view
    ..physicalSize = size
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

LifeMapChartBloc _createChartBloc() =>
    LifeMapChartBloc(FakeLifeMapChartRepository());
