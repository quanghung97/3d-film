import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:lifelight/common/widgets/app_blur_unlock_viewport.dart';
import 'package:go_router/go_router.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/app/router/routes.dart';
import 'package:lifelight/common/widgets/button/app_button.dart';
import 'package:lifelight/common/widgets/markdown/app_streaming_markdown_v2.dart';
import 'package:lifelight/common/wrapper/auth_user_wrapper.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_spacing.dart';
import 'package:lifelight/core/theme/app_typography.dart';
import 'package:lifelight/domain/auth/entities/user_entity.dart';
import 'package:lifelight/presentation/synastry/keys/synastry_key.dart';
import 'package:lifelight/shared/utils/app_utils.dart';
import 'package:lifelight_markdown/lifelight_markdown.dart';

/// Which ground [SynastryReadingNarrative] is painted on.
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
    this.surface = SynastryNarrativeSurface.light,
    super.key,
  });

  /// The settled narrative once streaming has finished (or never started).
  final String? resultText;

  /// The narrative revealed so far by the live stream, or null when there is
  /// no stream is being consumed by this presentation, or a stream dropped.
  final String? streamedText;

  /// Whether more deltas can still arrive for [streamedText].
  final bool isStreaming;

  /// The ground this narrative is painted on.
  final SynastryNarrativeSurface surface;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final text = isStreaming ? (streamedText ?? '') : (resultText ?? '');

    final styleSheet = _styleSheet(context);

    return AuthUserWrapper(
      builder: (context, user) {
        final isPro = user.isPro;

        if (isPro) {
          return AppStreamingMarkdownV2(
            key: SynastryKey.readingNarrative,
            text: text,
            surface: surface == SynastryNarrativeSurface.dark
                ? AppMarkdownSurface.dark
                : AppMarkdownSurface.light,
            textAlign: TextAlign.center,
            bodyStyle: _bodyStyle(context),
            revealText: isStreaming,
            isStreaming: isStreaming,
            styleSheet: styleSheet,
            indicatorColor: _indicatorColor(context),
          );
        }

        final parts = AppUtils.splitFromStrongBlockOfMarkdown(
          text,
          occurrence: 2,
        );

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AppStreamingMarkdownV2(
              key: SynastryKey.readingNarrative,
              text: parts.visible,
              surface: surface == SynastryNarrativeSurface.dark
                  ? AppMarkdownSurface.dark
                  : AppMarkdownSurface.light,
              textAlign: TextAlign.center,
              bodyStyle: _bodyStyle(context),
              revealText: isStreaming && parts.blurred == null,
              isStreaming: isStreaming && parts.blurred == null,
              styleSheet: styleSheet,
              indicatorColor: _indicatorColor(context),
            ),

            if (parts.blurred case final blurred?)
              AppBlurUnlockRegion(
                key: SynastryKey.readingBlurredContent,
                action: AppButton(
                  buttonKey: SynastryKey.readingUnlockButton,
                  onPressed: () => context.push(Routes.paywall),
                  label: l10n.synastryLockedUnlockButton,
                ),
                child: ClipRect(
                  child: ImageFiltered(
                    imageFilter: ui.ImageFilter.blur(sigmaX: 5, sigmaY: 5),
                    child: IgnorePointer(
                      child: AppStreamingMarkdownV2(
                        text: blurred,
                        surface: surface == SynastryNarrativeSurface.dark
                            ? AppMarkdownSurface.dark
                            : AppMarkdownSurface.light,
                        textAlign: TextAlign.center,
                        bodyStyle: _bodyStyle(context),
                        revealText: false,
                        isStreaming: isStreaming,
                        showStreamingIndicator: false,
                        indicatorColor: _indicatorColor(context),
                        styleSheet: _styleSheet(context),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        );
      },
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

  /// The body colour for this surface: `tx-base-white` on the tab's dark
  /// ground (Figma `2174:29802`), and the dark-blue token on a parchment card.
  Color _bodyColor(BuildContext context) {
    final colors = context.appColors;

    return switch (surface) {
      SynastryNarrativeSurface.dark => colors.text.base.white,
      SynastryNarrativeSurface.light => colors.text.darkBlue.primary,
    };
  }

  TextStyle _bodyStyle(BuildContext context) => AppTypography.of(
    context,
  ).body.text4Intrinsic.copyWith(color: _bodyColor(context), height: 1.4);

  LifelightMarkdownStyleSheet _styleSheet(BuildContext context) {
    final body = _bodyStyle(context);

    final heading = body.copyWith(fontWeight: FontWeight.w600);

    EdgeInsets headingPadding(double top) =>
        EdgeInsets.only(top: top, bottom: AppSpacing.xs);

    return LifelightMarkdownStyleSheet(
      strongStyle: body.bold,
      emphasisStyle: body.copyWith(fontStyle: FontStyle.italic),
      heading: HeadingStyle(
        showDivider: false,
        levelTextStyles: {
          1: heading.copyWith(fontSize: body.fontSize! * 1.28),
          2: heading.copyWith(fontSize: body.fontSize! * 1.18),
          3: heading.copyWith(fontSize: body.fontSize! * 1.10),
          4: heading,
          5: heading,
          6: heading,
        },
        levelPaddings: {
          1: headingPadding(AppSpacing.md),
          2: headingPadding(AppSpacing.md),
          3: headingPadding(AppSpacing.sm),
        },
      ),
      list: ListStyle(bulletColor: body.color, markerTextStyle: body),
    );
  }
}
