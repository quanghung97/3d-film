import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import 'package:astara/app/router/routes.dart';
import 'package:astara/common/display/transit_event_display.dart';
import 'package:astara/core/theme/app_theme_assets.dart';
import 'package:astara/domain/astrology/entities/astrology_mode.dart';
import 'package:astara/domain/conversation/entities/conversation_transit.dart';
import 'package:astara/domain/conversation/entities/create_conversation_input.dart';
import 'package:astara/domain/transit/entities/transit_event.dart';
import 'package:astara/l10n/app_localizations.dart';
import 'package:astara/presentation/nav_conversation/conversation_detail/conversation_draft_args.dart';

/// Shared by Home's live card and a notification's frozen transit reading.
void openTransitConversationDraft(
  BuildContext context,
  TransitEvent event, {
  String? quote,
  String? question,
  AstrologyMode? mode,
}) {
  final suggestion = question ?? event.chatQuestions.firstOrNull;
  context.go(
    Routes.conversationDraft,
    extra: ConversationDraftArgs(
      mode: mode,
      submitImmediately: quote == null && suggestion != null,
      transit: ConversationTransit(
        eventId: event.id,
        title: event.headline(
          AppLocalizations.of(context)!,
          mode ?? context.appThemeAssets.mode,
        ),
        planet: event.planet,
        occursAt: event.occursAt,
        description: event.description,
        astroNote: event.astroNote,
        entryAt: event.narrativeWindow == null ? event.entryAt : event.occursAt,
        exitAt: event.narrativeWindow == null
            ? event.exitAt
            : event.narrativeWindow?.endAtUtc?.toLocal(),
      ),
      quote: quote == null
          ? null
          : CreateConversationInput.quoteFromSelection(quote),
      question: quote == null && suggestion != null
          ? CreateConversationInput.messageFromSuggestion(suggestion)
          : null,
    ),
  );
}
