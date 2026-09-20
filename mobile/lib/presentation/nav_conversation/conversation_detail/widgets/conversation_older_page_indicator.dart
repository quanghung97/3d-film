import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/common/widgets/button/app_button.dart';
import 'package:lifelight/common/widgets/loading/app_circular_progress.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/nav_conversation/conversation_detail/keys/conversation_detail_key.dart';

/// Compact top-of-transcript loading and retry affordance.
class ConversationOlderPageIndicator extends StatelessWidget {
  /// Creates the older-page status surface.
  const ConversationOlderPageIndicator({
    required this.isLoading,
    required this.hasError,
    required this.onRetry,
    super.key,
  });

  /// Whether the next older page is loading.
  final bool isLoading;

  /// Whether the last older-page request failed.
  final bool hasError;

  /// Retries the older-page request.
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.appColors;
    return Semantics(
      container: true,
      liveRegion: true,
      label: isLoading
          ? l10n.conversationDetailLoadingOlder
          : l10n.conversationDetailRetryOlder,
      child: Container(
        key: ConversationDetailKey.olderPageIndicator,
        height: hasError ? 48.r : 32.r,
        alignment: Alignment.center,
        color: colors.surface.overlay.withValues(alpha: 0.92),
        child: isLoading
            ? const AppCircularProgress(size: 20)
            : AppButton(
                label: l10n.conversationDetailRetryOlder,
                onPressed: onRetry,
                size: AppButtonSize.s,
                variant: AppButtonVariant.link,
                buttonKey: ConversationDetailKey.olderPageRetry,
              ),
      ),
    );
  }
}
