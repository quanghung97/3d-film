import 'dart:io';
import 'dart:ui' show ImageByteFormat;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/domain/astrology/entities/astrology_mode.dart';
import 'package:lifelight/domain/notification/entities/notification_entity.dart';
import 'package:lifelight/domain/synastry/entities/synastry_turn.dart';

import '../support/notification_action_journey_harness.dart';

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
  final scenarios = [
    (
      NotificationType.askAnswered,
      'letters',
      'sealed',
      'en',
      AstrologyMode.vedic,
      false,
      false,
    ),
    (
      NotificationType.synastryAnswered,
      'synastry-envelope',
      'sealed-unopened',
      'vi',
      AstrologyMode.western,
      false,
      false,
    ),
    for (final (screen, state) in [
      ('synastry-reading', 'already-opened'),
      ('synastry-locked', 'already-opened-locked'),
      ('synastry-reading', 'open-error-retry'),
    ])
      (
        NotificationType.synastryAnswered,
        screen,
        state,
        'vi',
        AstrologyMode.western,
        false,
        false,
      ),
    for (final locale in ['en', 'vi'])
      for (final mode in AstrologyMode.values) ...[
        (
          NotificationType.dashaUpcoming,
          'dasha-draft',
          'prepared-editable',
          locale,
          mode,
          false,
          false,
        ),
        (
          NotificationType.upcomingEvent,
          'transit-detail',
          'frozen-narrative-window',
          locale,
          mode,
          false,
          false,
        ),
      ],
    for (final locale in ['en', 'vi']) ...[
      (
        NotificationType.upcomingEvent,
        'notification-action',
        'owned-lookup-error-retry',
        locale,
        AstrologyMode.vedic,
        true,
        false,
      ),
      (
        NotificationType.dashaUpcoming,
        'notification-feed',
        'release-time-metadata',
        locale,
        AstrologyMode.vedic,
        false,
        true,
      ),
    ],
  ];
  for (final (type, screen, state, locale, mode, lookupFailure, showFeed)
      in scenarios) {
    testWidgets('renders $screen $locale ${mode.name}', (tester) async {
      tester.view
        ..physicalSize = const Size(430, 932)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      const boundaryKey = ValueKey<String>('notification-update.capture');
      await pumpNotificationActionJourney(
        tester,
        type: type,
        locale: locale,
        mode: mode,
        captureKey: boundaryKey,
        lookupFailure: lookupFailure,
        showFeed: showFeed,
        synastryStatus: screen == 'synastry-reading'
            ? SynastryTurnStatus.answeredOpened
            : screen == 'synastry-locked'
            ? SynastryTurnStatus.answeredLocked
            : null,
        synastryOpenFailure: state == 'open-error-retry',
      );
      await tester.runAsync(() async {
        await Future<void>.delayed(const Duration(milliseconds: 350));
      });
      await tester.pump();
      final boundary = tester.renderObject<RenderRepaintBoundary>(
        find.byKey(boundaryKey),
      );
      final bytes = await tester.runAsync(() async {
        final image = await boundary.toImage();
        final bytes = await image.toByteData(format: ImageByteFormat.png);
        image.dispose();
        return bytes;
      });
      final stamp = DateTime.now()
          .toIso8601String()
          .replaceAll(RegExp(r'[-:.]'), '')
          .substring(0, 15);
      final file = File(
        '../.ui-workspace/notification-update/app_screenshots/$screen--$state--430x932--$locale--${mode.name}--$stamp.png',
      )..parent.createSync(recursive: true);
      file.writeAsBytesSync(bytes!.buffer.asUint8List());
      expect(file.lengthSync(), greaterThan(1000));
      expect(tester.takeException(), isNull);
    });
  }
}
