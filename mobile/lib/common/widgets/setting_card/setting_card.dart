import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_gradients.dart';
import 'package:lifelight/core/theme/app_typography.dart';

class SettingsCard extends StatelessWidget {
  const SettingsCard({required this.children, this.group, super.key});

  final String? group;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final hasGroup = group?.trim().isNotEmpty == true;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (hasGroup) ...[
          Text(
            group!,
            style: context.textTheme.body.text5.semibold.copyWith(
              color: context.appColors.text.base.whiteSecondary,
            ),
          ),
          10.verticalSpace,
        ],

        Container(
          width: double.infinity,
          padding: EdgeInsets.all(1.r),
          decoration: BoxDecoration(
            gradient: AppGradients.subtleCardBorder,
            borderRadius: BorderRadius.circular(2.r),
          ),
          child: Container(
            // Figma:
            // outer frame padding = 12
            // gradient border = 1
            // inner padding = 11
            padding: EdgeInsets.all(11.r),
            decoration: BoxDecoration(
              gradient: AppGradients.ctaCardBackground,
              borderRadius: BorderRadius.circular(1.r),
            ),
            child: Column(mainAxisSize: MainAxisSize.min, children: children),
          ),
        ),
      ],
    );
  }
}
