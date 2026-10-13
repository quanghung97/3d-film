import 'package:flutter/foundation.dart';
import 'package:lifelight/domain/astrology/entities/astrology_mode.dart';
import 'package:lifelight/domain/conversation/entities/conversation_transit.dart';

/// What a new conversation is asked about, carried as the draft route's
/// `extra`: the Home transit it starts from, if any, and the passage the
/// question quotes — a transit reading's, or the Calendar's day.
///
/// Held in memory only, like every `extra` here: a deep link or a restored
/// route opens a plain draft.
@immutable
final class ConversationDraftArgs {
  const ConversationDraftArgs({
    this.transit,
    this.quote,
    this.question,
    this.mode,
  });

  final ConversationTransit? transit;
  final String? quote;

  /// What the composer opens with, for the user to edit or send — never
  /// sent on its own: a Home transit's suggested question when the whole
  /// transit is asked about.
  final String? question;

  /// The mode a prepared notification question was written for. This draft
  /// keeps that mode when sent without changing the user's preference.
  final AstrologyMode? mode;
}
