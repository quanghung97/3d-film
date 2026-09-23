import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/app/router/app_router.dart';
import 'package:lifelight/common/widgets/keys/app_toast_key.dart';
import 'package:lifelight/common/widgets/toast/app_toast_type.dart';
import 'package:lifelight/common/widgets/toast/widgets/app_toast_gradient_border.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_gradients.dart';
import 'package:lifelight/core/theme/app_spacing.dart';
import 'package:lifelight/core/theme/app_typography.dart';
import 'package:lifelight/shared/extensions/string_extensions.dart';

/// A self-dismissing notification card: accent glyph, optional title, message.
///
/// Show it with [AppToast.show], which inserts an overlay entry into the root
/// navigator so any layer of the app can surface a toast without a local
/// `BuildContext`. The card also dismisses on an upward drag.
class AppToast extends StatelessWidget {
  const AppToast({
    required this.message,
    this.title,
    this.type = AppToastType.success,
    this.messageKey,
    super.key,
  });

  /// The body copy. Always rendered.
  final String message;

  /// Optional heading above [message]; the row collapses when absent.
  final String? title;

  final AppToastType type;

  /// Overrides the message's key so a caller can assert on its own toast.
  final Key? messageKey;

  /// Figma corner radius for the card (`8`).
  static const _cornerRadius = 8.0;

  /// Figma stroke weight (`1.5`).
  static const _borderWidth = 1.5;

  /// Fraction of the card's height a drag must cover to dismiss it.
  static const _dismissThreshold = 0.35;

  /// Inserts a toast into the root overlay above all app content.
  ///
  /// Auto-dismisses after [duration], or immediately on an upward drag —
  /// whichever happens first.
  static void show({
    required String message,
    String? title,
    AppToastType type = AppToastType.success,
    Duration duration = const Duration(seconds: 3),
    Key? messageKey,
  }) {
    final overlayState = rootNavigatorKey.currentState?.overlay;
    if (overlayState == null) return;

    late final OverlayEntry entry;
    late final Timer timeout;
    // A drag and the timeout race each other; whichever lands first must make
    // the other a no-op, since removing a detached entry throws. A manual
    // dismissal also has to cancel the timer, or it outlives the toast.
    var removed = false;
    void remove() {
      if (removed) return;
      removed = true;
      timeout.cancel();
      entry.remove();
    }

    entry = OverlayEntry(
      builder: (context) => Positioned(
        top: MediaQuery.of(context).padding.top + AppSpacing.md,
        left: AppSpacing.lg,
        right: AppSpacing.lg,
        child: Material(
          color: Colors.transparent,
          child: _DismissibleToast(
            onDismissed: remove,
            child: AppToast(
              message: message,
              title: title,
              type: type,
              messageKey: messageKey,
            ),
          ),
        ),
      ),
    );
    overlayState.insert(entry);
    timeout = Timer(duration, remove);
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final typography = AppTypography.of(context);
    final borderRadius = BorderRadius.circular(_cornerRadius.r);

    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: borderRadius,
        // Figma fills the card with the shared CTA gradient, running bottom
        // to top rather than the gradient's default left-to-right.
        gradient: LinearGradient(
          colors: AppGradients.ctaCardBackground.colors,
          begin: Alignment.bottomCenter,
          end: Alignment.topCenter,
        ),
        boxShadow: [
          BoxShadow(
            color: type.accentColor.withValues(alpha: 0.12),
            blurRadius: 24.r,
            spreadRadius: -4.r,
            offset: Offset(0, 8.h),
          ),
        ],
      ),
      child: AppToastGradientBorder(
        borderRadius: borderRadius,
        accentColor: type.accentColor,
        borderWidth: _borderWidth.r,
        child: Padding(
          padding: EdgeInsets.all(AppSpacing.xl - AppSpacing.xs),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              type.icon.svg(
                key: AppToastKey.icon,
                width: 20.r,
                height: 20.r,
                colorFilter: ColorFilter.mode(
                  type.accentColor,
                  BlendMode.srcIn,
                ),
              ),
              SizedBox(width: AppSpacing.lg),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (title case final title?) ...[
                      Text(
                        title,
                        key: AppToastKey.title,
                        style: _titleTextStyle(context),
                      ),
                      SizedBox(height: AppSpacing.xs),
                    ],
                    Text(
                      message,
                      key: messageKey ?? AppToastKey.message,
                      style: title.isNullOrEmpty
                          ? _titleTextStyle(context)
                          : typography.body.text4Intrinsic.copyWith(
                              color: colors.text.base.whiteSecondary,
                            ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  static void error({
    required String message,
    String? title,

    Duration duration = const Duration(seconds: 3),
    Key? messageKey,
  }) {
    show(
      message: message,
      title: title,
      type: AppToastType.error,
      duration: duration,
      messageKey: messageKey,
    );
  }

  TextStyle _titleTextStyle(BuildContext context) => context
      .textTheme
      .body
      .text3Intrinsic
      .semibold
      .copyWith(color: context.appColors.text.yellow.primary);
}

/// Wraps the card so an upward drag dismisses it, matching the Figma
/// component's hidden close affordance.
class _DismissibleToast extends StatelessWidget {
  const _DismissibleToast({required this.onDismissed, required this.child});

  final VoidCallback onDismissed;
  final Widget child;

  @override
  Widget build(BuildContext context) => Dismissible(
    key: AppToastKey.card,
    direction: DismissDirection.up,
    dismissThresholds: const {DismissDirection.up: AppToast._dismissThreshold},
    onDismissed: (_) => onDismissed(),
    child: child,
  );
}
