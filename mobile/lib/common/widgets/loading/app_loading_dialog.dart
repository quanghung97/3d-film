import 'package:flutter/material.dart';
import 'package:lifelight/app/router/app_router.dart';
import 'package:lifelight/common/widgets/loading/app_loading.dart';

class AppLoadingDialog {
  const AppLoadingDialog._();

  static Route<void>? _route;

  static bool get isShowing => _route != null;

  static Future<void> show() async {
    // Prevent duplicate loading dialogs.
    if (_route != null) return;

    final context = rootNavigatorKey.currentContext;
    if (context == null) return;

    final navigator = Navigator.of(context, rootNavigator: true);

    final route = DialogRoute<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) =>
          const PopScope(canPop: false, child: Center(child: AppLoading())),
    );

    _route = route;

    try {
      await navigator.push(route);
    } finally {
      // Dialog may have been removed elsewhere.
      if (identical(_route, route)) {
        _route = null;
      }
    }
  }

  static void dismiss() {
    final route = _route;
    if (route == null) return;

    final navigator = route.navigator;

    // Clear first to make dismiss idempotent.
    _route = null;

    if (navigator != null && route.isActive) {
      navigator.removeRoute(route);
    }
  }
}
