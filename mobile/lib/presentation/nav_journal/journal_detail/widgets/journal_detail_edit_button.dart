import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_typography.dart';
import 'package:lifelight/gen/assets.gen.dart';
import 'package:lifelight/presentation/nav_journal/keys/nav_journal_key.dart';

/// Bottom action that opens the journal composer in edit mode.
class JournalDetailEditButton extends StatelessWidget {
  const JournalDetailEditButton({
    required this.label,
    required this.onPressed,
    super.key,
  });

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    //* Edit Action Section: preserves the full-width, fixed-height CTA from
    //* the detail layout.
    return SizedBox(
      height: 30.h,
      width: double.infinity,
      child: Row(
        mainAxisAlignment: .center,
        children: [
          GestureDetector(
            key: NavJournalKey.detailEditButton,
            onTap: onPressed,
            child: Assets.icons.iconJournalQuillTopbar.image(height: 30.h),
          ),
          8.horizontalSpace,
          Container(
            height: 30.h,
            alignment: Alignment.bottomLeft,
            padding: EdgeInsets.only(bottom: 2.h),
            child: Text(
              label,
              style: context.textTheme.body.text4.copyWith(
                color: context.appColors.text.yellow.primary,
                height: 1.2,
                decoration: TextDecoration.underline,
                decorationColor: context.appColors.text.yellow.primary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
