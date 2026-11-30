import 'package:astara/core/theme/app_theme.dart';
import 'package:astara/l10n/app_localizations.dart';
import 'package:astara/presentation/astara_3d/astara_3d_screen/widgets/astara_3d_transit_timeline.dart';
import 'package:astara/presentation/astara_3d/keys/astara_3d_key.dart';
import 'package:astara/presentation/astara_3d/model/astara_3d_transit_playback.dart';
import 'package:astara/presentation/astara_3d/model/astara_3d_transit_snapshots.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('seeks, changes speed and controls playback', (tester) async {
    tester.view
      ..physicalSize = const Size(390, 844)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final textScale = ValueNotifier<double>(1);
    addTearDown(textScale.dispose);
    final snapshots = Astara3dTransitSnapshots.fromJson({
      'snapshots': [
        {'at': '2026-01-01T00:00:00.000Z', 'planets': <String, dynamic>{}},
        {'at': '2026-02-01T00:00:00.000Z', 'planets': <String, dynamic>{}},
      ],
    });
    final playback = Astara3dTransitPlayback(
      snapshots: snapshots,
      initial: DateTime.utc(2026),
    );
    addTearDown(playback.dispose);
    var closed = false;
    await tester.pumpWidget(
      ScreenUtilPlusInit(
        designSize: const Size(390, 844),
        builder: (_, _) => MaterialApp(
          theme: AppTheme.western,
          locale: const Locale('en'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          builder: (context, child) => ValueListenableBuilder<double>(
            valueListenable: textScale,
            builder: (context, value, _) => MediaQuery(
              data: MediaQuery.of(
                context,
              ).copyWith(textScaler: TextScaler.linear(value)),
              child: child!,
            ),
          ),
          home: Scaffold(
            body: Astara3dTransitTimeline(
              playback: playback,
              onClose: () => closed = true,
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    tester
        .widget<Slider>(find.byKey(Astara3dKey.transitTimelineSeek))
        .onChanged!(0.5);
    await tester.pump();
    expect(playback.position, DateTime.utc(2026, 1, 16, 12));

    await tester.tap(find.byKey(Astara3dKey.transitTimelineSpeed));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(Astara3dKey.transitTimelineSpeedOption(30)));
    await tester.pumpAndSettle();
    expect(playback.daysPerSecond, 30);
    await tester.tap(find.byKey(Astara3dKey.transitTimelinePlayPause));
    await tester.pump();
    expect(playback.playing, isTrue);
    await tester.tap(find.byKey(Astara3dKey.transitTimelinePlayPause));
    await tester.pump();
    expect(playback.playing, isFalse);
    tester.view.physicalSize = const Size(320, 568);
    tester.binding.handleMetricsChanged();
    textScale.value = 1.6;
    await tester.pump();
    expect(find.byKey(Astara3dKey.transitTimelineSeek), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.tap(find.byKey(Astara3dKey.transitTimelineClose));
    expect(closed, isTrue);
  });
}
