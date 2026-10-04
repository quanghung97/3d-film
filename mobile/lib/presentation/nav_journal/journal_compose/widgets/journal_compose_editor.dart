import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_typography.dart';
import 'package:lifelight/presentation/nav_journal/keys/nav_journal_key.dart';

/// The journal composer's title and body fields, written straight on the
/// night sky (Figma `2174:26324`).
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
    final colors = context.appColors;
    final body = context.textTheme.body;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        //* Title Field Section: short optional label for the journal entry,
        //* ruled off 12pt below it (Figma `title-input-wrapper`).
        DecoratedBox(
          decoration: BoxDecoration(
            border: Border(
              bottom: BorderSide(color: colors.stroke.strokeColor3),
            ),
          ),
          child: Padding(
            padding: EdgeInsets.only(bottom: 12.h),
            child: TextField(
              key: NavJournalKey.composeTitleField,
              controller: titleController,
              onChanged: onTitleChanged,
              style: body.text1Intrinsic.copyWith(
                color: colors.text.base.white,
              ),
              decoration: InputDecoration(
                isCollapsed: true,
                border: InputBorder.none,
                hintText: titlePlaceholder,
                hintStyle: body.text1Intrinsic.copyWith(
                  color: colors.text.base.whiteSecondary,
                ),
              ),
            ),
          ),
        ),
        SizedBox(height: 16.h),
        //* Body Field Section: expands to use the rest of the page.
        Expanded(
          child: TextField(
            key: NavJournalKey.composeBodyField,
            controller: bodyController,
            maxLines: null,
            expands: true,
            textAlignVertical: TextAlignVertical.top,
            onChanged: onBodyChanged,
            style: body.text4Intrinsic.copyWith(color: colors.text.base.white),
            decoration: InputDecoration(
              isCollapsed: true,
              border: InputBorder.none,
              hintText: bodyPlaceholder,
              hintStyle: body.text4Intrinsic.copyWith(
                color: colors.text.base.whiteSecondary,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
