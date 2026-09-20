import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/common/widgets/keys/app_time_picker_key.dart';
import 'package:lifelight/common/widgets/time_picker/app_time_picker.dart';
import 'package:lifelight/common/widgets/time_picker/app_time_picker_period.dart';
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

  testWidgets('renders smooth finite hour and minute wheels', (tester) async {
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
      12,
    );
    expect(
      (minutePicker.childDelegate as ListWheelChildBuilderDelegate).childCount,
      60,
    );
    expect(
      tester.widget<Text>(find.byKey(AppTimePickerKey.selectedHour)).data,
      '04',
    );
    expect(
      tester.widget<Text>(find.byKey(AppTimePickerKey.selectedMinute)).data,
      '00',
    );
    expect(
      tester.widget<InkWell>(find.byKey(AppTimePickerKey.pmOption)).onTap,
      isNotNull,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('emits exact time and period when the user changes them', (
    tester,
  ) async {
    TimeOfDay? changedTime;
    AppTimePickerPeriod? changedPeriod;
    await tester.pumpWidget(
      _harness(
        AppTimePicker(
          onChanged: (value) => changedTime = value,
          onPeriodChanged: (value) => changedPeriod = value,
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.drag(
      find.byKey(AppTimePickerKey.hourWheel),
      const Offset(0, -36),
    );
    await tester.pumpAndSettle();
    expect(changedTime?.hour, 17);

    await tester.tap(find.byKey(AppTimePickerKey.amOption));
    await tester.pump();
    expect(changedTime, const TimeOfDay(hour: 5, minute: 0));
    expect(changedPeriod, AppTimePickerPeriod.am);

    expect(tester.takeException(), isNull);
  });
}

Widget _harness(Widget child) => ScreenUtilPlusInit(
  designSize: const Size(390, 844),
  builder: (context, _) => MaterialApp(
    theme: AppTheme.western,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: Scaffold(body: Center(child: child)),
  ),
);
