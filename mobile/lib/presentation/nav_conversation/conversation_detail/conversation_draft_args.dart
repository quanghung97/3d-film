import 'package:flutter/foundation.dart';
import 'package:astara/domain/astrology/entities/astrology_mode.dart';
import 'package:astara/domain/conversation/entities/conversation_transit.dart';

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
    this.submitImmediately = false,
    this.fromFilm = false,
  });

  final ConversationTransit? transit;
  final String? quote;

  /// Optional prefilled question. It stays editable unless
  /// [submitImmediately] opts the source into sending it as soon as the draft
  /// route, entitlement and foreground-location permission are ready.
  final String? question;

  /// Whether [question] should be submitted once draft, entitlement and
  /// foreground-location permission are ready.
  final bool submitImmediately;

  /// Uses the Film guide while this conversation draft is unsent.
  final bool fromFilm;

  /// The mode a prepared notification question was written for. This draft
  /// keeps that mode when sent without changing the user's preference.
  final AstrologyMode? mode;
}
