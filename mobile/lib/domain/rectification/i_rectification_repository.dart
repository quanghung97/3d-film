import 'entities/rectification_recommendation.dart';
import 'entities/rectification_session.dart';
import 'entities/rectification_turn_event.dart';
import 'entities/time_window.dart';

/// Backend operations owned by the rectification (Flow E) feature, modelled
/// on `backend/src/modules/rectification/controllers/rectification.controller.ts`.
///
/// `POST /rectification/sessions` is one SSE-streamed endpoint the backend
/// reuses for every turn (first turn and every follow-up answer); this
/// contract exposes that as two business operations instead, since the
/// screening screen and the Q&A screen are distinct callers — a real
/// implementation can still call the same endpoint for both.
abstract interface class IRectificationRepository {
  /// Starts a new session from the screening result (first turn). Exactly
  /// one of [knownTime] / [estimatedWindow] must be supplied.
  Stream<RectificationTurnEvent> startSession({
    String? knownTime,
    TimeWindow? estimatedWindow,
  });

  /// Sends one Q&A answer turn on an existing [sessionId].
  Stream<RectificationTurnEvent> sendAnswer({
    required String sessionId,
    required String message,
  });

  /// Applies [proposedTimeId], unlocking the life map
  /// (`POST /rectification/:id/apply`).
  Future<RectificationSession> apply({
    required String sessionId,
    required String proposedTimeId,
  });

  /// Swaps the applied time to [proposedTimeId], free within the free-swap
  /// window (`POST /rectification/:id/swap`).
  Future<RectificationSession> swap({
    required String sessionId,
    required String proposedTimeId,
  });

  /// Loads the caller's most recent rectification session, or `null` when
  /// none exists yet (`GET /rectification/sessions`, newest-first).
  Future<RectificationSession?> loadCurrentSession();

  /// Loads the entitlement, quota and free-swap facts that decide where a
  /// rectification entry point leads (`GET /rectification/recommended`).
  ///
  /// Reserves nothing: starting a session remains the only call that spends
  /// an allowance, and stays the authority on whether one may begin.
  Future<RectificationRecommendation> loadRecommendation();
}
