import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

/// A one-line tab label that reveals overflowing text inside a clipped viewport.
///
/// Long labels scroll automatically unless reduced motion is enabled, in
/// which case they remain manually scrollable. Short labels stay centered.
class AppSegmentedTabOverflowLabel extends StatelessWidget {
  const AppSegmentedTabOverflowLabel({
    required this.label,
    required this.labelKey,
    required this.labelViewportKey,
    required this.style,
    super.key,
  });

  final String label;
  final Key? labelKey;
  final Key? labelViewportKey;
  final TextStyle style;

  @override
  Widget build(BuildContext context) {
    ScreenUtilPlus.of(context);
    return LayoutBuilder(
      builder: (context, constraints) {
        final availableWidth = constraints.maxWidth;
        if (!availableWidth.isFinite) {
          return ClipRect(key: labelViewportKey, child: _shortLabel(context));
        }

        final textDirection = Directionality.of(context);
        final textScaler = MediaQuery.textScalerOf(context);
        final painter = TextPainter(
          text: TextSpan(text: label, style: style),
          textDirection: textDirection,
          textScaler: textScaler,
          locale: Localizations.maybeLocaleOf(context),
          maxLines: 1,
        )..layout();
        final textWidth = painter.width;
        final textHeight = painter.height;
        painter.dispose();
        final travelDistance = textWidth - availableWidth;
        if (travelDistance <= 0) {
          return ClipRect(
            key: labelViewportKey,
            child: SizedBox(width: availableWidth, child: _shortLabel(context)),
          );
        }

        final text = _fullLabel(
          textDirection: textDirection,
          textScaler: textScaler,
          locale: Localizations.maybeLocaleOf(context),
        );

        return ClipRect(
          key: labelViewportKey,
          child: SizedBox(
            width: availableWidth,
            height: textHeight,
            child: MediaQuery.disableAnimationsOf(context)
                ? SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: SizedBox(
                      width: textWidth,
                      height: textHeight,
                      child: text,
                    ),
                  )
                : _AutoScrollingSegmentedTabLabel(
                    text: text,
                    textDirection: textDirection,
                    viewportWidth: availableWidth,
                    textHeight: textHeight,
                    textWidth: textWidth,
                    travelDistance: travelDistance,
                    travelDuration: Duration(
                      milliseconds: (travelDistance / 24.w * 1000)
                          .round()
                          .clamp(750, 60000),
                    ),
                  ),
          ),
        );
      },
    );
  }

  Widget _shortLabel(BuildContext context) => Text(
    label,
    key: labelKey,
    style: style,
    textAlign: TextAlign.center,
    maxLines: 1,
    overflow: TextOverflow.ellipsis,
  );

  Text _fullLabel({
    required TextDirection textDirection,
    required TextScaler textScaler,
    required Locale? locale,
  }) => Text(
    label,
    key: labelKey,
    semanticsLabel: label,
    style: style,
    textAlign: TextAlign.start,
    textDirection: textDirection,
    textScaler: textScaler,
    locale: locale,
    maxLines: 1,
    softWrap: false,
    overflow: TextOverflow.clip,
  );
}

class _AutoScrollingSegmentedTabLabel extends StatefulWidget {
  const _AutoScrollingSegmentedTabLabel({
    required this.text,
    required this.textDirection,
    required this.viewportWidth,
    required this.textHeight,
    required this.textWidth,
    required this.travelDistance,
    required this.travelDuration,
  });

  final Text text;
  final TextDirection textDirection;
  final double viewportWidth;
  final double textHeight;
  final double textWidth;
  final double travelDistance;
  final Duration travelDuration;

  @override
  State<_AutoScrollingSegmentedTabLabel> createState() =>
      _AutoScrollingSegmentedTabLabelState();
}

