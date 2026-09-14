import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/data/core/api_response.dart';
import 'package:lifelight/data/payment/apis/payment_api.dart';
import 'package:lifelight/data/payment/models/requests/store_claim_request.dart';
import 'package:lifelight/domain/payment/entities/payment_state_snapshot_entity.dart';

void main() {
  test('posts the exact Store claim body to the verify route', () async {
    final adapter = _RecordingAdapter(
      responseBody: _envelope({'snapshot': _snapshotBody()}),
    );
    final api = PaymentApi(
      Dio(BaseOptions(baseUrl: 'https://api.example.test'))
        ..httpClientAdapter = adapter,
    );

    final response = await api.verify(
      const StoreClaimRequest(
        provider: StorePaymentProvider.google,
        productRef: StoreProductId.annual,
        receiptData: 'opaque-store-proof',
      ),
    );

    expect(adapter.request?.method, 'POST');
    expect(adapter.request?.path, '/payments/verify');
    expect(adapter.requestBody, {
      'provider': 'google',
      'productRef': 'com.geniport.lifelight.annual',
      'receiptData': 'opaque-store-proof',
    });
    expect(response.data?.snapshot.entitlement.plan, PaymentPlan.pro);
  });

  test('parses cursor pagination metadata from a shared API envelope', () {
    final response = ApiResponse<Map<String, dynamic>>.fromJson({
      'success': true,
      'message': 'OK',
      'data': {},
      'meta': {
        'limit': 20,
        'startCursor': 'first',
        'endCursor': 'last',
        'hasNextPage': true,
        'hasPrevPage': false,
      },
    }, (json) => Map<String, dynamic>.from(json as Map));

    expect(response.meta?.startCursor, 'first');
    expect(response.meta?.endCursor, 'last');
    expect(response.meta?.page, isNull);
    expect(response.meta?.total, isNull);
  });

  test('reads the enveloped entitlement snapshot', () async {
    final adapter = _RecordingAdapter(responseBody: _envelope(_snapshotBody()));
    final api = PaymentApi(
      Dio(BaseOptions(baseUrl: 'https://api.example.test'))
        ..httpClientAdapter = adapter,
    );

    final response = await api.getEntitlement();

    expect(adapter.request?.method, 'GET');
    expect(adapter.request?.path, '/payments/entitlement');
    expect(response.data?.entitlement.plan, PaymentPlan.pro);
    expect(response.data?.subscription, isNull);
  });
}

Map<String, dynamic> _envelope(Object? data) => {
  'success': true,
  'message': 'ok',
  'data': data,
};

Map<String, dynamic> _snapshotBody() => {
  'entitlement': {'plan': 'pro'},
  'subscription': null,
};

final class _RecordingAdapter implements HttpClientAdapter {
  _RecordingAdapter({required this.responseBody});

  final Map<String, dynamic> responseBody;
  RequestOptions? request;
  Object? requestBody;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    request = options;
    if (requestStream != null) {
      final bytes = await requestStream.fold<BytesBuilder>(
        BytesBuilder(copy: false),
        (builder, chunk) => builder..add(chunk),
      );
      requestBody = jsonDecode(utf8.decode(bytes.takeBytes()));
    }
    return ResponseBody.fromString(
      jsonEncode(responseBody),
      200,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}
