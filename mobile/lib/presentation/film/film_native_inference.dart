import 'dart:async';
import 'dart:convert';
import 'dart:isolate';
import 'dart:typed_data';

import 'package:onnxruntime_v2/onnxruntime_v2.dart';

/// The voice page transfers typed ONNX tensors without JSON-encoding PCM or
/// intermediate floating point arrays.
typedef FilmTensor = ({
  String name,
  String type,
  List<int> dims,
  Uint8List bytes,
});

abstract final class FilmTensorPacket {
  static const maxBytes = 32 * 1024 * 1024;

  static int _elementBytes(String type) => switch (type) {
    'bool' => 1,
    'float32' || 'int32' => 4,
    'int64' => 8,
    _ => throw const FormatException('Unsupported Film tensor type.'),
  };

  static ({List<String>? outputs, List<FilmTensor> tensors}) decode(
    Uint8List packet,
  ) {
    if (packet.length < 4 || packet.length > maxBytes) {
      throw const FormatException('Invalid Film tensor packet length.');
    }
    final headerSize = ByteData.sublistView(packet).getUint32(0, Endian.little);
    final start = 4 + headerSize;
    if (headerSize > 65536 || start > packet.length) {
      throw const FormatException('Invalid Film tensor packet header.');
    }
    final header =
        jsonDecode(utf8.decode(packet.sublist(4, start)))
            as Map<String, dynamic>;
    final tensors = <FilmTensor>[];
    final names = <String>{};
    var offset = 0;
    for (final entry in header['tensors'] as List<dynamic>) {
      final tensor = entry as Map<String, dynamic>;
      final name = tensor['name'] as String;
      final type = tensor['type'] as String;
      final dims = (tensor['dims'] as List<dynamic>).cast<int>();
      final length = tensor['length'] as int;
      var expected = _elementBytes(type);
      if (dims.length > 8) {
        throw const FormatException('Invalid Film tensor rank.');
      }
      for (final dim in dims) {
        if (dim <= 0 || dim > maxBytes ~/ expected) {
          throw const FormatException('Invalid Film tensor shape.');
        }
        expected *= dim;
      }
      if (!names.add(name) ||
          name.isEmpty ||
          tensor['offset'] != offset ||
          length != expected ||
          start + offset + length > packet.length) {
        throw const FormatException('Invalid Film tensor payload.');
      }
      tensors.add((
        name: name,
        type: type,
        dims: dims,
        bytes: packet.sublist(start + offset, start + offset + length),
      ));
      offset += length;
    }
    if (start + offset != packet.length) {
      throw const FormatException('Unexpected Film tensor payload.');
    }
    return (
      outputs: (header['outputs'] as List<dynamic>?)?.cast<String>(),
      tensors: tensors,
    );
  }

  static Uint8List encode(List<FilmTensor> tensors, {List<String>? outputs}) {
    var offset = 0;
    final entries = <Map<String, Object>>[];
    for (final tensor in tensors) {
      entries.add({
        'name': tensor.name,
        'type': tensor.type,
        'dims': tensor.dims,
        'offset': offset,
        'length': tensor.bytes.length,
      });
      offset += tensor.bytes.length;
    }
    final header = utf8.encode(
      jsonEncode({'outputs': ?outputs, 'tensors': entries}),
    );
    if (offset + header.length + 4 > maxBytes) {
      throw const FormatException('Film tensor packet exceeds its size limit.');
    }
    final bytes = BytesBuilder(copy: false)
      ..add(
        (ByteData(
          4,
        )..setUint32(0, header.length, Endian.little)).buffer.asUint8List(),
      )
      ..add(header);
    for (final tensor in tensors) {
      bytes.add(tensor.bytes);
    }
    return bytes.takeBytes();
  }
}

/// Owns CPU ONNX sessions in a background Dart isolate, outside WebKit and
/// Chromium's rendering processes. Releasing a voice also releases its models.
final class FilmNativeInference {
  FilmNativeInference({required this.loadModel});

  final Future<Uint8List> Function(String locale, String name) loadModel;
  Future<_FilmOrtWorker>? _worker;
  Future<void> _releasing = Future<void>.value();
  int _generation = 0;
  bool _disposed = false;

