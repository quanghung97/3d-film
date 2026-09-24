import 'dart:async';

import 'package:flutter/widgets.dart';

/// A [ScrollController] that can bring an item into view even when a lazy
/// list has not built it yet.
///
/// `Scrollable.ensureVisible` needs the target's `BuildContext`, which a
/// lazy builder only creates for items near the viewport. For anything
/// further down there is nothing to aim at, which is why lists that must
/// reveal an arbitrary item are often built eagerly instead.
///
/// [scrollToItem] avoids that trade-off: it estimates where the item sits
/// and jumps there, which makes the builder materialise it, then centres it
/// precisely on the following frame. The estimate only has to land close
/// enough for the item to be built.
class ScrollToItemController extends ScrollController {
  /// Brings the item at [index] of [itemCount] into view.
  ///
  /// [keyOf] returns the [GlobalKey] attached to an item, or null when that
  /// item is not currently built. [alignment] and [duration] are passed to
  /// `Scrollable.ensureVisible` for the final positioning.
  ///
  /// Does nothing when the controller has no attached list, when [index] is
  /// out of range, or when the item is still unbuilt after the jump.
  ///
  /// The work may span two frames, so this returns immediately rather than
  /// awaiting them — awaiting a frame from a caller that is itself driving
  /// the frames (a widget test between pumps) would deadlock.
  void scrollToItem({
    required int index,
    required int itemCount,
    required GlobalKey? Function(int index) keyOf,
    double alignment = 0.5,
    Duration duration = const Duration(milliseconds: 300),
  }) {
    if (!hasClients || itemCount <= 0 || index < 0 || index >= itemCount) {
      return;
    }

    // Scrolling re-runs layout, which the framework forbids during a frame —
    // including from a post-frame callback, since semantics are compiled
    // after those run, and from a microtask, which drains inside the same
    // frame. Callers usually ask for this from a lifecycle callback, so do
    // the whole thing on the next turn of the event loop, clear of the
    // pipeline, rather than making every caller remember to defer.
    Timer.run(() {
      if (!hasClients) return;

      if (keyOf(index)?.currentContext == null) {
        final target = position.maxScrollExtent * (index / itemCount);
        jumpTo(target.clamp(0.0, position.maxScrollExtent));
        // The jump only moves the offset; the builder materialises the item
        // on the frame it schedules. Wait for that frame, then leave it
        // before scrolling again — `ensureVisible` re-runs layout, which a
        // post-frame callback is still too early for.
        WidgetsBinding.instance.addPostFrameCallback((_) {
          Timer.run(() => _ensureVisible(keyOf(index), alignment, duration));
        });
        return;
      }

      _ensureVisible(keyOf(index), alignment, duration);
    });
  }

  void _ensureVisible(GlobalKey? key, double alignment, Duration duration) {
    final context = key?.currentContext;
    if (context == null || !context.mounted) return;
    Scrollable.ensureVisible(context, alignment: alignment, duration: duration);
  }
}
