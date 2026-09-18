import 'package:flutter/foundation.dart';

/// User intents handled by the Conversation composer.
@immutable
sealed class ConversationComposeEvent {
  const ConversationComposeEvent();

  /// Requests submission of the current question text.
  const factory ConversationComposeEvent.submitted(String message) =
      ConversationComposeSubmitted;
}

/// Submission intent carrying the text currently entered by the user.
@immutable
final class ConversationComposeSubmitted extends ConversationComposeEvent {
  /// Creates a submission intent.
  const ConversationComposeSubmitted(this.message);

  /// Text to normalize and submit.
  final String message;

  @override
  bool operator ==(Object other) =>
      other is ConversationComposeSubmitted && other.message == message;

  @override
  int get hashCode => Object.hash(runtimeType, message);
}
