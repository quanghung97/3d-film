import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/gen/assets.gen.dart';
import 'package:lifelight/common/display/astrology_display.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_typography.dart';
import 'package:lifelight/domain/astrology/entities/astrology_mode.dart';
import 'package:lifelight/domain/astrology/entities/astrology_planet.dart';
import 'package:lifelight/domain/astrology/entities/chart_life_period.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/nav_chart/keys/chart_key.dart';
import 'package:lifelight/presentation/nav_chart/widgets/life_cycles/chart_life_cycle_display.dart';
import 'package:lifelight/presentation/nav_chart/widgets/life_cycles/chart_life_cycle_planet_art.dart';

const _transition = Duration(milliseconds: 250);

/// Snapping planetary carousel from Figma's life-cycle content (2425:20299).
class ChartLifeCycleTimeline extends StatelessWidget {
  const ChartLifeCycleTimeline({
    required this.periods,
    required this.selectedId,
    required this.mode,
    required this.onSelected,
    this.detailsBuilder,
    this.action,
    super.key,
  });

  final List<ChartLifePeriod> periods;
  final String selectedId;
  final AstrologyMode mode;
  final ValueChanged<ChartLifePeriod> onSelected;
  final Widget Function(ChartLifePeriod period)? detailsBuilder;
  final Widget? action;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (_, constraints) => _PlanetPager(
      periods: periods,
      selectedId: selectedId,
      mode: mode,
      onSelected: onSelected,
      detailsBuilder: detailsBuilder,
      action: action,
      width: constraints.maxWidth,
    ),
  );
}

class _PlanetPager extends StatefulWidget {
  const _PlanetPager({
    required this.periods,
    required this.selectedId,
    required this.mode,
    required this.onSelected,
    required this.width,
    this.detailsBuilder,
    this.action,
  });

  final List<ChartLifePeriod> periods;
  final String selectedId;
  final AstrologyMode mode;
  final ValueChanged<ChartLifePeriod> onSelected;
  final double width;
  final Widget Function(ChartLifePeriod period)? detailsBuilder;
  final Widget? action;

  @override
  State<_PlanetPager> createState() => _PlanetPagerState();
}

class _PlanetPagerState extends State<_PlanetPager> {
  late PageController _controller;
  int? _target;
  int _generation = 0;
  late String _reportedId;

  int get _selectedIndex => math.max(
    0,
    widget.periods.indexWhere((period) => period.id == widget.selectedId),
  );
  double get _pitch => widget.width / 2 + 16;
  double get _page => _controller.hasClients
      ? _controller.page ?? _selectedIndex.toDouble()
      : _selectedIndex.toDouble();
  bool get _reduceMotion => MediaQuery.disableAnimationsOf(context);

  @override
  void initState() {
    super.initState();
    _controller = _createController();
    _reportedId = widget.selectedId;
  }

  PageController _createController() => PageController(
    initialPage: _selectedIndex,
    viewportFraction: _pitch / widget.width,
    keepPage: false,
  );

  @override
  void didUpdateWidget(_PlanetPager oldWidget) {
    super.didUpdateWidget(oldWidget);
    _reportedId = widget.selectedId;
    final changedItems = !listEquals(
      oldWidget.periods.map((period) => period.id).toList(),
      widget.periods.map((period) => period.id).toList(),
    );
    if (changedItems || oldWidget.width != widget.width) {
      _generation++;
      _target = null;
      final previous = _controller;
      _controller = _createController();
      WidgetsBinding.instance.addPostFrameCallback((_) => previous.dispose());
    } else if (oldWidget.selectedId != widget.selectedId &&
        _controller.hasClients &&
        (_controller.page! - _selectedIndex).abs() > .001) {
      _generation++;
      _target = null;
      _controller.jumpToPage(_selectedIndex);
    }
  }

  @override
  void dispose() {
    _generation++;
    _controller.dispose();
    super.dispose();
  }

  void _settled() {
    if (!mounted || !_controller.hasClients) return;
    final page = _controller.page!;
    if ((page - page.round()).abs() > .001) return;
    final index = page.round().clamp(0, widget.periods.length - 1);
    if (_target != null && _target != index) return;
    setState(() => _target = null);
    final period = widget.periods[index];
    if (period.id != _reportedId) {
      _reportedId = period.id;
      widget.onSelected(period);
    }
  }

  Future<void> _goTo(int index) async {
    if (!_controller.hasClients ||
        index < 0 ||
        index >= widget.periods.length) {
      return;
    }
    final generation = ++_generation;
    setState(() => _target = index);
    if (_reduceMotion) {
      _controller.jumpToPage(index);
    } else {
      await _controller.animateToPage(
        index,
        duration: _transition,
        curve: Curves.easeOutCubic,
      );
    }
    if (mounted && generation == _generation) _settled();
  }

