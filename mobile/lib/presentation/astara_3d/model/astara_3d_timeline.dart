import 'package:flutter/widgets.dart' show Locale;
import 'package:intl/intl.dart' as intl;

import 'package:astara/common/display/astrology_display.dart';
import 'package:astara/domain/astrology/entities/astrology_planet.dart';
import 'package:astara/domain/astrology/entities/chart_life_period.dart';
import 'package:astara/l10n/app_localizations.dart';
import 'package:astara/presentation/astara_3d/model/astara_3d_chart.dart';
import 'package:astara/shared/extensions/datetime_extensions.dart';

/// A point in the renderer's shared, unscaled scene-world coordinates.
final class Astara3dScenePoint {
  const Astara3dScenePoint(this.x, this.y, this.z);

  /// Horizontal ecliptic position in scene-world units.
  final double x;

  /// Vertical position in scene-world units.
  final double y;

  /// Depth position in scene-world units.
  final double z;
}

/// Camera path metadata for one cinematic opening shot.
final class Astara3dCameraShot {
  const Astara3dCameraShot({
    required this.cameraPosition,
    required this.focus,
    this.controlPoint,
    this.durationMilliseconds = 1800,
  });

  /// Camera endpoint for this shot, in scene-world units.
  final Astara3dScenePoint cameraPosition;

  /// Optional quadratic control point in scene-world units; null lets the shot derive its path.
  final Astara3dScenePoint? controlPoint;

  /// Camera look-at point, in scene-world units.
  final Astara3dScenePoint focus;

  /// Duration of this camera move, in milliseconds.
  final int durationMilliseconds;
}

/// Verified source birth moment shown only during its dedicated opening cue.
final class Astara3dBirthMoment {
  const Astara3dBirthMoment({required this.date, required this.time});

  /// Source date string in `YYYY-MM-DD` form.
  final String date;

  /// Source wall-clock time string in `HH:mm:ss` form, without timezone conversion.
  final String time;

  /// UTC carrier for the source wall-clock fields; no timezone conversion occurs.
  DateTime get sourceWallClockDateTime {
    final dateParts = date.split('-');
    final timeParts = time.split(':');
    return DateTime.utc(
      int.parse(dateParts[0]),
      int.parse(dateParts[1]),
      int.parse(dateParts[2]),
      int.parse(timeParts[0]),
      int.parse(timeParts[1]),
      int.parse(timeParts[2]),
    );
  }
}

/// One deterministic shot or caption cue in an Astara 3D film.
enum Astara3dCueKind {
  opening,
  overview,
  body,
  ascendant,
  house,
  aspect,
  lifePeriod,
  closing,
}

/// A single timed visual or subtitle beat.
final class Astara3dTimelineCue {
  const Astara3dTimelineCue({
    required this.id,
    required this.kind,
    required this.startMilliseconds,
    required this.durationMilliseconds,
    required this.caption,
    this.targetId,
    this.cameraShot,
    this.birthMoment,
  });

  /// Stable cue identity for deterministic playback and seeking.
  final String id;

  /// Scene role controlled by this cue.
  final Astara3dCueKind kind;

  /// Scene object to focus, or null for a full-scene cue.
  final String? targetId;

  /// Optional camera move driven by this timed cue.
  final Astara3dCameraShot? cameraShot;

  /// Verified birth data for the opening clock overlay, when available.
  final Astara3dBirthMoment? birthMoment;

  /// Start offset in the timeline, in milliseconds.
  final int startMilliseconds;

  /// Cue length in milliseconds.
  final int durationMilliseconds;

  /// Localized copy based only on the available chart facts.
  final String caption;
}

/// Ordered native-rendered film cues for one chart and reference date.
final class Astara3dTimeline {
  const Astara3dTimeline({
    required this.cues,
    required this.durationMilliseconds,
    required this.openingDurationMilliseconds,
  });

  /// Ordered visual and subtitle beats.
  final List<Astara3dTimelineCue> cues;

  /// Total run time, in milliseconds.
  final int durationMilliseconds;

  /// End of the opening sequence, used by the skip control.
  final int openingDurationMilliseconds;

