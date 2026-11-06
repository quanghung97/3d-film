import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:astara/core/analytics/analytics_screen.dart';
import 'package:astara/core/analytics/i_analytics_service.dart';

/// Tracks painted leaf routes across root and shell Navigators, not builds.
class ScreenViewTracker extends NavigatorObserver {
  ScreenViewTracker(this.analytics, {required this.resolveScreen});

  final IAnalyticsService analytics;
  final AnalyticsScreen? Function(RouteSettings) resolveScreen;
  final _screens = <Route<dynamic>, AnalyticsScreen>{};
  (Route<dynamic>, AnalyticsScreen)? _lastView;
  bool _scheduled = false;

  /// Updates a route's selected tab without counting a covered/offstage page.
  void setScreen(Route<dynamic> route, AnalyticsScreen screen) {
    _screens[route] = screen;
    _scheduleReport();
  }

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    final screen = resolveScreen(route.settings);
    if (screen != null) _screens[route] = screen;
    _scheduleReport();
  }

  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) {
    _screens.remove(route);
    _scheduleReport();
  }

  @override
  void didRemove(Route<dynamic> route, Route<dynamic>? previousRoute) {
    _screens.remove(route);
    _scheduleReport();
  }

  @override
  void didReplace({Route<dynamic>? newRoute, Route<dynamic>? oldRoute}) {
    _screens.remove(oldRoute);
    if (newRoute != null) {
      final screen = resolveScreen(newRoute.settings);
      if (screen != null) _screens[newRoute] = screen;
    }
    _scheduleReport();
  }

  void _scheduleReport() {
    if (_scheduled) return;
    _scheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _scheduled = false;
      MapEntry<Route<dynamic>, AnalyticsScreen>? visible;
      var deepest = -1;
      for (final entry in _screens.entries) {
        final depth = _visibleDepth(entry.key);
        if (depth > deepest) {
          visible = entry;
          deepest = depth;
        }
      }
      if (visible == null) return;
      final view = (visible.key, visible.value);
      if (_lastView == view) return;
      _lastView = view;
      unawaited(analytics.logScreenView(visible.value));
    });
    WidgetsBinding.instance.ensureVisualUpdate();
  }

  /// A nested route is hidden when any enclosing shell is covered at root.
  int _visibleDepth(Route<dynamic> route) {
    var depth = 0;
    Route<dynamic>? current = route;
    while (current != null) {
      if (!current.isCurrent || !current.isActive) return -1;
      final navigator = current.navigator;
      if (navigator == null || !navigator.mounted) return -1;
      depth++;
      current = ModalRoute.of(navigator.context);
    }
    return depth;
  }
}
