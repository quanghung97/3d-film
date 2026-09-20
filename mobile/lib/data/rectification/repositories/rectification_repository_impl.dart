import 'package:injectable/injectable.dart';
import 'package:lifelight/core/network/api_exception.dart';
import 'package:lifelight/data/auth/datasources/local_auth_session_store.dart';
import 'package:lifelight/data/core/api_response_extensions.dart';
import 'package:lifelight/data/rectification/apis/rectification_api.dart';
import 'package:lifelight/data/rectification/datasources/rectification_stream_data_source.dart';
import 'package:lifelight/data/rectification/models/requests/rectify_turn_request.dart';
import 'package:lifelight/data/rectification/models/requests/select_proposed_time_request.dart';
import 'package:lifelight/data/rectification/models/responses/recommended_rectification_response.dart';
import 'package:lifelight/data/rectification/models/responses/rectification_session_response.dart';
import 'package:lifelight/domain/rectification/entities/rectification_recommendation.dart';
import 'package:lifelight/domain/rectification/entities/rectification_session.dart';
import 'package:lifelight/domain/rectification/entities/rectification_turn_event.dart';
import 'package:lifelight/domain/rectification/entities/time_window.dart';
import 'package:lifelight/domain/rectification/i_rectification_repository.dart';

/// Backend-backed implementation of the rectification repository contract,
/// mirroring `ConversationRepositoryImpl`'s conventions.
@LazySingleton(as: IRectificationRepository)
class RectificationRepositoryImpl implements IRectificationRepository {
  RectificationRepositoryImpl(this._api, this._streamDataSource, this._sessionStore);

  final RectificationApi _api;
  final RectificationStreamDataSource _streamDataSource;
  final LocalAuthSessionStore _sessionStore;

  @override
  Stream<RectificationTurnEvent> startSession({
    String? knownTime,
    TimeWindow? estimatedWindow,
  }) async* {
    final cachedUser = (await _sessionStore.read())?.cachedUser;
    final latitude = cachedUser?.birthLatitude;
    final longitude = cachedUser?.birthLongitude;
    final includeCoordinates = latitude != null && longitude != null;

    yield* _streamDataSource.streamTurn(
      RectifyTurnRequest(
        knownTime: knownTime,
        estimatedWindow: estimatedWindow == null
            ? null
            : {'start': estimatedWindow.start, 'end': estimatedWindow.end},
        birthLatitude: includeCoordinates ? latitude : null,
        birthLongitude: includeCoordinates ? longitude : null,
      ),
    );
  }

  @override
  Stream<RectificationTurnEvent> sendAnswer({
    required String sessionId,
    required String message,
  }) => _streamDataSource.streamTurn(
    RectifyTurnRequest(sessionId: sessionId, message: message),
  );

  @override
  Future<RectificationSession> apply({
    required String sessionId,
    required String proposedTimeId,
  }) async {
    try {
      (await _api.apply(
        sessionId,
        SelectProposedTimeRequest(selectedTimeId: proposedTimeId),
      )).requireData();
      return await _headSession();
    } catch (error, stackTrace) {
      throw ApiException.error(error, stackTrace);
    }
  }

  @override
  Future<RectificationSession> swap({
    required String sessionId,
    required String proposedTimeId,
  }) async {
    try {
      (await _api.swap(
        sessionId,
        SelectProposedTimeRequest(selectedTimeId: proposedTimeId),
      )).requireData();
      return await _headSession();
    } catch (error, stackTrace) {
      throw ApiException.error(error, stackTrace);
    }
  }

  @override
  Future<RectificationRecommendation> loadRecommendation() async {
    try {
      return (await _api.getRecommended()).requireData().toEntity();
    } catch (error, stackTrace) {
      throw ApiException.error(error, stackTrace);
    }
  }

  @override
  Future<RectificationSession?> loadCurrentSession() async {
    try {
      final sessions = (await _api.getSessions()).requireData();
      return sessions.isEmpty ? null : sessions.first.toEntity();
    } catch (error, stackTrace) {
      throw ApiException.error(error, stackTrace);
    }
  }

  /// Backend `apply`/`swap` return a narrow ack, not a full session; both
  /// re-fetch and return the newest session instead.
  Future<RectificationSession> _headSession() async {
    final sessions = (await _api.getSessions()).requireData();
    if (sessions.isEmpty) {
      throw ApiException.customError(
        errorMessage: 'No rectification session found after mutation',
      );
    }
    return sessions.first.toEntity();
  }
}
