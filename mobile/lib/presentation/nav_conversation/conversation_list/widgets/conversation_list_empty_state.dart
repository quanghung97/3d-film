import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_typography.dart';
import 'package:lifelight/presentation/nav_conversation/conversation_list/keys/conversation_list_key.dart';

/// The reusable empty conversation-list visual.
class ConversationListEmptyState extends StatelessWidget {
  const ConversationListEmptyState({
    required this.illustration,
    required this.title,
    required this.description,
    super.key,
  });

  final Widget illustration;
  final String title;
  final String description;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final typography = context.textTheme.body;

    return KeyedSubtree(
      key: ConversationListKey.emptyState,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final horizontalInset = context.w(16);
          final availableWidth = math.max(
            0.0,
            constraints.maxWidth - (horizontalInset * 2),
          );
          final contentWidth = math.min(context.w(358), availableWidth);
          final illustrationWidth = math.min(context.w(140), contentWidth);
          final illustrationHeight = illustrationWidth * (170.545455 / 140);

          return Container(
            padding: EdgeInsets.only(bottom: context.h(60)),
            constraints: BoxConstraints(maxWidth: contentWidth),
            child: Column(
              mainAxisAlignment: .center,
              children: [
                //* Empty State Illustration Section: artwork supplied by the screen.
                SizedBox(
                  key: ConversationListKey.emptyIllustration,
                  width: illustrationWidth,
                  height: illustrationHeight,
                  child: illustration,
                ),
                SizedBox(height: context.h(12)),
                //* Empty State Copy Section: title and supporting description.
                Text(
                  title,
                  key: ConversationListKey.emptyTitle,
                  textAlign: TextAlign.center,
                  style: typography.text1.copyWith(
                    color: colors.text.base.white,
                  ),
                ),
                SizedBox(height: context.h(12)),
                ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: context.w(308)),
                  child: Text(
                    description,
                    key: ConversationListKey.emptyDescription,
                    textAlign: TextAlign.center,
                    style: typography.text4Intrinsic.copyWith(
                      color: colors.text.base.whiteSecondary,
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
