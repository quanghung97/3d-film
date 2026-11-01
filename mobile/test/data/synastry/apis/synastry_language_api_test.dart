import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:astara/core/i18n/app_language_manager.dart';
import 'package:astara/core/network/accept_language_interceptor.dart';
import 'package:astara/data/synastry/apis/synastry_api.dart';
import 'package:astara/data/synastry/models/requests/create_synastry_turn_request.dart';
import 'package:astara/domain/astrology/entities/astrology_mode.dart';
import 'package:astara/domain/auth/entities/interpretation_preferences.dart';
import 'package:astara/domain/synastry/entities/synastry_turn.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test(
    'Synastry submission sends the current app language on every request',
    () async {
      final language = AppLanguageManager();
      final adapter = _RecordingAdapter();
      final dio = Dio(BaseOptions(baseUrl: 'https://fixture.invalid/api/v1'))
        ..httpClientAdapter = adapter
        ..interceptors.add(AcceptLanguageInterceptor(language));
      addTearDown(dio.close);
      final api = SynastryApi(dio);
      const template = CreateSynastryTurnRequest(
        profileId: 'fixture-partner',
        relationshipIntent: SynastryRelationshipIntent.love,
        readingVoice: ReadingVoiceEnum.warmFriend,
        astrologyMode: AstrologyMode.vedic,
        dashaWindowPreset: SynastryWindowPreset.threeYears,
      );

      for (final code in ['vi', 'en', 'vi']) {
        language.updateLanguage(code);
        final input = template.copyWith(language: code);
        await api.submitTurn(input);
        final request = adapter.requests.last;
        expect(request.uri.path, '/api/v1/synastry');
        expect(request.method, 'POST');
        expect(request.headers['Accept-Language'], code);
        expect(request.data, input.toJson());
        expect((request.data as Map<String, dynamic>)['language'], code);
      }
    },
  );
}

class _RecordingAdapter implements HttpClientAdapter {
  final requests = <RequestOptions>[];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<dynamic>? cancelFuture,
  ) async {
    requests.add(options);
    return ResponseBody.fromString(
      jsonEncode({'success': true, 'message': 'OK', 'data': null}),
      202,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}
