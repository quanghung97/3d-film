import 'dart:convert';

import 'package:astara/presentation/astara_3d/model/astara_3d_authored_content.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final content = Astara3dAuthoredContent({
    '1': {
      'confidence': {
        'sun': {'aries': 'Exact reading'},
      },
      'appearance': {
        'moon': {'taurus': 'Another reading'},
      },
    },
  });

  test('looks up only an exact normalized placement', () {
    expect(
      content.lookup(
        house: 'H01',
        topic: ' CONFIDENCE ',
        planet: 'Sun',
        sign: 'ARIES',
      ),
      (
        house: 1,
        topic: 'confidence',
        planet: 'Sun',
        sign: 'Aries',
        text: 'Exact reading',
      ),
    );
    expect(
      content.lookup(
        house: 1,
        topic: 'confidence',
        planet: 'Moon',
        sign: 'Aries',
      ),
      isNull,
    );
    expect(
      content.lookup(
        house: 13,
        topic: 'confidence',
        planet: 'Sun',
        sign: 'Aries',
      ),
      isNull,
    );
  });

  test('lists the house topics in deterministic order', () {
    expect(content.topics(1), ['appearance', 'confidence']);
    expect(content.topics('H00'), isEmpty);
  });

  test('loads an unchanged sample from the bundled demo corpus', () async {
    final source =
        jsonDecode(
              await rootBundle.loadString(
                'assets/astara_3d/demo-authored-core.json',
              ),
            )
            as Map<String, dynamic>;
    final real = Astara3dAuthoredContent(source).lookup(
      house: 1,
      topic: 'appearance_and_social_presence',
      planet: 'sun',
      sign: 'aries',
    );
    expect(real?.text.length, 385);
    expect(real?.text, startsWith('Mặt Trời ở Bạch Dương'));
  });
}
