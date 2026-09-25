import 'package:flutter/material.dart';
import 'package:lifelight/common/widgets/markdown/app_streaming_markdown.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_spacing.dart';
import 'package:lifelight/core/theme/app_typography.dart';
import 'package:lifelight/presentation/synastry/keys/synastry_key.dart';

/// Which ground [SynastryReadingNarrative] is painted on: the tab's dark
/// ground (the paywalled teaser) or the light parchment overview card the
/// full reading now hosts the narrative inside.
enum SynastryNarrativeSurface { dark, light }

/// The already-generated Synastry narrative, styled for whichever surface it
/// is mounted on.
///
/// Takes the settled text directly rather than a [SynastryTurn] — the widget
/// only ever needed `turn.resultText`, and a single required [resultText]
/// (nullable, since a reading can settle with none) makes "no text supplied"
/// the only ambiguous state, instead of also allowing both a turn and a
/// resultText to be passed with no stated precedence between them. Callers
/// that hold a whole turn pass `turn.resultText` themselves.
class SynastryReadingNarrative extends StatelessWidget {
  const SynastryReadingNarrative({
    required this.resultText,
    this.streamedText,
    this.isStreaming = false,
    this.surface = SynastryNarrativeSurface.dark,
    super.key,
  });

  /// The settled narrative once streaming has finished (or never started).
  final String? resultText;

  /// The narrative revealed so far by the live stream, or null when there is
  /// no stream for this reading (Free teaser, locked, or a dropped stream).
  final String? streamedText;

  /// Whether more deltas can still arrive for [streamedText].
  final bool isStreaming;

  /// The ground this narrative is painted on.
  final SynastryNarrativeSurface surface;

  @override
  Widget build(BuildContext context) {
    // While frames are arriving the stream is the only text there is; once it
    // stops, `resultText` is the authoritative full narrative, so a dropped
    // stream degrades to the whole reading instead of a truncated one.
    final text = isStreaming ? (streamedText ?? '') : (resultText ?? '');

    return AppStreamingMarkdown(
      key: SynastryKey.readingNarrative,
      text: text,
      // Type out only what is still being generated; an already-settled
      // reading is shown at once rather than retyped on every rebuild.
      revealText: isStreaming,
      isStreaming: isStreaming,
      styleSheet: _styleSheet(context),
      // The style sheet only colours the markdown body; the animated
      // "waiting" dots take their own colour, which defaults to white. That
      // is right on the teaser's dark ground and invisible on the parchment,
      // so each surface names its own — as
      // `home_life_map_domain_content.dart` does for the same pattern.
      indicatorColor: _indicatorColor(context),
    );
  }

  /// The animated streaming dots' colour for this surface.
  Color _indicatorColor(BuildContext context) {
    final colors = context.appColors;

    return switch (surface) {
      SynastryNarrativeSurface.dark => colors.text.base.white,
      SynastryNarrativeSurface.light => colors.text.onPrimary,
    };
  }

  MarkdownStyleSheet _styleSheet(BuildContext context) => switch (surface) {
    SynastryNarrativeSurface.dark => _darkStyleSheet(context),
    SynastryNarrativeSurface.light => _lightStyleSheet(context),
  };

  /// The teaser renders on the tab's dark ground, but
  /// [AppStreamingMarkdown]'s default sheet colours text for the light
  /// parchment surface it was built for, which leaves it all but invisible
  /// here. Mirrors `home_life_map_domain_content.dart`'s heading treatment.
  MarkdownStyleSheet _darkStyleSheet(BuildContext context) {
    final colors = context.appColors;
    final body = AppTypography.of(
      context,
    ).body.text4Intrinsic.copyWith(color: colors.text.base.white, height: 1.4);
    final heading = body.copyWith(fontWeight: FontWeight.w600);

    return MarkdownStyleSheet.fromTheme(Theme.of(context)).copyWith(
      p: body,
      h1: heading.copyWith(fontSize: body.fontSize! * 1.15),
      h2: heading.copyWith(fontSize: body.fontSize! * 1.08),
      h3: heading,
      h4: heading,
      h5: heading,
      h6: heading,
      h1Padding: EdgeInsets.only(top: AppSpacing.md, bottom: AppSpacing.xs),
      h2Padding: EdgeInsets.only(top: AppSpacing.md, bottom: AppSpacing.xs),
      h3Padding: EdgeInsets.only(top: AppSpacing.sm, bottom: AppSpacing.xs),
      strong: body.copyWith(fontWeight: FontWeight.w600),
      em: body.copyWith(fontStyle: FontStyle.italic),
      listBullet: body,
    );
  }

  /// The overview card hosts the narrative inside its light parchment
  /// surface, so body text needs to be dark and centered rather than the
  /// teaser's white-on-dark, left-aligned treatment. Modeled on
  /// `home_life_map_domain_content.dart`'s own SSE-into-a-parchment-card
  /// style sheet (same pattern, different body colour/alignment).
  MarkdownStyleSheet _lightStyleSheet(BuildContext context) {
    final colors = context.appColors;
    final body = AppTypography.of(context).body.text4Intrinsic.copyWith(
      color: colors.text.darkBlue.primary,
      height: 1.4,
    );
    final heading = body.copyWith(fontWeight: FontWeight.w600);

    return MarkdownStyleSheet.fromTheme(Theme.of(context)).copyWith(
      p: body,
      textAlign: WrapAlignment.center,
      h1: heading.copyWith(fontSize: body.fontSize! * 1.15),
      h2: heading.copyWith(fontSize: body.fontSize! * 1.08),
      h3: heading,
      h4: heading,
      h5: heading,
      h6: heading,
      h1Padding: EdgeInsets.only(top: AppSpacing.md, bottom: AppSpacing.xs),
      h2Padding: EdgeInsets.only(top: AppSpacing.md, bottom: AppSpacing.xs),
      h3Padding: EdgeInsets.only(top: AppSpacing.sm, bottom: AppSpacing.xs),
      strong: body.copyWith(fontWeight: FontWeight.w600),
      em: body.copyWith(fontStyle: FontStyle.italic),
      listBullet: body,
    );
  }
}
