import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/common/widgets/button/app_button.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_spacing.dart';
import 'package:lifelight/core/theme/app_typography.dart';
import 'package:lifelight/presentation/nav_journal/keys/nav_journal_key.dart';

/// Shown on the Journal tab once the PIN popup has been dismissed without
/// unlocking.
///
/// The tab keeps the user where they are rather than bouncing them elsewhere,
/// so it has to explain why it is empty and offer the way back in. Behind the
/// message sit blurred placeholder rows: real entries are not loaded — nothing
/// is fetched before the PIN is accepted — so these are inert shapes standing
/// in for the list, which reads as "there is content here, locked" instead of
/// as an empty or broken tab.
///
/// The placeholders carry no journal text of any kind. Blur alone is not a
/// confidentiality barrier (see `docs/architecture/journal-pin-flow.md`); it is
/// safe here only because there is nothing real underneath it.
class JournalLockedPrompt extends StatelessWidget {
  const JournalLockedPrompt({required this.onUnlock, super.key});

  final VoidCallback onUnlock;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.appColors;

    return Stack(
      key: NavJournalKey.lockedPrompt,
      fit: StackFit.expand,
      children: [
        // Inert, non-interactive and hidden from screen readers: it is
        // decoration standing in for content, and announcing it would describe
        // entries that do not exist.
        ExcludeSemantics(
          child: IgnorePointer(
            child: ImageFiltered(
              imageFilter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
              child: const _PlaceholderEntries(),
            ),
          ),
        ),

        Center(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: AppSpacing.xl),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  l10n.journalLockedPromptMessage,
                  textAlign: TextAlign.center,
                  style: context.textTheme.body.text3.copyWith(
                    color: colors.text.base.white,
                  ),
                ),
                SizedBox(height: AppSpacing.lg),
                AppButton(
                  buttonKey: NavJournalKey.lockedPromptCta,
                  onPressed: onUnlock,
                  label: l10n.journalLockedPromptCta,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// Inert stand-ins for entry cards. Sized like the real list so the blur reads
/// as content rather than as a grey wash; deliberately holds no text.
class _PlaceholderEntries extends StatelessWidget {
  const _PlaceholderEntries();

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return Padding(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.xxl,
        AppSpacing.lg,
        0,
      ),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (var row = 0; row < 6; row++) ...[
              _PlaceholderCard(colors: colors, lines: row.isEven ? 3 : 2),
              SizedBox(height: AppSpacing.md),
            ],
          ],
        ),
      ),
    );
  }
}

class _PlaceholderCard extends StatelessWidget {
  const _PlaceholderCard({required this.colors, required this.lines});

  final AppColors colors;
  final int lines;

  @override
  Widget build(BuildContext context) {
    final bar = colors.text.base.white.withValues(alpha: 0.18);

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: colors.text.base.white.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(16.r),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _Bar(width: 140.w, height: 14.h, color: bar),
          SizedBox(height: AppSpacing.sm),
          for (var line = 0; line < lines; line++) ...[
            _Bar(
              width: line == lines - 1 ? 180.w : double.infinity,
              height: 10.h,
              color: bar,
            ),
            SizedBox(height: AppSpacing.xs),
          ],
        ],
      ),
    );
  }
}

class _Bar extends StatelessWidget {
  const _Bar({required this.width, required this.height, required this.color});

  final double width;
  final double height;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
    width: width,
    height: height,
    decoration: BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(6.r),
    ),
  );
}
