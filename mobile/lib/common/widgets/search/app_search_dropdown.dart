import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_radius.dart';
import 'package:lifelight/core/theme/app_typography.dart';

/// Generic translucent result panel rendered by [AppSearchField].
class AppSearchDropdown extends StatelessWidget {
  const AppSearchDropdown({
    required this.statusChild,
    this.dropdownKey,
    super.key,
  });

  final Key? dropdownKey;
  final Widget statusChild;

  @override
  Widget build(BuildContext context) {
    final typography = AppTypography.of(context);
    final colors = context.appColors;

    return Container(
      key: dropdownKey,
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(AppRadius.xs),
        border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
      ),
      clipBehavior: Clip.antiAlias,
      child: DefaultTextStyle(
        style: typography.body.compact.copyWith(
          color: colors.text.primary,
          fontSize: 14.sp,
          height: 20 / 14,
        ),
        child: statusChild,
      ),
    );
  }
}

/// A fixed-height loading row for [AppSearchDropdown].
class AppSearchDropdownLoading extends StatelessWidget {
  const AppSearchDropdownLoading({this.loadingKey, super.key});

  final Key? loadingKey;

  @override
  Widget build(BuildContext context) => Container(
    key: loadingKey,
    height: 46.h,
    width: double.infinity,
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(AppRadius.xs),
      border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
    ),
    child: const Center(child: CircularProgressIndicator(strokeWidth: 2)),
  );
}

/// A fixed-height informational row for an empty/error search state.
class AppSearchDropdownMessage extends StatelessWidget {
  const AppSearchDropdownMessage({
    required this.message,
    this.messageKey,
    super.key,
  });

  final String message;
  final Key? messageKey;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 46.h,
    width: double.infinity,
    child: Container(
      alignment: Alignment.center,
      color: Colors.white,
      child: Text(message, key: messageKey),
    ),
  );
}
