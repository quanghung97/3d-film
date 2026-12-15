import 'dart:async';

import 'package:astara/core/logging/app_talker.dart';
import 'package:astara/core/network/dio_scope.dart';
import 'package:astara/data/core/failures/repository_failure_guard.dart';
import 'package:astara/domain/astrology/entities/astrology_mode.dart';
import 'package:astara/domain/core/failures/app_failure.dart';
import 'package:astara/domain/core/failures/app_failure_reason.dart';
import 'package:astara/domain/film/film_locale.dart';
import 'package:astara/domain/film/film_manifest.dart';
import 'package:astara/domain/film/i_film_repository.dart';
import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';

/// Polls the authenticated Astara bridge using the app's shared Dio client.
@LazySingleton(as: IFilmRepository)
final class FilmRepository implements IFilmRepository {
  FilmRepository(@Named(DioScope.main) this._dio);

  final Dio _dio;

  @override
  Stream<FilmManifest> watch({
    required AstrologyMode mode,
    required String locale,
    bool retry = false,
  }) {
    final language = normalizeFilmLocale(locale);
    return Stream.multi((controller) {
      final cancellation = CancelToken();
      controller.onCancel = cancellation.cancel;

      Future<FilmManifest?> poll(String language, {bool retry = false}) async {
        final elapsed = Stopwatch()..start();
        var restart = retry;
        var notifyWhenReady = true;
        while (!cancellation.isCancelled &&
            elapsed.elapsed < const Duration(minutes: 3)) {
          final response = await _dio.post<Map<String, dynamic>>(
            '/vedic/chart-film',
            data: {
              'locale': language,
              'mode': mode.wireValue,
              if (restart) 'retry': true,
              if (notifyWhenReady) 'notifyWhenReady': true,
            },
            cancelToken: cancellation,
          );
          restart = false;
          notifyWhenReady = false;
          final envelope = response.data;
          final body = envelope?['data'];
          if (envelope?['success'] != true || body is! Map<String, dynamic>) {
            throw const FormatException('Film response is missing data');
          }
          switch (body['status']) {
            case 'ready':
              final FilmManifest manifest;
              try {
                manifest = _decode(body['manifest']);
                // The decoder casts untrusted JSON fields at this boundary.
                // ignore: avoid_catching_errors
              } on TypeError {
                throw const FormatException('Invalid Film manifest field type');
              }
              if (manifest.locale != language || manifest.mode != mode) {
                throw const FormatException('Unexpected Film locale or mode');
              }
              return manifest;
            case 'failed':
              final code = body['errorCode'] == 'FILM_GENERATION_FAILED'
                  ? 'FILM_GENERATION_FAILED'
                  : 'unrecognized or missing code';
              appTalker.warning(
                'Chart Film job failed (${mode.wireValue}/$language, $code)',
              );
              throw const AppFailure(AppFailureReason.filmGenerationFailed);
            case 'pending':
              final delay =
                  (body['retryAfterMs'] is int
                          ? body['retryAfterMs'] as int
                          : 5000)
                      .clamp(100, 12000);
              await Future.any([
                Future<void>.delayed(Duration(milliseconds: delay)),
                cancellation.whenCancel,
              ]);
            default:
              throw const FormatException('Unknown Film status');
          }
        }
        if (!cancellation.isCancelled) {
          throw const AppFailure(AppFailureReason.timeout);
        }
        return null;
      }

      unawaited(() async {
        try {
          await guardFailure(() async {
            try {
              FilmManifest? manifest;
              try {
                manifest = await poll(language, retry: retry);
              } on AppFailure catch (failure) {
                if (language == 'en' ||
                    cancellation.isCancelled ||
                    (failure.reason != AppFailureReason.filmGenerationFailed &&
                        failure.reason != AppFailureReason.timeout)) {
                  rethrow;
                }
                // Reuse an existing English Film. Only an explicit Retry can
                // restart an English job that the server reports as failed.
                try {
                  manifest = await poll('en');
                } on AppFailure catch (fallbackFailure) {
                  if (!retry ||
                      cancellation.isCancelled ||
                      fallbackFailure.reason !=
                          AppFailureReason.filmGenerationFailed) {
                    rethrow;
                  }
                  manifest = await poll('en', retry: true);
                }
              }
              if (manifest != null && !cancellation.isCancelled) {
                controller.add(manifest);
              }
            } on DioException catch (error) {
              final status = error.response?.statusCode;
              if (status == 404 || status == 412) {
                throw const AppFailure(AppFailureReason.invalidResourceState);
              }
              if (status == 503) {
                appTalker.warning('Chart Film service unavailable (HTTP 503)');
                throw const AppFailure(AppFailureReason.aiUnavailable);
              }
              rethrow;
            } on FormatException catch (error) {
              appTalker.warning(
                'Invalid Chart Film response: ${error.message}',
              );
              throw const AppFailure(AppFailureReason.filmInvalidManifest);
            }
          });
        } catch (error, stack) {
          if (!cancellation.isCancelled) controller.addError(error, stack);
        } finally {
          await controller.close();
        }
      }());
    });
  }
}

FilmManifest _decode(Object? json) {
  if (json is! Map<String, dynamic> ||
      json['status'] != 'committed' ||
      json['openingScene'] != 'OPENING' ||
      json['endingScene'] != 'ENDING') {
    throw const FormatException('Film is not committed');
  }
  final mode = switch (json['mode']) {
    'western' => AstrologyMode.western,
    'vedic' || null => AstrologyMode.vedic,
    _ => throw const FormatException('Invalid Film mode'),
  };
  return FilmManifest(
    filmId: json['filmId'] as String,
    locale: json['locale'] as String,
    mode: mode,
    chartRevision: json['chartRevision'] as String,
    dashaAsOf: json['dashaAsOf'] as String,
    registryVersion: json['registryVersion'] as String,
    policyVersion: json['policyVersion'] as String,
    knowledgeVersion: json['knowledgeVersion'] as String,
    readings: [
      for (final reading
          in (json['readings'] as List).cast<Map<String, dynamic>>())
        FilmManifestReading(
          readingId: reading['readingId'] as String,
          section: reading['section'] as String,
          slot: reading['slot'] as String,
          configurationId: reading['configurationId'] as String,
          sceneType: reading['sceneType'] as String,
          sceneParams: reading['sceneParams'] as Map<String, dynamic>,
          markdown: reading['markdown'] as String,
          evidenceIds: (reading['evidenceIds'] as List).cast<String>(),
        ),
    ],
  );
}
