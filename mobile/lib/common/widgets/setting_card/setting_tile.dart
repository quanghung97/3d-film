import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/common/widgets/card_select/widgets/app_card_select_pro_badge.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_typography.dart';

class SettingsTile extends StatelessWidget {
  const SettingsTile({
    required this.title,
    this.subtitle,
    this.onTap,
    this.showDivider = false,
    this.showPro = false,
    this.destructive = false,
    this.showChevron = true,
    super.key,
  });

  final String title;
  final String? subtitle;
  final VoidCallback? onTap;

  final bool showDivider;
  final bool showPro;
  final bool destructive;
  final bool showChevron;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    final titleColor = destructive
        ? const Color(0xFFEF4444)
        : colors.text.base.white;

    return InkWell(
      onTap: onTap,
      child: Container(
        constraints: BoxConstraints(minHeight: 67.h),
        padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 16.h),
        decoration: BoxDecoration(
          border: showDivider
              ? Border(
                  bottom: BorderSide(
                    color: Colors.white.withValues(alpha: 0.1),
                    width: 1.r,
                  ),
                )
              : null,
        ),
        child: Row(
          children: [
            Expanded(
              child: _SettingsTileContent(
                title: title,
                subtitle: subtitle,
                titleColor: titleColor,
              ),
            ),

            if (showPro) ...[
              8.horizontalSpace,
              const AppCardSelectProBadge(selected: false),
            ],

            if (showChevron) ...[
              8.horizontalSpace,
              Icon(
                Icons.chevron_right,
                size: 16.r,
                color: colors.text.base.white,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _SettingsTileContent extends StatelessWidget {
  const _SettingsTileContent({
    required this.title,
    required this.titleColor,
    this.subtitle,
  });

  final String title;
  final String? subtitle;
  final Color titleColor;

  @override
  Widget build(BuildContext context) {
    final hasSubtitle = subtitle?.trim().isNotEmpty == true;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: context.textTheme.body.text4.medium.copyWith(
            color: titleColor,
          ),
        ),

        if (hasSubtitle) ...[
          2.verticalSpace,
          Text(
            subtitle!,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: context.textTheme.body.text5.regular.copyWith(
              color: context.appColors.text.base.whiteSecondary,
            ),
          ),
        ],
      ],
    );
  }
}
