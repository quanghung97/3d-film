import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:astara/core/theme/app_spacing.dart';
import 'package:astara/l10n/app_localizations.dart';
import 'package:astara/presentation/astara_3d/keys/astara_3d_key.dart';

/// Playback, timeline seek and soundtrack controls for the chart film.
class Astara3dFilmControls extends StatelessWidget {
  const Astara3dFilmControls({
    required this.isPlaying,
    required this.soundEnabled,
    required this.positionMilliseconds,
    required this.durationMilliseconds,
    required this.onToggle,
    required this.onToggleSound,
    required this.onSeek,
    this.compact = false,
    super.key,
  });

  final bool isPlaying;
  final bool soundEnabled;
  final int positionMilliseconds;
  final int durationMilliseconds;
  final VoidCallback onToggle;
  final VoidCallback onToggleSound;
  final ValueChanged<double> onSeek;

  /// Places transport controls and the timeline in one low-profile row.
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final max = math.max(1, durationMilliseconds).toDouble();
    final value = positionMilliseconds.toDouble().clamp(0, max).toDouble();
    final label = isPlaying ? l10n.threeDPause : l10n.threeDPlay;
    final seek = MergeSemantics(
      child: Semantics(
        label: l10n.threeDFilmTimeline,
        child: Slider(
          key: Astara3dKey.seek,
          value: value,
          max: max,
          onChanged: durationMilliseconds > 0 ? onSeek : null,
          semanticFormatterCallback: (value) => l10n.threeDFilmPosition(
            (value / 1000).round(),
            (durationMilliseconds / 1000).round(),
          ),
        ),
      ),
    );
    final playPause = IconButton.filledTonal(
      key: Astara3dKey.playPause,
      tooltip: label,
      onPressed: durationMilliseconds > 0 ? onToggle : null,
      icon: Icon(isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded),
    );
    final sound = IconButton(
      key: Astara3dKey.soundToggle,
      tooltip: soundEnabled ? l10n.threeDSoundOff : l10n.threeDSoundOn,
      onPressed: onToggleSound,
      icon: Icon(
        soundEnabled ? Icons.volume_up_rounded : Icons.volume_off_rounded,
      ),
    );
    if (compact) {
      return Row(
        children: [
          playPause,
          Expanded(child: seek),
          sound,
        ],
      );
    }
    return Column(
      children: [
        seek,
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            playPause,
            SizedBox(width: AppSpacing.md),
            sound,
          ],
        ),
      ],
    );
  }
}
