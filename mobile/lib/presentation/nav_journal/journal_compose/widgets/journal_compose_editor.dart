import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_spacing.dart';
import 'package:lifelight/core/theme/app_typography.dart';
import 'package:lifelight/presentation/nav_journal/keys/nav_journal_key.dart';
import 'package:lifelight/presentation/nav_journal/widgets/app_journal_paper_sheet.dart';

/// Paper-backed title and body fields used by the journal composer.
class JournalComposeEditor extends StatelessWidget {
  const JournalComposeEditor({
    required this.titleController,
    required this.bodyController,
    required this.titlePlaceholder,
    required this.bodyPlaceholder,
    required this.onTitleChanged,
    required this.onBodyChanged,
    super.key,
  });

  final TextEditingController titleController;
  final TextEditingController bodyController;
  final String titlePlaceholder;
  final String bodyPlaceholder;
  final ValueChanged<String> onTitleChanged;
  final ValueChanged<String> onBodyChanged;

  @override
  Widget build(BuildContext context) {
    return AppJournalPaperSheet(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          //* Title Field Section: short optional label for the journal entry.
          TextField(
            key: NavJournalKey.composeTitleField,
            controller: titleController,
            onChanged: onTitleChanged,
            style: context.textTheme.body.text1.copyWith(
              color: context.appColors.text.darkBlue.primary,
            ),
            decoration: InputDecoration(
              isCollapsed: true,
              border: InputBorder.none,
              hintText: titlePlaceholder,
              hintStyle: context.textTheme.body.text1.copyWith(
                color: context.appColors.text.placeholder,
              ),
            ),
          ),
          Divider(
            height: AppSpacing.xl,
            color: context.appColors.stroke.strokeColor,
          ),
          8.verticalSpace,
          //* Body Field Section: expands to use the remaining paper area.
          Expanded(
            child: TextField(
              key: NavJournalKey.composeBodyField,
              controller: bodyController,
              maxLines: null,
              expands: true,
              textAlignVertical: TextAlignVertical.top,
              onChanged: onBodyChanged,
              style: context.textTheme.body.text4.copyWith(
                color: context.appColors.text.muted,
              ),
              decoration: InputDecoration(
                isCollapsed: true,
                border: InputBorder.none,
                hintText: bodyPlaceholder,
                hintStyle: context.textTheme.body.text4.copyWith(
                  color: context.appColors.text.placeholder,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
