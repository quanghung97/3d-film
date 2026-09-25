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
    // this.height = 85,
    this.titleStyle,
    this.descriptionStyle,
    this.hasLeading = true,
    this.padding,
    this.needCenterTitle = true,
    this.backButtonKey,
    super.key,
  });

  final String title;
  final String? description;
  final Widget? trailing;
  final VoidCallback? onBack;
  final TextStyle? titleStyle;
  final TextStyle? descriptionStyle;
  final bool hasLeading;

  /// Overrides the default 12/24 top/bottom padding.
  ///
  /// Flow G's journal frames put 16dp above and below the bar content
  /// (Figma `332:9769` top-bar y=44..129 around content at y=60 h=53), which
  /// is not what the other fifteen callers were built against — hence an
  /// opt-in rather than changing the default under them.
  final EdgeInsetsGeometry? padding;

  final bool needCenterTitle;
  final Key? backButtonKey;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return Container(
      key: key ?? AppBarWrapperKey.bar,
      padding: padding ?? EdgeInsets.only(bottom: 24.h, top: 12.h),
      child: Stack(
        alignment: Alignment.center,
        children: [
          if (hasLeading)
            Align(
              alignment: Alignment.centerLeft,
              child: AppBackButton(
                key: backButtonKey ?? AppBarWrapperKey.backButton,
                onPressed: onBack,
              ),
            ),
          if (trailing == null || !hasLeading)
            Container(
              alignment: Alignment.centerLeft,
              padding: EdgeInsets.only(left: hasLeading ? 44.w : 0),
              child: _TitleBlock(
                title: title,
                description: description,
                colors: colors,
                titleStyle: titleStyle,
                descriptionStyle: descriptionStyle,
                isCentered: !needCenterTitle,
              ),
            )
          else
            Positioned.fill(
              child: needCenterTitle
                  ? Center(child: _buildTitle(colors))
                  : Padding(
                      padding: EdgeInsets.only(left: hasLeading ? 44.w : 0),
                      child: _buildTitle(colors),
                    ),
                    
            ),
          if (trailing != null)
            Positioned(
              right: 0,
              top: 0,
              bottom: 0,
              child: KeyedSubtree(
                key: AppBarWrapperKey.trailing,
                child: trailing!,
              ),
            ),
        ],
      ),
    );
  }

  _TitleBlock _buildTitle(AppColors colors) {
    return _TitleBlock(
      title: title,
      description: description,
      colors: colors,
      titleStyle: titleStyle,
      descriptionStyle: descriptionStyle,
      isCentered: needCenterTitle,
    );
  }
}

class _TitleBlock extends StatelessWidget {
  const _TitleBlock({
    required this.title,
    required this.description,
    required this.colors,
    required this.isCentered,
    this.titleStyle,
    this.descriptionStyle,
  });

  final String title;
  final String? description;
  final AppColors colors;
  final TextStyle? titleStyle;
  final TextStyle? descriptionStyle;
  final bool isCentered;

  @override
  Widget build(BuildContext context) {
    return FittedBox(
      fit: BoxFit.scaleDown,
      alignment: Alignment.centerLeft,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: isCentered
            ? CrossAxisAlignment.center
            : CrossAxisAlignment.start,
        children: [
          Text(
            title,
            key: AppBarWrapperKey.title,
            style: (titleStyle ?? context.textTheme.body.text2.semibold)
                .copyWith(color: colors.text.base.white),
          ),
          if (description != null)
            Padding(
              padding: EdgeInsets.only(top: 4.0.h),
              child: Text(
                description!,
                key: AppBarWrapperKey.description,
                style:
                    descriptionStyle ??
                    (context.textTheme.body.text4
                        .copyWith(color: colors.text.base.white)
                        .fontNormal),
              ),
            ),
        ],
      ),
    );
  }
}
