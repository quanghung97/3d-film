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
import 'package:lifelight/presentation/synastry/keys/synastry_key.dart';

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
/// - A point whose `representativeDate` fails to parse, or that falls
///   strictly outside `[from, to]`, is skipped rather than clamped to an
///   edge: clamping would stack unrelated points on top of each other and
///   misrepresent when they actually occur.
/// - `from == to` collapses the axis to a single instant, so every point is
///   drawn at the canvas midpoint instead of dividing by a zero-length span.
/// - The "now" indicator is chrome, not plotted data, so it is clamped into
///   `[from, to]` rather than disappearing when today falls outside the
///   window.
/// - A marker's centre, not its top-left corner, maps onto `[from, to]`: the
///   plotted range is inset by half a marker on each side so a point exactly
///   on `from` or `to` still draws fully inside the canvas instead of
///   overflowing its edge.
/// - `from`/`to` are plain API strings and can be malformed; when either
///   fails to parse, the card still renders its shell (lanes and legend) but
///   without markers, the "now" indicator, or year ticks, since none of
///   those have a well-defined position without a valid window.
/// - `anchorDate` failing to parse only drops the active-year styling; it
///   does not blank the whole axis the way an unparseable `from`/`to` does.
/// - The year axis caps at [_DashaAxisTicks.maxTicks] labels, thinning
///   evenly across a long window so the `spaceBetween` row never overflows.
class SynastryDashaTimelineCard extends StatelessWidget {
  const SynastryDashaTimelineCard({required this.timeline, super.key});

  final SynastryDashaTimeline timeline;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final typography = context.textTheme;
    final colors = context.appColors;

    return SizedBox(
      key: SynastryKey.readingDashaTimelineCard,
      // Figma fixes this card's height for its sample data; a real timeline
      // varies, so the card hugs its content instead. The explicit width
      // stretches the background across the row rather than shrink to fit.
      width: double.infinity,
      child: Stack(
        children: [
          const Positioned.fill(child: AppDialogBg()),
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
                    color: colors.text.darkBlue.primary,
                  ),
                ),
                SizedBox(height: AppSpacing.lg),
                _DashaChart(timeline: timeline),
                SizedBox(height: AppSpacing.lg),
                _DashaAxisTicks(timeline: timeline),
                SizedBox(height: AppSpacing.lg),
                _DashaLegend(l10n: l10n),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _DashaChart extends StatelessWidget {
  const _DashaChart({required this.timeline});

  final SynastryDashaTimeline timeline;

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
    final totalMs = hasValidWindow ? to.difference(from).inMilliseconds : 0;

    double fractionOf(DateTime date) =>
        totalMs <= 0 ? 0.5 : date.difference(from!).inMilliseconds / totalMs;

    final nowFraction = hasValidWindow
        ? fractionOf(DateTime.now()).clamp(0.0, 1.0)
        : null;

    final markers = <(SynastryDashaPoint, double)>[];
    if (hasValidWindow) {
      for (final point in timeline.points) {
        final date = DateTime.tryParse(point.representativeDate);
        if (date == null) {
          continue;
        }
        final fraction = fractionOf(date);
        if (totalMs > 0 && (fraction < 0 || fraction > 1)) {
          continue;
        }
        markers.add((point, fraction));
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
          // A marker's centre, not its top-left corner, maps onto the
          // window: inset the usable plot range by half a marker on each
          // side so a point exactly at `from` or `to` (fraction 0 or 1)
          // still draws fully inside the canvas instead of overflowing it.
          double centerXFor(double fraction) =>
              (markerSize / 2) + fraction * (width - markerSize);

          return Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned.fill(
                child: CustomPaint(
                  painter: _DashaChartPainter(
                    laneYs: const [30.0, 74.0, 118.0]
                        .map((y) => y.r)
                        .toList(),
                    laneColor: colors.border.secondary,
                    lineWidth: 1.r,
                    dashWidth: 4.r,
                    dashGap: 4.r,
                    indicatorGradient: AppGradients.primaryBorder,
                    indicatorX: nowFraction == null
                        ? null
                        : centerXFor(nowFraction),
                    indicatorTop: _indicatorTop.r,
                    indicatorHeight: _indicatorHeight.r,
                  ),
                ),
              ),
              for (final (point, fraction) in markers)
                Positioned(
                  left: centerXFor(fraction) - (markerSize / 2),
                  top: _laneY(point.tag).r - (markerSize / 2),
                  child: _assetFor(point.tag).image(
                    key: SynastryKey.readingDashaMarker(
                      point.representativeDate,
                    ),
                    width: markerSize,
                    height: markerSize,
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

  /// Null when [timeline.from]/`to` failed to parse: there is then no
  /// well-defined "now" position, so the indicator is not drawn at all.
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
  const _DashaAxisTicks({required this.timeline});

  final SynastryDashaTimeline timeline;

  /// Figma's sample fits 7 year ticks; a longer real window thins evenly
  /// instead of overflowing the `spaceBetween` row.
  static const maxTicks = 7;

  static List<int> _visibleYears(int fromYear, int toYear) {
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
    final from = DateTime.tryParse(timeline.from);
    final to = DateTime.tryParse(timeline.to);
    if (from == null || to == null) {
      // No well-defined window to plot years across; the card falls back to
      // its bare chart shell without an axis rather than guessing a range.
      return const SizedBox.shrink();
    }
    final anchor = DateTime.tryParse(timeline.anchorDate);
    final years = _visibleYears(from.year, to.year);

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 8.r),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          for (final year in years)
            // Flexible, rather than a bare tick, so a wide year count (after
            // thinning) shares the row's width instead of overflowing it.
            Flexible(
              child: _AxisTick(
                year: year,
                // An unparseable anchorDate just loses the active-year
                // styling; it does not blank the whole axis.
                isActive: anchor != null && year == anchor.year,
              ),
            ),
        ],
      ),
    );
  }
}

class _AxisTick extends StatelessWidget {
  const _AxisTick({required this.year, required this.isActive});

  final int year;
  final bool isActive;

  @override
  Widget build(BuildContext context) {
    final typography = context.textTheme;
    final colors = context.appColors;

    return Column(
      key: SynastryKey.readingDashaAxisTick(year),
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          '$year',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: typography.body.text4Intrinsic.copyWith(
            color: isActive
                ? colors.text.darkBlue.primary
                : colors.text.placeholder,
          ),
        ),
        SizedBox(height: 4.r),
        if (isActive)
          Container(
            width: 4.r,
            height: 4.r,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              gradient: AppGradients.primaryBorder,
            ),
          )
        else
          SizedBox(height: 4.r),
      ],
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
              color: colors.text.muted,
            ),
          ),
        ),
      ],
    );
  }
}
