import 'dart:math' as math;

import 'package:astara/common/widgets/loading/app_circular_progress.dart';
import 'package:astara/common/widgets/markdown/app_markdown.dart';
import 'package:astara/core/theme/app_colors.dart';
import 'package:astara/core/theme/app_spacing.dart';
import 'package:astara/core/theme/app_typography.dart';
import 'package:astara/gen/assets.gen.dart';
import 'package:astara/l10n/app_localizations.dart';
import 'package:astara/presentation/film/film_screen/widgets/film_surface.dart';
import 'package:astara/presentation/film/keys/film_key.dart';
import 'package:astara/presentation/film/model/film_ui_state.dart';
import 'package:astara/presentation/film/shared/widgets/film_control.dart';
import 'package:astara/shared/extensions/datetime_extensions.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

/// Flutter chrome for the selected TSX event (Figma 3265:30624, 3268:38322).
class FilmEventDetail extends StatefulWidget {
  const FilmEventDetail({
    required this.state,
    required this.action,
    required this.onBack,
    required this.onSettings,
    super.key,
  });

  final FilmUiState? state;
  final FilmCommand action;
  final VoidCallback onBack;
  final VoidCallback onSettings;

  @override
  State<FilmEventDetail> createState() => _FilmEventDetailState();
}

class _FilmEventDetailState extends State<FilmEventDetail> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final data =
        widget.state?.data.object('upcoming') ?? const <String, dynamic>{};
    final card = data.object('card');
    final topics = card.objects('topics').toList();
    final topicId = data.text('topicId');
    final topicIndex = topics.indexWhere(
      (topic) => topic.text('topicId') == topicId,
    );
    final duration = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : const Duration(milliseconds: 340);

    return LayoutBuilder(
      builder: (context, bounds) => Stack(
        children: [
          //* Event Header Section: Back to the feed and Film settings.
          SafeArea(
            bottom: false,
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: context.w(22),
                vertical: context.h(8),
              ),
              child: Row(
                children: [
                  _IconAction(
                    buttonKey: FilmKey.eventDetailBack,
                    asset: 'assets/icons/film_event_back.svg',
                    tooltip: MaterialLocalizations.of(
                      context,
                    ).backButtonTooltip,
                    onTap: widget.onBack,
                    bare: true,
                  ),
                  Expanded(
                    child: Text(
                      l10n.homeUpcomingTitle.toUpperCase(),
                      textAlign: TextAlign.center,
                      style: context.textTheme.body.text4Mono.copyWith(
                        color: context.appColors.text.base.white,
                      ),
                    ),
                  ),
                  _IconAction(
                    asset: 'assets/icons/film_event_settings.svg',
                    tooltip: l10n.filmSettingsTitle,
                    onTap: widget.onSettings,
                  ),
                ],
              ),
            ),
          ),
          //* Event Panel Section: Resizes over the same mounted TSX scene.
          Align(
            alignment: Alignment.bottomCenter,
            child: AnimatedSize(
              key: FilmKey.eventDetail,
              duration: duration,
              curve: Curves.easeInOutCubic,
              alignment: Alignment.bottomCenter,
              child: SizedBox(
                width: bounds.maxWidth,
                height: math.min(
                  context.h(_expanded ? 566 : 294),
                  math.max(
                    0,
                    bounds.maxHeight -
                        MediaQuery.paddingOf(context).top -
                        context.h(72),
                  ),
                ),
                child: topicIndex < 0
                    ? FilmSurface(
                        child: Center(
                          child: data.flag('failed')
                              ? TextButton(
                                  key: FilmKey.eventDetailRetry,
                                  onPressed: () =>
                                      widget.action(FilmAction.upcomingRetry),
                                  child: Text(
                                    l10n.homeUpcomingTransitsLoadFailed,
                                  ),
                                )
                              : AppCircularProgress(size: context.r(24)),
                        ),
                      )
                    : Stack(
                        clipBehavior: Clip.none,
                        children: [
                          Positioned.fill(
                            top: context.h(12),
                            child: FilmSurface(
                              child: _EventContent(
                                card: card,
                                data: data,
                                topics: topics,
                                topicIndex: topicIndex,
                                expanded: _expanded,
                                state: widget.state!,
                                onAction: widget.action,
                              ),
                            ),
                          ),
                          Align(
                            alignment: Alignment.topCenter,
                            heightFactor: 1,
                            child: Semantics(
                              expanded: _expanded,
                              child: IconButton(
                                key: FilmKey.eventDetailToggle,
                                tooltip: _expanded
                                    ? MaterialLocalizations.of(
                                        context,
                                      ).expansionTileExpandedTapHint
                                    : MaterialLocalizations.of(
                                        context,
                                      ).expansionTileCollapsedTapHint,
                                onPressed: () =>
                                    setState(() => _expanded = !_expanded),
                                padding: EdgeInsets.zero,
                                constraints: BoxConstraints.tightFor(
                                  width: context.r(44),
                                  height: context.r(32),
                                ),
                                icon: AnimatedRotation(
                                  turns: _expanded ? 0.5 : 0,
                                  duration: duration,
                                  child:
                                      const SvgGenImage(
                                        'assets/icons/film_event_expand.svg',
                                      ).svg(
                                        width: context.r(24),
                                        height: context.r(24),
                                      ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _EventContent extends StatelessWidget {
  const _EventContent({
    required this.card,
    required this.data,
    required this.topics,
    required this.topicIndex,
    required this.expanded,
    required this.state,
    required this.onAction,
  });

  final FilmUiData card;
  final FilmUiData data;
  final List<FilmUiData> topics;
  final int topicIndex;
  final bool expanded;
  final FilmUiState state;
  final FilmCommand onAction;

  @override
  Widget build(BuildContext context) {
    final topic = topics[topicIndex];
    final labels = state.labels;
    final colors = context.appColors;
    final body = context.textTheme.body;
    final white = colors.text.base.white;
    final gold = colors.text.yellow.primary;
    final date = DateTime.tryParse(card.text('at'));
    final playback = data.object('playback');
    final playing = playback.text('state') == 'playing';
    final canPlay =
        state.active &&
        card.objects('scenes').isNotEmpty &&
        !data.flag('sceneLoading') &&
        playback.text('state') != 'preparing';
    final story = topic.text('narrative');
    final title = card.text('title');
    final caption = playback.text('caption');
    final summary = [
      title,
      if (topic.text('title') != title && topic.text('title').isNotEmpty)
        topic.text('title'),
    ].join(' · ');
    final label = AppLocalizations.of(context)!.homeChatWithPriest;
    final material = MaterialLocalizations.of(context);
    final storyStyle = (expanded ? body.text4Intrinsic : body.text3Intrinsic)
        .copyWith(color: white);

    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(
              context.w(24),
              context.h(24),
              context.w(24),
              AppSpacing.sm,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        date?.toLocalizedEventDateTime(
                              locale: Localizations.localeOf(context),
                            ) ??
                            '',
                        style: body.text5Mono.copyWith(
                          color: colors.text.base.whiteSecondary,
                        ),
                      ),
                    ),
                    _IconAction(
                      buttonKey: FilmKey.eventDetailAsk,
                      asset: 'assets/icons/film_event_message.svg',
                      tooltip: label,
                      onTap: state.active && topic.flag('canAsk')
                          ? () => onAction(FilmAction.ask)
                          : null,
                    ),
                  ],
                ),
                SizedBox(height: AppSpacing.sm),
                Text(
                  expanded ? title : summary,
                  style: (expanded ? body.text2Intrinsic : body.text3Intrinsic)
                      .copyWith(color: white),
                ),
                if (caption.isNotEmpty && playing) ...[
                  SizedBox(height: AppSpacing.sm),
                  Text(caption, style: storyStyle.copyWith(color: gold)),
                ] else if (!expanded) ...[
                  SizedBox(height: AppSpacing.xs),
                  Text(
                    topic.text('narrative').split('\n\n').first,
                    maxLines: 4,
                    overflow: TextOverflow.ellipsis,
                    style: storyStyle,
                  ),
                ],
                if (expanded) ...[
                  SizedBox(height: AppSpacing.md),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        for (final item in topics)
                          TextButton(
                            onPressed: () => onAction(
                              FilmAction.topic,
                              item.text('topicId'),
                            ),
                            style: TextButton.styleFrom(foregroundColor: white),
                            child: Text(
                              item.text('label'),
                              style: body.text5Mono.copyWith(
                                color: item == topic
                                    ? white
                                    : colors.text.base.whiteSecondary,
                                decoration: item == topic
                                    ? TextDecoration.underline
                                    : null,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                  SizedBox(height: AppSpacing.md),
                  AppMarkdown(
                    story,
                    key: FilmKey.eventDetailStory,
                    surface: AppMarkdownSurface.dark,
                    style: storyStyle,
                    incremental: false,
                  ),
                ],
                if (data.flag('sceneFailed'))
                  Text(labels.text('skyFailed'), style: storyStyle)
                else if (card.objects('scenes').isEmpty)
                  Text(labels.text('missingScene'), style: storyStyle),
              ],
            ),
          ),
        ),
        Padding(
          padding: EdgeInsets.fromLTRB(
            context.w(24),
            AppSpacing.sm,
            context.w(24),
            AppSpacing.xs,
          ),
          child: Row(
            children: [
              if (expanded) ...[
                FilmControl(
                  icon: Icons.chevron_left,
                  tooltip: material.previousPageTooltip,
                  onTap: topicIndex > 0
                      ? () => onAction(
                          FilmAction.topic,
                          topics[topicIndex - 1].text('topicId'),
                        )
                      : null,
                ),
                SizedBox(width: AppSpacing.md),
              ],
              Expanded(
                child: OutlinedButton(
                  key: FilmKey.eventDetailPlay,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: gold,
                    disabledForegroundColor: gold.withValues(alpha: 0.48),
                    side: BorderSide(color: gold.withValues(alpha: 0.7)),
                    minimumSize: Size(0, context.h(44)),
                    backgroundColor: const Color(0x55382A16),
                  ),
                  onPressed: canPlay
                      ? () => onAction(FilmAction.eventPlay)
                      : null,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (playing)
                        Icon(Icons.pause, size: context.r(20))
                      else
                        const SvgGenImage(
                          'assets/icons/film_event_play.svg',
                        ).svg(
                          width: context.r(15),
                          height: context.r(16),
                          colorFilter: ColorFilter.mode(gold, BlendMode.srcIn),
                        ),
                      SizedBox(width: AppSpacing.sm),
                      Flexible(
                        child: Text(
                          playing
                              ? labels.text('pause')
                              : AppLocalizations.of(context)!.homeUpcomingPlay,
                          style: body.text3Intrinsic.copyWith(
                            color: canPlay
                                ? gold
                                : gold.withValues(alpha: 0.48),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              if (expanded) ...[
                SizedBox(width: AppSpacing.md),
                FilmControl(
                  icon: Icons.chevron_right,
                  tooltip: material.nextPageTooltip,
                  onTap: topicIndex < topics.length - 1
                      ? () => onAction(
                          FilmAction.topic,
                          topics[topicIndex + 1].text('topicId'),
                        )
                      : null,
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _IconAction extends StatelessWidget {
  const _IconAction({
    required this.asset,
    required this.tooltip,
    required this.onTap,
    this.buttonKey,
    this.bare = false,
  });

  final String asset;
  final String tooltip;
  final VoidCallback? onTap;
  final Key? buttonKey;
  final bool bare;

  @override
  Widget build(BuildContext context) => IconButton(
    key: buttonKey,
    tooltip: tooltip,
    onPressed: onTap,
    padding: EdgeInsets.zero,
    icon: DecoratedBox(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: bare
            ? null
            : const LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0x44FFFFFF), Color(0x08FFFFFF)],
              ),
      ),
      child: SizedBox.square(
        dimension: context.r(32),
        child: Center(
          child: SvgGenImage(
            asset,
          ).svg(width: context.r(24), height: context.r(24)),
        ),
      ),
    ),
  );
}
