import 'package:flutter/gestures.dart';

/// A vertical drag that claims the gesture only when the orbit can turn in
/// the drag's direction.
///
/// When the orbit sits in a scrolling page, claiming every vertical drag
/// would leave no way to scroll to content below it or to pull to refresh,
/// so a drag the orbit cannot use is left for the page to win.
class TransitOrbitDragGestureRecognizer extends VerticalDragGestureRecognizer {
  TransitOrbitDragGestureRecognizer({super.debugOwner}) {
    // Never start merely by being the only claimant; always decide at the
    // slop, where the drag's direction is known.
    onlyAcceptDragOnThreshold = true;
  }

  /// Whether the orbit may turn toward later sections ([forward], a drag
  /// up) or earlier ones, asked once the drag leaves the touch slop.
  bool Function({required bool forward})? canDrag;

  Offset? _origin;
  double _travel = 0;

  @override
  void addAllowedPointer(PointerDownEvent event) {
    _origin = event.position;
    _travel = 0;
    super.addAllowedPointer(event);
  }

  @override
  void handleEvent(PointerEvent event) {
    final origin = _origin;
    if (event is PointerMoveEvent && origin != null) {
      _travel = event.position.dy - origin.dy;
    }
    super.handleEvent(event);
  }

  @override
  bool hasSufficientGlobalDistanceToAccept(
    PointerDeviceKind pointerDeviceKind,
    double? deviceTouchSlop,
  ) =>
      super.hasSufficientGlobalDistanceToAccept(
        pointerDeviceKind,
        deviceTouchSlop,
      ) &&
      (canDrag?.call(forward: _travel < 0) ?? true);

  @override
  String get debugDescription => 'transit orbit drag';
}
