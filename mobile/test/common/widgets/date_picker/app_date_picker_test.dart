import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/common/widgets/date_picker/app_date_picker.dart';
import 'package:lifelight/common/widgets/date_picker/widgets/app_date_picker_wheel.dart';
import 'package:lifelight/common/widgets/keys/app_date_picker_key.dart';
import 'package:lifelight/core/theme/app_theme.dart';
import 'package:lifelight/l10n/app_localizations.dart';

void main() {
  setUp(() {
    final view =
        TestWidgetsFlutterBinding.instance.platformDispatcher.views.first;
    view.devicePixelRatio = 1;
    view.physicalSize = const Size(390, 844);
    addTearDown(() {
      view.resetPhysicalSize();
      view.resetDevicePixelRatio();
    });
  });

  testWidgets('renders the Figma date selection with three wheel columns', (
    tester,
  ) async {
    await tester.pumpWidget(_harness(const AppDatePicker()));
    await tester.pumpAndSettle();

    expect(find.byKey(AppDatePickerKey.dayWheel), findsOneWidget);
    expect(find.byKey(AppDatePickerKey.monthWheel), findsOneWidget);
    expect(find.byKey(AppDatePickerKey.yearWheel), findsOneWidget);
    expect(
      tester.widget<Text>(find.byKey(AppDatePickerKey.selectedDay)).data,
      '16',
    );
    expect(
      tester.widget<Text>(find.byKey(AppDatePickerKey.selectedMonth)).data,
      'July',
    );
    expect(
      tester.widget<Text>(find.byKey(AppDatePickerKey.selectedYear)).data,
      '1996',
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('uses a finite iOS-style wheel with inertial selection', (
    tester,
  ) async {
    await tester.pumpWidget(_harness(const AppDatePicker()));

    final picker = tester.widget<CupertinoPicker>(
      find.byKey(AppDatePickerKey.dayWheel),
    );

    expect(picker.useMagnifier, isTrue);
    expect(picker.magnification, greaterThan(1));
    expect(picker.diameterRatio, lessThan(2));
    expect(picker.squeeze, greaterThan(1));
    expect(
      picker.changeReportingBehavior,
      ChangeReportingBehavior.onScrollUpdate,
    );
    expect(picker.selectionOverlay, isNull);
    expect(
      (picker.childDelegate as ListWheelChildBuilderDelegate).childCount,
      31,
    );
  });

  testWidgets('reports centered items while the wheel is moving', (
    tester,
  ) async {
    final controller = FixedExtentScrollController();
    final selectedIndices = <int>[];
    addTearDown(controller.dispose);

    await tester.pumpWidget(
      _harness(
        AppDatePickerWheel(
          controller: controller,
          values: List<int>.generate(10, (index) => index),
          selectedIndex: 0,
          selectedWidth: 43,
          labelBuilder: (value) => value.toString(),
          onSelectedItemChanged: selectedIndices.add,
          wheelKey: AppDatePickerKey.dayWheel,
          selectedValueKey: AppDatePickerKey.selectedDay,
          semanticLabel: 'Day',
        ),
      ),
    );
    await tester.pump();

    await tester.fling(
      find.byKey(AppDatePickerKey.dayWheel),
      const Offset(0, -180),
      1000,
    );
    await tester.pump(const Duration(milliseconds: 100));

    expect(selectedIndices, isNotEmpty);

    await tester.pumpAndSettle();
  });

  testWidgets('emits the changed date when the day wheel moves', (
    tester,
  ) async {
    DateTime? changedDate;
    await tester.pumpWidget(
      _harness(AppDatePicker(onChanged: (date) => changedDate = date)),
    );
    await tester.pumpAndSettle();

    await tester.drag(
      find.byKey(AppDatePickerKey.dayWheel),
      const Offset(0, -30),
    );
    await tester.pumpAndSettle();

    expect(changedDate, DateTime(1996, 7, 17));
    expect(
      tester.widget<Text>(find.byKey(AppDatePickerKey.selectedDay)).data,
      '17',
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('keeps momentum when the day wheel is flung across items', (
    tester,
  ) async {
    DateTime? changedDate;
    await tester.pumpWidget(
      _harness(AppDatePicker(onChanged: (date) => changedDate = date)),
    );
    await tester.pumpAndSettle();

    await tester.fling(
      find.byKey(AppDatePickerKey.dayWheel),
      const Offset(0, -240),
      1000,
    );
    await tester.pumpAndSettle();

    expect(changedDate, isNotNull);
    expect(changedDate!.day, greaterThan(17));
    expect(tester.takeException(), isNull);
  });

  testWidgets('renders month labels from the active locale', (tester) async {
    await tester.pumpWidget(
      _harness(const AppDatePicker(), locale: const Locale('vi')),
    );
    await tester.pumpAndSettle();

    expect(
      tester.widget<Text>(find.byKey(AppDatePickerKey.selectedMonth)).data,
      'Tháng 7',
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('keeps the full selected month label visible', (tester) async {
    await tester.pumpWidget(
      _harness(AppDatePicker(initialDate: DateTime(1996, 9, 16))),
    );
    await tester.pumpAndSettle();

    expect(
      tester.widget<Text>(find.byKey(AppDatePickerKey.selectedMonth)).data,
      'September',
    );
    expect(
      tester.getSize(find.byKey(AppDatePickerKey.selectedMonthContainer)).width,
      greaterThan(60),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('adjusts an invalid day when the month wheel changes', (
    tester,
  ) async {
    DateTime? changedDate;
    await tester.pumpWidget(
      _harness(
        AppDatePicker(
          initialDate: DateTime(2000, 1, 31),
          lastDate: DateTime(2100, 12, 31),
          onChanged: (date) => changedDate = date,
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.fling(
      find.byKey(AppDatePickerKey.monthWheel),
      const Offset(0, -30),
      1000,
    );
    await tester.pumpAndSettle();

    expect(changedDate, DateTime(2000, 2, 29));
    expect(
      tester.widget<Text>(find.byKey(AppDatePickerKey.selectedDay)).data,
      '29',
    );
    expect(
      tester.widget<Text>(find.byKey(AppDatePickerKey.selectedMonth)).data,
      'February',
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('keeps the date picker usable on a narrow viewport', (
    tester,
  ) async {
    final view =
        TestWidgetsFlutterBinding.instance.platformDispatcher.views.first;
    view.physicalSize = const Size(320, 700);

    await tester.pumpWidget(_harness(const AppDatePicker()));
    await tester.pumpAndSettle();

    expect(find.byKey(AppDatePickerKey.dayWheel), findsOneWidget);
    expect(
      tester.getSize(find.byKey(AppDatePickerKey.dayWheel)).height,
      lessThanOrEqualTo(700),
    );
    expect(tester.takeException(), isNull);
  });
}

Widget _harness(Widget child, {Locale locale = const Locale('en')}) =>
    ScreenUtilPlusInit(
      designSize: const Size(390, 844),
      builder: (context, _) => MaterialApp(
        locale: locale,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        theme: AppTheme.western,
        home: Scaffold(body: Center(child: child)),
      ),
    );
