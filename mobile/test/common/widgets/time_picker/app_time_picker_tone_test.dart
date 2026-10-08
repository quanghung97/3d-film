import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/common/widgets/keys/app_time_picker_key.dart';
import 'package:lifelight/common/widgets/time_picker/app_time_picker.dart';
import 'package:lifelight/common/widgets/time_picker/app_time_picker_tone.dart';
import 'package:lifelight/core/theme/app_colors.dart';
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

  testWidgets('the dark tone renders the centered value in tx-base-white', (
    tester,
  ) async {
    await tester.pumpWidget(_harness(AppTimePickerTone.dark));
    await tester.pumpAndSettle();

    final hour = find.byKey(AppTimePickerKey.selectedHour);
    final context = tester.element(hour);
    expect(
      tester.widget<Text>(hour).style!.color,
      context.appColors.text.base.white,
    );
    expect(tester.widget<Text>(hour).data, '14');
    expect(find.byKey(AppTimePickerKey.amOption), findsNothing);
    expect(find.byKey(AppTimePickerKey.pmOption), findsNothing);
  });

  testWidgets('the light tone keeps the dark-blue centered value', (
    tester,
  ) async {
    await tester.pumpWidget(_harness(AppTimePickerTone.light));
    await tester.pumpAndSettle();

    final hour = find.byKey(AppTimePickerKey.selectedHour);
    final context = tester.element(hour);
    expect(
      tester.widget<Text>(hour).style!.color,
      context.appColors.text.onPrimary,
    );
    expect(tester.widget<Text>(hour).data, '14');
    expect(find.byKey(AppTimePickerKey.amOption), findsNothing);
    expect(find.byKey(AppTimePickerKey.pmOption), findsNothing);
  });
}

Widget _harness(AppTimePickerTone tone) => ScreenUtilPlusInit(
  designSize: const Size(390, 844),
  builder: (context, _) => MaterialApp(
    theme: AppTheme.western,
    locale: const Locale('en'),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: Scaffold(
      body: Center(
        child: AppTimePicker(
          tone: tone,
          initialTime: const TimeOfDay(hour: 14, minute: 30),
        ),
      ),
    ),
  ),
);