class _AutoScrollingSegmentedTabLabelState
    extends State<_AutoScrollingSegmentedTabLabel>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  static const _initialPause = Duration(milliseconds: 800);
  static const _edgePause = Duration(milliseconds: 900);

  late final Ticker _ticker;
  ScrollableState? _scrollable;
  ScrollPosition? _scrollPosition;
  double? _lastScrollPixels;
  double? _viewportTopAtMeasure;
  double? _scrollPixelsAtMeasure;
  double? _viewportHeightAtMeasure;
  double? _labelHeightAtMeasure;
  AxisDirection? _axisDirectionAtMeasure;
  Duration _elapsed = Duration.zero;
  Duration? _lastTickerElapsed;
  bool _isInViewport = false;
  bool _appIsResumed = true;
  bool _tickerModeEnabled = true;
  bool _visibilityCheckScheduled = false;

  Duration _cycleDuration() => Duration(
    milliseconds:
        widget.travelDuration.inMilliseconds * 2 +
        _initialPause.inMilliseconds * 2 +
        _edgePause.inMilliseconds,
  );

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    final lifecycleState = WidgetsBinding.instance.lifecycleState;
    _appIsResumed =
        lifecycleState == null || lifecycleState == AppLifecycleState.resumed;
    _ticker = createTicker(_handleTick);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _tickerModeEnabled = TickerMode.valuesOf(context).enabled;
    _attachScrollPosition();
    _scheduleVisibilityCheck();
    _syncTicker();
  }

  @override
  void didUpdateWidget(covariant _AutoScrollingSegmentedTabLabel oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.travelDuration != widget.travelDuration ||
        oldWidget.travelDistance != widget.travelDistance ||
        oldWidget.viewportWidth != widget.viewportWidth ||
        oldWidget.textWidth != widget.textWidth ||
        oldWidget.textDirection != widget.textDirection) {
      _elapsed = Duration.zero;
      _lastTickerElapsed = null;
    }
    _scheduleVisibilityCheck();
  }

  void _attachScrollPosition() {
    final nextScrollable = Scrollable.maybeOf(context, axis: Axis.vertical);
    final nextPosition = nextScrollable?.position;
    if (identical(nextPosition, _scrollPosition)) {
      _scrollable = nextScrollable;
      return;
    }
    _scrollPosition?.removeListener(_handleScrollPositionChanged);
    _scrollable = nextScrollable;
    _scrollPosition = nextPosition;
    _lastScrollPixels = nextPosition?.hasPixels == true
        ? nextPosition!.pixels
        : null;
    _viewportTopAtMeasure = null;
    _scrollPixelsAtMeasure = null;
    _viewportHeightAtMeasure = null;
    _labelHeightAtMeasure = null;
    nextPosition?.addListener(_handleScrollPositionChanged);
  }

  void _handleScrollPositionChanged() {
    final position = _scrollPosition;
    if (position == null || !position.hasPixels) return;
    if (position.pixels == _lastScrollPixels) return;
    _lastScrollPixels = position.pixels;
    if (_viewportHeightAtMeasure != position.viewportDimension) {
      _scheduleVisibilityCheck();
      return;
    }
    _updateVisibilityFromPosition();
  }

  void _scheduleVisibilityCheck() {
    if (_visibilityCheckScheduled) return;
    _visibilityCheckScheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _visibilityCheckScheduled = false;
      if (mounted) _updateVisibility();
    });
  }

  void _updateVisibility() {
    final position = _scrollPosition;
    final labelRenderObject = context.findRenderObject();
    if (position == null) {
      _setInViewport(true);
      return;
    }
    if (!position.hasViewportDimension ||
        labelRenderObject is! RenderBox ||
        !labelRenderObject.attached) {
      _setInViewport(false);
      return;
    }

    final viewportObject = RenderAbstractViewport.of(labelRenderObject);
    if (viewportObject is! RenderBox || !viewportObject.attached) {
      _setInViewport(false);
      return;
    }
    final viewport = viewportObject as RenderBox;
    final labelOrigin = labelRenderObject.localToGlobal(
      Offset.zero,
      ancestor: viewport,
    );
    _viewportTopAtMeasure = labelOrigin.dy;
    _scrollPixelsAtMeasure = position.pixels;
    _viewportHeightAtMeasure = viewport.size.height;
    _labelHeightAtMeasure = labelRenderObject.size.height;
    _axisDirectionAtMeasure = _scrollable?.axisDirection;
    _updateVisibilityFromPosition();
  }

  void _updateVisibilityFromPosition() {
    final position = _scrollPosition;
    final viewportTop = _viewportTopAtMeasure;
    final measuredPixels = _scrollPixelsAtMeasure;
    final viewportHeight = _viewportHeightAtMeasure;
    final labelHeight = _labelHeightAtMeasure;
    if (position == null ||
        viewportTop == null ||
        measuredPixels == null ||
        viewportHeight == null ||
        labelHeight == null ||
        !position.hasPixels) {
      _setInViewport(false);
      return;
    }
    final scrollDelta = position.pixels - measuredPixels;
    final labelTop = _axisDirectionAtMeasure == AxisDirection.up
        ? viewportTop + scrollDelta
        : viewportTop - scrollDelta;
    _setInViewport(labelTop + labelHeight > 0 && labelTop < viewportHeight);
  }

  void _setInViewport(bool isInViewport) {
    if (_isInViewport == isInViewport) return;
    _isInViewport = isInViewport;
    _syncTicker();
  }

  void _syncTicker() {
    final shouldTick = _isInViewport && _appIsResumed && _tickerModeEnabled;
    if (shouldTick && !_ticker.isActive) {
      _lastTickerElapsed = Duration.zero;
      _ticker.start();
    } else if (!shouldTick && _ticker.isActive) {
      _ticker.stop();
      _lastTickerElapsed = null;
    }
  }

  void _handleTick(Duration elapsed) {
    final previous = _lastTickerElapsed;
    if (previous != null) _elapsed += elapsed - previous;
    _lastTickerElapsed = elapsed;
    setState(() {});
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _appIsResumed = state == AppLifecycleState.resumed;
    _syncTicker();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _scrollPosition?.removeListener(_handleScrollPositionChanged);
    _ticker.dispose();
    super.dispose();
  }

  double _progress() {
    final elapsed = _elapsed.inMilliseconds % _cycleDuration().inMilliseconds;
    final initialPause = _initialPause.inMilliseconds.toDouble();
    final edgePause = _edgePause.inMilliseconds.toDouble();
    final travelDuration = widget.travelDuration.inMilliseconds.toDouble();
    final forwardEnd = initialPause + travelDuration;
    final reverseStart = forwardEnd + edgePause;
    final reverseEnd = reverseStart + travelDuration;

    if (elapsed < initialPause) return 0;
    if (elapsed < forwardEnd) return (elapsed - initialPause) / travelDuration;
    if (elapsed < reverseStart) return 1;
    if (elapsed < reverseEnd) {
      return 1 - (elapsed - reverseStart) / travelDuration;
    }
    return 0;
  }

  @override
  Widget build(BuildContext context) {
    final progress = _progress();
    final left = widget.textDirection == TextDirection.rtl
        ? -widget.travelDistance * (1 - progress)
        : -widget.travelDistance * progress;
    return SizedBox(
      width: widget.viewportWidth,
      height: widget.textHeight,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned(
            top: 0,
            left: left,
            width: widget.textWidth,
            height: widget.textHeight,
            child: widget.text,
          ),
        ],
      ),
    );
  }
}
