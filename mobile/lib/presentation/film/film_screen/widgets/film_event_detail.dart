import 'dart:math' as math;

import 'package:astara/common/widgets/shimmer/app_text_shimmer.dart';
import 'package:astara/common/widgets/markdown/app_markdown.dart';
import 'package:astara/core/theme/app_colors.dart';
import 'package:astara/core/theme/app_radius.dart';
import 'package:astara/core/theme/app_spacing.dart';
import 'package:astara/core/theme/app_typography.dart';
import 'package:astara/gen/assets.gen.dart';
import 'package:astara/l10n/app_localizations.dart';
import 'package:astara/presentation/film/film_screen/widgets/film_surface.dart';
import 'package:astara/presentation/film/keys/film_key.dart';
import 'package:astara/presentation/film/model/film_ui_state.dart';
import 'package:astara/presentation/film/shared/widgets/film_control.dart';
import 'package:astara/shared/extensions/datetime_extensions.dart';
import 'package:flutter/foundation.dart' show defaultTargetPlatform;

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
    final topInset = MediaQuery.paddingOf(context).top;
    final toolbarOffset = defaultTargetPlatform == TargetPlatform.iOS
        ? math.max(0.0, math.min(context.h(3), topInset - context.h(44)))
        : 0.0;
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
              padding: EdgeInsetsDirectional.fromSTEB(
                context.w(22),
                context.h(8) - toolbarOffset,
                context.w(10),
                0,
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
                    header: true,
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
                    header: true,
                    smallIcon: true,
                  ),
                ],
              ),
            ),
          ),
          //* Event Panel Section: Resizes over the same mounted TSX scene.
          Align(
            alignment: Alignment.bottomCenter,
            child: TweenAnimationBuilder<double>(
              duration: duration,
              curve: Curves.easeInOutCubic,
              tween: Tween<double>(end: context.h(_expanded ? 578 : 306)),
              builder: (context, height, child) => SizedBox(
                key: FilmKey.eventDetail,
                width: bounds.maxWidth,
                height: math.min(
                  height,
                  math.max(
                    0,
                    bounds.maxHeight -
                        MediaQuery.paddingOf(context).top -
                        context.h(72),
                  ),
                ),
                child: child,
              ),
              child: topicIndex < 0
                  ? FilmSurface(
                      decorationKey: FilmKey.eventDetailSurface,
                      topBorderOnly: true,
                      child: Align(
                        alignment: Alignment.topCenter,
                        child: data.flag('failed')
                            ? TextButton(
                                key: FilmKey.eventDetailRetry,
                                onPressed: () =>
                                    widget.action(FilmAction.upcomingRetry),
                                child: Text(
                                  l10n.homeUpcomingTransitsLoadFailed,
                                ),
                              )
                            : Padding(
                                padding: EdgeInsetsDirectional.only(
                                  start: context.w(24),
                                  top: context.h(36),
                                ),
                                child: AppLinesShimmer(
                                  key: FilmKey.eventDetailShimmer,
                                  widthFactors: const [0.4, 1, 0.9, 0.6],
                                  lineHeight: context.h(24),
                                ),
                              ),
                      ),
                    )
                  : Stack(
                      clipBehavior: Clip.none,
                      children: [
                        Positioned.fill(
                          top: context.h(12),
                          child: FilmSurface(
                            decorationKey: FilmKey.eventDetailSurface,
                            safeBottom: false,
                            topBorderOnly: true,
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
                              icon: Transform.translate(
                                offset: Offset(0, -context.h(11)),
                                child: AnimatedRotation(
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
                        ),
                      ],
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
        playback.text('state') != 'loading' &&
        playback.text('state') != 'preparing';
    final loading = playback.text('state') == 'loading';
    final story = topic.text('narrative');
    final title = card.text('title');
    final caption = playback.text('caption');
    final lead = story.split('\n\n').first.trim();
    final summary = topic.text('title').trim();
    final preview = lead.isEmpty && summary != title ? summary : lead;
    final separator = title.endsWith(':') || title.endsWith('.') ? ' ' : ': ';
    final condensed = preview.isEmpty || preview.startsWith(title)
        ? (preview.isEmpty ? title : preview)
        : '$title$separator$preview';
    final label = AppLocalizations.of(context)!.homeChatWithPriest;
    final material = MaterialLocalizations.of(context);
    final storyStyle = (expanded ? body.text4Intrinsic : body.text3Intrinsic)
        .copyWith(color: white);

    final bottom = MediaQuery.viewPaddingOf(context).bottom;
    final reserved = defaultTargetPlatform == TargetPlatform.iOS
        ? bottom - context.h(16)
        : bottom;
    return Stack(
      fit: StackFit.expand,
      children: [
        SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(
            context.w(24),
            context.h(24),
            0,
            context.h(100) + math.max(0, reserved - context.h(19)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: EdgeInsetsDirectional.only(end: context.w(24)),
                child: Row(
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
              ),
              SizedBox(height: context.h(12)),
              if (expanded) ...[
                Padding(
                  padding: EdgeInsetsDirectional.only(end: context.w(24)),
                  child: loading
                      ? AppTextShimmer(text: title, style: body.text2Intrinsic)
                      : Text(
                          title,
                          style: body.text2Intrinsic.copyWith(color: white),
                        ),
                ),
                SizedBox(height: context.h(24)),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    spacing: context.w(4),
                    children: [
                      for (final item in topics)
                        _TopicTab(
                          controlKey: FilmKey.eventDetailTopic(
                            item.text('topicId'),
                          ),
                          label: item.text('label'),
                          selected: item == topic,
                          onTap: () =>
                              onAction(FilmAction.topic, item.text('topicId')),
                        ),
                    ],
                  ),
                ),
                SizedBox(height: context.h(24)),
                Padding(
                  padding: EdgeInsetsDirectional.only(end: context.w(24)),
                  child: loading
                      ? AppTextShimmer(
                          key: FilmKey.eventDetailShimmer,
                          text: story,
                          style: storyStyle,
                        )
                      : AppMarkdown(
                          story,
                          key: FilmKey.eventDetailStory,
                          surface: AppMarkdownSurface.dark,
                          style: storyStyle,
                          incremental: false,
                        ),
                ),
              ] else if (!playing || caption.isEmpty)
                Padding(
                  padding: EdgeInsetsDirectional.only(end: context.w(24)),
                  child: loading
                      ? AppTextShimmer(
                          key: FilmKey.eventDetailShimmer,
                          text: condensed,
                          style: storyStyle,
                        )
                      : AppMarkdown(
                          condensed,
                          key: FilmKey.eventDetailPreview,
                          surface: AppMarkdownSurface.dark,
                          style: storyStyle,
                          incremental: false,
                        ),
                ),
              if (caption.isNotEmpty && playing)
                Padding(
                  padding: EdgeInsetsDirectional.only(end: context.w(24)),
                  child: Text(caption, style: storyStyle.copyWith(color: gold)),
                ),
              if (data.flag('sceneFailed'))
                Text(labels.text('skyFailed'), style: storyStyle)
              else if (card.objects('scenes').isEmpty)
                Text(labels.text('missingScene'), style: storyStyle),
            ],
          ),
        ),
        Align(
          alignment: Alignment.bottomCenter,
          child: DecoratedBox(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Colors.transparent, Color(0xFF1C1C1C)],
                stops: [0.03, 0.75],
              ),
            ),
            child: Padding(
              padding: EdgeInsets.fromLTRB(
                context.w(24),
                context.h(32),
                context.w(24),
                math.max(context.h(expanded ? 19 : 25), reserved),
              ),
              child: Row(
                children: [
                  if (expanded) ...[
                    _TopicArrow(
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
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(AppRadius.full),
                        gradient: const LinearGradient(
                          begin: Alignment.bottomLeft,
                          end: Alignment.topRight,
                          colors: [
                            Color(0xD9594D3E),
                            Color(0xAA221E1B),
                            Color(0xE606080C),
                          ],
                          stops: [0, 0.5, 1],
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0x38E18C3A),
                            blurRadius: context.r(16),
                            offset: Offset(-context.w(4), context.h(4)),
                          ),
                        ],
                      ),
                      child: OutlinedButton(
                        key: FilmKey.eventDetailPlay,
                        style: OutlinedButton.styleFrom(
                          foregroundColor: gold,
                          disabledForegroundColor: gold.withValues(alpha: 0.48),
                          side: BorderSide(color: gold.withValues(alpha: 0.6)),
                          minimumSize: Size(0, context.h(44)),
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          padding: EdgeInsets.symmetric(
                            horizontal: context.w(12),
                            vertical: context.h(6),
                          ),
                          backgroundColor: Colors.transparent,
                          shape: const StadiumBorder(),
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
                                colorFilter: ColorFilter.mode(
                                  gold,
                                  BlendMode.srcIn,
                                ),
                              ),
                            SizedBox(width: AppSpacing.sm),
                            Flexible(
                              child: Text(
                                playing
                                    ? labels.text('pause')
                                    : AppLocalizations.of(
                                        context,
                                      )!.homeUpcomingPlay,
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
                  ),
                  if (expanded) ...[
                    SizedBox(width: AppSpacing.md),
                    _TopicArrow(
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
          ),
        ),
      ],
    );
  }
}

class _TopicTab extends StatelessWidget {
  const _TopicTab({
    required this.controlKey,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final Key controlKey;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final white = context.appColors.text.base.white;
    return Semantics(
      selected: selected,
      child: InkWell(
        key: controlKey,
        onTap: onTap,
        child: Container(
          constraints: BoxConstraints(minHeight: context.h(32)),
          padding: EdgeInsets.symmetric(
            horizontal: context.w(8),
            vertical: context.h(7),
          ),
          decoration: selected
              ? BoxDecoration(
                  border: Border(
                    bottom: BorderSide(
                      width: context.h(4 / 3),
                      color: white.withValues(alpha: 0.7),
                    ),
                  ),
                )
              : null,
          child: Text(
            label,
            style: context.textTheme.body.text5Mono.copyWith(
              color: selected
                  ? white
                  : context.appColors.text.base.whiteSecondary,
            ),
          ),
        ),
      ),
    );
  }
}

class _TopicArrow extends StatelessWidget {
  const _TopicArrow({required this.icon, required this.tooltip, this.onTap});

  final IconData icon;
  final String tooltip;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: context.w(44),
    height: context.h(44),
    child: FilmControl(icon: icon, tooltip: tooltip, onTap: onTap),
  );
}

class _IconAction extends StatelessWidget {
  const _IconAction({
    required this.asset,
    required this.tooltip,
    required this.onTap,
    this.buttonKey,
    this.bare = false,
    this.header = false,
    this.smallIcon = false,
  });

  final String asset;
  final String tooltip;
  final VoidCallback? onTap;
  final Key? buttonKey;
  final bool bare;
  final bool header;
  final bool smallIcon;

  @override
  Widget build(BuildContext context) => IconButton(
    key: buttonKey,
    tooltip: tooltip,
    onPressed: onTap,
    padding: EdgeInsets.zero,
    style: IconButton.styleFrom(
      minimumSize: Size(
        context.w(header ? 48 : 32),
        context.h(header ? 48 : 32),
      ),
      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
    ),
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
          child: SvgGenImage(asset).svg(
            width: context.r(smallIcon ? 16 : 24),
            height: context.r(smallIcon ? 16 : 24),
          ),
        ),
      ),
    ),
  );
}
