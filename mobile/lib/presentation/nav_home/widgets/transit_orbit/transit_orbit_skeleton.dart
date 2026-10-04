import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/common/widgets/shimmer/app_shimmer.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/presentation/nav_home/keys/home_key.dart';
import 'package:lifelight/presentation/nav_home/widgets/transit_orbit/home_transit_orbit.dart';
import 'package:lifelight/presentation/nav_home/widgets/transit_orbit/transit_orbit_layout.dart';

/// The orbit before its first transits arrive: the real ring, and shimmering
/// stand-ins where the focused planet, its dot, date, headline, reading and
/// links land, with the next transit faded below — so nothing moves when the
/// transits replace them. There is no Figma for this state.
///
/// Placed with [TransitOrbitLayout] and the slot layouts of
/// `TransitOrbitSectionView`, in design pixels from each slot's date anchor.
class TransitOrbitSkeleton extends StatelessWidget {
  const TransitOrbitSkeleton({super.key});

  /// The planet's disc inside its artwork's glow (the Sun's spans 288 to 306).
  static const _planetDiameter = 300.0;

  /// Month over day, as `TransitOrbitDateLabel` lays them out (48 tall).
  static const _dateSize = Size(30, 48);
  static const _date = [
    Rect.fromLTWH(0, 4, 30, 13),
    Rect.fromLTWH(0, 26.5, 24, 17),
  ];

  /// The focused headline: one 16px line at 140%, under the date and an
  /// 8px gap. A headline that wraps pushes the reading one line down.
  static const _titleAt = Offset(0, 56);
  static const _titleSize = Size(228, 22.4);
  static const _title = [Rect.fromLTWH(0, 4, 212, 15)];

  /// The focused reading: three 14px lines at 140%, after another 8px.
  static const _readingAt = Offset(0, 86.4);
  static const _readingSize = Size(228, 58.8);
  static const _reading = [
    Rect.fromLTWH(0, 5, 228, 10),
    Rect.fromLTWH(0, 24.6, 228, 10),
    Rect.fromLTWH(0, 44.2, 160, 10),
  ];

  /// The two links, right-aligned 24px inside the content column.
  static const _linksAt = Offset(0, 153.2);
  static const _linksSize = Size(228, 59.2);
  static const _links = [
    Rect.fromLTWH(132, 8, 72, 11),
    Rect.fromLTWH(64, 39.6, 140, 11),
  ];

  /// The next transit's faded headline and reading, 54px under its date.
  static const _nextContentAt = Offset(0, 54);
  static const _nextContentSize = Size(261, 64);
  static const _nextContent = [
    Rect.fromLTWH(0, 3, 240, 13),
    Rect.fromLTWH(0, 30.6, 252, 9),
    Rect.fromLTWH(0, 47.4, 236, 9),
  ];

  /// The neighbour layout draws its headline and reading at 30%.
  static const _nextContentOpacity = 0.3;

  @override
  Widget build(BuildContext context) {
    final scale = 1.r;
    final center = TransitOrbitLayout.center * scale;
    final focus = center + TransitOrbitLayout.anchorFor(0) * scale;
    final next = center + TransitOrbitLayout.anchorFor(1) * scale;
    final white = context.appColors.text.base.white;

    return Stack(
      clipBehavior: Clip.none,
      fit: StackFit.expand,
      children: [
        CustomPaint(
          painter: TransitOrbitRingPainter(
            center: center,
            radius: TransitOrbitLayout.ringRadius * scale,
            strokeWidth: TransitOrbitLayout.ringStrokeWidth,
          ),
        ),
        AppShimmerV2(
          baseColor: white.withValues(alpha: 0.08),
          highlightColor: white.withValues(alpha: 0.24),
          child: Stack(
            clipBehavior: Clip.none,
            fit: StackFit.expand,
            children: [
              _Disc(
                discKey: HomeKey.transitOrbitSkeletonPlanet,
                center: center,
                diameter: _planetDiameter * scale,
              ),
              for (final offset in const [0.0, 1.0])
                _Disc(
                  center: center + TransitOrbitLayout.dotFor(offset) * scale,
                  diameter: TransitOrbitLayout.dotSize.r,
                  opacity: TransitOrbitLayout.markerOpacity(offset),
                ),
              _Bars(
                barsKey: HomeKey.transitOrbitSkeletonDate,
                at: focus,
                size: _dateSize,
                bars: _date,
              ),
              _Bars(
                barsKey: HomeKey.transitOrbitSkeletonTitle,
                at: focus + _titleAt * scale,
                size: _titleSize,
                bars: _title,
              ),
              _Bars(
                at: focus + _readingAt * scale,
                size: _readingSize,
                bars: _reading,
              ),
              _Bars(
                at: focus + _linksAt * scale,
                size: _linksSize,
                bars: _links,
              ),
              _Bars(
                at: next,
                size: _dateSize,
                bars: _date,
                opacity: TransitOrbitLayout.markerOpacity(1),
              ),
              _Bars(
                at: next + _nextContentAt * scale,
                size: _nextContentSize,
                bars: _nextContent,
                opacity: _nextContentOpacity,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// A round placeholder centred on [center], in logical pixels.
class _Disc extends StatelessWidget {
  const _Disc({
    required this.center,
    required this.diameter,
    this.opacity = 1,
    this.discKey,
  });

  final Offset center;
  final double diameter;
  final double opacity;
  final Key? discKey;

  @override
  Widget build(BuildContext context) => Positioned(
    left: center.dx - diameter / 2,
    top: center.dy - diameter / 2,
    width: diameter,
    height: diameter,
    child: Opacity(
      opacity: opacity,
      // Any opaque fill: the shimmer paints over its shape.
      child: DecoratedBox(
        key: discKey,
        decoration: const BoxDecoration(
          color: Colors.white,
          shape: BoxShape.circle,
        ),
      ),
    ),
  );
}

/// Placeholder text lines in a [size] box at [at], each bar given in design
/// pixels from the box's top-left.
class _Bars extends StatelessWidget {
  const _Bars({
    required this.at,
    required this.size,
    required this.bars,
    this.opacity = 1,
    this.barsKey,
  });

  final Offset at;
  final Size size;
  final List<Rect> bars;
  final double opacity;
  final Key? barsKey;

  @override
  Widget build(BuildContext context) {
    final scale = 1.r;
    return Positioned(
      left: at.dx,
      top: at.dy,
      child: Opacity(
        opacity: opacity,
        child: SizedBox(
          key: barsKey,
          width: size.width * scale,
          height: size.height * scale,
          child: Stack(
            children: [
              for (final bar in bars)
                Positioned(
                  left: bar.left * scale,
                  top: bar.top * scale,
                  width: bar.width * scale,
                  height: bar.height * scale,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(4 * scale),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
