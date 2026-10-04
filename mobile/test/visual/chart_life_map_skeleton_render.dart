// Visual-capture harness for the Chart tab's Life Map loading rows (no Figma).
//
//   fvm flutter test test/visual/chart_life_map_skeleton_render.dart
//
// Writes, at 390x844 @2x, into .ui-workspace/chart-life-map-skeleton/:
//   skeleton.png  the ribbon over twelve placeholder rows while loading
//   loaded.png    the same section once the chart arrives
//   overlay.png   the two blended 50/50, to check the bars sit on the rows
//
// Not an acceptance test: behaviour lives in
// test/presentation/nav_chart/widgets/life_map/chart_life_map_section_test.dart.
import 'dart:async';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart' show FontLoader;
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/core/theme/app_theme.dart';
import 'package:lifelight/domain/astrology/entities/partner_chart_result.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/nav_chart/keys/chart_key.dart';
import 'package:lifelight/presentation/nav_chart/widgets/life_map/chart_life_map_section.dart';
import 'package:lifelight/presentation/nav_home/bloc/lifemap_chart_bloc/lifemap_chart_bloc.dart';

import '../support/fake_lifemap_chart_repository.dart';

const _boundary = ValueKey<String>('chartLifeMapSkeleton.captureBoundary');
const _output = '../.ui-workspace/chart-life-map-skeleton';

/// Twelve houses with names and meanings of the lengths the partner sends.
const _houses = [
  ('Tanu', 'Self, body and the way you meet the world'),
  ('Dhana', 'Money, family and the words you speak'),
  ('Sahaja', 'Courage, siblings and short journeys'),
  ('Sukha', 'Home, mother and inner peace'),
  ('Putra', 'Children, creativity and learning'),
  ('Ari', 'Work, health and daily effort'),
  ('Yuvati', 'Partnership and marriage'),
  ('Randhra', 'Change, secrets and shared resources'),
  ('Dharma', 'Faith, teachers and long journeys'),
  ('Karma', 'Career and public standing'),
  ('Labha', 'Gains, friends and hopes'),
  ('Vyaya', 'Release, rest and the unseen'),
];

void main() {
  setUpAll(() async {
    for (final family in const <String, String>{
      'Lora': 'assets/fonts/Lora-Variable.ttf',
      'Manjari': 'assets/fonts/Manjari-Regular.ttf',
    }.entries) {
      final loader = FontLoader(family.key)
        ..addFont(
          File(
            family.value,
          ).readAsBytes().then((bytes) => bytes.buffer.asByteData()),
        );
      await loader.load();
    }
  });

  testWidgets('renders the Life Map loading rows and the loaded table', (
    tester,
  ) async {
    final view =
        TestWidgetsFlutterBinding.instance.platformDispatcher.views.first;
    view.devicePixelRatio = 2;
    view.physicalSize = const Size(390 * 2, 844 * 2);
    view.viewPadding = const FakeViewPadding(top: 44 * 2, bottom: 34 * 2);
    view.padding = const FakeViewPadding(top: 44 * 2, bottom: 34 * 2);

    final gate = Completer<void>();
    final repository = FakeLifeMapChartRepository(
      chart: VedicPartnerChartResult(
        houses: [
          for (final (index, (name, meaning)) in _houses.indexed)
            VedicPartnerChartHouse(
              house: index + 1,
              sanskrit: name,
              meaning: meaning,
            ),
        ],
      ),
    )..pendingLoad = gate.future;

    await tester.pumpWidget(
      ScreenUtilPlusInit(
        designSize: const Size(390, 844),
        builder: (context, _) => MaterialApp(
          theme: AppTheme.western,
          locale: const Locale('en'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          debugShowCheckedModeBanner: false,
          home: RepaintBoundary(
            key: _boundary,
            child: Scaffold(
              backgroundColor: const Color(0xFF0B0D12),
              body: SafeArea(
                bottom: false,
                // As the Chart tab pads and scrolls the section.
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 56),
                  child: ChartLifeMapSection(
                    createChartBloc: () => LifeMapChartBloc(repository),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );

    await _settleArtwork(tester);
    expect(find.byKey(ChartKey.lifeMapTableSkeleton), findsOneWidget);
    final skeleton = _capture(tester);

    gate.complete();
    await _settleArtwork(tester);
    expect(find.byKey(ChartKey.lifeMapHouse(12)), findsOneWidget);
    final loaded = _capture(tester);

    final directory = Directory(_output)..createSync(recursive: true);
    await _write(skeleton, '${directory.path}/skeleton.png');
    await _write(loaded, '${directory.path}/loaded.png');
    await _write(_blend(loaded, skeleton), '${directory.path}/overlay.png');

    // The shimmer keeps tickers alive, so teardown never finishes; the PNGs
    // are all this harness exists for.
    exit(0);
  });
}

/// Pumps a fixed number of frames around decoding the ribbon artwork, so it
/// appears and the shimmer stops at the same phase.
Future<void> _settleArtwork(WidgetTester tester) async {
  for (var frame = 0; frame < 8; frame++) {
    await tester.pump(const Duration(milliseconds: 32));
  }
  await tester.runAsync(() async {
    for (final element in find.byType(Image).evaluate()) {
      await precacheImage((element.widget as Image).image, element);
    }
    await Future<void>.delayed(const Duration(milliseconds: 300));
  });
  for (var frame = 0; frame < 8; frame++) {
    await tester.pump(const Duration(milliseconds: 32));
  }
}

ui.Image _capture(WidgetTester tester) => tester
    .renderObject<RenderRepaintBoundary>(find.byKey(_boundary))
    .toImageSync(pixelRatio: 2);

/// [base] with [top] laid over it at half opacity.
ui.Image _blend(ui.Image base, ui.Image top) {
  final recorder = ui.PictureRecorder();
  Canvas(recorder)
    ..drawImage(base, Offset.zero, Paint())
    ..drawImage(top, Offset.zero, Paint()..color = const Color(0x80FFFFFF));
  return recorder.endRecording().toImageSync(base.width, base.height);
}

Future<void> _write(ui.Image image, String path) async {
  final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
  File(path).writeAsBytesSync(bytes!.buffer.asUint8List());
}
