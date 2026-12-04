import 'dart:async';

import 'package:astara/data/core/api_response_extensions.dart';
import 'package:astara/data/core/failures/repository_failure_guard.dart';
import 'package:astara/data/film/apis/film_upcoming_api.dart';
import 'package:astara/data/film/models/film_upcoming_response.dart';
import 'package:astara/domain/film/film_upcoming.dart';
import 'package:astara/domain/film/i_film_upcoming_repository.dart';
import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';

@LazySingleton(as: IFilmUpcomingRepository)
final class FilmUpcomingRepository implements IFilmUpcomingRepository {
  FilmUpcomingRepository(this._api);

  final FilmUpcomingApi _api;

  @override
  Stream<FilmUpcoming> read({required int atUtcMs, required String language}) =>
      Stream.multi((controller) {
        final token = CancelToken();
        controller.onCancel = token.cancel;
        unawaited(() async {
          try {
            final result = await guardFailure(
              () async => (await _api.read(
                atUtcMs,
                language,
                token,
              )).requireData().toEntity(atUtcMs),
            );
            if (!token.isCancelled) controller.add(result);
          } catch (error, stack) {
            if (!token.isCancelled) controller.addError(error, stack);
          } finally {
            await controller.close();
          }
        }());
      });
}
