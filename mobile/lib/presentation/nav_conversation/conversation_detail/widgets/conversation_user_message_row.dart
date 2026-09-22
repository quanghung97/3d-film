import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_radius.dart';
import 'package:lifelight/core/theme/app_typography.dart';
import 'package:lifelight/domain/conversation/entities/conversation_message.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/nav_conversation/conversation_detail/keys/conversation_detail_key.dart';
import 'package:lifelight/shared/extensions/datetime_extensions.dart';

/// Renders one user-authored Conversation message aligned to the trailing edge.
///
/// Supports both:
/// - optimistic messages before server acknowledgement
/// - authoritative server-backed messages
class ConversationUserMessageRow extends StatelessWidget {
  const ConversationUserMessageRow._({
    required this.id,
    required this.content,
    required this.createdAt,
    super.key,
  });

  /// Creates an authoritative server-backed user message.
  factory ConversationUserMessageRow({
    required ConversationMessage message,
    Key? key,
  }) {
    return ConversationUserMessageRow._(
      key: key,
      id: message.id,
      content: message.content,
      createdAt: message.createdAt,
    );
  }

  /// Creates an optimistic user message before server acknowledgement.
  factory ConversationUserMessageRow.pending({
    required String clientMessageId,
    required String content,
    required DateTime? createdAt,
    Key? key,
  }) {
    return ConversationUserMessageRow._(
      key: key,
      id: 'pending-$clientMessageId',
      content: content,
      createdAt: createdAt,
    );
  }

  /// Stable render identity.
  ///
  /// Uses the server message id for authoritative rows and the client message
  /// id for optimistic rows.
  final String id;

  /// User-authored message content.
  final String content;

  /// Authoritative server timestamp.
  ///
  /// Null while the optimistic send has not yet been acknowledged.
  final DateTime? createdAt;

  bool get isPending => createdAt == null;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.appColors;
    final typography = AppTypography.of(context);
    final locale = Localizations.localeOf(context);

    final time = createdAt?.toLocalizedTime(locale: locale);

    return LayoutBuilder(
      builder: (context, constraints) {
        final maxBubbleWidth = math.max(0.0, constraints.maxWidth - 32.r);

        return Semantics(
          container: true,
          label: _semanticsLabel(l10n: l10n, time: time),
          child: Align(
            alignment: AlignmentDirectional.centerEnd,
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: maxBubbleWidth),
              child: Padding(
                padding: EdgeInsets.only(bottom: 12.h),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      l10n.conversationDetailYourLabel,
                      style: typography.body.text4Medium.copyWith(
                        color: colors.text.base.white,
                      ),
                    ),
                    SizedBox(height: 4.h),
                    Container(
                      key: ConversationDetailKey.messageBubble(id),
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
                      child: Text(
                        content,
                        key: ConversationDetailKey.messageContent(id),
                        style: typography.body.text4Medium.copyWith(
                          color: colors.text.darkBlue.primary,
                        ),
                      ),
                    ),
                    if (!isPending && time != null) ...[
                      SizedBox(height: 4.h),
                      Text(
                        time,
                        key: ConversationDetailKey.messageTimestamp(id),
                        style: typography.body.text5Intrinsic.copyWith(
                          color: colors.text.base.whiteSecondary,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  String _semanticsLabel({
    required AppLocalizations l10n,
    required String? time,
  }) {
    if (time == null) {
      return '${l10n.conversationDetailYourLabel}: $content';
    }

    return l10n.conversationDetailMessageSemantics(
      l10n.conversationDetailYourLabel,
      time,
      content,
    );
  }
}