  /// Builds a repeatable film timeline; [referenceDate] controls period selection.
  factory Astara3dTimeline.create({
    required Astara3dChart chart,
    required DateTime referenceDate,
    required AppLocalizations l10n,
  }) {
    final cues = <Astara3dTimelineCue>[];
    var cursor = 0;

    void append({
      required String id,
      required Astara3dCueKind kind,
      required String caption,
      int? durationMilliseconds,
      String? targetId,
      Astara3dCameraShot? cameraShot,
      Astara3dBirthMoment? birthMoment,
    }) {
      final cueDuration = durationMilliseconds ?? _captionDuration(caption);
      cues.add(
        Astara3dTimelineCue(
          id: id,
          kind: kind,
          targetId: targetId,
          startMilliseconds: cursor,
          durationMilliseconds: cueDuration,
          caption: caption,
          cameraShot: cameraShot,
          birthMoment: birthMoment,
        ),
      );
      cursor += cueDuration;
    }

    final birthMoment = _verifiedBirthMoment(chart);
    append(
      id: 'opening-galaxy',
      kind: Astara3dCueKind.opening,
      caption: l10n.threeDFilmOpeningGalaxy,
      cameraShot: const Astara3dCameraShot(
        cameraPosition: Astara3dScenePoint(0, 8, 64),
        controlPoint: Astara3dScenePoint(5, 13, 44),
        focus: Astara3dScenePoint(0, 0, 0),
      ),
    );
    append(
      id: 'opening-solar-system',
      kind: Astara3dCueKind.opening,
      caption: l10n.threeDFilmOpeningSolarSystem,
      cameraShot: const Astara3dCameraShot(
        cameraPosition: Astara3dScenePoint(0, 5, 17),
        controlPoint: Astara3dScenePoint(0, 10, 35),
        focus: Astara3dScenePoint(0, 0, 0),
      ),
    );
    append(
      id: 'opening-birth-clock',
      kind: Astara3dCueKind.opening,
      caption: birthMoment == null
          ? l10n.threeDFilmBirthMomentUnknown
          : _birthMomentCaption(birthMoment, l10n),
      cameraShot: const Astara3dCameraShot(
        cameraPosition: Astara3dScenePoint(0, 2.5, 7.5),
        controlPoint: Astara3dScenePoint(0, 4, 12),
        focus: Astara3dScenePoint(0, 0, 0),
      ),
      birthMoment: birthMoment,
    );
    append(
      id: 'opening-earth',
      kind: Astara3dCueKind.opening,
      targetId: 'earth-hero',
      caption: l10n.threeDFilmOpeningEarth,
      cameraShot: const Astara3dCameraShot(
        cameraPosition: Astara3dScenePoint(0.95, 0.28, 0.8),
        controlPoint: Astara3dScenePoint(2.4, 1.2, 4.0),
        focus: Astara3dScenePoint(0.1, -0.12, 0),
      ),
    );
    append(
      id: 'opening-zodiac',
      kind: Astara3dCueKind.opening,
      caption: l10n.threeDFilmOpeningZodiac,
      cameraShot: const Astara3dCameraShot(
        cameraPosition: Astara3dScenePoint(0, 6, 16),
        controlPoint: Astara3dScenePoint(3, 8, 12),
        focus: Astara3dScenePoint(0, 0, 0),
      ),
    );
    final openingDurationMilliseconds = cursor;

    append(
      id: 'overview',
      kind: Astara3dCueKind.overview,
      caption: l10n.threeDOverview,
    );

    for (final body in chart.bodies) {
      final planetName = body.planet.displayName(l10n, mode: chart.mode);
      final signName = body.sign.displayNameOrNull(l10n, mode: chart.mode);
      append(
        id: 'body-${body.id}',
        kind: Astara3dCueKind.body,
        targetId: body.id,
        caption: signName == null ? planetName : '$planetName · $signName',
      );
    }

    final ascendantSign = chart.ascendantSign.displayNameOrNull(
      l10n,
      mode: chart.mode,
    );
    if (ascendantSign != null) {
      append(
        id: 'ascendant',
        kind: Astara3dCueKind.ascendant,
        targetId: 'ascendant',
        caption: l10n.rectificationQaResultAscendantLabel(ascendantSign),
      );
    }

    for (final house in chart.houses) {
      final houseLabel = l10n.homeTransitHouseLabel(house.number);
      final signName = house.sign.displayNameOrNull(l10n, mode: chart.mode);
      append(
        id: 'house-${house.id}',
        kind: Astara3dCueKind.house,
        targetId: house.id,
        caption: signName == null ? houseLabel : '$houseLabel · $signName',
      );
    }

    for (final aspect in chart.aspects) {
      final planetName = aspect.sourcePlanet.displayName(
        l10n,
        mode: chart.mode,
      );
      append(
        id: aspect.id,
        kind: Astara3dCueKind.aspect,
        targetId: aspect.id,
        caption: l10n.threeDFilmAspect(
          planetName,
          l10n.homeTransitHouseLabel(aspect.targetHouseNumber),
        ),
      );
    }

    final day = DateTime.utc(
      referenceDate.year,
      referenceDate.month,
      referenceDate.day,
    );
    final periods = List<ChartLifePeriod>.of(chart.lifePeriods)
      ..sort((a, b) {
        final byStart = a.start.compareTo(b.start);
        return byStart != 0 ? byStart : a.id.compareTo(b.id);
      });
    for (final period in periods.where(
      (period) => !period.start.isAfter(day),
    )) {
      ChartLifePeriod? activeSubperiod;
      for (final child in period.children) {
        if (!child.start.isAfter(day) && child.end.isAfter(day)) {
          activeSubperiod = child;
          break;
        }
      }
      final periodLabel = l10n.homeTransitChartPeriod(
        l10n.homeTransitOrbitDetailPeriod,
        period.planet.displayName(l10n, mode: chart.mode),
      );
      final periodStatus = period.end.isAfter(day)
          ? l10n.homeTransitOrbitTimingOngoing
          : l10n.homeTransitOrbitTimingPast;
      final periodEndDate = period.end.subtract(const Duration(days: 1));
      final periodText =
          '$periodStatus · ${_date(period.start, l10n)}–${_date(periodEndDate, l10n)}';
      final subperiodText = activeSubperiod == null
          ? ''
          : ' · ${l10n.homeTransitChartPeriod(l10n.homeTransitChartTier(chart.mode.name, 'antar'), activeSubperiod.planet.displayName(l10n, mode: chart.mode))} · ${_date(activeSubperiod.start, l10n)}–${_date(activeSubperiod.end.subtract(const Duration(days: 1)), l10n)}';
      append(
        id: 'period-${period.id}',
        kind: Astara3dCueKind.lifePeriod,
        targetId: _bodyIdForPlanet(chart, period.planet),
        caption: '$periodLabel · $periodText$subperiodText',
      );
    }

    append(
      id: 'closing',
      kind: Astara3dCueKind.closing,
      caption: l10n.threeDDiscoverHint,
    );

    return Astara3dTimeline(
      cues: List.unmodifiable(cues),
      durationMilliseconds: cursor,
      openingDurationMilliseconds: openingDurationMilliseconds,
    );
  }
}

