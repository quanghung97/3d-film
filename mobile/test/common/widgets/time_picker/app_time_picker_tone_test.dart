import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/common/widgets/keys/app_time_picker_key.dart';
import 'package:lifelight/common/widgets/time_picker/app_time_picker.dart';
import 'package:lifelight/common/widgets/time_picker/app_time_picker_tone.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_theme.dart';
import 'package:lifelight/l10n/app_localizations.dart';

/// Guards the Figma `2174:24970` restyle: the rectification screening screen
/// draws this picker on the dark app background, where the light tone's
/// dark-blue values and tinted meridiem plate wash out to near-invisible.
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
  });

  testWidgets('the dark tone fills the selected meridiem with the cream '
      'gradient and inks its label dark', (tester) async {
    await tester.pumpWidget(_harness(AppTimePickerTone.dark));
    await tester.pumpAndSettle();

    // The 14:30 fixture is PM, so PM is the selected plate.
    final decoration =
        tester.widget<Ink>(_inkOf(tester, AppTimePickerKey.pmOption)).decoration
            as BoxDecoration;
    expect(decoration.gradient, isNotNull);
    expect((decoration.gradient! as LinearGradient).colors, const [
      Color(0xFFEFE1BB),
      Color(0xFFEDD4AE),
    ]);

    final label = find.descendant(
      of: find.byKey(AppTimePickerKey.pmOption),
      matching: find.byType(Text),
    );
    expect(tester.widget<Text>(label).style!.color, const Color(0xFF1C1A14));
  });

  testWidgets('the dark tone actually paints the selected meridiem plate', (
    tester,
  ) async {
    await tester.pumpWidget(_harness(AppTimePickerTone.dark));
    await tester.pumpAndSettle();

    // A `BoxDecoration` carrying both a gradient and a transparent `color`
    // paints nothing, because the paint's alpha modulates its shader. Every
    // colour assertion above can still pass while the plate is invisible, so
    // this one reads the rendered pixels instead.
    final plate = tester.getRect(find.byKey(AppTimePickerKey.pmOption));
    final pixel = await _pixelAt(tester, plate.centerLeft + const Offset(4, 0));

    expect(pixel.a, 1.0, reason: 'the cream plate is unpainted');
    expect(pixel.r, greaterThan(0.8));
    expect(pixel.g, greaterThan(0.75));
    expect(pixel.b, greaterThan(0.55));
  });

  testWidgets('the dark tone labels the unselected meridiem in white', (
    tester,
  ) async {
    await tester.pumpWidget(_harness(AppTimePickerTone.dark));
    await tester.pumpAndSettle();

    final label = find.descendant(
      of: find.byKey(AppTimePickerKey.amOption),
      matching: find.byType(Text),
    );
    final context = tester.element(label);
    expect(
      tester.widget<Text>(label).style!.color,
      context.appColors.text.base.white,
    );
  });
}

/// The `Ink` inside one meridiem option, which carries its decoration.
Finder _inkOf(WidgetTester tester, Key optionKey) =>
    find.descendant(of: find.byKey(optionKey), matching: find.byType(Ink));

/// One rendered pixel of the mounted tree at a logical [offset].
///
/// The harness pins the device pixel ratio to 1, so logical offsets index the
/// raster directly.
Future<Color> _pixelAt(WidgetTester tester, Offset offset) async {
  final boundary = tester.renderObject<RenderRepaintBoundary>(
    find.byKey(_boundary),
  );
  final origin = tester.getTopLeft(find.byKey(_boundary));
  late ByteData data;
  await tester.runAsync(() async {
    final image = await boundary.toImage();
    data = (await image.toByteData())!;
    image.dispose();
  });
  final local = offset - origin;
  final bytes = data.buffer.asUint8List();
  final index =
      (local.dy.round() * boundary.size.width.round() + local.dx.round()) * 4;
  return Color.fromARGB(
    bytes[index + 3],
    bytes[index],
    bytes[index + 1],
    bytes[index + 2],
  );
}

const _boundary = ValueKey<String>('toneTest.boundary');

Widget _harness(AppTimePickerTone tone) => ScreenUtilPlusInit(
  designSize: const Size(390, 844),
  builder: (context, _) => MaterialApp(
    theme: AppTheme.western,
    locale: const Locale('en'),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: Scaffold(
      body: Center(
        child: RepaintBoundary(
          key: _boundary,
          child: AppTimePicker(
            tone: tone,
            // An afternoon fixture, so PM is the selected plate and AM the
            // outlined one. Stated here rather than left to the default.
            initialTime: const TimeOfDay(hour: 14, minute: 30),
          ),
        ),
      ),
    ),
  ),
);
