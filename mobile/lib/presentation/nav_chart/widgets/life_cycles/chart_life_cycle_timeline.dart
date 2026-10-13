import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/common/display/astrology_display.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_typography.dart';
import 'package:lifelight/domain/astrology/entities/astrology_mode.dart';
import 'package:lifelight/domain/astrology/entities/chart_life_period.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/nav_chart/keys/chart_key.dart';
import 'package:lifelight/presentation/nav_chart/widgets/life_cycles/chart_life_cycle_display.dart';
import 'package:lifelight/presentation/nav_chart/widgets/life_cycles/chart_life_cycle_planet_art.dart';

const _ringAnimation = Duration(milliseconds: 250);
const _planetSize = 30.0;

/// Horizontal strip of equal-width period items joined by a thin connector.
class ChartLifeCycleTimeline extends StatefulWidget {
  const ChartLifeCycleTimeline({
    required this.periods,
    required this.selectedId,
    required this.mode,
    required this.onSelected,
    super.key,
  });

  final List<ChartLifePeriod> periods;
  final String selectedId;
  final AstrologyMode mode;
  final ValueChanged<ChartLifePeriod> onSelected;

  @override
  State<ChartLifeCycleTimeline> createState() => _ChartLifeCycleTimelineState();
}

class _ChartLifeCycleTimelineState extends State<ChartLifeCycleTimeline> {
  final _controller = ScrollController();

