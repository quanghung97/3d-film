import 'package:flutter/material.dart';

class AppShimmer extends StatefulWidget {
  const AppShimmer({
    required this.child,
    this.duration = const Duration(milliseconds: 1400),
    super.key,
  });

  final Widget child;
  final Duration duration;

  @override
  State<AppShimmer> createState() => _AppShimmerState();

  static Animation<double> of(BuildContext context) {
    final scope = context
        .dependOnInheritedWidgetOfExactType<_AppShimmerScope>();

    assert(scope != null, 'AppShimmer.of() called outside of an AppShimmer.');

    return scope!.animation;
  }

  static Animation<double>? maybeOf(BuildContext context) {
    return context
        .dependOnInheritedWidgetOfExactType<_AppShimmerScope>()
        ?.animation;
  }
}

class _AppShimmerState extends State<AppShimmer>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: widget.duration,
  )..repeat();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return _AppShimmerScope(animation: _controller, child: widget.child);
  }
}

class _AppShimmerScope extends InheritedWidget {
  const _AppShimmerScope({required this.animation, required super.child});

  final Animation<double> animation;

  @override
  bool updateShouldNotify(_AppShimmerScope oldWidget) {
    return animation != oldWidget.animation;
  }
}

class AppShimmerV2 extends StatefulWidget {
  const AppShimmerV2({
    required this.child,
    this.baseColor = const Color(0xFF808080),
    this.highlightColor = const Color(0xFFE0E0E0),
    this.hasBorder = false,
    this.borderColor = const Color(0x33FFFFFF),
    this.borderWidth = 1,
    this.borderRadius = BorderRadius.zero,
    this.decoration,
    super.key,
  });

  final Widget child;

  final Color baseColor;
  final Color highlightColor;

  final bool hasBorder;
  final Color borderColor;
  final double borderWidth;
  final BorderRadiusGeometry borderRadius;

  /// Overrides [hasBorder], [borderColor], [borderWidth]
  /// and [borderRadius] when provided.
  final BoxDecoration? decoration;

  @override
  State<AppShimmerV2> createState() => _AppShimmerV2State();
}

class _AppShimmerV2State extends State<AppShimmerV2>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1200),
  )..repeat();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final decoration =
        widget.decoration ??
        BoxDecoration(
          borderRadius: widget.borderRadius,
          border: widget.hasBorder
              ? Border.all(color: widget.borderColor, width: widget.borderWidth)
              : null,
        );

    return IgnorePointer(
      child: DecoratedBox(
        position: DecorationPosition.foreground,
        decoration: decoration,
        child: ClipRRect(
          borderRadius: widget.borderRadius,
          child: AnimatedBuilder(
            animation: _controller,
            child: widget.child,
            builder: (_, child) => ShaderMask(
              blendMode: BlendMode.srcIn,
              shaderCallback: (bounds) => LinearGradient(
                colors: [
                  widget.baseColor,
                  widget.highlightColor,
                  widget.baseColor,
                ],
                stops: const [0.25, 0.5, 0.75],
                transform: _ShimmerTransform(
                  slidePercent: _controller.value,
                  width: bounds.width,
                ),
              ).createShader(bounds),
              child: child,
            ),
          ),
        ),
      ),
    );
  }
}

class _ShimmerTransform extends GradientTransform {
  const _ShimmerTransform({required this.slidePercent, required this.width});

  final double slidePercent;
  final double width;

  @override
  Matrix4 transform(Rect bounds, {TextDirection? textDirection}) {
    return Matrix4.translationValues(width * (slidePercent * 2 - 1), 0, 0);
  }
}
