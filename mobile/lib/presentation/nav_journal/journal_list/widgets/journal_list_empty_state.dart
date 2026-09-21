import 'package:flutter/material.dart';
import 'package:lifelight/common/widgets/button/app_button.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_spacing.dart';
import 'package:lifelight/core/theme/app_typography.dart';
import 'package:lifelight/presentation/nav_journal/keys/nav_journal_key.dart';

/// Empty-state block (`Frame 42`, G-11/G-12): shown for both the Chronicle
/// List and Time Wheel tabs when there is nothing to show yet.
class JournalListEmptyState extends StatelessWidget {
  const JournalListEmptyState({
    required this.title,
    required this.description,
    required this.ctaLabel,
    required this.onCta,
    super.key,
  });

  final String title;
  final String description;
  final String ctaLabel;
  final VoidCallback onCta;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final body = context.textTheme.body;

    return KeyedSubtree(
      key: NavJournalKey.emptyState,
      child: Center(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: AppSpacing.xl),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                title,
                textAlign: TextAlign.center,
                style: body.text2.copyWith(color: colors.text.base.white),
              ),
              SizedBox(height: AppSpacing.md),
              Text(
                description,
                textAlign: TextAlign.center,
                style: body.text4Intrinsic.copyWith(
                  color: colors.text.base.whiteSecondary,
                ),
              ),
              SizedBox(height: AppSpacing.xl),
              AppButton(
                buttonKey: NavJournalKey.emptyCta,
                label: ctaLabel,
                onPressed: onCta,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
