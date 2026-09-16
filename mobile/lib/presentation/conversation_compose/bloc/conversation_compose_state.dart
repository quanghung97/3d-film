import 'package:flutter/foundation.dart';
import 'package:lifelight/core/bloc/app_bloc_status.dart';
import 'package:lifelight/core/network/api_exception.dart';
import 'package:lifelight/domain/conversation/entities/send_message_result.dart';

/// One-shot presentation effect emitted by a Conversation submission.
enum ConversationComposeOutcome { locationUnavailable, success }

/// Immutable render and effect state for the route-scoped composer.
@immutable
final class ConversationComposeState {
  /// Creates the initial composer state.
  const ConversationComposeState({
    this.status = AppBlocStatus.initial,
    this.outcome,
    this.error,
    this.result,
    this.clientMessageId,
  });

  /// Current asynchronous submission phase.
  final AppBlocStatus status;

  /// One-shot accepted or location-unavailable presentation outcome.
  final ConversationComposeOutcome? outcome;

  /// Typed API failure retained for localized presentation.
  final ApiException? error;

  /// Accepted server result when [outcome] is [ConversationComposeOutcome.success].
  final SendMessageResult? result;

  /// Id used by the most recent logical submission, when one was allocated.
  final String? clientMessageId;

  /// Whether a location lookup or POST is currently in flight.
  bool get isSubmitting => status.isLoading;

  /// Creates an immutable state with selected fields replaced.
  ConversationComposeState copyWith({
    AppBlocStatus? status,
    Object? outcome = _unset,
    Object? error = _unset,
    Object? result = _unset,
    Object? clientMessageId = _unset,
  }) => ConversationComposeState(
    status: status ?? this.status,
    outcome: identical(outcome, _unset)
        ? this.outcome
        : outcome as ConversationComposeOutcome?,
    error: identical(error, _unset) ? this.error : error as ApiException?,
    result: identical(result, _unset)
        ? this.result
        : result as SendMessageResult?,
    clientMessageId: identical(clientMessageId, _unset)
        ? this.clientMessageId
        : clientMessageId as String?,
  );

  @override
  bool operator ==(Object other) =>
      other is ConversationComposeState &&
      other.status == status &&
      other.outcome == outcome &&
      other.error == error &&
      other.result == result &&
      other.clientMessageId == clientMessageId;

  @override
  int get hashCode =>
      Object.hash(status, outcome, error, result, clientMessageId);
}

const _unset = Object();
