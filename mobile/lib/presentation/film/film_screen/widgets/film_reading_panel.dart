import 'dart:math' show max;

import 'package:astara/common/widgets/markdown/app_markdown.dart';
import 'package:astara/core/theme/app_colors.dart';
import 'package:astara/core/theme/app_radius.dart';
import 'package:astara/core/theme/app_spacing.dart';
import 'package:astara/core/theme/app_typography.dart';
import 'package:astara/l10n/app_localizations.dart';
import 'package:astara/presentation/film/film_screen/widgets/film_surface.dart';
import 'package:astara/presentation/film/shared/widgets/film_control.dart';
import 'package:astara/presentation/film/keys/film_key.dart';
import 'package:astara/presentation/film/model/film_ui_state.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

/// Overview and narrated reading layouts (Figma 3215:7893, 3225:15302).
class FilmReadingPanel extends StatefulWidget {
  const FilmReadingPanel({
    required this.state,
    required this.action,
    this.narrationProgress,
    super.key,
  });
  final FilmUiState state;
  final FilmCommand action;

  /// Fraction of narration synthesized on this device while preparing.
  final ValueListenable<double?>? narrationProgress;

  @override
  State<FilmReadingPanel> createState() => _FilmReadingPanelState();
}

class _FilmReadingPanelState extends State<FilmReadingPanel> {
  bool _expanded = false;

  FilmUiState get state => widget.state;
  FilmCommand get action => widget.action;

