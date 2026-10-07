// Visual-capture harness for the Home orbit's loading skeleton (no Figma).
//
//   fvm flutter test test/visual/home_orbit_skeleton_render.dart
//
// Writes, at 390x844 @2x, into .ui-workspace/home-orbit-skeleton/:
//   skeleton.png  the first load, nothing cached
//   loaded.png    the same screen once the transits arrive
//   overlay.png   the two blended 50/50, to check the placeholders sit where
//                 the planet and the text land
//
// Not an acceptance test: behaviour lives in
// test/presentation/home/home_transit_orbit_screen_test.dart.
import 'dart:async';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart' show FontLoader;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/core/bloc/auth/auth_bloc.dart';
import 'package:lifelight/core/theme/app_theme.dart';
import 'package:lifelight/domain/astrology/entities/astrology_mode.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/nav_home/cubit/home_upcoming_transits_cubit.dart';
import 'package:lifelight/presentation/nav_home/home_transit_orbit_screen.dart';
import 'package:lifelight/presentation/nav_home/keys/home_key.dart';
import 'package:lifelight/presentation/notification/cubit/notification_badge_cubit.dart';

import '../support/fake_transit_repository.dart';
import '../support/fake_upcoming_transit_cache.dart';
import '../support/home_dependencies_fixture.dart';
import '../support/test_auth_bloc.dart';

const _boundary = ValueKey<String>('homeOrbitSkeleton.captureBoundary');
const _output = '../.ui-workspace/home-orbit-skeleton';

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

  testWidgets('renders the orbit skeleton and the loaded orbit', (
    tester,
  ) async {
    final view =
        TestWidgetsFlutterBinding.instance.platformDispatcher.views.first;
    view.devicePixelRatio = 2;
    view.physicalSize = const Size(390 * 2, 844 * 2);
    view.viewPadding = const FakeViewPadding(top: 44 * 2, bottom: 34 * 2);
    view.padding = const FakeViewPadding(top: 44 * 2, bottom: 34 * 2);

    final gate = Completer<void>();
    final repository = FakeTransitRepository()..pendingUpcoming = gate.future;
    final cubit =
        HomeUpcomingTransitsCubit(repository, FakeUpcomingTransitCache())..load(
          ownerUserId: 'test-user',
          mode: AstrologyMode.western,
          languageCode: 'en',
        );

    await tester.pumpWidget(
      ScreenUtilPlusInit(
        designSize: const Size(390, 844),
        builder: (context, _) => MultiBlocProvider(
          providers: [
            BlocProvider<AuthBloc>(create: (_) => TestAuthBloc()),
            BlocProvider<NotificationBadgeCubit>(
              create: (_) =>
                  NotificationBadgeCubit(InertNotificationRepository()),
            ),
            BlocProvider<HomeUpcomingTransitsCubit>.value(value: cubit),
          ],
          child: MaterialApp(
            theme: AppTheme.western,
            locale: const Locale('en'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            debugShowCheckedModeBanner: false,
            home: const RepaintBoundary(
              key: _boundary,
              child: Scaffold(
                backgroundColor: Colors.black,
                body: SafeArea(bottom: false, child: HomeTransitOrbitScreen()),
              ),
            ),
          ),
        ),
      ),
    );

    await _settleArtwork(tester);
    expect(find.byKey(HomeKey.transitOrbitLoading), findsOneWidget);
    final skeleton = _capture(tester);

    gate.complete();
    await _settleArtwork(tester);
    expect(find.byKey(HomeKey.transitOrbit), findsOneWidget);
    final loaded = _capture(tester);

    final directory = Directory(_output)..createSync(recursive: true);
    await _write(skeleton, '${directory.path}/skeleton.png');
    await _write(loaded, '${directory.path}/loaded.png');
    await _write(_blend(loaded, skeleton), '${directory.path}/overlay.png');

    // The shimmer and the badge cubit keep tickers and streams alive, so
    // teardown never finishes; the PNGs are all this harness exists for.
    exit(0);
  });
}

/// Pumps a fixed number of frames around decoding the real artwork, so the
/// sky and the planet appear and the shimmer stops at the same phase.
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
