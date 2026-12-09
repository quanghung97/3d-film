import 'package:astara/common/widgets/markdown/app_markdown.dart';
import 'package:astara/core/theme/app_colors.dart';
import 'package:astara/core/theme/app_spacing.dart';
import 'package:astara/core/theme/app_typography.dart';
import 'package:astara/presentation/film/film_screen/widgets/film_surface.dart';
import 'package:astara/presentation/film/shared/widgets/film_control.dart';
import 'package:astara/presentation/film/keys/film_key.dart';
import 'package:astara/presentation/film/model/film_ui_state.dart';
import 'package:astara/shared/extensions/datetime_extensions.dart';
import 'package:flutter/material.dart';

class FilmUpcomingPanel extends StatelessWidget {
  const FilmUpcomingPanel({
    required this.state,
    required this.action,
    super.key,
  });
  final FilmUiState state;
  final FilmCommand action;

  @override
  Widget build(BuildContext context) {
    final data = state.data.object('upcoming');
    final card = data.object('card');
    final labels = state.labels;
    final topic = card
        .objects('topics')
        .where((item) => item.text('topicId') == data.text('topicId'))
        .firstOrNull;
    final scenes = card.objects('scenes');
    final playback = data.object('playback');
    final clip = playback.text('state');
    final locale = Localizations.localeOf(context);
    final colors = context.appColors;
    final textStyle = context.textTheme.body.text4Intrinsic.copyWith(
      color: colors.text.base.white,
    );
    final dateStyle = context.textTheme.body.text5Mono.copyWith(
      color: colors.text.base.whiteSecondary,
    );
    final play = FilmControl(
      icon: clip == 'playing' ? Icons.pause : Icons.play_arrow_rounded,
      tooltip: labels.text(clip == 'playing' ? 'pause' : 'play'),
      onTap:
          state.active &&
              scenes.isNotEmpty &&
              !data.flag('sceneLoading') &&
              clip != 'preparing'
          ? () => action(FilmAction.eventPlay)
          : null,
    );
    if (state.focused) {
      return topic != null && scenes.isNotEmpty
          ? play
          : const SizedBox.shrink();
    }
    Widget eventTile(FilmUiData event) {
      final details = [
        if (DateTime.tryParse(event.text('at')) case final DateTime at)
          at.toLocalizedMilestone(locale: locale),
        event.text('timing'),
      ].where((value) => value.isNotEmpty).join(' · ');
      return ListTile(
        key: FilmKey.eventEntry(event.text('id')),
        contentPadding: EdgeInsets.zero,
        title: Text(event.text('title'), style: textStyle),
        subtitle: details.isEmpty ? null : Text(details, style: dateStyle),
        trailing: Icon(Icons.chevron_right, color: colors.text.base.white),
        onTap: () => action(FilmAction.event, event.text('id')),
      );
    }

    return FilmSurface(
      key: FilmKey.upcomingPanel,
      child: SingleChildScrollView(
        key: PageStorageKey(
          card.isEmpty ? 'film.events' : 'film.story.${card.text('title')}',
        ),
        padding: EdgeInsets.fromLTRB(
          AppSpacing.xl,
          AppSpacing.lg,
          AppSpacing.xl,
          AppSpacing.md,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                FilmControl(
                  controlKey: FilmKey.upcomingBack,
                  icon: Icons.chevron_left,
                  tooltip: MaterialLocalizations.of(context).backButtonTooltip,
                  onTap: () => action(FilmAction.upcomingBack),
                ),
                SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Text(
                    card.isEmpty ? labels.text('upcoming') : card.text('title'),
                    style: context.textTheme.title.filmPanel.copyWith(
                      color: colors.text.base.white,
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: AppSpacing.md),
            if (data.flag('loading'))
              Text(labels.text('eventLoading'), style: textStyle)
            else if (data.flag('failed')) ...[
              Text(labels.text('eventFailed'), style: textStyle),
              TextButton(
                onPressed: () => action(FilmAction.upcomingRetry),
                child: Text(labels.text('skyRetry')),
              ),
            ] else if (topic == null) ...[
              if (data.objects('cards').isEmpty)
                Text(labels.text('eventEmpty'), style: textStyle),
              for (final event in data.objects('cards')) eventTile(event),
            ] else ...[
              Wrap(
                spacing: AppSpacing.sm,
                children: [
                  for (final item in card.objects('topics'))
                    ChoiceChip(
                      label: Text(item.text('label')),
                      selected: item.text('topicId') == topic.text('topicId'),
                      onSelected: (_) =>
                          action(FilmAction.topic, item.text('topicId')),
                    ),
                ],
              ),
              SizedBox(height: AppSpacing.md),
              Text(topic.text('title'), style: textStyle),
              SizedBox(height: AppSpacing.sm),
              if (clip == 'playing' && playback.text('caption').isNotEmpty)
                Text(
                  playback.text('caption'),
                  style: textStyle.copyWith(color: const Color(0xFFFFE0AA)),
                )
              else
                AppMarkdown(
                  topic.text('narrative'),
                  surface: AppMarkdownSurface.dark,
                  style: textStyle,
                  incremental: false,
                ),
              SizedBox(height: AppSpacing.md),
              for (final id in ['entry', 'exact', 'exit'])
                if (DateTime.tryParse(
                      card.object('milestones').text('${id}AtUtc'),
                    )
                    case final DateTime at)
                  Text(
                    '${labels.text(id)} · ${at.toLocalizedMilestone(locale: locale)}',
                    style: dateStyle,
                  ),
              if (data.text('locale') == 'en' && locale.languageCode != 'en')
                Text(labels.text('englishStory'), style: dateStyle),
              if (data.flag('sceneLoading') || clip == 'preparing')
                Text(
                  labels.text(clip == 'preparing' ? 'preparing' : 'skyLoading'),
                  style: textStyle,
                ),
              if (data.flag('sceneFailed'))
                Text(labels.text('skyFailed'), style: textStyle),
              if (scenes.isEmpty)
                Text(labels.text('missingScene'), style: textStyle),
              if (topic.flag('canAsk'))
                FilmControl(
                  controlKey: FilmKey.ask,
                  label: labels.text('ask'),
                  gold: true,
                  onTap: state.active ? () => action(FilmAction.ask) : null,
                ),
              if (scenes.isNotEmpty)
                Wrap(
                  spacing: AppSpacing.sm,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    play,
                    for (final scene in scenes)
                      if (scene.text('id') != 'event')
                        TextButton(
                          onPressed: () =>
                              action(FilmAction.eventScene, scene.number('at')),
                          child: Text(scene.text('label')),
                        ),
                  ],
                ),
            ],
          ],
        ),
      ),
    );
  }
}
