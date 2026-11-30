import 'dart:typed_data';

import 'package:astara/presentation/astara_3d/scene/astara_3d_nakshatra_constellations.dart';
import 'package:astara/presentation/astara_3d/scene/astara_3d_nakshatra_relic_assets.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:thermion_flutter/thermion_flutter.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('maps all 27 canonical Nakshatras to bundled relic GLBs', () async {
    const expectedFiles = [
      '01_ashwini.glb',
      '02_bharani.glb',
      '03_krittika.glb',
      '04_rohini.glb',
      '05_mrigashira.glb',
      '06_ardra.glb',
      '07_punarvasu.glb',
      '08_pushya.glb',
      '09_ashlesha.glb',
      '10_magha.glb',
      '11_purva_phalguni.glb',
      '12_uttara_phalguni.glb',
      '13_hasta.glb',
      '14_chitra.glb',
      '15_swati.glb',
      '16_vishakha.glb',
      '17_anuradha.glb',
      '18_jyeshtha.glb',
      '19_mula.glb',
      '20_purva_ashadha.glb',
      '21_uttara_ashadha.glb',
      '22_shravana.glb',
      '23_dhanishta.glb',
      '24_shatabhisha.glb',
      '25_purva_bhadrapada.glb',
      '26_uttara_bhadrapada.glb',
      '27_revati.glb',
    ];

    expect(Astara3dNakshatraConstellations.patterns, hasLength(27));
    final paths = <String>[];
    for (var index = 0; index < expectedFiles.length; index++) {
      final path = Astara3dNakshatraRelicAssets.assetPathForIndex(index);
      expect(path, endsWith(expectedFiles[index]));
      final bytes = await rootBundle.load(path);
      expect(
        ByteData.sublistView(bytes).getUint32(0, Endian.little),
        0x46546c67,
      );
      paths.add(path);
    }
    expect(paths.toSet(), hasLength(27));
  });

  test('keeps relics upright and facing toward the chart center', () {
    final center = Vector3(4, 1, -3);
    final transform = Astara3dNakshatraRelicAssets.transformFor(
      center: center,
      longitudeDegrees: 90,
      scale: 0.5,
    );

    final origin = transform.transform3(Vector3.zero());
    final up = transform.transform3(Vector3(0, 1, 0));
    final front = transform.transform3(Vector3(0, 0, 1));

    expect(origin.x, closeTo(4, 0.00001));
    expect(origin.y, closeTo(1, 0.00001));
    expect(origin.z, closeTo(-3, 0.00001));
    expect(up.x, closeTo(4, 0.00001));
    expect(up.y, closeTo(1.5, 0.00001));
    expect(up.z, closeTo(-3, 0.00001));
    expect(front.x, closeTo(3.5, 0.00001));
    expect(front.y, closeTo(1, 0.00001));
    expect(front.z, closeTo(-3, 0.00001));
  });
}
