import 'package:flutter/foundation.dart';
import 'package:lifelight/domain/conversation/entities/conversation_transit.dart';

/// What a new conversation is asked about, carried as the draft route's
/// `extra`: the Home transit it starts from, if any, and the passage the
/// question quotes — a transit reading's, or the Calendar's day.
///
/// Held in memory only, like every `extra` here: a deep link or a restored
/// route opens a plain draft.
@immutable
final class ConversationDraftArgs {
  const ConversationDraftArgs({this.transit, this.quote});

  final ConversationTransit? transit;
  final String? quote;
}
