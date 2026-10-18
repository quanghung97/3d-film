import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/gen/assets.gen.dart';
import 'package:lifelight/presentation/nav_home/widgets/transit_detail/transit_detail_rahu_art.dart';

import '../../visual/ui_evidence_capture.dart';

const _boundary = ValueKey<String>('test.rahuExactProgressBoundary');

void main() => rahuSphereRasterTests();

void rahuSphereRasterTests() {
  testWidgets('rahu exact 90 degrees retains a broad textured curved body', (
    tester,
  ) async {
    final resources = await _load(tester);
    final pixels = await _render(tester, resources, .5);
    await _capture(tester, '90deg');
    var solid = 0;
    final colors = <int>{};
    for (var y = 95; y < 235; y++) {
      for (var x = 95; x < 235; x++) {
        final i = (y * 330 + x) * 4;
        if (pixels[i + 3] > 240) solid++;
        colors.add(
          (pixels[i] ~/ 8) * 1024 +
              (pixels[i + 1] ~/ 8) * 32 +
              pixels[i + 2] ~/ 8,
        );
      }
    }
    expect(
      solid / (140 * 140),
      greaterThan(.98),
      reason: 'The 90-degree body must not collapse into a planar slit.',
    );
    expect(
      colors.length,
      greaterThan(30),
      reason: 'The bridge retains artwork texture, not a flat fill.',
    );
    expect(pixels[(165 * 330 + 20) * 4 + 3], greaterThan(240));
    expect(
      pixels[(20 * 330 + 20) * 4 + 3],
      lessThan(10),
      reason: 'The silhouette must remain curved.',
    );
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('rahu curved middle retains fine artwork detail', (tester) async {
    final resources = await _load(tester);
    final reference = await _render(tester, resources, 0);
    final sourceDetail = _fineDetail(reference);
    final detail = <double, double>{};
    for (final progress in [.25, .5, .75]) {
      final frame = await _render(tester, resources, progress);
      await _capture(tester, 'detail-${(progress * 180).round()}deg');
      detail[progress] = _fineDetail(frame) / sourceDetail;
    }
    expect(
      detail,
      containsPair(.5, greaterThan(.30)),
      reason:
          'The side-on bridge should retain fine artwork texture, '
          'not stretch a small cloud patch over the whole body.',
    );
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets(
    'rahu exact angles endpoints continuity and reverse match pixels',
    (tester) async {
      final resources = await _load(tester);
      final frames = <double, Uint8List>{};
      for (final progress in [
        0.0,
        .001,
        .01,
        .25,
        .48,
        .5,
        .52,
        .75,
        .99,
        .999,
        1.0,
      ]) {
        final pixels = await _render(tester, resources, progress);
        frames[progress] = pixels;
        for (final x in [70, 110, 165, 220, 260]) {
          expect(
            pixels[(165 * 330 + x) * 4 + 3],
            greaterThan(240),
            reason: 'A full body remains at progress $progress, x=$x.',
          );
        }
        await _capture(tester, '${(progress * 180).toStringAsFixed(2)}deg');
      }
      for (final progress in [.75, .52, .5, .48, .25]) {
        final reverse = await _render(tester, resources, progress);
        expect(
          reverse,
          orderedEquals(frames[progress]!),
          reason:
              'The same explicit progress is independent of flight direction.',
        );
      }
      for (final progress in [0.0, 1.0]) {
        final reference = await _render(
          tester,
          resources,
          progress,
          reference: true,
        );
        expect(
          frames[progress],
          orderedEquals(reference),
          reason: 'Endpoint $progress remains the raw original/mirrored image.',
        );
      }
      expect(_difference(frames[0]!, frames[.001]!), lessThan(1));
      expect(_difference(frames[1]!, frames[.999]!), lessThan(1));
      expect(_difference(frames[0]!, frames[.01]!), lessThan(5));
      expect(_difference(frames[1]!, frames[.99]!), lessThan(5));
      expect(_difference(frames[.48]!, frames[.5]!), lessThan(10));
      expect(_difference(frames[.5]!, frames[.52]!), lessThan(10));
      await tester.pumpWidget(const SizedBox.shrink());
    },
  );

  testWidgets(
    'rahu renderer retains independent handles after owner disposal',
    (tester) async {
      final resources = await _load(tester, dispose: false);
      final before = await _render(tester, resources, .5);
      resources.dispose();
      await tester.pump();
      expect(await _pixels(tester), orderedEquals(before));
      await tester.pumpWidget(const SizedBox.shrink());
      expect(tester.takeException(), isNull);
    },
  );
}

double _fineDetail(Uint8List pixels) {
  var total = 0.0;
  var count = 0;
  for (var y = 65; y < 265; y++) {
    for (var x = 65; x < 265; x++) {
      final center = (y * 330 + x) * 4;
      for (var channel = 0; channel < 3; channel++) {
        final value = pixels[center + channel];
        final horizontal =
            pixels[center - 4 + channel] +
            pixels[center + 4 + channel] -
            2 * value;
        final vertical =
            pixels[center - 330 * 4 + channel] +
            pixels[center + 330 * 4 + channel] -
            2 * value;
        total += horizontal.abs() + vertical.abs();
        count += 2;
      }
    }
  }
  return total / count;
}

double _difference(Uint8List a, Uint8List b) {
  var total = 0;
  for (var i = 0; i < a.length; i++) {
    total += (a[i] - b[i]).abs();
  }
  return total / a.length;
}

Future<RahuSphereResources> _load(
  WidgetTester tester, {
  bool dispose = true,
}) async {
  final resources = await tester.runAsync(
    () => RahuSphereResources.load(const ImageConfiguration()),
  );
  if (dispose) addTearDown(resources!.dispose);
  return resources!;
}

Future<void> _capture(WidgetTester tester, String angle) async {
  const revision = String.fromEnvironment(
    'UI_EVIDENCE_REVISION',
    defaultValue: 'after',
  );
  await tester.runAsync(
    () => captureUiEvidence(
      tester,
      _boundary,
      screen: 'rahu-exact-progress',
      state: '$revision-$angle',
      locale: 'en',
      theme: 'transparent',
    ),
  );
}

Future<Uint8List> _render(
  WidgetTester tester,
  RahuSphereResources resources,
  double progress, {
  bool reference = false,
}) async {
  await tester.pumpWidget(
    Directionality(
      textDirection: TextDirection.ltr,
      child: Center(
        child: RepaintBoundary(
          key: _boundary,
          child: SizedBox.square(
            dimension: 330,
            child: reference
                ? Transform(
                    alignment: Alignment.center,
                    transform: Matrix4.diagonal3Values(
                      progress == 1 ? -1 : 1,
                      1,
                      1,
                    ),
                    child: Assets.images.transitOrbit.planetRahu.image(
                      fit: BoxFit.contain,
                    ),
                  )
                : TransitDetailRahuArt(
                    progress: progress,
                    resources: resources,
                  ),
          ),
        ),
      ),
    ),
  );
  await tester.runAsync(
    () => precacheImage(
      Assets.images.transitOrbit.planetRahu.provider(),
      tester.element(find.byKey(_boundary)),
    ),
  );
  await tester.pump();
  return _pixels(tester);
}

Future<Uint8List> _pixels(WidgetTester tester) async {
  final image = tester
      .renderObject<RenderRepaintBoundary>(find.byKey(_boundary))
      .toImageSync();
  final bytes = await tester.runAsync(image.toByteData);
  image.dispose();
  return Uint8List.fromList(bytes!.buffer.asUint8List());
}
