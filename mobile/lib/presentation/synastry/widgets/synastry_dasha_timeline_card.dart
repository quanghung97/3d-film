import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/common/widgets/app_dialog_bg.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_gradients.dart';
import 'package:lifelight/core/theme/app_spacing.dart';
import 'package:lifelight/core/theme/app_typography.dart';
import 'package:lifelight/domain/synastry/entities/synastry_turn.dart';
import 'package:lifelight/gen/assets.gen.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/synastry/extensions/synastry_dasha_display.dart';
import 'package:lifelight/presentation/synastry/keys/synastry_key.dart';
import 'package:lifelight/presentation/synastry/widgets/mansions_path_detail_sheet.dart';

/// F-07b "Lunar Mansions Path" dasha timeline (Figma `461:9505`, 358 wide):
/// plots [SynastryDashaTimeline.points] on a 3-lane chart spanning
/// [SynastryDashaTimeline.from] to [SynastryDashaTimeline.to].
///
/// The caller only mounts this when `turn.result.dashaTimeline != null` (see
/// `SynastryReadingScreen`), so this widget takes a non-nullable timeline.
///
/// A real timeline does not look like Figma's fixed 2025-2031 sample, so
/// every position below is derived from [timeline] instead of the sample's
/// node coordinates. In particular:
/// - Every year/tag group is plotted as one marker on its own **year tick**,
///   not at a continuous date fraction: Figma `461:9427` places all twelve
///   sample markers on tick centres, and a fraction would leave a marker
///   floating between the labels it belongs to. Markers and the "now"
///   indicator share one slot formula, so both stay in lockstep with the axis
///   row. Multiple periods with the same year and tag share one marker.
/// - A point whose `representativeDate` fails to parse, or whose year has no
///   visible tick (outside `[from, to]`, or thinned out of a long axis), is
///   skipped rather than clamped to an edge: clamping would stack unrelated
///   points on top of each other and misrepresent when they occur.
/// - The "now" indicator marks the active **year tick** below it (Figma
///   `461:9427`: the indicator sits exactly on the active tick's centre), so
///   it is anchored to [SynastryDashaTimeline.anchorDate] — the same field
///   that styles that tick active — rather than to the device clock's
///   continuous `DateTime.now()`. Those are two different coordinate systems
///   (a date fraction across the chart's own width versus a tick index
///   across the axis row's width) that would otherwise drift apart; [years]
///   and the active tick index are computed once here and passed to both
///   [_DashaChart] and [_DashaAxisTicks] so they cannot disagree. The
///   indicator is chrome, not plotted data: it has no position at all
///   (rather than a clamped one) when there is no active tick, i.e. when
///   `anchorDate` fails to parse or its year is not one of the visible
///   ticks.
/// - A marker is centred on its tick. The first and last ticks sit half a
///   slot in from the canvas edges, which leaves room for a 24pt marker to
///   be centred on them without crossing the edge.
/// - `from`/`to` are plain API strings and can be malformed; when either
///   fails to parse, the card still renders its shell (lanes and legend) but
///   without markers, the "now" indicator, or year ticks, since none of
///   those have a well-defined position without a valid window.
/// - `anchorDate` failing to parse only drops the active-year styling; it
///   does not blank the whole axis the way an unparseable `from`/`to` does.
/// - The year axis caps at [_DashaAxisTicks.maxTicks] labels, thinning
///   evenly across a long window so the row of equal-width tick slots never
///   overflows.
class SynastryDashaTimelineCard extends StatelessWidget {
  const SynastryDashaTimelineCard({
    required this.timeline,
    // required this.onPointTap,
    super.key,
  });

  final SynastryDashaTimeline timeline;

  // final ValueChanged<int> onPointTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final typography = context.textTheme;
    final colors = context.appColors;

    final from = DateTime.tryParse(timeline.from);
    final to = DateTime.tryParse(timeline.to);
    final anchor = DateTime.tryParse(timeline.anchorDate);
    // Computed once and shared by the chart (for the "now" indicator) and
    // the axis row (for the tick labels), so they read off the same years
    // and the same active index instead of deriving their own positions —
    // see the class doc.
    final years = (from == null || to == null)
        ? const <int>[]
        : _DashaAxisTicks.visibleYears(from.year, to.year);
    final anchorYearIndex = anchor == null ? -1 : years.indexOf(anchor.year);
    final activeYearIndex = anchorYearIndex < 0 ? null : anchorYearIndex;

