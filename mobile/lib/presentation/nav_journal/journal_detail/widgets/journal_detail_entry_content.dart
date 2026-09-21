import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_spacing.dart';
import 'package:lifelight/core/theme/app_typography.dart';
import 'package:lifelight/domain/journal/entities/journal_entry.dart';
import 'package:lifelight/presentation/nav_journal/keys/nav_journal_key.dart';
import 'package:lifelight/presentation/nav_journal/widgets/app_journal_paper_sheet.dart';

/// Scrollable paper content for a read-only journal entry.
class JournalDetailEntryContent extends StatelessWidget {
  const JournalDetailEntryContent({required this.entry, super.key});

  final JournalEntry entry;

  @override
  Widget build(BuildContext context) {
    final title = entry.title;

    return AppJournalPaperSheet(
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            //* Title Section: renders the optional title only when provided.
            Text(
              title ?? '',
              key: NavJournalKey.detailTitle,
              style: context.textTheme.body.text1.copyWith(
                color: context.appColors.text.darkBlue.primary,
              ),
            ),
            Divider(
              height: AppSpacing.xl,
              color: context.appColors.stroke.strokeColor,
            ),
            8.verticalSpace,
            //* Body Section: renders the journal's main read-only content.
            Text(
              entry.body,
              key: NavJournalKey.detailBody,
              style: context.textTheme.body.text5Intrinsic128.copyWith(
                color: context.appColors.text.secondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
