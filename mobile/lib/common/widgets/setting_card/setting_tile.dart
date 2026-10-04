import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/common/widgets/button/switch/app_switch.dart';
import 'package:lifelight/common/widgets/card_select/widgets/app_card_select_pro_badge.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_typography.dart';
import 'package:lifelight/gen/assets.gen.dart';

class SettingsTile extends StatelessWidget {
  const SettingsTile({
    required this.title,
    this.subtitle,
    this.onTap,
    this.verticalPadding = 12,
    this.showPro = false,
    this.destructive = false,
    this.showChevron = true,
    this.switchValue,
    this.onSwitchChanged,
    this.switchKey,
    this.titleKey,
    this.subtitleKey,
    super.key,
  });

  final String title;
  final String? subtitle;
  final VoidCallback? onTap;

  /// Space above and below the row's content. Figma `2174:30466` draws most
  /// rows at 12 and the Astrology System and Notifications rows at 16.
  final double verticalPadding;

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

  /// Key for the title, supplied by the owning feature for tests.
  final Key? titleKey;

  /// Key for the subtitle, supplied by the owning feature for tests.
  final Key? subtitleKey;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    final titleColor = destructive
        ? colors.status.error
        : colors.text.base.white;

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: verticalPadding.h),
        child: Row(
          children: [
            Expanded(
              child: _SettingsTileContent(
                title: title,
                subtitle: subtitle,
                titleColor: titleColor,
                titleKey: titleKey,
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
              SizedBox.square(
                dimension: 16.r,
                child: Center(
                  // The left chevron's 4x8 stroke-2 glyph, turned to point right.
                  child: RotatedBox(
                    quarterTurns: 2,
                    child: Assets.icons.chevronLeft.svg(
                      width: 7.r,
                      height: 10.r,
                      colorFilter: ColorFilter.mode(
                        colors.icon.white,
                        BlendMode.srcIn,
                      ),
                    ),
                  ),
                ),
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
    this.titleKey,
    this.subtitleKey,
  });

  final String title;
  final String? subtitle;
  final Color titleColor;
  final Key? titleKey;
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
          key: titleKey,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: context.textTheme.body.text4Medium.copyWith(color: titleColor),
        ),

        if (hasSubtitle) ...[
          2.verticalSpace,
          Text(
            subtitle!,
            key: subtitleKey,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: context.textTheme.body.text5Intrinsic128.copyWith(
              color: context.appColors.text.base.whiteSecondary,
            ),
          ),
        ],
      ],
    );
  }
}
