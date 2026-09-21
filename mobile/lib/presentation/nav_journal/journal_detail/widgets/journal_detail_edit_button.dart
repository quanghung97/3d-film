import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_typography.dart';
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
      width: double.infinity,
      height: 52.h,
      child: TextButton(
        key: NavJournalKey.detailEditButton,
        onPressed: onPressed,
        child: Text(
          label,
          style: context.textTheme.body.text4Medium.copyWith(
            color: context.appColors.text.base.white,
          ),
        ),
      ),
    );
  }
}