    return SizedBox(
      key: SynastryKey.readingDashaTimelineCard,
      // Figma fixes this card's height for its sample data; a real timeline
      // varies, so the card hugs its content instead. The explicit width
      // stretches the background across the row rather than shrink to fit.
      width: double.infinity,
      child: Stack(
        children: [
          const Positioned.fill(child: AppDialogBg(isDarkSynastry: true)),
          Padding(
            padding: EdgeInsets.symmetric(
              horizontal: AppSpacing.lg,
              vertical: 33.r,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  l10n.synastryReadingLunarMansionsHeading,
                  key: SynastryKey.readingDashaTimelineHeading,
                  textAlign: TextAlign.center,
                  style: typography.body.text3Intrinsic.copyWith(
                    color: colors.text.base.white,
                  ),
                ),
                SizedBox(height: AppSpacing.lg),
                _DashaChart(
                  timeline: timeline,
                  activeYearIndex: activeYearIndex,
                  years: years,
                  onPointTap: (group) =>
                      _showDetailSheet(context, points: group.points),
                ),
                SizedBox(height: AppSpacing.lg),
                _DashaAxisTicks(
                  years: years,
                  activeYearIndex: activeYearIndex,
                  onYearTap: (year) => _showDetailSheet(context, year: year),
                ),
                SizedBox(height: AppSpacing.lg),
                _DashaLegend(l10n: l10n),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _showDetailSheet(
    BuildContext context, {
    List<SynastryDashaPoint>? points,
    int? year,
  }) {
    return MansionsPathDetailSheet.show(
      context: context,
      timeline: timeline,
      points: points,
      year: year,
    );
  }
}

class _DashaChart extends StatelessWidget {
  const _DashaChart({
    required this.timeline,
    required this.activeYearIndex,
    required this.years,
    required this.onPointTap,
  });

  final ValueChanged<SynastryDashaPointGroup> onPointTap;

  final SynastryDashaTimeline timeline;

  /// Index of [SynastryDashaTimeline.anchorDate]'s year within the axis
  /// row's visible ticks, or null when there is no active tick (an
  /// unparseable `anchorDate`, or its year thinned out of the ticks) — see
  /// the class doc. Shared with [_DashaAxisTicks] so the "now" indicator
  /// below always marks the same tick the axis styles as active.
  final int? activeYearIndex;

  /// The exact years the axis row is showing (after thinning). Markers and
  /// the "now" indicator both position by slot within this list, so a period
  /// sits on its own year's tick instead of at a continuous date fraction
  /// that drifts away from the label beneath it.
  final List<int> years;

  static const _canvasHeight = 150.0;
  static const _markerSize = 24.0;
  static const _indicatorTop = 28.0;
  static const _indicatorHeight = 122.0;

  static double _laneY(SynastryDashaTag tag) => switch (tag) {
    SynastryDashaTag.supportive => 30,
    SynastryDashaTag.neutral => 74,
    SynastryDashaTag.caution => 118,
  };

  static AssetGenImage _assetFor(SynastryDashaTag tag) => switch (tag) {
    SynastryDashaTag.supportive =>
      Assets.images.synastry.imageSynastryDashaSupportive,
    SynastryDashaTag.neutral =>
      Assets.images.synastry.imageSynastryDashaNeutral,
    SynastryDashaTag.caution =>
      Assets.images.synastry.imageSynastryDashaCaution,
  };

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final from = DateTime.tryParse(timeline.from);
    final to = DateTime.tryParse(timeline.to);
    // An unparseable window has no well-defined position for anything plotted
    // against it, so the chart falls back to bare lanes: no markers, no "now"
    // indicator.
    final hasValidWindow = from != null && to != null;

    // Each year/tag group is plotted on its year's tick, using the same slot
    // geometry the axis row and the "now" indicator use. Positioning by a
    // continuous date fraction instead would leave a marker floating between
    // the labels it belongs to — Figma `461:9427` places all twelve sample
    // markers on tick centres.
    final markers = <(SynastryDashaPointGroup, int)>[];
    if (hasValidWindow) {
      for (final group in timeline.markerGroups) {
        // A year absent from `years` is either outside the window or was
        // thinned out of the axis; either way it has no tick to sit on, so
        // it is skipped rather than drawn at an unrelated position.
        final slot = years.indexOf(group.year);
        if (slot < 0) {
          continue;
        }
        markers.add((group, slot));
      }
    }

    return SizedBox(
      key: SynastryKey.readingDashaTimelineCanvas,
      width: double.infinity,
      height: _canvasHeight.r,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final width = constraints.maxWidth;
          final markerSize = _markerSize.r;
          // Each year tick divides the axis row's full width (this canvas's
          // own width — see the class doc) into `years.length` equal slots
          // and centres itself in its slot. `_DashaAxisTicks` lays out ticks
          // the same way, so markers and the "now" indicator both stay in
          // lockstep with the labels instead of computing their own,
          // possibly-drifting positions.
          double centerXOfSlot(int slot) => (slot + 0.5) / years.length * width;

          final activeYearIndex = this.activeYearIndex;
          final indicatorX = activeYearIndex == null
              ? null
              : centerXOfSlot(activeYearIndex);

          return Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned.fill(
                child: CustomPaint(
                  painter: _DashaChartPainter(
                    laneYs: const [30.0, 74.0, 118.0].map((y) => y.r).toList(),
                    laneColor: colors.border.secondary,
                    lineWidth: 1.r,
                    dashWidth: 4.r,
                    dashGap: 4.r,
                    indicatorGradient: AppGradients.subtleCardBorder,
                    indicatorX: indicatorX,
                    indicatorTop: _indicatorTop.r,
                    indicatorHeight: _indicatorHeight.r,
                  ),
                ),
              ),
              for (final (group, slot) in markers)
                Positioned(
                  left: centerXOfSlot(slot) - (markerSize / 2),
                  top: _laneY(group.tag).r - (markerSize / 2),
                  child: InkWell(
                    onTap: () => onPointTap(group),
                    child: _assetFor(group.tag).image(
                      key: SynastryKey.readingDashaMarker(
                        group.points.first.representativeDate,
                      ),
                      width: markerSize,
                      height: markerSize,
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _DashaChartPainter extends CustomPainter {
  const _DashaChartPainter({
    required this.laneYs,
    required this.laneColor,
    required this.lineWidth,
    required this.dashWidth,
    required this.dashGap,
    required this.indicatorGradient,
    required this.indicatorX,
    required this.indicatorTop,
    required this.indicatorHeight,
  });

  final List<double> laneYs;
  final Color laneColor;
  final double lineWidth;
  final double dashWidth;
  final double dashGap;
  final Gradient indicatorGradient;

  /// Null when there is no active year tick to mark — `from`/`to` failed to
  /// parse (so there are no ticks at all), or `anchorDate` failed to parse
  /// or its year thinned out of the visible ticks — since there is then no
  /// well-defined tick to align the indicator to.
  final double? indicatorX;
  final double indicatorTop;
  final double indicatorHeight;

  @override
  void paint(Canvas canvas, Size size) {
    final lanePaint = Paint()
      ..color = laneColor
      ..strokeWidth = lineWidth;
    for (final y in laneYs) {
      var x = 0.0;
      while (x < size.width) {
        final end = math.min(x + dashWidth, size.width);
        canvas.drawLine(Offset(x, y), Offset(end, y), lanePaint);
        x += dashWidth + dashGap;
      }
    }

    final indicatorX = this.indicatorX;
    if (indicatorX == null) {
      return;
    }
    final indicatorRect = Rect.fromLTWH(
      indicatorX,
      indicatorTop,
      lineWidth,
      indicatorHeight,
    );
    final indicatorPaint = Paint()
      ..strokeWidth = lineWidth
      ..shader = indicatorGradient.createShader(indicatorRect);
    canvas.drawLine(
      Offset(indicatorX, indicatorTop),
      Offset(indicatorX, indicatorTop + indicatorHeight),
      indicatorPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _DashaChartPainter oldDelegate) =>
      !listEquals(oldDelegate.laneYs, laneYs) ||
      oldDelegate.laneColor != laneColor ||
      oldDelegate.lineWidth != lineWidth ||
      oldDelegate.dashWidth != dashWidth ||
      oldDelegate.dashGap != dashGap ||
      oldDelegate.indicatorGradient != indicatorGradient ||
      oldDelegate.indicatorX != indicatorX ||
      oldDelegate.indicatorTop != indicatorTop ||
      oldDelegate.indicatorHeight != indicatorHeight;
}

class _DashaAxisTicks extends StatelessWidget {
  const _DashaAxisTicks({
    required this.years,
    required this.activeYearIndex,
    required this.onYearTap,
  });

  /// The years to label, already thinned to [maxTicks] by [visibleYears].
  final List<int> years;

  /// Index within [years] of the active tick, or null for none — see
  /// [_DashaChart.activeYearIndex].
  final int? activeYearIndex;

  final ValueChanged<int> onYearTap;

  /// Figma's sample fits 7 year ticks; a longer real window thins evenly
  /// instead of overflowing the row.
  static const maxTicks = 7;

  static List<int> visibleYears(int fromYear, int toYear) {
    final total = toYear - fromYear + 1;
    if (total <= maxTicks) {
      return [for (var y = fromYear; y <= toYear; y++) y];
    }
    final step = (total / maxTicks).ceil();
    final years = [for (var y = fromYear; y <= toYear; y += step) y];
    if (years.last != toYear) {
      years.add(toYear);
    }
    return years;
  }

  @override
  Widget build(BuildContext context) {
    if (years.isEmpty) {
      // No well-defined window to plot years across; the card falls back to
      // its bare chart shell without an axis rather than guessing a range.
      return const SizedBox.shrink();
    }

    return Row(
      children: [
        for (final (index, year) in years.indexed)
          // Expanded, rather than a bare/Flexible tick, so every tick gets
          // an equal-width slot spanning the row: this is what the "now"
          // indicator's shared centre-of-slot formula in _DashaChart
          // assumes, and what keeps a wide year count (after thinning)
          // sharing the row's width instead of overflowing it.
          Expanded(
            child: Center(
              child: _AxisTick(
                year: year,
                isActive: index == activeYearIndex,
                onTap: () => onYearTap(year),
              ),
            ),
          ),
      ],
    );
  }
}

class _AxisTick extends StatelessWidget {
  const _AxisTick({
    required this.year,
    required this.isActive,
    required this.onTap,
  });

  final int year;
  final bool isActive;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final typography = context.textTheme;
    final colors = context.appColors;

    return GestureDetector(
      key: SynastryKey.readingDashaAxisTick(year),
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Semantics(
        button: true,
        label: '$year',
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 4.r),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '$year',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: typography.body.text4Intrinsic.copyWith(
                  color: isActive
                      ? colors.text.base.white
                      : colors.text.base.whiteFaint,
                ),
              ),
              SizedBox(height: 4.r),
              if (isActive)
                Container(
                  width: 4.r,
                  height: 4.r,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: AppGradients.subtleCardBorder,
                  ),
                )
              else
                SizedBox(height: 4.r),
            ],
          ),
        ),
      ),
    );
  }
}

class _DashaLegend extends StatelessWidget {
  const _DashaLegend({required this.l10n});

  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    return Row(
      key: SynastryKey.readingDashaTimelineLegend,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        // Flexible, rather than a bare item, so a long localized label
        // shrinks (with ellipsis) instead of overflowing the row.
        Flexible(
          child: _LegendItem(
            asset: Assets.images.synastry.imageSynastryDashaSupportive,
            label: l10n.synastryDashaTagSupportive,
          ),
        ),
        SizedBox(width: 12.r),
        Flexible(
          child: _LegendItem(
            asset: Assets.images.synastry.imageSynastryDashaNeutral,
            label: l10n.synastryDashaTagNeutral,
          ),
        ),
        SizedBox(width: 12.r),
        Flexible(
          child: _LegendItem(
            asset: Assets.images.synastry.imageSynastryDashaCaution,
            label: l10n.synastryDashaTagCaution,
          ),
        ),
      ],
    );
  }
}

class _LegendItem extends StatelessWidget {
  const _LegendItem({required this.asset, required this.label});

  final AssetGenImage asset;
  final String label;

  @override
  Widget build(BuildContext context) {
    final typography = context.textTheme;
    final colors = context.appColors;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        asset.image(width: 24.r, height: 24.r),
        SizedBox(width: 4.r),
        Flexible(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: typography.body.text5Intrinsic128.copyWith(
              color: colors.text.base.whiteSecondary,
            ),
          ),
        ),
      ],
    );
  }
}
