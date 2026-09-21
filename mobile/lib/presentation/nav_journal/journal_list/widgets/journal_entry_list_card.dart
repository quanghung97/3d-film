import 'package:flutter/material.dart';
import 'package:lifelight/common/widgets/app_dialog_bg.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_gradients.dart';
import 'package:lifelight/core/theme/app_spacing.dart';
import 'package:lifelight/core/theme/app_typography.dart';
import 'package:lifelight/domain/journal/entities/journal_entry.dart';
import 'package:lifelight/shared/extensions/datetime_extensions.dart';

/// Chronicle List row (G-10): date · time · body preview. Per audit D-2, the
/// list card never shows [JournalEntry.title] — that only appears on
/// [JournalEntryCalendarCard].
class JournalEntryListCard extends StatelessWidget {
  const JournalEntryListCard({
    required this.entry,
    required this.onTap,
    super.key,
  });

  final JournalEntry entry;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final body = context.textTheme.body;
    final locale = Localizations.localeOf(context);

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppSpacing.sm),
      child: Stack(
        children: [
          // Figma paints the card on warm paper (#FFF7E0 -> #F5E9D6) and
          // writes on it in #6B675E. AppCardBg only draws the ornate SVG
          // frame, so without a fill behind it the dark app background shows
          // through and that dark-on-dark text is barely legible.
          const Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: AppGradients.warmCardBackground,
              ),
            ),
          ),
          const Positioned.fill(child: AppCardBg(isActive: false)),
          Padding(
            padding: EdgeInsets.all(AppSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      entry.entryTimestamp.toStringWithPattern(
                        locale: locale,
                        patterns: 'MMM d, yyyy',
                      ),
                      style: body.text4Medium.copyWith(
                        color: colors.text.darkBlue.primary,
                      ),
                    ),
                    SizedBox(width: AppSpacing.xs),
                    Text(
                      '•',
                      style: body.text4Medium.copyWith(
                        color: colors.text.muted,
                      ),
                    ),
                    SizedBox(width: AppSpacing.xs),
                    Text(
                      entry.entryTimestamp.toLocalizedTime(locale: locale),
                      style: body.text5Normal140.fontNormal.copyWith(
                        color: colors.text.muted,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: AppSpacing.xs),
                Text(
                  entry.body,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: body.text5Intrinsic128.copyWith(
                    color: colors.text.muted,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
