import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_typography.dart';

class SettingsCard extends StatelessWidget {
  const SettingsCard({
    required this.children,
    this.group,
    this.groupKey,
    super.key,
  });

  final String? group;

  /// Key for the group title, supplied by the owning feature for tests.
  final Key? groupKey;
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
            key: groupKey,
            style: context.textTheme.body.text5Intrinsic128.semibold.copyWith(
              color: context.appColors.text.base.white,
            ),
          ),
          10.verticalSpace,
        ],

        // Figma `1799:12701` (Variant2): rows sit directly on the page, with
        // no card frame, fill or row dividers.
        ...children,
      ],
    );
  }
}
