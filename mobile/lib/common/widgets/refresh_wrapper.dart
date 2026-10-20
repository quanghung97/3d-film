import 'package:flutter/material.dart';
import 'package:lifelight/common/widgets/keys/refresh_wrapper_key.dart';
import 'package:lifelight/common/widgets/loading/app_circular_progress.dart';
import 'package:lifelight/core/theme/app_spacing.dart';

/// Adds pull-to-refresh and near-end pagination to one scrollable child.
class RefreshWrapper extends StatefulWidget {
  const RefreshWrapper({
    required this.child,
    required this.onRefresh,
    this.onLoadMore,
    this.isLoadingMore = false,
    this.canLoadMore = true,
    this.notificationPredicate = defaultScrollNotificationPredicate,
    super.key,
  });

  static const _loadMoreThreshold = 200.0;

  final Widget child;
  final RefreshCallback onRefresh;

  /// Selects the scrollable whose overscroll triggers refresh.
  final ScrollNotificationPredicate notificationPredicate;
  final VoidCallback? onLoadMore;
  final bool isLoadingMore;

  /// Whether a forward scroll may request another page.
  final bool canLoadMore;

  @override
  State<RefreshWrapper> createState() => _RefreshWrapperState();
}

class _RefreshWrapperState extends State<RefreshWrapper> {
  bool _showRefreshIndicator = false;
  bool _canPaginateScroll = false;
  bool _isRefreshing = false;

  @override
  void didUpdateWidget(covariant RefreshWrapper oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isLoadingMore || !widget.canLoadMore) {
      _canPaginateScroll = false;
    }
  }

  Future<void> _refresh() async {
    _canPaginateScroll = false;
    _isRefreshing = true;
    try {
      await widget.onRefresh();
    } finally {
      _isRefreshing = false;
    }
  }

  void _onRefreshStatusChange(RefreshIndicatorStatus? status) {
    final showIndicator = switch (status) {
      RefreshIndicatorStatus.armed ||
      RefreshIndicatorStatus.snap ||
      RefreshIndicatorStatus.refresh => true,
      // Flutter enters `drag` before it knows whether the gesture is a
      // pull-to-refresh or a regular forward scroll from the top.
      RefreshIndicatorStatus.drag ||
      RefreshIndicatorStatus.canceled ||
      RefreshIndicatorStatus.done ||
      null => false,
    };

    if (showIndicator == _showRefreshIndicator) {
      return;
    }

    setState(() => _showRefreshIndicator = showIndicator);
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        RefreshIndicator.noSpinner(
          onRefresh: _refresh,
          notificationPredicate: widget.notificationPredicate,
          onStatusChange: _onRefreshStatusChange,
          child: NotificationListener<ScrollNotification>(
            onNotification: _onScroll,
            child: widget.child,
          ),
        ),
        if (_showRefreshIndicator)
          Positioned(
            top: AppSpacing.sm,
            left: 0,
            right: 0,
            child: IgnorePointer(
              child: Semantics(
                container: true,
                liveRegion: true,
                label: MaterialLocalizations.of(
                  context,
                ).refreshIndicatorSemanticLabel,
                child: const Center(
                  child: AppCircularProgress(
                    key: RefreshWrapperKey.indicator,
                    size: 20,
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }

  bool _onScroll(ScrollNotification notification) {
    if (notification.depth != 0 || notification.metrics.axis != Axis.vertical) {
      return false;
    }
    final metrics = notification.metrics;
    if (notification is ScrollStartNotification) {
      _canPaginateScroll = notification.dragDetails != null;
      return false;
    }
    // A top pull and its bounce belong to the same scroll activity. Neither
    // may paginate, even when the bounce produces a positive scroll delta.
    if (notification is ScrollEndNotification ||
        metrics.pixels < metrics.minScrollExtent ||
        (notification is OverscrollNotification &&
            notification.overscroll < 0)) {
      _canPaginateScroll = false;
      return false;
    }

    if (_canPaginateScroll &&
        !_isRefreshing &&
        widget.canLoadMore &&
        notification is ScrollUpdateNotification &&
        // Rebound, ballistic, and programmatic updates have no drag details.
        notification.dragDetails != null &&
        (notification.scrollDelta ?? 0) > 0 &&
        !metrics.outOfRange &&
        metrics.extentBefore > 0 &&
        metrics.extentAfter <= RefreshWrapper._loadMoreThreshold &&
        !widget.isLoadingMore) {
      // Latch before dispatch: the parent may not rebuild with loading=true
      // until several more notifications have already arrived.
      _canPaginateScroll = false;
      widget.onLoadMore?.call();
    }
    return false;
  }
}