String? _bodyIdForPlanet(Astara3dChart chart, AstrologyPlanet planet) {
  for (final body in chart.bodies) {
    if (body.planet == planet) return body.id;
  }
  return null;
}

Astara3dBirthMoment? _verifiedBirthMoment(Astara3dChart chart) {
  if (!chart.birthTimeVerified) return null;
  final date = chart.birthDate;
  final time = chart.birthTime;
  if (date == null || time == null) return null;
  final dateMatch = RegExp(r'^(\d{4})-(\d{2})-(\d{2})$').firstMatch(date);
  final timeMatch = RegExp(
    r'^([01]\d|2[0-3]):[0-5]\d:[0-5]\d$',
  ).firstMatch(time);
  if (dateMatch == null || timeMatch == null) return null;
  final year = int.parse(dateMatch.group(1)!);
  final month = int.parse(dateMatch.group(2)!);
  final day = int.parse(dateMatch.group(3)!);
  final parsedDate = DateTime.utc(year, month, day);
  if (parsedDate.year != year ||
      parsedDate.month != month ||
      parsedDate.day != day) {
    return null;
  }
  return Astara3dBirthMoment(date: date, time: time);
}

String _birthMomentCaption(
  Astara3dBirthMoment birthMoment,
  AppLocalizations l10n,
) {
  final dateTime = birthMoment.sourceWallClockDateTime;
  return l10n.threeDFilmBirthMomentConfirmed(
    dateTime.toLongDate(Locale(l10n.localeName)),
    intl.DateFormat.jms(l10n.localeName).format(dateTime),
  );
}

int _captionDuration(String caption) {
  const minimumDurationMilliseconds = 2000;
  const charactersPerSecond = 16;
  final estimated = (caption.length * 1000 / charactersPerSecond).ceil();
  return estimated < minimumDurationMilliseconds
      ? minimumDurationMilliseconds
      : estimated;
}

String _date(DateTime value, AppLocalizations l10n) =>
    value.toLongDate(Locale(l10n.localeName));
