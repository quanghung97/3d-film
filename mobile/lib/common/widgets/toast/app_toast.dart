import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/app/router/app_router.dart';
import 'package:lifelight/common/widgets/toast/app_toast_type.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_radius.dart';
import 'package:lifelight/core/theme/app_spacing.dart';
import 'package:lifelight/core/theme/app_typography.dart';

/// A lightweight, self-dismissing notification card.
///
/// Show it with [AppToast.show], which inserts an overlay entry into the
/// root navigator so any layer of the app can surface a toast without a
/// local `BuildContext`.
class AppToast extends StatelessWidget {
  const AppToast({
    required this.message,
    this.type = AppToastType.success,
    this.messageKey,
    super.key,
  });

  final String message;
  final AppToastType type;
  final Key? messageKey;

  /// Inserts a toast into the root overlay above all app content. Auto-
  /// dismisses after [duration].
  static void show({
    required String message,
    AppToastType type = AppToastType.success,
    Duration duration = const Duration(seconds: 3),
    Key? messageKey,
  }) {
    final overlayState = rootNavigatorKey.currentState?.overlay;
    if (overlayState == null) return;

    late final OverlayEntry entry;
    entry = OverlayEntry(
      builder: (context) => Positioned(
        top: MediaQuery.of(context).padding.top + AppSpacing.md,
        left: AppSpacing.lg,
        right: AppSpacing.lg,
        child: Material(
          color: Colors.transparent,
          child: AppToast(message: message, type: type, messageKey: messageKey),
        ),
      ),
    );
    overlayState.insert(entry);
    Future.delayed(duration, entry.remove);
  }

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: context.appColors.surface.overlay,
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.sm,
        ),
        child: Row(
          children: [
            Icon(type.icon, color: type.accentColor(context), size: 20.r),
            SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Text(
                message,
                key: messageKey,
                style: AppTypography.of(context).body.compact.copyWith(
                  color: context.appColors.text.onOverlay,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
