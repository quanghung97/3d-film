import 'package:flutter/material.dart';
import 'package:lifelight/common/widgets/app_dialog_bg.dart';
import 'package:lifelight/common/widgets/text_gradient.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_gradients.dart';
import 'package:lifelight/core/theme/app_spacing.dart';
import 'package:lifelight/core/theme/app_typography.dart';
import 'package:lifelight/domain/journal/entities/journal_entry.dart';
import 'package:lifelight/shared/extensions/datetime_extensions.dart';

/// Journal entry row: heading · time · body preview. Used by BOTH the
/// Chronicle List (G-10) and the calendar's selected-day entries (G-13) —
/// the two cards were one widget as of "feat: update journal CRUD".
///
/// The heading is [JournalEntry.title], falling back to the first line of
/// [JournalEntry.body] when the title is null (Q-15). The fallback is
/// client-side only: the backend returns `title: null` truthfully, and every
/// entry written before the title column exists has one.
///
/// This supersedes audit D-2 ("list card has no title"), which described the
/// two cards while they were still separate.
class JournalEntryListCard extends StatelessWidget {
  const JournalEntryListCard({
    required this.entry,
    required this.onTap,
    super.key,
  });

  final JournalEntry entry;
  final VoidCallback onTap;

  /// Q-15: title when present, otherwise the first line of the body. A title
  /// that is present but blank is treated as absent — a whitespace-only
  /// heading would render as an empty row.
  String get _heading {
    final title = entry.title?.trim();
    if (title != null && title.isNotEmpty) return title;
    return entry.body.split('\n').first.trim();
  }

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

          const Positioned.fill(child: AppCardBg(isActive: true)),

          Padding(
            padding: EdgeInsets.all(AppSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: TextGradient(
                        gradient: AppGradients.primaryBorder,
                        child: Text(
                          _heading,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: body.text4Medium.copyWith(
                            color: colors.text.darkBlue.primary,
                          ),
                        ),
                      ),
                    ),

                    SizedBox(width: AppSpacing.xs),
                    Text(
                      entry.entryTimestamp.toLocaleTimeWithPeriod(
                        locale: locale,
                      ),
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
