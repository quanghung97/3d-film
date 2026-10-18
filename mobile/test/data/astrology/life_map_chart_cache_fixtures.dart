import 'dart:convert';
import 'dart:ffi';
import 'dart:io';

import 'package:isar_community/isar.dart';
import 'package:lifelight/core/storage/secure_store.dart';

Future<void> initializeChartCacheIsar() async {
  final config =
      jsonDecode(await File('.dart_tool/package_config.json').readAsString())
          as Map<String, dynamic>;
  final package = (config['packages'] as List)
      .cast<Map<String, dynamic>>()
      .firstWhere((entry) => entry['name'] == 'isar_community_flutter_libs');
  final root = Directory.fromUri(Uri.parse(package['rootUri'] as String));
  final relative = switch (true) {
    _ when Platform.isMacOS => 'macos/libisar.dylib',
    _ when Platform.isLinux => 'linux/libisar.so',
    _ when Platform.isWindows => 'windows/libisar.dll',
    _ => throw UnsupportedError('Unsupported Isar test platform'),
  };
  final library = File('${root.path}/$relative');
  if (!library.existsSync()) throw StateError('Missing Isar test library');
  await Isar.initializeIsarCore(libraries: {Abi.current(): library.path});
}

class ChartCacheSecureStore implements SecureStore {
  final values = <String, String>{};
  @override
  Future<String?> read(String key) async => values[key];
  @override
  Future<void> write(String key, String value) async => values[key] = value;
  @override
  Future<void> delete(String key) async => values.remove(key);
}

Map<String, dynamic> chartCacheFixture(
  String mode, {
  String meaning = 'CACHE_PRIVATE_MEANING',
}) {
  final child = {
    'planet': 'Moon',
    'startDate': '2026-01-01',
    'endDate': '2027-01-01',
    'meaning': {'vi': 'Tiểu vận', 'en': meaning},
  };
  final major = {
    'planet': 'Sun',
    'startDate': '2025-01-01',
    'endDate': '2030-01-01',
    'meaning': {'en': meaning, 'vi': 'Đại vận'},
    if (mode == 'vedic') 'antardasas': [child] else 'subPeriods': [child],
  };
  return {
    'chartResult': {
      'mode': mode,
      'isEnrichment': false,
      'birthInfo': {
        'date': '1990-05-15',
        'time': '10:30:00',
        'place': 'PRIVATE_BIRTH_CITY',
        'latitude': 21.0,
        'longitude': 105.0,
        'timezone': 'Asia/Ho_Chi_Minh',
        'gender': 'male',
      },
      'moonLongitude': 123.45,
      'ascendant': {'degree': '12', 'sign': 'Leo'},
      'houses': [
        {
          'house': 1,
          'meaning': 'Self',
          'sign': 'Leo',
          'houseLord': 'Sun',
          'planets': [
            {
              'planet': 'Sun',
              'sign': 'Leo',
              'degree': '4',
              'motion': 'D',
              'speed': '1',
              'status': 'strong',
              'statusCategory': 'own',
              'isCombust': false,
              'sunDistance': 10.0,
            },
          ],
          'aspectedBy': [
            {'planet': 'Moon', 'houseCount': 7, 'strength': 'full'},
          ],
        },
      ],
      if (mode == 'vedic') ...{
        'dasha': {
          'vimshottariDasha': {
            'currentDasha': {'planet': 'Sun'},
            'mahadashas': [major],
          },
        },
        'varga': {
          'D9': {
            'Sun': {'sign': 'Aries', 'signIndex': 0, 'houseFromLagna': 1},
          },
        },
      } else ...{
        'period': {
          'planetaryPeriods': {
            'currentPeriod': {'planet': 'Sun'},
            'majorPeriods': [major],
          },
        },
        'harmonicCharts': {
          'H1': {
            'Sun': {'sign': 'Aries', 'degree': 10.0},
          },
        },
      },
    },
  };
}

Map<String, dynamic> minorCacheFixture() => {
  'pratyantardasas': [
    {
      'planet': 'Moon',
      'startDate': '2026-01-01',
      'endDate': '2026-02-01',
      'meaning': {'en': 'Minor **meaning**', 'vi': 'Tiểu tiểu vận'},
    },
  ],
};
