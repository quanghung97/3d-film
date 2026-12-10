import 'package:astara/common/widgets/markdown/app_markdown.dart';
import 'package:astara/core/theme/app_colors.dart';
import 'package:astara/core/theme/app_spacing.dart';
import 'package:astara/core/theme/app_typography.dart';
import 'package:astara/l10n/app_localizations.dart';
import 'package:astara/presentation/film/film_screen/widgets/film_surface.dart';
import 'package:astara/presentation/film/shared/widgets/film_control.dart';
import 'package:astara/presentation/film/keys/film_key.dart';
import 'package:astara/presentation/film/model/film_ui_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

/// Overview and narrated reading layouts (Figma 3215:7893, 3225:15302).
class FilmReadingPanel extends StatefulWidget {
  const FilmReadingPanel({
    required this.state,
    required this.action,
    super.key,
  });
  final FilmUiState state;
  final FilmCommand action;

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
      FilmPlayStatus.failed => labels.text('retry'),
      _ => labels.text(status.name),
    };
    final finished = data.flag('finished');
    final play = FilmControl(
      controlKey: FilmKey.play,
      tooltip: !state.playing && statusLabel.isNotEmpty
          ? statusLabel
          : data.text('playLabel'),
      icon: switch (status) {
        FilmPlayStatus.failed => Icons.refresh_rounded,
        FilmPlayStatus.unavailable => Icons.lock_outline_rounded,
        _ => state.playing ? Icons.pause_rounded : Icons.play_arrow_rounded,
      },
      gold: true,
      onTap: !state.active || opening || status == FilmPlayStatus.unavailable
          ? null
          : () => action(
              status == FilmPlayStatus.failed
                  ? FilmAction.retryFilm
                  : finished
                  ? FilmAction.replayFilm
                  : FilmAction.play,
            ),
    );
    if (state.focused || opening || closing) {
      if (opening || (state.focused && overview)) {
        return const SizedBox.shrink();
      }
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          play,
          if (closing && !state.focused) ...[
            SizedBox(width: AppSpacing.sm),
            FilmControl(
              label: l10n.filmViewOverview,
              onTap: () => action(
                finished ? FilmAction.overview : FilmAction.skipClosing,
              ),
            ),
          ],
        ],
      );
    }
    final titleStyle = context.textTheme.title.filmPanel.copyWith(
      color: const Color(0xFFE5E0D4),
    );
    final mono = context.textTheme.body.text5Mono.copyWith(
      color: const Color(0xCCFFFFFF),
    );
    final paragraph = context.textTheme.body.text4Intrinsic.copyWith(
      color: overview ? Colors.white : const Color(0xFFD9D6CF),
    );
    final kicker = overview ? l10n.filmYourSky : copy.text('kicker');
    final caption = copy.text('caption');
    final readingText = copy.text('text');
    final showCaption =
        !_expanded && state.playing && caption.trim().isNotEmpty;
    final gap = SizedBox(height: AppSpacing.md);
    final credits = FilmImageInformation(
      onPressed: () => action(FilmAction.credits),
    );
    return FilmSurface(
      key: overview ? FilmKey.overview : FilmKey.reading,
      child: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            AppSpacing.xl,
            overview ? AppSpacing.xxl : AppSpacing.lg,
            AppSpacing.xl,
            overview ? AppSpacing.xl : AppSpacing.md,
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
                          overview
                              ? l10n.filmOverviewTitle
                              : copy.text('title'),
                          style: titleStyle,
                        ),
                        if (!overview && copy.text('data').isNotEmpty)
                          Text(
                            copy.text('data'),
                            style: context.textTheme.body.text4Mono.copyWith(
                              color: mono.color,
                            ),
                          ),
                      ],
                    ),
                  ),
                  SizedBox(width: AppSpacing.lg),
                  play,
                ],
              ),
              //* Film Copy Section: Gesture guide or the current reading.
              if (overview) ...[
                gap,
                Text(l10n.filmExploreHint, style: paragraph),
              ] else if (showCaption || readingText.trim().isNotEmpty) ...[
                gap,
                GestureDetector(
                  onTap: () {
                    if (!_expanded && !locked) action(FilmAction.holdReading);
                    setState(() => _expanded = !_expanded);
                  },
                  child: showCaption
                      ? Text(
                          caption,
                          key: FilmKey.readingCaption,
                          style: paragraph.copyWith(
                            color: const Color(0xFFFFE0AA),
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
              gap,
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
                    if (!locked) ...[
                      SizedBox(width: AppSpacing.md),
                      FilmControl(
                        icon: Icons.chevron_left,
                        tooltip: labels.text('previous'),
                        onTap: state.active
                            ? () => action(FilmAction.previous)
                            : null,
                      ),
                      SizedBox(width: AppSpacing.md),
                      FilmControl(
                        icon: Icons.chevron_right,
                        tooltip: labels.text('next'),
                        onTap: state.active
                            ? () => action(FilmAction.next)
                            : null,
                      ),
                    ],
                  ],
                ),
              ],
              gap,
              if (overview)
                Center(child: credits)
              else
                Wrap(
                  alignment: WrapAlignment.center,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: AppSpacing.md,
                  children: [
                    if (!locked &&
                        status == FilmPlayStatus.ready &&
                        labels.text('replay').trim().isNotEmpty)
                      TextButton(
                        key: FilmKey.replayReading,
                        style: TextButton.styleFrom(
                          foregroundColor: context.appColors.text.base.white,
                        ),
                        onPressed: () => action(FilmAction.replayReading),
                        child: Text(labels.text('replay')),
                      ),
                    if (copy.flag('paced'))
                      TextButton(
                        onPressed: () => action(FilmAction.speed),
                        child: Text('${data.number('speed') ?? 1}×'),
                      ),
                    credits,
                  ],
                ),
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
      style: context.textTheme.body.filmCredits.copyWith(
        color: const Color(0xFFC6C2B8),
        decoration: TextDecoration.underline,
        decorationColor: const Color(0xFFC6C2B8),
      ),
    ),
  );
}
