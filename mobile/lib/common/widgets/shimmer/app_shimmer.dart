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
