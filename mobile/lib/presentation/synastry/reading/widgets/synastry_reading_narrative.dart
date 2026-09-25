import 'package:flutter/material.dart';
import 'package:lifelight/common/widgets/markdown/app_streaming_markdown.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_spacing.dart';
import 'package:lifelight/core/theme/app_typography.dart';
import 'package:lifelight/domain/synastry/entities/synastry_turn.dart';
import 'package:lifelight/presentation/synastry/keys/synastry_key.dart';

/// The already-generated Synastry narrative, styled for the dark reading
/// surface used by both access variants.
class SynastryReadingNarrative extends StatelessWidget {
  const SynastryReadingNarrative({
    required this.turn,
    this.streamedText,
    this.isStreaming = false,
    super.key,
  });

  final SynastryTurn turn;

  /// The narrative revealed so far by the live stream, or null when there is
  /// no stream for this reading (Free teaser, locked, or a dropped stream).
  final String? streamedText;

  /// Whether more deltas can still arrive for [streamedText].
  final bool isStreaming;

  @override
  Widget build(BuildContext context) {
    // While frames are arriving the stream is the only text there is; once it
    // stops, `resultText` is the authoritative full narrative, so a dropped
    // stream degrades to the whole reading instead of a truncated one.
    final text = isStreaming ? (streamedText ?? '') : (turn.resultText ?? '');

    return AppStreamingMarkdown(
      key: SynastryKey.readingNarrative,
      text: text,
      // Type out only what is still being generated; an already-settled
      // reading is shown at once rather than retyped on every rebuild.
      revealText: isStreaming,
      isStreaming: isStreaming,
      styleSheet: _styleSheet(context),
    );
  }

  /// The narrative renders on the tab's dark ground, but
  /// [AppStreamingMarkdown]'s default sheet colours text for the light
  /// parchment surface it was built for, which leaves it all but invisible
  /// here. Mirrors `home_life_map_domain_content.dart`'s heading treatment.
  MarkdownStyleSheet _styleSheet(BuildContext context) {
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
}
