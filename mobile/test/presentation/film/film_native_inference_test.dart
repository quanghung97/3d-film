import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:astara/presentation/film/film_native_inference.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('the native tensor packet preserves unaligned typed inputs', () {
    final tensors = <FilmTensor>[
      (
        name: 'pad',
        type: 'bool',
        dims: [1, 3],
        bytes: Uint8List.fromList([1, 0, 1]),
      ),
      (
        name: 'ids',
        type: 'int64',
        dims: [1, 2],
        bytes: Int64List.fromList([17, -1]).buffer.asUint8List(),
      ),
      (
        name: 'wave',
        type: 'float32',
        dims: [2],
        bytes: Float32List.fromList([0.5, -0.25]).buffer.asUint8List(),
      ),
    ];
    final packet = FilmTensorPacket.encode(tensors, outputs: ['audio']);
    final decoded = FilmTensorPacket.decode(packet);
    expect(decoded.outputs, ['audio']);
    expect(decoded.tensors.map((tensor) => tensor.name), [
      'pad',
      'ids',
      'wave',
    ]);
    expect(decoded.tensors[1].bytes.buffer.asInt64List(), [17, -1]);
    expect(decoded.tensors[2].bytes.buffer.asFloat32List(), [0.5, -0.25]);
    expect(
      () => FilmTensorPacket.decode(packet.sublist(0, packet.length - 1)),
      throwsFormatException,
    );
  });

  test(
    'native inference release invalidates an in-flight model load',
    () async {
      final pending = Future<Uint8List>.delayed(
        Duration.zero,
        () => Uint8List(1),
      );
      final inference = FilmNativeInference(loadModel: (_, _) => pending);
      final opening = inference.open('en', 'model.onnx');
      await inference.release();
      await expectLater(opening, throwsStateError);
      await inference.dispose();
      await expectLater(inference.open('en', 'model.onnx'), throwsStateError);
    },
  );

  test(
    'the native CPU runtime produces the bundled narrator waveform',
    () async {
      const directory = 'assets/film_web/voice_en';
      final inference = FilmNativeInference(
        loadModel: (_, _) async => Uint8List.fromList(
          gzip.decode(await File('$directory/model.onnx.gz').readAsBytes()),
        ),
      );
      addTearDown(inference.dispose);
      final model =
          jsonDecode(utf8.decode(await inference.open('en', 'model.onnx')))
              as Map<String, dynamic>;
      final vocab =
          jsonDecode(await File('$directory/vocab.json').readAsString())
              as Map<String, dynamic>;
      final ids = Int64List.fromList([
        0,
        for (final phoneme in 'həloʊ'.runes)
          if (vocab[String.fromCharCode(phoneme)] case final int id) id,
        10,
        0,
      ]);
      final styles = gzip.decode(
        await File('$directory/eleanor.f32.gz').readAsBytes(),
      );
      final row = (ids.length - 1) * 256 * 4;
      final packet = FilmTensorPacket.encode(
        [
          (
            name: 'input_ids',
            type: 'int64',
            dims: [1, ids.length],
            bytes: ids.buffer.asUint8List(),
          ),
          (
            name: 'style',
            type: 'float32',
            dims: [1, 256],
            bytes: Uint8List.fromList(styles.sublist(row, row + 256 * 4)),
          ),
          (
            name: 'speed',
            type: 'float32',
            dims: [1],
            bytes: Float32List.fromList([1]).buffer.asUint8List(),
          ),
        ],
        outputs: ['waveform', 'durations'],
      );
      final result = FilmTensorPacket.decode(
        await inference.run(model['session'] as int, packet),
      );
      expect(result.tensors.map((tensor) => tensor.name), [
        'waveform',
        'durations',
      ]);
      final waveform = result.tensors.first.bytes.buffer.asFloat32List();
      expect(waveform.length, greaterThan(2400));
      expect(waveform.any((sample) => sample.abs() > 0.001), isTrue);
      expect(waveform.every((sample) => sample.isFinite), isTrue);
      await inference.release();
      await expectLater(
        inference.run(model['session'] as int, packet),
        throwsStateError,
      );
    },
    skip: !const bool.fromEnvironment('FILM_NATIVE_ORT_TEST'),
  );
}
