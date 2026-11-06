import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:astara/gen/assets.gen.dart';
import 'package:astara/common/widgets/keys/app_ornamental_dialog_key.dart';

typedef DialogContentBuilder = Widget Function(BuildContext context);

class AppDialogWrapper {
  const AppDialogWrapper._();

  /// Full-height modal for surfaces that need the whole screen — the journal
  /// PIN gate, whose keypad does not fit [OrnamentalDialog]'s fixed 450h.
  ///
  /// Not dismissible by the barrier: the gate owns its own back affordance, so
  /// a stray tap outside must not be mistaken for "cancel".
  static Future<T?> showFullHeightDialog<T>({
    required BuildContext context,
    required DialogContentBuilder content,
    RouteSettings? routeSettings,
  }) {
    return showGeneralDialog<T>(
      routeSettings: routeSettings,
      context: context,
      barrierColor: Colors.black54,
      transitionDuration: const Duration(milliseconds: 300),
      pageBuilder: (dialogCtx, _, _) =>
          Dialog.fullscreen(child: content(dialogCtx)),
      transitionBuilder: (_, animation, _, child) => SlideTransition(
        position: Tween<Offset>(begin: const Offset(1, 0), end: Offset.zero)
            .animate(
              CurvedAnimation(
                parent: animation,
                curve: Curves.easeOutCubic,
                reverseCurve: Curves.easeInCubic,
              ),
            ),
        child: child,
      ),
    );
  }

  static Future<T?> showOrnamentalDialog<T>({
    required BuildContext context,
    required DialogContentBuilder content,
    bool fitContent = false,
  }) {
    return showDialog<T>(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext dialogCtx) {
        return Material(
          type: MaterialType.transparency,
          child: Center(
            child: OrnamentalDialog(
              content: content(dialogCtx),
              fitContent: fitContent,
            ),
          ),
        );
      },
    );
  }
}

class OrnamentalDialog extends StatelessWidget {
  const OrnamentalDialog({
    required this.content,
    this.fitContent = false,
    super.key,
  });

  final Widget content;

  /// Lets the straight-sided body grow with content while preserving the crest.
  final bool fitContent;

  @override
  Widget build(BuildContext context) {
    if (fitContent) {
      return Padding(
        padding: const EdgeInsets.all(16),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final width = math.min(353.0, constraints.maxWidth);
            return SizedBox(
              key: AppOrnamentalDialogKey.surface,
              width: width,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Positioned.fill(
                    // Slice at the asset's native width before scaling; using
                    // a fractional image scale can round the full-width slice.
                    child: LayoutBuilder(
                      builder: (context, frame) => FittedBox(
                        fit: BoxFit.fill,
                        child: Assets.images.ornamentalDialogBackground.image(
                          key: AppOrnamentalDialogKey.artwork,
                          width: 712,
                          height: frame.maxHeight * 712 / width,
                          centerSlice: const Rect.fromLTRB(0, 280, 712, 730),
                          fit: BoxFit.fill,
                          excludeFromSemantics: true,
                        ),
                      ),
                    ),
                  ),
                  content,
                  Positioned(
                    top: 0,
                    right: 0,
                    child: GestureDetector(
                      key: AppOrnamentalDialogKey.close,
                      onTap: () => Navigator.of(context).pop(),
                      child: Padding(
                        padding: const EdgeInsets.all(6),
                        child: Assets.icons.hexTechClose.svg(
                          width: 32,
                          height: 32,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      );
    }
    return Container(
      key: AppOrnamentalDialogKey.surface,
      width: 353.w,
      height: 450.h,
      decoration: BoxDecoration(borderRadius: BorderRadius.circular(16)),
      child: Stack(
        children: [
          Positioned.fill(
            child: Padding(
              padding: EdgeInsets.only(top: 6.h),
              child: Assets.images.ornamentalDialogBackground.image(
                key: AppOrnamentalDialogKey.artwork,
              ),
            ),
          ),
          content,
          Positioned(
            top: -6.h,
            right: -6.w,
            child: GestureDetector(
              key: AppOrnamentalDialogKey.close,
              onTap: () {
                Navigator.of(context).pop();
              },
              child: Padding(
                padding: EdgeInsets.all(6.r),
                child: Assets.icons.hexTechClose.svg(),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
