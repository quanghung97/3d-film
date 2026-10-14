import 'dart:io';
import 'dart:ui' show ImageByteFormat;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/core/theme/app_theme.dart';
import 'package:lifelight/domain/astrology/entities/astrology_planet.dart';
import 'package:lifelight/domain/astrology/entities/zodiac_sign.dart';
import 'package:lifelight/domain/transit/entities/transit_event.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/nav_home/keys/home_key.dart';
import 'package:lifelight/presentation/nav_home/transit_orbit_detail_screen.dart';
import 'package:lifelight/presentation/nav_home/widgets/transit_orbit/home_transit_orbit.dart';
import 'package:lifelight/presentation/nav_home/widgets/transit_orbit/home_transit_orbit_scope.dart';

void main() {
  setUpAll(() async {
    for (final font in {
      'Lora': 'Lora-Variable.ttf',
      'Manjari': 'Manjari-Regular.ttf',
    }.entries) {
      final loader = FontLoader(font.key)
        ..addFont(
          File(
            'assets/fonts/${font.value}',
          ).readAsBytes().then((bytes) => bytes.buffer.asByteData()),
        );
      await loader.load();
    }
  });
  testWidgets('captures transit detail mid swipe', (tester) async {
    tester.view
      ..physicalSize = const Size(390, 844)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final moon = TransitEvent(
      id: 'moon-1',
      planet: AstrologyPlanet.moon,
      type: TransitEventType.nakshatraChange,
      sign: ZodiacSign.libra,
      nakshatra: 'Swati',
      occursAt: DateTime(2026, 3, 12, 9, 41),
      title: 'A changing rhythm around marriage',
      description: 'The Moon enters Swati, loosening old expectations.',
    );
    const boundaryKey = ValueKey<String>('transit-swipe.capture');
    await tester.pumpWidget(
      RepaintBoundary(
        key: boundaryKey,
        child: ScreenUtilPlusInit(
          designSize: const Size(390, 844),
          builder: (context, _) => MaterialApp(
            debugShowCheckedModeBanner: false,
            theme: AppTheme.vedic,
            locale: const Locale('vi'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: Scaffold(
              body: HomeTransitOrbitScope(
                sections: [moon],
                child: Builder(
                  builder: (context) => HomeTransitOrbit(
                    onViewDetail: (event) => Navigator.of(
                      context,
                    ).push(TransitOrbitDetailScreen.route(event)),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.runAsync(() async {
      await Future<void>.delayed(const Duration(milliseconds: 500));
    });
    await tester.pumpAndSettle();

    Future<void> capture(String state) async {
      final boundary = tester.renderObject<RenderRepaintBoundary>(
        find.byKey(boundaryKey),
      );
      final bytes = await tester.runAsync(() async {
        final image = await boundary.toImage();
        final data = await image.toByteData(format: ImageByteFormat.png);
        image.dispose();
        return data;
      });
      final now = DateTime.now();
      String twoDigits(int value) => value.toString().padLeft(2, '0');
      final stamp =
          '${now.year}${twoDigits(now.month)}${twoDigits(now.day)}-'
          '${twoDigits(now.hour)}${twoDigits(now.minute)}${twoDigits(now.second)}';
      File(
          '../.ui-workspace/transit-detail-hero/app_screenshots/'
          'transit-orbit-detail--$state--390x844--vi--vedic--$stamp.png',
        )
        ..parent.createSync(recursive: true)
        ..writeAsBytesSync(bytes!.buffer.asUint8List());
    }

    await capture('orbit-source');
    await tester.tap(find.byKey(HomeKey.transitOrbitViewDetail('moon-1')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 250));
    await capture('hero-flight');
    await tester.pumpAndSettle();
    await tester.runAsync(() async {
      await Future<void>.delayed(const Duration(milliseconds: 500));
    });
    await tester.pump();
    await capture('detail-settled');
    final gesture = await tester.startGesture(
      tester.getCenter(find.byKey(HomeKey.transitOrbitDetailDate)),
    );
    for (var i = 0; i < 7; i++) {
      await gesture.moveBy(const Offset(25, 0));
      await tester.pump(const Duration(milliseconds: 16));
    }
    await tester.pump(const Duration(milliseconds: 50));
    await capture('mid-swipe');
    await gesture.up();
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}
