import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/common/widgets/app_back_button.dart';
import 'package:lifelight/common/widgets/keys/app_bar_wrapper_key.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_typography.dart';

/// Shared app bar with a back button, title, description, and optional trailing
/// widget. The title follows the back button without a trailing widget and is
/// centered absolutely when a trailing widget is present.
class AppBarWrapper extends StatelessWidget {
  const AppBarWrapper({
    required this.title,
    this.description,
    this.trailing,
    this.onBack,
    super.key,
  });

  final String title;
  final String? description;
  final Widget? trailing;
  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return SizedBox(
      key: key ?? AppBarWrapperKey.bar,
      height: 85.h,
      child: Padding(
        padding: EdgeInsets.fromLTRB(20.w, 16.h, 20.w, 16.h),
        child: Stack(
          alignment: Alignment.center,
          children: [
            Align(
              alignment: Alignment.centerLeft,
              child: AppBackButton(
                key: AppBarWrapperKey.backButton,
                onPressed: onBack,
              ),
            ),
            if (trailing == null)
              Align(
                alignment: Alignment.centerLeft,
                child: Padding(
                  padding: EdgeInsets.only(left: 44.w),
                  child: _TitleBlock(
                    title: title,
                    description: description,
                    colors: colors,
                  ),
                ),
              )
            else
              Center(
                child: _TitleBlock(
                  title: title,
                  description: description,
                  colors: colors,
                ),
              ),
            if (trailing != null)
              Align(
                alignment: Alignment.centerRight,
                child: KeyedSubtree(
                  key: AppBarWrapperKey.trailing,
                  child: trailing!,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _TitleBlock extends StatelessWidget {
  const _TitleBlock({
    required this.title,
    required this.description,
    required this.colors,
  });

  final String title;
  final String? description;
  final AppColors colors;

  @override
  Widget build(BuildContext context) {
    return FittedBox(
      fit: BoxFit.scaleDown,
      alignment: Alignment.centerLeft,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            key: AppBarWrapperKey.title,
            style: context.textTheme.title.large.medium.copyWith(
              color: colors.text.base.white,
            ),
          ),
          if (description != null)
            Text(
              description!,
              key: AppBarWrapperKey.description,
              style: context.textTheme.normal.compact.copyWith(
                color: colors.text.base.white,
              ),
            ),
        ],
      ),
    );
  }
}