  Future<Uint8List> open(String locale, String name) async {
    final generation = _generation;
    final model = await loadModel(locale, name);
    if (_disposed || generation != _generation) {
      throw StateError('Film inference was released.');
    }
    await _releasing;
    if (_disposed || generation != _generation) {
      throw StateError('Film inference was released.');
    }
    final worker = await (_worker ??= _FilmOrtWorker.start());
    if (_disposed || generation != _generation) {
      throw StateError('Film inference was released.');
    }
    return worker.request('open', TransferableTypedData.fromList([model]));
  }

  Future<Uint8List> run(int session, Uint8List packet) async {
    final generation = _generation;
    final worker = await _worker;
    if (worker == null || _disposed || generation != _generation) {
      throw StateError('Film inference was released.');
    }
    return worker.request('run', (
      session,
      TransferableTypedData.fromList([packet]),
    ));
  }

  Future<void> release() {
    _generation++;
    final worker = _worker;
    _worker = null;
    if (worker == null) return _releasing;
    return _releasing = () async {
      await (await worker).close();
    }();
  }

  Future<void> dispose() {
    _disposed = true;
    return release();
  }
}

final class _FilmOrtWorker {
  _FilmOrtWorker();

  final _responses = ReceivePort();
  final _ready = Completer<SendPort>();
  final _pending = <int, ({Completer<Uint8List> result, OrtRunOptions? run})>{};
  late final Isolate _isolate;
  int _next = 0;
  bool _closed = false;
  bool _closing = false;

  static Future<_FilmOrtWorker> start() async {
    final worker = _FilmOrtWorker();
    worker._responses.listen(worker._receive);
    try {
      worker._isolate = await Isolate.spawn(
        _runFilmOrt,
        worker._responses.sendPort,
        onError: worker._responses.sendPort,
        onExit: worker._responses.sendPort,
      );
      await worker._ready.future;
      return worker;
    } catch (_) {
      worker._responses.close();
      rethrow;
    }
  }

  void _receive(Object? message) {
    if (message is SendPort) {
      _ready.complete(message);
    } else if (message case (final int id, final Object response)) {
      final pending = _pending.remove(id);
      pending?.run?.release();
      if (response is TransferableTypedData) {
        pending?.result.complete(response.materialize().asUint8List());
      } else {
        pending?.result.completeError(StateError(response.toString()));
      }
    } else {
      _closed = true;
      final error = StateError('The Film native inference isolate stopped.');
      if (!_ready.isCompleted) _ready.completeError(error);
      for (final pending in _pending.values) {
        pending.run?.release();
        pending.result.completeError(error);
      }
      _pending.clear();
      _responses.close();
    }
  }

  Future<Uint8List> request(String operation, Object? data) async {
    final port = await _ready.future;
    if (_closed || (_closing && operation != 'close')) {
      throw StateError('Film native inference is closed.');
    }
    final id = ++_next;
    final result = Completer<Uint8List>();
    // Retain the run options until native execution returns. ORT allows the
    // caller to request termination concurrently with the inference.
    final run = operation == 'run' ? OrtRunOptions() : null;
    _pending[id] = (result: result, run: run);
    port.send((id, operation, data, run?.address));
    return result.future;
  }

  Future<void> close() async {
    _closing = true;
    try {
      if (!_closed) {
        for (final pending in _pending.values) {
          try {
            pending.run?.setTerminate();
          } catch (_) {
            // Still await the native call and release its tensors.
          }
        }
        await request('close', null);
      }
    } finally {
      _closed = true;
      _responses.close();
      _isolate.kill();
    }
  }
}

