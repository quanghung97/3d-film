import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/common/widgets/app_back_button.dart';
import 'package:lifelight/common/widgets/text_gradient.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_gradients.dart';
import 'package:lifelight/core/theme/app_typography.dart';
import 'package:lifelight/presentation/nav_journal/keys/nav_journal_key.dart';

/// Header actions for the journal write/edit screen.
class JournalComposeHeader extends StatelessWidget {
  const JournalComposeHeader({
    required this.title,
    required this.saveLabel,
    required this.isSaveEnabled,
    required this.onBackPressed,
    required this.onSavePressed,
    super.key,
  });

  final String title;
  final String saveLabel;
  final bool isSaveEnabled;
  final VoidCallback onBackPressed;
  final VoidCallback onSavePressed;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        //* Back Navigation Section: returns to the previous journal surface.
        AppBackButton(
          key: NavJournalKey.composeBackButton,
          onPressed: onBackPressed,
        ),
        12.horizontalSpace,
        //* Title Section: keeps write and edit modes visually centered.
        Expanded(
          child: Text(
            title,
            // Figma Bodytext 2/Medium.
            style: context.textTheme.body.text2Intrinsic.medium.copyWith(
              color: context.appColors.text.base.white,
            ),
          ),
        ),
        //* Save Action Section: follows the draft body state supplied by the
        //* screen and remains disabled for an empty body.
        // Figma `action-trigger`: Bodytext 3/Bold in the gradient fill, at
        // half opacity until there is something to save.
        Opacity(
          key: NavJournalKey.composeSaveOpacity,
          opacity: isSaveEnabled ? 1 : 0.5,
          child: TextButton(
            key: NavJournalKey.composeSaveButton,
            onPressed: isSaveEnabled ? onSavePressed : null,
            style: TextButton.styleFrom(
              padding: EdgeInsets.zero,
              minimumSize: Size.zero,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            child: TextGradient(
              gradient: AppGradients.subtleCardBorder,
              child: Text(
                saveLabel,
                style: context.textTheme.body.text3Intrinsic.bold,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
