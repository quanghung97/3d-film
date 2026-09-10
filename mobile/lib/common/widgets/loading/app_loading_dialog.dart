import 'package:flutter/material.dart';
import 'package:lifelight/app/router/app_router.dart';
import 'package:lifelight/common/widgets/loading/app_loading.dart';

/// Displays and dismisses the app-wide loading dialog.
class AppLoadingDialog {
  const AppLoadingDialog._();

  static Future<void> show() async {
    await showDialog(
      context: rootNavigatorKey.currentContext!,
      barrierDismissible: false,
      builder: (context) => const Center(child: AppLoading()),
    );
  }

  static Future<void> dismiss(BuildContext context) async {
    if (Navigator.of(rootNavigatorKey.currentContext!).canPop()) {
      Navigator.of(rootNavigatorKey.currentContext!).pop();
    }
  }
}
