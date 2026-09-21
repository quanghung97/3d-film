import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/common/widgets/app_dialog_bg.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_gradients.dart';
import 'package:lifelight/core/theme/app_spacing.dart';
import 'package:lifelight/core/theme/app_typography.dart';
import 'package:lifelight/domain/journal/entities/journal_entry.dart';
import 'package:lifelight/shared/extensions/datetime_extensions.dart';

/// Time Wheel selected-day entry row (G-13). Unlike [JournalEntryListCard],
/// this shows a title — falling back to the first line of `body` when
/// [JournalEntry.title] is null (Q-15; fallback is client-side, the backend
/// keeps reporting `title: null` truthfully).
class JournalEntryCalendarCard extends StatelessWidget {
  const JournalEntryCalendarCard({required this.entry, super.key});

  final JournalEntry entry;

  String get _displayTitle {
    final title = entry.title;
    if (title != null && title.isNotEmpty) return title;
    return entry.body.split('\n').first;
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final body = context.textTheme.body;
    final locale = Localizations.localeOf(context);

    return Stack(
      children: [
        // Same warm paper fill as the list card — AppCardBg draws only the
        // ornate frame, so the #6B675E text needs a light surface under it.
        const Positioned.fill(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: AppGradients.warmCardBackground,
            ),
          ),
        ),
        const Positioned.fill(child: AppCardBg(isActive: false)),
        Padding(
          // Figma `341:10344`: the card spans y=638..766 around content at
          // y=658..746 and x=32..358 — 20dp vertical, 16dp horizontal.
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 20.h),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      _displayTitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: body.text4Medium.copyWith(
                        color: colors.text.darkBlue.primary,
                      ),
                    ),
                  ),
                  Text(
                    entry.entryTimestamp.toLocalizedTime(locale: locale),
                    style: body.text5Normal140.fontNormal.copyWith(
                      color: colors.text.muted,
                    ),
                  ),
                ],
              ),
              SizedBox(height: AppSpacing.sm),
              // Figma `341:10344` shows the body preview under the title —
              // the card is a preview of the entry, not just its heading.
              Text(
                entry.body,
                // Figma draws a 62dp body block at 12/140% — three lines.
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: body.text5Intrinsic128.copyWith(
                  color: colors.text.muted,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
