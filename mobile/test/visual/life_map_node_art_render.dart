import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/core/theme/app_theme.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/domain/astrology/entities/astrology_planet.dart';
import 'package:lifelight/domain/astrology/entities/zodiac_sign.dart';
import 'package:lifelight/domain/transit/entities/transit_event.dart';
import 'package:lifelight/presentation/nav_home/keys/home_key.dart';
import 'package:lifelight/presentation/nav_home/widgets/transit_detail/transit_detail_planet.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/nav_chart/keys/chart_key.dart';
import 'package:lifelight/presentation/nav_chart/life_map_planet_detail/widgets/life_map_planet_detail_header.dart';
import 'package:lifelight/presentation/nav_home/widgets/transit_orbit/transit_orbit_planet_art.dart';

void main() {
  testWidgets(
    'render production node artwork on a controlled comparison canvas',
    (tester) async {
      tester.view
        ..devicePixelRatio = 3
        ..physicalSize = const Size(660, 1200);
      addTearDown(tester.view.reset);
      final directory = Directory(
        '../.ui-workspace/life-map-priest-questions/app_screenshots',
      )..createSync(recursive: true);
      final now = DateTime.now().toIso8601String().replaceAll(
        RegExp('[^0-9]'),
        '',
      );
      final timestamp = '${now.substring(0, 8)}-${now.substring(8, 14)}';
      for (final planet in [AstrologyPlanet.rahu, AstrologyPlanet.ketu]) {
        await tester.pumpWidget(
          ScreenUtilPlusInit(
            designSize: const Size(390, 844),
            builder: (_, _) => MaterialApp(
              debugShowCheckedModeBanner: false,
              theme: AppTheme.western,
              locale: const Locale('vi'),
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: Scaffold(
                backgroundColor: Colors.black,
                body: LifeMapPlanetDetailHeader(planet: planet),
              ),
            ),
          ),
        );
        final art = find.byKey(ChartKey.planetDetailArt);
        await tester.runAsync(
          () => precacheImage(
            planet.orbitArt!.image.provider(),
            tester.element(art),
          ),
        );
        await tester.pumpAndSettle();
        final rect = tester.getRect(art);
        expect(rect.size, const Size(200, 200));
        final renderView = tester.binding.renderViews.single;
        final layer = renderView.debugLayer! as OffsetLayer;
        await tester.runAsync(() async {
          final image = await layer.toImage(
            Rect.fromLTRB(
              rect.left * 3,
              rect.top * 3,
              rect.right * 3,
              rect.bottom * 3,
            ),
          );
          final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
          File(
            '${directory.path}/node-art--${planet.name}-controlled--200x200-dpr3--vi--western--$timestamp.png',
          ).writeAsBytesSync(bytes!.buffer.asUint8List());
          image.dispose();
        });
        expect(tester.takeException(), isNull);
      }
      await tester.pumpWidget(const SizedBox.shrink());
    },
  );

  testWidgets('render the mirrored detail head in its production transform', (
    tester,
  ) async {
    tester.view
      ..devicePixelRatio = 1
      ..physicalSize = const Size(390, 500)
      ..padding = const FakeViewPadding(top: 168);
    addTearDown(tester.view.reset);
    final event = TransitEvent(
      id: 'rahu-detail-art',
      planet: AstrologyPlanet.rahu,
      type: TransitEventType.signChange,
      sign: ZodiacSign.leo,
      nakshatra: 'Magha',
      occursAt: DateTime(2026, 10, 17),
      title: 'Controlled artwork',
    );
    await tester.pumpWidget(
      ScreenUtilPlusInit(
        designSize: const Size(390, 500),
        builder: (_, _) => MaterialApp(
          debugShowCheckedModeBanner: false,
          home: Scaffold(
            backgroundColor: Colors.black,
            body: Stack(
              clipBehavior: Clip.none,
              children: [TransitDetailPlanet(event: event)],
            ),
          ),
        ),
      ),
    );
    final art = find.byKey(HomeKey.transitOrbitDetailPlanet('rahu'));
    await tester.runAsync(
      () => precacheImage(
        AstrologyPlanet.rahu.orbitArt!.image.provider(),
        tester.element(art),
      ),
    );
    await tester.pumpAndSettle();
    final rect = tester.getRect(art);
    expect(rect.size, const Size(330, 330));
    final layer = tester.binding.renderViews.single.debugLayer! as OffsetLayer;
    await tester.runAsync(() async {
      final image = await layer.toImage(rect);
      final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      File(
        '../.ui-workspace/life-map-priest-questions/app_screenshots/'
        'transit-node-art--mirrored-layer--330x330--vi--western--$timestamp.png',
      ).writeAsBytesSync(bytes!.buffer.asUint8List());
      image.dispose();
    });
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
  });
}
