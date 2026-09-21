import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/core/design_system/tokens/generated/app_token_font_families.g.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/gen/assets.gen.dart';

/// Key surface fill variant (audit §4.2): `subtle` (@0.04) is used by
/// set-pin, `elevated` (@0.06) by enter-pin/confirm-pin.
enum AppPinKeyboardFill {
  subtle(Color(0x0AFFFFFF)),
  elevated(Color(0x0FFFFFFF));

  const AppPinKeyboardFill(this.color);

  final Color color;
}

class AppPinKeyboard extends StatelessWidget {
  const AppPinKeyboard({
    required this.onNumberPressed,
    required this.onDeletePressed,
    this.enabled = true,
    this.deleteIcon,
    this.fill = AppPinKeyboardFill.subtle,
    this.numberKeys = const {},
    this.deleteKey,
    super.key,
  });

  final ValueChanged<int> onNumberPressed;
  final VoidCallback onDeletePressed;

  final bool enabled;
  final Widget? deleteIcon;
  final AppPinKeyboardFill fill;

  /// Explicit per-digit keys supplied by the owning feature for test
  /// selection (testing.md — shared widgets do not import feature keys).
  final Map<int, Key> numberKeys;
  final Key? deleteKey;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _buildNumberRow(context, 1, 2, 3),
        SizedBox(height: 12.h),
        _buildNumberRow(context, 4, 5, 6),
        SizedBox(height: 12.h),
        _buildNumberRow(context, 7, 8, 9),
        SizedBox(height: 12.h),
        _buildBottomRow(context),
      ],
    );
  }

  Widget _buildNumberRow(
    BuildContext context,
    int first,
    int second,
    int third,
  ) {
    return Row(
      children: [
        Expanded(child: _buildNumberKey(context, first)),
        SizedBox(width: 12.w),
        Expanded(child: _buildNumberKey(context, second)),
        SizedBox(width: 12.w),
        Expanded(child: _buildNumberKey(context, third)),
      ],
    );
  }

  Widget _buildBottomRow(BuildContext context) {
    return Row(
      children: [
        const Expanded(child: SizedBox.shrink()),
        SizedBox(width: 12.w),
        Expanded(child: _buildNumberKey(context, 0)),
        SizedBox(width: 12.w),
        Expanded(
          child: _AppPinKey(
            key: deleteKey,
            enabled: enabled,
            fill: fill,
            onPressed: onDeletePressed,
            child:
                deleteIcon ??
                Assets.icons.iconJournalKeypadDelete.svg(
                  width: 17.w,
                  height: 12.h,
                ),
          ),
        ),
      ],
    );
  }

  Widget _buildNumberKey(BuildContext context, int number) {
    return _AppPinKey(
      key: numberKeys[number],
      enabled: enabled,
      fill: fill,
      onPressed: () => onNumberPressed(number),
      child: Text(
        '$number',
        style: TextStyle(
          color: context.appColors.icon.white,
          fontSize: 20.sp,
          height: 0,
          fontFamily: AppTokenFontFamilies.normal,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class _AppPinKey extends StatelessWidget {
  const _AppPinKey({
    required this.child,
    required this.onPressed,
    required this.enabled,
    required this.fill,
    super.key,
  });

  final Widget child;
  final VoidCallback onPressed;
  final bool enabled;
  final AppPinKeyboardFill fill;

  @override
  Widget build(BuildContext context) {
    final borderRadius = BorderRadius.circular(12.r);

    return ClipRRect(
      borderRadius: borderRadius,
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: Material(
          color: fill.color,
          shape: RoundedRectangleBorder(
            borderRadius: borderRadius,
            side: const BorderSide(color: Color(0x1AFFFFFF)),
          ),
          child: InkWell(
            onTap: enabled
                ? () {
                    HapticFeedback.selectionClick();
                    onPressed();
                  }
                : null,
            borderRadius: borderRadius,
            splashColor: Colors.white.withValues(alpha: 0.08),
            highlightColor: Colors.white.withValues(alpha: 0.04),
            child: SizedBox(
              height: 54.h,
              child: Center(
                child: AnimatedOpacity(
                  duration: const Duration(milliseconds: 150),
                  opacity: enabled ? 1 : 0.4,
                  child: child,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
