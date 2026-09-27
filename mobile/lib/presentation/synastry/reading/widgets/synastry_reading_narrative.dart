import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:go_router/go_router.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/app/router/routes.dart';
import 'package:lifelight/common/widgets/button/app_button.dart';
import 'package:lifelight/common/widgets/markdown/app_streaming_markdown.dart';
import 'package:lifelight/common/wrapper/auth_user_wrapper.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_spacing.dart';
import 'package:lifelight/core/theme/app_typography.dart';
import 'package:lifelight/domain/auth/entities/user_entity.dart';
import 'package:lifelight/presentation/synastry/keys/synastry_key.dart';
import 'package:lifelight/shared/utils/app_utils.dart';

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

    final styleSheet = _lightStyleSheet(context);

    return AuthUserWrapper(
      builder: (context, user) {
        final isPro = user.isPro;

        if (isPro) {
          return AppStreamingMarkdown(
            key: SynastryKey.readingNarrative,
            text: text,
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
            AppStreamingMarkdown(
              key: SynastryKey.readingNarrative,
              text: parts.visible,
              revealText: isStreaming && parts.blurred == null,
              isStreaming: isStreaming && parts.blurred == null,
              styleSheet: styleSheet,
              indicatorColor: _indicatorColor(context),
            ),

            if (parts.blurred case final blurred?)
              ClipRect(
                child: Stack(
                  children: [
                    ImageFiltered(
                      imageFilter: ui.ImageFilter.blur(sigmaX: 5, sigmaY: 5),
                      child: IgnorePointer(
                        child: AppStreamingMarkdown(
                          text: blurred,
                          revealText: false,
                          isStreaming: isStreaming,
                          showStreamingIndicator: false,
                          indicatorColor: _indicatorColor(context),
                        ),
                      ),
                    ),
                    Positioned(
                      top: 32.h,
                      left: 0,
                      right: 0,
                      child: AppButton(
                        onPressed: () {
                          context.push(Routes.paywall);
                        },
                        label: l10n.synastryLockedUnlockButton,
                      ),
                    ),
                  ],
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

  MarkdownStyleSheet _lightStyleSheet(BuildContext context) {
    final colors = context.appColors;

    final body = AppTypography.of(context).body.text4Intrinsic.copyWith(
      color: colors.text.darkBlue.primary,
      height: 1.4,
    );

    final heading = body.copyWith(fontWeight: FontWeight.w600);

    return MarkdownStyleSheet.fromTheme(Theme.of(context)).copyWith(
      p: body,
      textAlign: .center,

      h1: heading.copyWith(fontSize: body.fontSize! * 1.28),
      h2: heading.copyWith(fontSize: body.fontSize! * 1.18),
      h3: heading.copyWith(fontSize: body.fontSize! * 1.10),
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
