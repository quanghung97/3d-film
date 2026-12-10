import 'package:astara/core/theme/app_colors.dart';
import 'package:astara/core/theme/app_spacing.dart';
import 'package:astara/core/theme/app_typography.dart';
import 'package:astara/presentation/film/film_screen/widgets/film_surface.dart';
import 'package:astara/presentation/film/shared/widgets/film_control.dart';
import 'package:astara/presentation/film/keys/film_key.dart';
import 'package:astara/presentation/film/model/film_ui_state.dart';
import 'package:astara/shared/extensions/datetime_extensions.dart';
import 'package:flutter/material.dart';

class FilmSkyPanel extends StatefulWidget {
  const FilmSkyPanel({required this.state, required this.action, super.key});
  final FilmUiState state;
  final FilmCommand action;

  @override
  State<FilmSkyPanel> createState() => _FilmSkyPanelState();
}

class _FilmSkyPanelState extends State<FilmSkyPanel> {
  double? _preview;
  bool _options = false;

  Future<void> _chooseTime(DateTime initial) async {
    final day = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(1800),
      lastDate: DateTime(2399, 12, 31),
    );
    if (!mounted || day == null) return;
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(initial),
    );
    if (!mounted || time == null) return;
    final instant = DateTime(
      day.year,
      day.month,
      day.day,
      time.hour,
      time.minute,
    );
    widget.action(FilmAction.skyDate, instant.millisecondsSinceEpoch);
  }

  @override
  Widget build(BuildContext context) {
    final state = widget.state;
    final data = state.data.object('sky');
    final labels = state.labels;
    final range = data.object('range');
    final start = range.number('start')?.toDouble();
    final end = range.number('end')?.toDouble();
    final at = data.number('utcMs')?.toInt();
    final instant = at == null
        ? DateTime.now()
        : DateTime.fromMillisecondsSinceEpoch(at);
    final locale = Localizations.localeOf(context);
    final selected = data.object('detail');
    final playing = data.flag('playing');
    final ready = data.flag('ready');
    final quality = data.text('quality');
    final style = context.textTheme.body.text4Intrinsic.copyWith(
      color: context.appColors.text.base.white,
    );
    final play = FilmControl(
      icon: playing ? Icons.pause : Icons.play_arrow_rounded,
      tooltip: labels.text(playing ? 'skyPause' : 'skyPlay'),
      onTap: ready && state.active
          ? () => widget.action(FilmAction.skyPlay)
          : null,
    );
    if (state.focused) return play;
    return FilmSurface(
      key: FilmKey.skyPanel,
      child: SingleChildScrollView(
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
                Expanded(child: Text(labels.text('skyTimeline'), style: style)),
                FilmControl(
                  header: true,
                  icon: Icons.public,
                  tooltip: labels.text('chart'),
                  onTap: () => widget.action(FilmAction.chart),
                ),
                if (state.data.flag('upcomingEnabled'))
                  FilmControl(
                    header: true,
                    icon: Icons.event_outlined,
                    tooltip: labels.text('upcoming'),
                    onTap: () => widget.action(FilmAction.upcoming),
                  ),
              ],
            ),
            if (selected.isNotEmpty) ...[
              Text(
                "${selected.text('name')} · ${selected.text('sign')} ${selected.number('degree')}° · ${selected.text('motion')}",
                style: style,
              ),
              Text(
                "${labels.text('skyLatitude')} ${selected.text('latitude')}° · ${labels.text('skyDistance')} ${selected.text('distance')} AU",
                style: style,
              ),
            ],
            TextButton(
              onPressed: () => setState(() => _options = !_options),
              child: Text(
                at == null
                    ? labels.text('skyOptions')
                    : instant.toLocalizedMilestone(locale: locale),
              ),
            ),
            if (ready && quality.isNotEmpty) Text(quality, style: style),
            if (ready)
              Row(
                children: [
                  play,
                  if (start != null && end != null && start < end)
                    Expanded(
                      child: Slider(
                        min: start,
                        max: end,
                        value: (_preview ?? at?.toDouble() ?? start).clamp(
                          start,
                          end,
                        ),
                        onChanged: (value) {
                          setState(() => _preview = value);
                          widget.action(FilmAction.skyPreview, value.round());
                        },
                        onChangeEnd: (value) {
                          widget.action(FilmAction.skySeek, value.round());
                          setState(() => _preview = null);
                        },
                      ),
                    )
                  else
                    Expanded(
                      child: TextButton(
                        onPressed: () => widget.action(FilmAction.skyLoad),
                        child: Text(labels.text('skyTimeline')),
                      ),
                    ),
                ],
              ),
            if (_options)
              Wrap(
                spacing: AppSpacing.sm,
                children: [
                  TextButton(
                    onPressed: () => _chooseTime(instant),
                    child: Text(labels.text('skyOptions')),
                  ),
                  TextButton(
                    onPressed: () => widget.action(FilmAction.skyNow),
                    child: Text(labels.text('skyNow')),
                  ),
                  PopupMenuButton<String>(
                    tooltip: labels.text('skyPlanet'),
                    onSelected: (id) => widget.action(
                      FilmAction.skyPlanet,
                      id.isEmpty ? null : id,
                    ),
                    itemBuilder: (_) => [
                      PopupMenuItem(
                        value: '',
                        child: Text(labels.text('skyPlanet')),
                      ),
                      for (final planet in data.objects('planets'))
                        PopupMenuItem(
                          value: planet.text('id'),
                          child: Text(planet.text('title')),
                        ),
                    ],
                    child: Padding(
                      padding: EdgeInsets.all(AppSpacing.md),
                      child: Text(labels.text('skyPlanet'), style: style),
                    ),
                  ),
                ],
              ),
            if (data.flag('loading'))
              Text(labels.text('skyLoading'), style: style),
            if (data.flag('failed')) ...[
              Text(labels.text('skyFailed'), style: style),
              TextButton(
                onPressed: () => widget.action(FilmAction.skyRetry),
                child: Text(labels.text('skyRetry')),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