  double _itemWidth = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted ||
          PageStorage.maybeOf(context)?.readState(context) != null) {
        return;
      }
      _reveal(animate: false);
    });
  }

  @override
  void didUpdateWidget(ChartLifeCycleTimeline oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.selectedId != widget.selectedId) {
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => _reveal(animate: true),
      );
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  /// Scrolls the selected item to the viewport centre, clamped to the strip.
  void _reveal({required bool animate}) {
    if (!mounted || !_controller.hasClients) return;
    final index = widget.periods.indexWhere((p) => p.id == widget.selectedId);
    if (index < 0) return;
    final position = _controller.position;
    final centered =
        index * _itemWidth - (position.viewportDimension - _itemWidth) / 2;
    final target = ((centered / _itemWidth).round() * _itemWidth).clamp(
      position.minScrollExtent,
      position.maxScrollExtent,
    );
    if (animate) {
      _controller.animateTo(
        target,
        duration: _ringAnimation,
        curve: Curves.easeOut,
      );
    } else {
      _controller.jumpTo(target);
    }
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final scale = MediaQuery.textScalerOf(context).scale(14) / 14;
      final itemWidth = constraints.maxWidth / 6 * scale.clamp(1.0, 2.0);
      _itemWidth = itemWidth;
      final ringSize = math.min(44.0, itemWidth - 4);
      final width = math.max(
        constraints.maxWidth,
        itemWidth * widget.periods.length,
      );
      final selectedIndex = widget.periods.indexWhere(
        (period) => period.id == widget.selectedId,
      );
      return SingleChildScrollView(
        key: ChartKey.cyclesTimeline,
        controller: _controller,
        scrollDirection: Axis.horizontal,
        physics: const ClampingScrollPhysics(),
        child: SizedBox(
          width: width,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                height: ringSize + 24,
                child: CustomPaint(
                  key: ChartKey.cyclesConnector,
                  painter: _TimelineRailPainter(
                    gold: context.appColors.text.yellow.primary,
                    itemWidth: itemWidth,
                    count: widget.periods.length,
                    selectedIndex: selectedIndex,
                    ringRadius: ringSize / 2,
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (final period in widget.periods)
                      SizedBox(
                        width: itemWidth,
                        child: _TimelineItem(
                          period: period,
                          ringSize: ringSize,
                          mode: widget.mode,
                          isSelected: period.id == widget.selectedId,
                          onTap: () => widget.onSelected(period),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
}

class _TimelineItem extends StatelessWidget {
  const _TimelineItem({
    required this.period,
    required this.ringSize,
    required this.mode,
    required this.isSelected,
    required this.onTap,
  });

  final ChartLifePeriod period;
  final double ringSize;
  final AstrologyMode mode;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final body = context.textTheme.body;
    final gold = colors.text.yellow.primary;
    final name = period.planet.displayName(
      AppLocalizations.of(context)!,
      mode: mode,
    );
    final years = period.yearsLabel();

    return Semantics(
      button: true,
      selected: isSelected,
      label: '$name $years',
      excludeSemantics: true,
      child: GestureDetector(
        key: ChartKey.cycleItem(period.id),
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Column(
          children: [
            SizedBox(
              height: ringSize,
              child: Stack(
                alignment: Alignment.center,
                clipBehavior: Clip.none,
                children: [
                  AnimatedContainer(
                    key: ChartKey.cycleRing(period.id),
                    duration: _ringAnimation,
                    width: ringSize,
                    height: ringSize,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: isSelected ? gold : Colors.transparent,
                        width: 1.5,
                      ),
                      boxShadow: [
                        if (isSelected)
                          BoxShadow(
                            color: gold.withValues(alpha: 0.45),
                            blurRadius: 12,
                          ),
                      ],
                    ),
                    child: ChartLifeCyclePlanetArt(
                      key: ChartKey.cycleArt(period.id),
                      planet: period.planet,
                      size: math.min(_planetSize, ringSize - 12),
                    ),
                  ),
                  if (isSelected) ...[
                    Positioned(
                      left: -2,
                      top: ringSize / 2 - 2,
                      child: _JoinDot(
                        key: ChartKey.cycleJoinLeft(period.id),
                        gold: gold,
                      ),
                    ),
                    Positioned(
                      right: -2,
                      top: ringSize / 2 - 2,
                      child: _JoinDot(
                        key: ChartKey.cycleJoinRight(period.id),
                        gold: gold,
                      ),
                    ),
                  ],
                  // Sits on the ring's bottom edge.
                  Positioned(
                    bottom: -3.w,
                    child: AnimatedOpacity(
                      duration: _ringAnimation,
                      opacity: isSelected ? 1 : 0,
                      child: Container(
                        width: 6.w,
                        height: 6.w,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: gold,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: 8.h),
            _Label(
              name,
              textKey: ChartKey.cycleName(period.id),
              style: body.text6.copyWith(
                color: isSelected ? gold : colors.text.base.white,
              ),
            ),
            SizedBox(height: 2.h),
            _Label(
              years,
              textKey: ChartKey.cycleYears(period.id),
              style: body.text6.copyWith(
                color: isSelected ? gold : colors.text.base.whiteSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A single rail behind the whole strip, so gradients never restart per item.
class _TimelineRailPainter extends CustomPainter {
  const _TimelineRailPainter({
    required this.gold,
    required this.itemWidth,
    required this.count,
    required this.selectedIndex,
    required this.ringRadius,
  });

  final Color gold;
  final double itemWidth;
  final int count;
  final int selectedIndex;
  final double ringRadius;

  @override
  void paint(Canvas canvas, Size size) {
    final y = size.height / 2;
    const edge = 18.0;
    final start = Offset(edge, y);
    final end = Offset(size.width - edge, y);
    final shader = LinearGradient(
      colors: [
        gold.withValues(alpha: 0.15),
        gold.withValues(alpha: 0.9),
        gold.withValues(alpha: 0.65),
        gold.withValues(alpha: 0.1),
      ],
      stops: const [0, 0.12, 0.85, 1],
    ).createShader(Offset.zero & size);
    canvas.save();
    final railClip = Path()..addRect(Offset.zero & size);
    // Only the selection ring interrupts the rail; artwork keeps its own alpha.
    if (selectedIndex >= 0) {
      railClip.addOval(
        Rect.fromCircle(
          center: Offset((selectedIndex + 0.5) * itemWidth, y),
          radius: ringRadius + 1.5,
        ),
      );
    }
    railClip.fillType = PathFillType.evenOdd;
    canvas.clipPath(railClip);
    canvas.drawLine(
      start,
      end,
      Paint()
        ..shader = shader
        ..strokeWidth = 3
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3),
    );
    canvas.drawLine(
      start,
      end,
      Paint()
        ..shader = shader
        ..strokeWidth = 1.25
        ..strokeCap = StrokeCap.round,
    );
    canvas.restore();

    for (var index = 0; index < count; index++) {
      final center = Offset((index + 0.5) * itemWidth, y);
      final halo = Rect.fromCircle(center: center, radius: ringRadius + 10);
      canvas.drawCircle(
        center,
        halo.width / 2,
        Paint()
          ..shader = RadialGradient(
            colors: [
              gold.withValues(alpha: index == selectedIndex ? 0.16 : 0.08),
              gold.withValues(alpha: 0),
            ],
          ).createShader(halo),
      );
    }

    for (var index = 0; index < count - 1; index++) {
      final point = Offset((index + 1) * itemWidth, y);
      canvas.drawCircle(
        point,
        3.5,
        Paint()
          ..color = gold.withValues(alpha: 0.25)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3),
      );
      canvas.drawCircle(
        point,
        1.5,
        Paint()..color = gold.withValues(alpha: 0.9),
      );
    }
    for (var index = 0; index < 3; index++) {
      final opacity = 0.15 + index * 0.15;
      final paint = Paint()..color = gold.withValues(alpha: opacity);
      canvas.drawCircle(Offset(3 + index * 5.0, y), 1, paint);
      canvas.drawCircle(Offset(size.width - 3 - index * 5.0, y), 1, paint);
    }
  }

  @override
  bool shouldRepaint(_TimelineRailPainter oldDelegate) =>
      gold != oldDelegate.gold ||
      itemWidth != oldDelegate.itemWidth ||
      count != oldDelegate.count ||
      selectedIndex != oldDelegate.selectedIndex ||
      ringRadius != oldDelegate.ringRadius;
}

class _JoinDot extends StatelessWidget {
  const _JoinDot({required this.gold, super.key});

  final Color gold;

  @override
  Widget build(BuildContext context) => Container(
    width: 4,
    height: 4,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      color: gold,
      boxShadow: [BoxShadow(color: gold.withValues(alpha: 0.8), blurRadius: 5)],
    ),
  );
}

/// Centered label that wraps instead of shrinking, so text scaling works.
class _Label extends StatelessWidget {
  const _Label(this.text, {required this.textKey, required this.style});

  final String text;
  final Key textKey;
  final TextStyle style;

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.symmetric(horizontal: 4.w),
    child: Text(text, key: textKey, style: style, textAlign: TextAlign.center),
  );
}
