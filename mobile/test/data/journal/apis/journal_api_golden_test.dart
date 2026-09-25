import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/data/journal/apis/journal_api.dart';
import 'package:lifelight/data/journal/models/requests/create_journal_entry_request.dart';
import 'package:lifelight/data/journal/models/requests/journal_lease_request.dart';

import '../../../support/journal_wire_golden.dart';
import '../../../support/journal_wire_golden_fixtures.dart';

/// Asserts `JournalApi.createEntry` sends exactly the golden
/// `createEntryRequest` keys, and that `getEntries`/`getCalendarMonth`
/// correctly decode `entriesPageMeta`/`calendarMonth` through the shared
/// `ApiResponse` envelope — the literal shapes the backend e2e spec captured,
/// not a hand-typed guess. Mirrors
/// `test/data/rectification/apis/rectification_api_golden_test.dart`.
///
/// The `entryWithTitle` response body is decoded via
/// `resolveJournalGoldenPlaceholders` — see that helper's doc for why.
void main() {
  final golden = loadJournalWireGolden();

  test(
    'createEntry sends exactly the golden createEntryRequest keys',
    () async {
      final adapter = _RecordingAdapter(
        responseBody: {
          'success': true,
          'message': 'OK',
          'data': resolveJournalGoldenPlaceholders('entryWithTitle'),
        },
      );
      final api = JournalApi(
        Dio(BaseOptions(baseUrl: 'https://api.example.test'))
          ..httpClientAdapter = adapter,
      );
      final requestJson = golden['createEntryRequest'] as Map<String, dynamic>;

      await api.createEntry(
        CreateJournalEntryRequest(
          body: requestJson['body'] as String,
          title: requestJson['title'] as String,
        ),
      );

      expect(
        (adapter.requestBody as Map<String, dynamic>).keys.toSet(),
        requestJson.keys.toSet(),
      );
    },
  );

  test(
    'getEntries decodes the golden entriesPageMeta into ApiPaginationMeta',
    () async {
      final adapter = _RecordingAdapter(
        responseBody: {
          'success': true,
          'message': 'OK',
          'data': [resolveJournalGoldenPlaceholders('entryWithTitle')],
          'meta': golden['entriesPageMeta'],
        },
      );
      final api = JournalApi(
        Dio(BaseOptions(baseUrl: 'https://api.example.test'))
          ..httpClientAdapter = adapter,
      );
      final metaJson = golden['entriesPageMeta'] as Map<String, dynamic>;

      final response = await api.getEntries(page: 1, limit: 1);

      expect(response.data, hasLength(1));
      expect(response.meta?.page, metaJson['page']);
      expect(response.meta?.total, metaJson['total']);
      expect(response.meta?.totalPages, metaJson['totalPages']);
      expect(response.meta?.hasNextPage, metaJson['hasNextPage']);
      expect(response.meta?.hasPrevPage, metaJson['hasPrevPage']);
    },
  );

  test('getPinStatus decodes the PIN gate response', () async {
    final adapter = _RecordingAdapter(
      responseBody: {
        'success': true,
        'message': 'OK',
        'data': golden['pinStatusUnlocked'],
      },
    );
    final api = JournalApi(
      Dio(BaseOptions(baseUrl: 'https://api.example.test'))
        ..httpClientAdapter = adapter,
    );

    final response = await api.getPinStatus();

    expect(response.data?.set, isTrue);
    expect(response.data?.unlocked, isTrue);
    expect(response.data?.lockedUntil, isNull);
  });

  test('lock and keepalive send only the current lease ID', () async {
    final adapter = _RecordingAdapter(
      responseBody: {
        'success': true,
        'message': 'OK',
        'data': {'locked': true},
      },
    );
    final api = JournalApi(
      Dio(BaseOptions(baseUrl: 'https://api.example.test'))
        ..httpClientAdapter = adapter,
    );

    await api.lock(const JournalLeaseRequest(leaseId: 'lease-one'));
    expect(adapter.requestPath, '/journal/lock');
    expect(adapter.requestBody, {'leaseId': 'lease-one'});

    adapter.responseBody = {
      'success': true,
      'message': 'OK',
      'data': {'unlockedUntil': '2026-09-22T14:15:00.000Z'},
    };
    final response = await api.keepalive(
      const JournalLeaseRequest(leaseId: 'lease-one'),
    );
    expect(adapter.requestPath, '/journal/keepalive');
    expect(adapter.requestBody, {'leaseId': 'lease-one'});
    expect(response.data?.unlockedUntil, DateTime.utc(2026, 9, 22, 14, 15));
  });

  test('getCalendarMonth decodes the golden calendarMonth list', () async {
    final adapter = _RecordingAdapter(
      responseBody: {
        'success': true,
        'message': 'OK',
        'data': golden['calendarMonth'],
      },
    );
    final api = JournalApi(
      Dio(BaseOptions(baseUrl: 'https://api.example.test'))
        ..httpClientAdapter = adapter,
    );

    final response = await api.getCalendarMonth(month: '2026-10');

    expect(response.data, hasLength(1));
    expect(response.data!.single.hasJournal, isTrue);
  });
}

final class _RecordingAdapter implements HttpClientAdapter {
  _RecordingAdapter({required this.responseBody}) : statusCode = 200;

  Object responseBody;
  final int statusCode;
  Object? requestBody;
  String? requestPath;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requestPath = options.path;
    requestBody = null;
    if (requestStream != null) {
      final bytes = await requestStream.fold<BytesBuilder>(
        BytesBuilder(copy: false),
        (builder, chunk) => builder..add(chunk),
      );
      final body = utf8.decode(bytes.takeBytes());
      if (body.isNotEmpty) {
        requestBody = jsonDecode(body);
      }
    }
    return ResponseBody.fromString(
      jsonEncode(responseBody),
      statusCode,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}
