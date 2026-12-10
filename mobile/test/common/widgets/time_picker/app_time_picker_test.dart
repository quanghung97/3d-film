import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:astara/common/widgets/keys/app_time_picker_key.dart';
import 'package:astara/common/widgets/time_picker/app_time_picker.dart';
import 'package:astara/core/theme/app_theme.dart';
import 'package:astara/l10n/app_localizations.dart';

void main() {
  testWidgets('optional period controls preserve a canonical 24-hour value', (
    tester,
  ) async {
    TimeOfDay? selected;
    await tester.pumpWidget(
      _harness(
        AppTimePicker(
          initialTime: const TimeOfDay(hour: 0, minute: 7),
          showPeriod: true,
          onChanged: (time) => selected = time,
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(
      tester.widget<Text>(find.byKey(AppTimePickerKey.selectedHour)).data,
      '12',
    );
    await tester.tap(find.byKey(AppTimePickerKey.pmOption));
    await tester.pumpAndSettle();
    expect(selected, const TimeOfDay(hour: 12, minute: 7));
    await tester.tap(find.byKey(AppTimePickerKey.amOption));
    await tester.pumpAndSettle();
    expect(selected, const TimeOfDay(hour: 0, minute: 7));
  });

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

  testWidgets('renders finite 24-hour and minute wheels without AM/PM', (
    tester,
  ) async {
    await tester.pumpWidget(_harness(const AppTimePicker()));
    await tester.pumpAndSettle();

    final hourPicker = tester.widget<CupertinoPicker>(
      find.byKey(AppTimePickerKey.hourWheel),
    );
    final minutePicker = tester.widget<CupertinoPicker>(
      find.byKey(AppTimePickerKey.minuteWheel),
    );

    expect(hourPicker.useMagnifier, isTrue);
    expect(hourPicker.magnification, greaterThan(1));
    expect(hourPicker.selectionOverlay, isNull);
    expect(
      (hourPicker.childDelegate as ListWheelChildBuilderDelegate).childCount,
      24,
    );
    expect(
      (minutePicker.childDelegate as ListWheelChildBuilderDelegate).childCount,
      60,
    );
    expect(
      tester.widget<Text>(find.byKey(AppTimePickerKey.selectedHour)).data,
      '16',
    );
    expect(
      tester.widget<Text>(find.byKey(AppTimePickerKey.selectedMinute)).data,
      '00',
    );
    expect(find.byKey(AppTimePickerKey.amOption), findsNothing);
    expect(find.byKey(AppTimePickerKey.pmOption), findsNothing);
    expect(tester.takeException(), isNull);
  });

  for (final time in const [
    TimeOfDay(hour: 0, minute: 0),
    TimeOfDay(hour: 12, minute: 0),
    TimeOfDay(hour: 13, minute: 5),
    TimeOfDay(hour: 23, minute: 59),
  ]) {
    testWidgets('renders canonical wheel values for $time', (tester) async {
      await tester.pumpWidget(_harness(AppTimePicker(initialTime: time)));
      await tester.pumpAndSettle();

      expect(
        tester.widget<Text>(find.byKey(AppTimePickerKey.selectedHour)).data,
        time.hour.toString().padLeft(2, '0'),
      );
      expect(
        tester.widget<Text>(find.byKey(AppTimePickerKey.selectedMinute)).data,
        time.minute.toString().padLeft(2, '0'),
      );
      final wheel = tester.widget<CupertinoPicker>(
        find.byKey(AppTimePickerKey.hourWheel),
      );
      expect(wheel.scrollController!.selectedItem, time.hour);
    });
  }

  testWidgets('scrolling across noon emits canonical hours without a toggle', (
    tester,
  ) async {
    TimeOfDay? changedTime;
    await tester.pumpWidget(
      _harness(
        AppTimePicker(
          initialTime: const TimeOfDay(hour: 11, minute: 5),
          onChanged: (value) => changedTime = value,
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.drag(
      find.byKey(AppTimePickerKey.hourWheel),
      const Offset(0, -36),
    );
    await tester.pumpAndSettle();
    expect(changedTime, const TimeOfDay(hour: 12, minute: 5));
    await tester.drag(
      find.byKey(AppTimePickerKey.hourWheel),
      const Offset(0, -36),
    );
    await tester.pumpAndSettle();
    expect(changedTime, const TimeOfDay(hour: 13, minute: 5));
    expect(tester.takeException(), isNull);
  });

  for (final size in const [Size(320, 568), Size(844, 390), Size(1024, 768)]) {
    testWidgets('24-hour picker fits $size with Vietnamese and large text', (
      tester,
    ) async {
      tester.view.physicalSize = size;
      await tester.pumpWidget(
        _harness(
          const AppTimePicker(initialTime: TimeOfDay(hour: 23, minute: 59)),
          locale: const Locale('vi'),
          textScale: 2,
        ),
      );
      await tester.pumpAndSettle();
      expect(
        tester.widget<Text>(find.byKey(AppTimePickerKey.selectedHour)).data,
        '23',
      );
      expect(find.byKey(AppTimePickerKey.amOption), findsNothing);
      expect(find.byKey(AppTimePickerKey.pmOption), findsNothing);
      expect(tester.takeException(), isNull);
    });
  }
}

Widget _harness(
  Widget child, {
  Locale locale = const Locale('en'),
  double textScale = 1,
}) => ScreenUtilPlusInit(
  designSize: const Size(390, 844),
  builder: (context, _) => MaterialApp(
    theme: AppTheme.western,
    locale: locale,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: MediaQuery(
      data: MediaQuery.of(
        context,
      ).copyWith(textScaler: TextScaler.linear(textScale)),
      child: Scaffold(body: Center(child: child)),
    ),
  ),
);
