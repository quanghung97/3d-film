import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/gen/assets.gen.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/nav_conversation/conversation_compose/keys/conversation_compose_key.dart';

/// Exact history-clock artwork from Figma node 2830:7133.
class ConversationAskHistoryAction extends StatelessWidget {
  const ConversationAskHistoryAction({
    required this.hasUnreadReply,
    required this.onPressed,
    super.key,
  });

  final bool hasUnreadReply;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return IconButton(
      key: ConversationComposeKey.askHistory,
      tooltip: hasUnreadReply
          ? l10n.conversationAskHistoryUnreadSemantics
          : l10n.conversationHistoryTitle,
      onPressed: onPressed,
      padding: EdgeInsets.zero,
      constraints: BoxConstraints(
        minWidth: math.max(kMinInteractiveDimension, context.r(40)),
        minHeight: math.max(kMinInteractiveDimension, context.r(48)),
      ),
      icon: Stack(
        clipBehavior: Clip.none,
        children: [
          Assets.images.conversationHistoryClock.image(
            width: context.r(30),
            height: context.r(40),
            fit: BoxFit.contain,
            excludeFromSemantics: true,
          ),
          if (hasUnreadReply)
            Positioned(
              top: 0,
              right: 0,
              child: Container(
                key: ConversationComposeKey.askHistoryBadge,
                width: context.r(8),
                height: context.r(8),
                decoration: BoxDecoration(
                  color: context.appColors.status.error,
                  shape: BoxShape.circle,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
