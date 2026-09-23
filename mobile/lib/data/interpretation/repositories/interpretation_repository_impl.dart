import 'package:injectable/injectable.dart';
import 'package:lifelight/core/network/api_exception.dart';
import 'package:lifelight/data/core/api_response_extensions.dart';
import 'package:lifelight/data/interpretation/apis/interpretation_api.dart';
import 'package:lifelight/data/interpretation/datasources/interpretation_stream_data_source.dart';
import 'package:lifelight/data/interpretation/models/requests/interpretation_deep_dive_request.dart';
import 'package:lifelight/data/interpretation/models/responses/interpretation_response.dart';
import 'package:lifelight/domain/auth/entities/user_entity.dart';
import 'package:lifelight/domain/interpretation/entities/interpretation.dart';
import 'package:lifelight/domain/interpretation/entities/interpretation_stream_event.dart';
import 'package:lifelight/domain/interpretation/i_interpretation_repository.dart';
import 'package:lifelight/domain/onboarding/entities/onboarding_options.dart';

/// Backend-backed implementation of the life-map interpretation contract.
@LazySingleton(as: IInterpretationRepository)
class InterpretationRepositoryImpl implements IInterpretationRepository {
  InterpretationRepositoryImpl(this._api, this._streamDataSource)
    : _now = DateTime.now;

  /// Test-only construction hook for deterministic request-date assertions.
  InterpretationRepositoryImpl.withClock(
    this._api,
    this._streamDataSource,
    this._now,
  );

  final InterpretationApi _api;
  final InterpretationStreamDataSource _streamDataSource;
  final DateTime Function() _now;

  @override
  Future<Interpretation> getDeepDive({
    required InterpretationDomain domain,
    required UserEntity user,
  }) async {
    try {
      final request = InterpretationDeepDiveRequest.fromUser(
        domain,
        userEntity: user,
        now: _now(),
      );
      return (await _api.getInterpretation(request)).requireData().toEntity();
    } catch (error, stackTrace) {
      throw ApiException.error(error, stackTrace);
    }
  }

  @override
  Stream<InterpretationStreamEvent> streamDeepDive({
    required InterpretationDomain domain,
    required UserEntity user,
  }) => _streamDataSource.streamInterpretation(
    InterpretationDeepDiveRequest.fromUser(
      domain,
      userEntity: user,
      now: _now(),
    ),
  );
}
