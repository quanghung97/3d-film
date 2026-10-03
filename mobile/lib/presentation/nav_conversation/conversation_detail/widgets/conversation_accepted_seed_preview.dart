import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_radius.dart';
import 'package:lifelight/core/theme/app_typography.dart';
import 'package:lifelight/domain/conversation/entities/conversation_accepted_seed.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/nav_conversation/conversation_detail/keys/conversation_detail_key.dart';
import 'package:lifelight/presentation/nav_conversation/conversation_detail/widgets/conversation_message_quote.dart';

/// Shows accepted user text while the server supplies authoritative metadata.
class ConversationAcceptedSeedPreview extends StatelessWidget {
  /// Creates a timestamp-free accepted message preview.
  const ConversationAcceptedSeedPreview({required this.seed, super.key});

  /// Accepted command identity and submitted user text.
  final ConversationAcceptedSeed seed;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.appColors;
    final typography = AppTypography.of(context);
    return LayoutBuilder(
      builder: (context, constraints) {
        final maxBubbleWidth = math.max<double>(0, constraints.maxWidth - 32.r);
        return Semantics(
          container: true,
          label: l10n.conversationDetailAcceptedMessageSemantics(
            l10n.conversationDetailYourLabel,
            seed.userMessage,
          ),
          child: Align(
            alignment: AlignmentDirectional.centerEnd,
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: maxBubbleWidth),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Padding(
                    padding: EdgeInsetsDirectional.only(end: 4.w),
                    child: Text(
                      l10n.conversationDetailYourLabel,
                      style: typography.body.text4Medium.copyWith(
                        color: colors.text.onOverlay,
                      ),
                    ),
                  ),
                  Container(
                    margin: EdgeInsets.only(bottom: 12.h),
                    padding: EdgeInsets.symmetric(
                      horizontal: 16.w,
                      vertical: 12.h,
                    ),
                    decoration: BoxDecoration(
                      color: colors.surface.frame,
                      borderRadius: BorderRadius.only(
                        topLeft: Radius.circular(AppRadius.lg),
                        topRight: Radius.circular(AppRadius.xs),
                        bottomLeft: Radius.circular(AppRadius.lg),
                        bottomRight: Radius.circular(AppRadius.lg),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (seed.userQuote case final quote?) ...[
                          ConversationMessageQuote(
                            messageId: seed.userMessageId,
                            quote: quote,
                          ),
                          SizedBox(height: 4.h),
                        ],
                        Text(
                          seed.userMessage,
                          key: ConversationDetailKey.messageContent(
                            seed.userMessageId,
                          ),
                          style: typography.body.text4Medium.copyWith(
                            color: colors.text.onPrimary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
