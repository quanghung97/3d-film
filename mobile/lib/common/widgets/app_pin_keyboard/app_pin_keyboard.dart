import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/core/design_system/tokens/generated/app_token_font_families.g.dart';

class AppPinKeyboard extends StatelessWidget {
  const AppPinKeyboard({
    required this.onNumberPressed,
    required this.onDeletePressed,
    this.enabled = true,
    this.deleteIcon,
    super.key,
  });

  final ValueChanged<int> onNumberPressed;
  final VoidCallback onDeletePressed;

  final bool enabled;
  final Widget? deleteIcon;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _buildNumberRow(1, 2, 3),
        SizedBox(height: 14.h),
        _buildNumberRow(4, 5, 6),
        SizedBox(height: 14.h),
        _buildNumberRow(7, 8, 9),
        SizedBox(height: 14.h),
        _buildBottomRow(),
      ],
    );
  }

  Widget _buildNumberRow(int first, int second, int third) {
    return Row(
      children: [
        Expanded(child: _buildNumberKey(first)),
        SizedBox(width: 12.w),
        Expanded(child: _buildNumberKey(second)),
        SizedBox(width: 12.w),
        Expanded(child: _buildNumberKey(third)),
      ],
    );
  }

  Widget _buildBottomRow() {
    return Row(
      children: [
        const Expanded(child: SizedBox.shrink()),
        SizedBox(width: 12.w),
        Expanded(child: _buildNumberKey(0)),
        SizedBox(width: 12.w),
        Expanded(
          child: _AppPinKey(
            enabled: enabled,
            onPressed: onDeletePressed,
            child:
                deleteIcon ??
                Icon(
                  Icons.backspace_outlined,
                  size: 21.r,
                  color: const Color(0xFFF7F0DF),
                ),
          ),
        ),
      ],
    );
  }

  Widget _buildNumberKey(int number) {
    return _AppPinKey(
      enabled: enabled,
      onPressed: () => onNumberPressed(number),
      child: Text(
        '$number',
        style: TextStyle(
          color: const Color(0xFFE8E3D9),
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
  });

  final Widget child;
  final VoidCallback onPressed;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final borderRadius = BorderRadius.circular(12.r);

    return ClipRRect(
      borderRadius: borderRadius,
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: Material(
          color: const Color(0x0AFFFFFF),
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
              height: 60.h,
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
