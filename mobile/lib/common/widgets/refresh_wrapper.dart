import 'package:flutter/material.dart';

/// Adds pull-to-refresh and near-end pagination to one scrollable child.
class RefreshWrapper extends StatelessWidget {
  const RefreshWrapper({
    required this.child,
    required this.onRefresh,
    required this.onLoadMore,
    required this.isLoadingMore,
    super.key,
  });

  static const _loadMoreThreshold = 200.0;

  final Widget child;
  final RefreshCallback onRefresh;
  final VoidCallback onLoadMore;
  final bool isLoadingMore;

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: onRefresh,
      child: NotificationListener<ScrollNotification>(
        onNotification: _onScroll,
        child: child,
      ),
    );
  }

  bool _onScroll(ScrollNotification notification) {
    final isVertical = notification.metrics.axis == Axis.vertical;
    final isNearListEnd =
        notification.metrics.extentAfter <= _loadMoreThreshold;
    final isMovingTowardListEnd = switch (notification) {
      ScrollUpdateNotification(:final scrollDelta) =>
        scrollDelta != null && scrollDelta > 0,
      OverscrollNotification(:final overscroll) => overscroll > 0,
      _ => false,
    };

    if (isVertical &&
        isMovingTowardListEnd &&
        isNearListEnd &&
        !isLoadingMore) {
      onLoadMore();
    }
    return false;
  }
}
