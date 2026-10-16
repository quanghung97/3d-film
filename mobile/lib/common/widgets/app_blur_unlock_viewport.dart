import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/core/theme/app_colors.dart';

/// Keeps a reading's unlock action outside its scrollable and clipped content.
class AppBlurUnlockViewport extends StatefulWidget {
  const AppBlurUnlockViewport({
    required this.child,
    this.backdropKey,
    super.key,
  });

  final Widget child;
  final Key? backdropKey;

  @override
  State<AppBlurUnlockViewport> createState() => _AppBlurUnlockViewportState();
}

class _AppBlurUnlockViewportState extends State<AppBlurUnlockViewport> {
  final _viewportKey = GlobalKey();
  final _regions = <_RenderBlurUnlockRegion>{};
  bool _updateScheduled = false;
  _RenderBlurUnlockRegion? _active;
  Rect? _bounds;
  Widget? _action;

  void _scheduleUpdate() {
    if (_updateScheduled || !mounted) return;
    _updateScheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _updateScheduled = false;
      if (!mounted) return;
      final viewport = _viewportKey.currentContext?.findRenderObject();
      if (viewport is! RenderBox || !viewport.hasSize) return;
      _RenderBlurUnlockRegion? active;
      Rect? bounds;
      for (final region in _regions) {
        if (!region.attached || !region.hasSize) continue;
        final rect = MatrixUtils.transformRect(
          region.getTransformTo(viewport),
          Offset.zero & region.size,
        );
        var visible = rect.intersect(Offset.zero & viewport.size);
        var ancestor = region.parent;
        while (ancestor != null && ancestor != viewport) {
          if (ancestor is RenderOffstage && ancestor.offstage) {
            visible = Rect.zero;
            break;
          }
          if (ancestor is RenderBox &&
              ancestor.hasSize &&
              (ancestor is RenderAbstractViewport ||
                  ancestor is RenderClipRect)) {
            visible = visible.intersect(
              MatrixUtils.transformRect(
                ancestor.getTransformTo(viewport),
                Offset.zero & ancestor.size,
              ),
            );
          }
          ancestor = ancestor.parent;
        }
        if (visible.width > 0 && visible.height > 0) {
          active = region;
          bounds = rect;
          break;
        }
      }
      final action = active?.action;
      if (_active == active &&
          _bounds?.left == bounds?.left &&
          _bounds?.right == bounds?.right &&
          _action == action) {
        return;
      }
      setState(() {
        _active = active;
        _bounds = bounds;
        _action = action;
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    _scheduleUpdate();
    return _BlurUnlockScope(
      host: this,
      child: NotificationListener<ScrollMetricsNotification>(
        onNotification: (_) {
          _scheduleUpdate();
          return false;
        },
        child: NotificationListener<ScrollNotification>(
          onNotification: (_) {
            _scheduleUpdate();
            return false;
          },
          child: Stack(
            key: _viewportKey,
            fit: StackFit.expand,
            children: [
              widget.child,
              if (_active != null)
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  height: 160.h,
                  child: IgnorePointer(
                    child: ExcludeSemantics(
                      child: DecoratedBox(
                        key: widget.backdropKey,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            stops: const [0, .55, 1],
                            colors: [
                              context.appColors.bg.scaffold.withValues(
                                alpha: 0,
                              ),
                              context.appColors.bg.scaffold.withValues(
                                alpha: .8,
                              ),
                              context.appColors.bg.scaffold.withValues(
                                alpha: 0,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              if (_active case final active?)
                Positioned(
                  left: math.max(0, _bounds!.left + active.insets.left),
                  width: math.max(0, _bounds!.width - active.insets.horizontal),
                  bottom: 24.h,
                  child: _action!,
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BlurUnlockScope extends InheritedWidget {
  const _BlurUnlockScope({required this.host, required super.child});

  final _AppBlurUnlockViewportState host;

  @override
  bool updateShouldNotify(_BlurUnlockScope oldWidget) => host != oldWidget.host;
}

/// Marks the actual blurred region; it never reserves room for the action.
class AppBlurUnlockRegion extends SingleChildRenderObjectWidget {
  const AppBlurUnlockRegion({
    required this.action,
    required super.child,
    this.insets = EdgeInsets.zero,
    super.key,
  });

  final Widget action;
  final EdgeInsets insets;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderBlurUnlockRegion(
        context.dependOnInheritedWidgetOfExactType<_BlurUnlockScope>()?.host,
        action,
        insets,
      );

  @override
  void updateRenderObject(BuildContext context, RenderObject renderObject) {
    final region = renderObject as _RenderBlurUnlockRegion;
    region.host?._regions.remove(region);
    region.host?._scheduleUpdate();
    region
      ..host = context
          .dependOnInheritedWidgetOfExactType<_BlurUnlockScope>()
          ?.host
      ..action = action
      ..insets = insets;
    region.host?._regions.add(region);
    region.host?._scheduleUpdate();
  }
}

class _RenderBlurUnlockRegion extends RenderProxyBox {
  _RenderBlurUnlockRegion(this.host, this.action, this.insets);

  _AppBlurUnlockViewportState? host;
  Widget action;
  EdgeInsets insets;

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    host?._regions.add(this);
    host?._scheduleUpdate();
  }

  @override
  void detach() {
    host?._regions.remove(this);
    host?._scheduleUpdate();
    super.detach();
  }

  @override
  void performLayout() {
    super.performLayout();
    host?._scheduleUpdate();
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    super.paint(context, offset);
    host?._scheduleUpdate();
  }
}
