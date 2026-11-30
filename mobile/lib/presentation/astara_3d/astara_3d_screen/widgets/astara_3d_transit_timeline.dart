import 'package:astara/core/theme/app_colors.dart';
import 'package:astara/core/theme/app_spacing.dart';
import 'package:astara/core/theme/app_typography.dart';
import 'package:astara/l10n/app_localizations.dart';
import 'package:astara/presentation/astara_3d/keys/astara_3d_key.dart';
import 'package:astara/presentation/astara_3d/model/astara_3d_transit_playback.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:intl/intl.dart' as intl;

/// Controls playback of the demo's daily UTC transit snapshots.
class Astara3dTransitTimeline extends StatelessWidget {
  const Astara3dTransitTimeline({
    required this.playback,
    required this.onClose,
    super.key,
  });

  final Astara3dTransitPlayback playback;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    ScreenUtilPlus.of(context);
    final l10n = AppLocalizations.of(context)!;
    final colors = context.appColors;
    final foreground = colors.text.base.white;
    final typography = context.textTheme;
    final dateFormat = intl.DateFormat.yMMMd(l10n.localeName).add_Hm();
    final start = playback.snapshots.start!;
    final end = playback.snapshots.end!;
    final totalMicros = end.difference(start).inMicroseconds;

    return AnimatedBuilder(
      animation: playback,
      builder: (context, _) {
        final position = playback.position;
        final progress = totalMicros == 0
            ? 0.0
            : (position.difference(start).inMicroseconds / totalMicros).clamp(
                0.0,
                1.0,
              );
        return SafeArea(
          child: SingleChildScrollView(
            key: Astara3dKey.transitTimelinePanel,
            padding: EdgeInsets.fromLTRB(
              AppSpacing.lg,
              AppSpacing.sm,
              AppSpacing.lg,
              AppSpacing.lg,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        l10n.homeTransitOrbitLabel,
                        style: typography.body.text4Medium.copyWith(
                          color: foreground,
                        ),
                      ),
                    ),
                    IconButton(
                      key: Astara3dKey.transitTimelineClose,
                      tooltip: MaterialLocalizations.of(
                        context,
                      ).closeButtonTooltip,
                      onPressed: onClose,
                      color: foreground,
                      icon: Icon(Icons.close, size: 20.r),
                    ),
                  ],
                ),
                Text(
                  '${dateFormat.format(position)} UTC',
                  style: typography.body.text4Intrinsic.copyWith(
                    color: foreground,
                  ),
                ),
                Slider(
                  key: Astara3dKey.transitTimelineSeek,
                  value: progress,
                  onChanged: totalMicros == 0
                      ? null
                      : (value) => playback.seek(
                          start.add(
                            Duration(
                              microseconds: (value * totalMicros).round(),
                            ),
                          ),
                        ),
                  semanticFormatterCallback: (value) =>
                      '${dateFormat.format(start.add(Duration(microseconds: (value * totalMicros).round())))} UTC',
                ),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        '${dateFormat.format(start)} UTC',
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: typography.body.text5Intrinsic.copyWith(
                          color: foreground,
                        ),
                      ),
                    ),
                    Expanded(
                      child: Text(
                        '${dateFormat.format(end)} UTC',
                        textAlign: TextAlign.end,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: typography.body.text5Intrinsic.copyWith(
                          color: foreground,
                        ),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: AppSpacing.sm),
                Row(
                  children: [
                    IconButton.filled(
                      key: Astara3dKey.transitTimelinePlayPause,
                      tooltip: playback.playing
                          ? l10n.threeDPause
                          : l10n.threeDPlay,
                      onPressed: playback.playing
                          ? playback.pause
                          : playback.play,
                      icon: Icon(
                        playback.playing ? Icons.pause : Icons.play_arrow,
                      ),
                    ),
                    SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: PopupMenuButton<int>(
                        key: Astara3dKey.transitTimelineSpeed,
                        tooltip:
                            '${l10n.chartCycleDays(playback.daysPerSecond)} / s',
                        onSelected: playback.setSpeed,
                        itemBuilder: (context) => [
                          for (final speed in const [1, 7, 30])
                            PopupMenuItem<int>(
                              key: Astara3dKey.transitTimelineSpeedOption(
                                speed,
                              ),
                              value: speed,
                              child: Text('${l10n.chartCycleDays(speed)} / s'),
                            ),
                        ],
                        child: Padding(
                          padding: EdgeInsets.all(AppSpacing.sm),
                          child: Text(
                            '${l10n.chartCycleDays(playback.daysPerSecond)} / s',
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: typography.body.text4Intrinsic.copyWith(
                              color: foreground,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