  @override
  void didUpdateWidget(covariant FilmReadingPanel oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.state.data.object('reading').text('id') !=
        state.data.object('reading').text('id')) {
      _expanded = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final data = state.data;
    final labels = state.labels;
    final copy = data.object('reading');
    final overview = state.view == FilmView.overview;
    final opening = state.view == FilmView.opening;
    final closing = state.view == FilmView.closing;
    final locked = data.flag('locked');
    final status = state.playStatus;
    final statusLabel = switch (status) {
      FilmPlayStatus.ready => '',
      FilmPlayStatus.failed ||
      FilmPlayStatus.voiceFailed => labels.text('retry'),
      _ => labels.text(status.name),
    };
    final finished = data.flag('finished');
    // Pending generation and narration share one waiting presentation.
    final waiting =
        !state.playing &&
        (status == FilmPlayStatus.pending ||
            status == FilmPlayStatus.preparing);
    final play = FilmControl(
      loading: waiting,
      loadingKey: FilmKey.playLoading,
      controlKey: FilmKey.play,
      tooltip: !state.playing && statusLabel.isNotEmpty
          ? statusLabel
          : data.text('playLabel'),
      icon: switch (status) {
        FilmPlayStatus.failed ||
        FilmPlayStatus.voiceFailed => Icons.refresh_rounded,
        FilmPlayStatus.unavailable => Icons.lock_outline_rounded,
        _ => state.playing ? Icons.pause_rounded : Icons.play_arrow_rounded,
      },
      gold: true,
      // Unavailable stays tappable so Film can explain why it cannot play.
      onTap: !state.active || opening
          ? null
          : () => action(switch (status) {
              FilmPlayStatus.failed => FilmAction.retryFilm,
              FilmPlayStatus.voiceFailed => FilmAction.retryNarration,
              _ when finished => FilmAction.replayFilm,
              _ => FilmAction.play,
            }),
    );
    if (state.focused || opening || closing) {
      if (opening || (state.focused && overview)) {
        return const SizedBox.shrink();
      }
      return IntrinsicHeight(
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            play,
            if (closing && !state.focused) ...[
              SizedBox(width: AppSpacing.sm),
              Flexible(
                child: IntrinsicWidth(
                  child: FilmControl(
                    label: l10n.filmViewOverview,
                    onTap: () => action(
                      finished ? FilmAction.overview : FilmAction.skipClosing,
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      );
    }
    final titleStyle = context.textTheme.title.filmPanel.copyWith(
      color: const Color(0xFFE5E0D4),
    );
    final color = context.appColors;
    final mono = context.textTheme.body.text5Mono.copyWith(
      color: color.text.base.whiteSecondary,
    );
    final paragraph = context.textTheme.body.text4Intrinsic.copyWith(
      color: overview ? color.text.base.white : const Color(0xFFD9D6CF),
    );
    final kicker = overview ? l10n.filmYourSky : copy.text('kicker');
    final caption = copy.text('caption');
    final readingText = copy.text('text');
    final planetary = copy.flag('planetary');
    final hasCaption = caption.trim().isNotEmpty;
    final showCaption = !_expanded && hasCaption;
    final gap = SizedBox(height: AppSpacing.md);
    final sectionGap = overview ? gap : SizedBox(height: AppSpacing.xl);
    final credits = FilmImageInformation(
      onPressed: () => action(FilmAction.credits),
    );
    return FilmSurface(
      key: overview ? FilmKey.overview : FilmKey.reading,
      decorationKey: FilmKey.readingSurface,
      topBorderOnly: true,
      safeBottom: false,
      child: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            AppSpacing.xl,
            AppSpacing.xxl,
            AppSpacing.xl,
            max(AppSpacing.xxl, MediaQuery.viewPaddingOf(context).bottom),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              //* Film Title Section: Current reading and playback.
              if (kicker.trim().isNotEmpty) ...[Text(kicker, style: mono), gap],
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          key: FilmKey.readingTitle,
                          overview
                              ? l10n.filmOverviewTitle
                              : copy.text('title'),
                          style: titleStyle,
                        ),
                        if (!overview && copy.text('data').isNotEmpty) ...[
                          SizedBox(height: context.h(2)),
                          Text(
                            copy.text('data'),
                            key: FilmKey.readingPlacement,
                            style: context.textTheme.body.text4Mono.copyWith(
                              color: mono.color,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  SizedBox(width: AppSpacing.md),
                  play,
                ],
              ),
              //* Film Copy Section: Gesture guide or the current reading.
              if (overview) ...[
                gap,
                Text(l10n.filmExploreHint, style: paragraph),
              ] else if (showCaption || readingText.trim().isNotEmpty) ...[
                sectionGap,
                AnimatedSize(
                  alignment: Alignment.topCenter,
                  duration: MediaQuery.disableAnimationsOf(context)
                      ? Duration.zero
                      : const Duration(milliseconds: 240),
                  curve: Curves.easeInOutCubic,
                  child: GestureDetector(
                    onTap: () {
                      if (!_expanded && !locked) action(FilmAction.holdReading);
                      setState(() => _expanded = !_expanded);
                    },
                    child: showCaption
                        ? Text(
                            caption,
                            key: FilmKey.readingCaption,
                            style: paragraph.copyWith(
                              color: AppColors.filmReadingHighlight,
                            ),
                          )
                        : AppMarkdown(
                            readingText,
                            key: ValueKey(copy.text('id')),
                            surface: AppMarkdownSurface.dark,
                            style: paragraph,
                            incremental: false,
                            maxLines: _expanded ? null : 4,
                            overflow: TextOverflow.ellipsis,
                          ),
                  ),
                ),
              ],
              if (overview) ...[
                if (statusLabel.isNotEmpty) ...[
                  gap,
                  Semantics(
                    liveRegion: true,
                    child: Text(
                      statusLabel,
                      key: FilmKey.playStatus,
                      style: paragraph,
                    ),
                  ),
                  if (waiting) ...[
                    SizedBox(height: AppSpacing.sm),
                    _FilmWaitingProgress(
                      narrationProgress: status == FilmPlayStatus.preparing
                          ? widget.narrationProgress
                          : null,
                    ),
                  ],
                ] else if (labels.text('gestures').trim().isNotEmpty) ...[
                  gap,
                  Text(labels.text('gestures').toUpperCase(), style: mono),
                ],
              ],
              if (state.englishFallback &&
                  labels.text('englishStory').isNotEmpty) ...[
                gap,
                Text(
                  labels.text('englishStory'),
                  key: FilmKey.englishFallback,
                  style: paragraph,
                ),
              ],
              sectionGap,
              //* Film Actions Section: Ask and navigate between readings.
              if (overview)
                Row(
                  children: [
                    Expanded(
                      flex: 173,
                      child: FilmControl(
                        label: data.flag('showAspects')
                            ? l10n.filmHideAspect
                            : l10n.filmViewAspect,
                        controlKey: FilmKey.aspectToggle,
                        onTap: state.active && data.flag('hasAspects')
                            ? () => action(FilmAction.aspects)
                            : null,
                      ),
                    ),
                    SizedBox(width: AppSpacing.md),
                    Expanded(
                      flex: 156,
                      child: FilmControl(
                        label: l10n.filmAskNow,
                        gold: true,
                        compactGold: true,
                        controlKey: FilmKey.ask,
                        onTap: state.active
                            ? () => action(FilmAction.ask)
                            : null,
                      ),
                    ),
                  ],
                )
              else ...[
                FilmControl(
                  label: l10n.filmAskNow,
                  gold: true,
                  controlKey: FilmKey.ask,
                  onTap: state.active ? () => action(FilmAction.ask) : null,
                ),
                gap,
                Row(
                  children: [
                    Expanded(
                      child: FilmControl(
                        label: l10n.filmViewOverview,
                        controlKey: FilmKey.viewOverview,
                        onTap: state.active
                            ? () => action(FilmAction.overview)
                            : null,
                      ),
                    ),
                    if (!locked || planetary || hasCaption) ...[
                      SizedBox(width: AppSpacing.md),
                      FilmControl(
                        icon: Icons.chevron_left,
                        tooltip: labels.text('previous'),
                        onTap: state.active && !locked
                            ? () => action(FilmAction.previous)
                            : null,
                      ),
                      SizedBox(width: AppSpacing.md),
                      FilmControl(
                        icon: Icons.chevron_right,
                        controlKey: FilmKey.nextReading,
                        tooltip: labels.text('next'),
                        onTap: state.active && !locked
                            ? () => action(FilmAction.next)
                            : null,
                      ),
                    ],
                  ],
                ),
              ],
              sectionGap,
              Center(child: credits),
            ],
          ),
        ),
      ),
    );
  }
}

class FilmImageInformation extends StatelessWidget {
  const FilmImageInformation({required this.onPressed, super.key});
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => TextButton(
    key: FilmKey.imageInformation,
    onPressed: onPressed,
    style: TextButton.styleFrom(
      minimumSize: Size(0, context.h(26)),
      padding: EdgeInsets.zero,
      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
    ),
    child: Text(
      AppLocalizations.of(context)!.filmImageInformation,
      key: FilmKey.imageInformationLabel,
      style: context.textTheme.body.filmCredits.copyWith(
        color: const Color(0xFFC6C2B8),
        decoration: TextDecoration.underline,
        decorationColor: const Color(0xFFC6C2B8),
      ),
    ),
  );
}

/// Indeterminate while Core generates the Film; determinate once on-device
/// narration reports how many readings are synthesized.
class _FilmWaitingProgress extends StatelessWidget {
  const _FilmWaitingProgress({required this.narrationProgress});

  final ValueListenable<double?>? narrationProgress;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    Widget bar(double? value) => ClipRRect(
      borderRadius: BorderRadius.circular(AppRadius.full),
      child: LinearProgressIndicator(
        key: FilmKey.playProgress,
        minHeight: context.h(2),
        value: value == null || value <= 0 ? null : value.clamp(0.0, 1.0),
        color: colors.text.accent,
        backgroundColor: colors.text.base.white.withValues(alpha: 0.16),
      ),
    );
    final progress = narrationProgress;
    if (progress == null) return bar(null);
    return ValueListenableBuilder<double?>(
      valueListenable: progress,
      builder: (_, value, _) => bar(value),
    );
  }
}