/// The isolate owns the native sessions and their tensors.
Future<void> _runFilmOrt(SendPort caller) async {
  final requests = ReceivePort();
  caller.send(requests.sendPort);
  final sessions = <int, OrtSession>{};
  var environmentOpen = false;
  var nextSession = 0;
  await for (final (int id, String operation, Object? data, int? runAddress)
      in requests.cast<(int, String, Object?, int?)>()) {
    try {
      late final Uint8List response;
      if (operation == 'open') {
        final model = (data as TransferableTypedData)
            .materialize()
            .asUint8List();
        if (!environmentOpen) {
          OrtEnv.instance.init();
          environmentOpen = true;
        }
        final options = OrtSessionOptions()
          ..setIntraOpNumThreads(1)
          ..setInterOpNumThreads(1)
          // Older native ORT graph fusion can produce duplicate node names
          // while optimizing the bundled Kitten model.
          ..setSessionGraphOptimizationLevel(
            GraphOptimizationLevel.ortEnableBasic,
          )
          ..appendCPUProvider(CPUFlags.useNone);
        try {
          final session = OrtSession.fromBuffer(model, options);
          final handle = ++nextSession;
          sessions[handle] = session;
          response = Uint8List.fromList(
            utf8.encode(
              jsonEncode({'session': handle, 'outputs': session.outputNames}),
            ),
          );
        } finally {
          options.release();
        }
      } else if (operation == 'run') {
        final (int handle, TransferableTypedData bytes) =
            data as (int, TransferableTypedData);
        final session = sessions[handle];
        if (session == null) throw StateError('Unknown Film ONNX session.');
        response = _infer(
          session,
          bytes.materialize().asUint8List(),
          OrtRunOptions.fromAddress(runAddress!),
        );
      } else if (operation == 'close') {
        for (final session in sessions.values) {
          await session.release();
        }
        if (environmentOpen) OrtEnv.instance.release();
        sessions.clear();
        response = Uint8List(0);
      } else {
        throw StateError('Unknown Film inference operation.');
      }
      caller.send((id, TransferableTypedData.fromList([response])));
    } catch (error) {
      caller.send((id, error.toString()));
    }
    if (operation == 'close') {
      requests.close();
      break;
    }
  }
}

Uint8List _infer(OrtSession session, Uint8List packet, OrtRunOptions options) {
  final input = FilmTensorPacket.decode(packet);
  final names = input.outputs ?? session.outputNames;
  final tensors = <String, OrtValue>{};
  final output = <OrtValue?>[];
  try {
    for (final tensor in input.tensors) {
      final data = tensor.bytes.buffer;
      final values = switch (tensor.type) {
        'float32' => data.asFloat32List(),
        'int32' => data.asInt32List(),
        'int64' => data.asInt64List(),
        'bool' => tensor.bytes.map((byte) => byte != 0).toList(),
        _ => throw const FormatException('Unsupported Film tensor type.'),
      };
      tensors[tensor.name] = OrtValueTensor.createTensorWithDataList(
        values as List,
        tensor.dims,
      );
    }
    output.addAll(session.run(options, tensors, names));
    return FilmTensorPacket.encode([
      for (var i = 0; i < output.length; i++)
        _outputTensor(names[i], output[i]!.value),
    ]);
  } finally {
    for (final tensor in tensors.values) {
      tensor.release();
    }
    for (final tensor in output) {
      tensor?.release();
    }
  }
}

// All Film model outputs are non-empty float32 or int64 tensors. The runtime's
// public value API represents the original tensor shape as nested lists.
FilmTensor _outputTensor(String name, Object? value) {
  final dims = <int>[];
  var scalar = value;
  while (scalar is List) {
    if (scalar.isEmpty) throw StateError('Empty Film ONNX tensor.');
    dims.add(scalar.length);
    scalar = scalar.first;
  }
  void flatten(Object? node, void Function(Object?) append) {
    if (node is List) {
      for (final item in node) {
        flatten(item, append);
      }
    } else {
      append(node);
    }
  }

  final count = dims.fold(1, (total, dim) => total * dim);
  var offset = 0;
  late final String type;
  late final Uint8List bytes;
  switch (scalar) {
    case double():
      type = 'float32';
      final values = Float32List(count);
      flatten(value, (sample) => values[offset++] = sample as double);
      bytes = values.buffer.asUint8List();
    case int():
      type = 'int64';
      final values = Int64List(count);
      flatten(value, (sample) => values[offset++] = sample as int);
      bytes = values.buffer.asUint8List();
    case bool():
      type = 'bool';
      final values = Uint8List(count);
      flatten(value, (sample) => values[offset++] = sample == true ? 1 : 0);
      bytes = values;
    default:
      throw StateError('Unsupported Film ONNX output.');
  }
  return (name: name, type: type, dims: dims, bytes: bytes);
}