  Widget _informationMotion(Widget Function(ChartLifePeriod) builder) =>
      AnimatedBuilder(
        animation: _controller,
        builder: (_, _) {
          final page = _page;
          final index = page.round().clamp(0, widget.periods.length - 1);
          final offset = (page - index).clamp(-.5, .5);
          return Opacity(
            opacity: _reduceMotion ? 1 : 1 - 2 * offset.abs(),
            child: Transform.translate(
              offset: Offset(_reduceMotion ? 0 : -context.w(24) * offset, 0),
              child: builder(widget.periods[index]),
            ),
          );
        },
      );

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors.text.base;
    final body = context.textTheme.body;
    final material = MaterialLocalizations.of(context);
    return Column(
      children: [
        //* Planet Carousel Section: Swipe or tap a ruler to center its period.
        SizedBox(
          height: 162.r,
          child: NotificationListener<ScrollNotification>(
            onNotification: (notification) {
              if (notification.depth != 0) return false;
              if (notification is ScrollStartNotification &&
                  notification.dragDetails != null) {
                _generation++;
                setState(() => _target = null);
              } else if (notification is ScrollEndNotification) {
                _settled();
              }
              return false;
            },
            child: KeyedSubtree(
              key: ObjectKey(_controller),
              child: PageView.builder(
                key: ChartKey.cyclesTimeline,
                controller: _controller,
                clipBehavior: Clip.none,
                itemCount: widget.periods.length,
                itemBuilder: (_, index) => AnimatedBuilder(
                  animation: _controller,
                  builder: (_, _) {
                    final page = _controller.hasClients
                        ? _controller.page ?? _selectedIndex.toDouble()
                        : _selectedIndex.toDouble();
                    final distance = (index - page).abs().clamp(0.0, 1.0);
                    final period = widget.periods[index];
                    final isSaturn = period.planet == AstrologyPlanet.saturn;
                    final centerSize = isSaturn ? 120.0 : 100.0;
                    final sideSize = isSaturn ? 80.0 : 64.0;
                    return Align(
                      alignment: Alignment.topCenter,
                      child: Padding(
                        padding: EdgeInsets.only(top: 42.r * distance),
                        child: Semantics(
                          selected: period.id == widget.selectedId,
                          child: GestureDetector(
                            key: ChartKey.cycleItem(period.id),
                            behavior: HitTestBehavior.opaque,
                            onTap: () => _goTo(index),
                            child: Semantics(
                              button: true,
                              label:
                                  '${period.planet.displayName(AppLocalizations.of(context)!, mode: widget.mode)} ${period.yearsLabel()}',
                              excludeSemantics: true,
                              child: SizedBox.square(
                                key: ChartKey.cycleRing(period.id),
                                dimension: (150 - 30 * distance).r,
                                child: Center(
                                  child: ChartLifeCyclePlanetArt(
                                    key: ChartKey.cycleArt(period.id),
                                    planet: period.planet,
                                    haloKey: ChartKey.cycleHalo(period.id),
                                    size:
                                        (centerSize -
                                                (centerSize - sideSize) *
                                                    distance)
                                            .r,
                                    emphasis: 1 - distance,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 18),
        //* Period Navigation Section: Controls follow the same live page as the copy.
        AnimatedBuilder(
          animation: _controller,
          builder: (_, _) {
            final target =
                _target ?? _page.round().clamp(0, widget.periods.length - 1);
            return SizedBox(
              width: math.min(context.w(284), widget.width),
              child: Row(
                children: [
                  if (target > 0)
                    IconButton(
                      key: ChartKey.cyclePrevious,
                      tooltip: material.previousPageTooltip,
                      onPressed: () => _goTo(target - 1),
                      icon: Assets.images.lifeCycles.chevronLeft.svg(
                        width: 24,
                        height: 24,
                        colorFilter: ColorFilter.mode(
                          colors.white,
                          BlendMode.srcIn,
                        ),
                      ),
                    )
                  else
                    const SizedBox(width: kMinInteractiveDimension),
                  Expanded(
                    child: _informationMotion(
                      (period) => Column(
                        children: [
                          Text(
                            period.planet.displayName(
                              AppLocalizations.of(context)!,
                              mode: widget.mode,
                            ),
                            key: ChartKey.cycleSummaryTitle,
                            textAlign: TextAlign.center,
                            style: body.text4Intrinsic.copyWith(
                              color: colors.whiteSecondary,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            period.yearsLabel(),
                            key: ChartKey.cycleSummaryYears,
                            textAlign: TextAlign.center,
                            style: body.text2Intrinsic.copyWith(
                              color: colors.white,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (target < widget.periods.length - 1)
                    IconButton(
                      key: ChartKey.cycleNext,
                      tooltip: material.nextPageTooltip,
                      onPressed: () => _goTo(target + 1),
                      icon: Assets.images.lifeCycles.chevronRight.svg(
                        width: 24,
                        height: 24,
                        colorFilter: ColorFilter.mode(
                          colors.white,
                          BlendMode.srcIn,
                        ),
                      ),
                    )
                  else
                    const SizedBox(width: kMinInteractiveDimension),
                ],
              ),
            );
          },
        ),
        if (widget.detailsBuilder != null) ...[
          SizedBox(height: context.h(18)),
          _informationMotion(widget.detailsBuilder!),
        ],
        if (widget.action != null) ...[
          SizedBox(height: context.h(18)),
          widget.action!,
        ],
      ],
    );
  }
}
