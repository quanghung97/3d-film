import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/common/widgets/button/switch/app_switch.dart';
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
    this.switchValue,
    this.onSwitchChanged,
    this.switchKey,
    this.subtitleKey,
    super.key,
  });

  final String title;
  final String? subtitle;
  final VoidCallback? onTap;

  final bool showDivider;
  final bool showPro;
  final bool destructive;
  final bool showChevron;

  /// Renders a trailing switch instead of the chevron when non-null. A row
  /// that toggles in place has no destination, so the chevron would promise
  /// navigation that never happens.
  final bool? switchValue;

  /// Called with the requested value. The caller owns the state: some toggles
  /// must confirm (REQ-JOUR-003 consent) or roll back on an API failure, so
  /// this widget never flips [switchValue] on its own.
  final ValueChanged<bool>? onSwitchChanged;

  /// Key for the switch itself, supplied by the owning feature for tests.
  final Key? switchKey;

  /// Key for the subtitle, supplied by the owning feature for tests.
  final Key? subtitleKey;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    final titleColor = destructive
        ? const Color(0xFFEF4444)
        : colors.text.base.white;

    return InkWell(
      onTap: onTap,
      child: Container(
        constraints: BoxConstraints(minHeight: 48.h),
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
                subtitleKey: subtitleKey,
              ),
            ),

            if (showPro) ...[
              8.horizontalSpace,
              const AppCardSelectProBadge(selected: false),
            ],

            if (switchValue != null) ...[
              8.horizontalSpace,
              AppSwitch(
                key: switchKey,
                value: switchValue!,
                onChanged: onSwitchChanged,
              ),
            ] else if (showChevron) ...[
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
    this.subtitleKey,
  });

  final String title;
  final String? subtitle;
  final Color titleColor;
  final Key? subtitleKey;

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
          4.verticalSpace,
          Text(
            subtitle!,
            key: subtitleKey,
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
