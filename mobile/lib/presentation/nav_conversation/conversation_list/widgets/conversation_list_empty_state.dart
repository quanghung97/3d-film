import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/common/widgets/button/app_button.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_typography.dart';
import 'package:lifelight/gen/assets.gen.dart';
import 'package:lifelight/presentation/nav_conversation/conversation_list/keys/conversation_list_key.dart';

/// The reusable empty conversation-list visual.
class ConversationListEmptyState extends StatelessWidget {
  const ConversationListEmptyState({
    required this.illustration,
    required this.onStartAsking,
    required this.title,
    required this.description,
    required this.startAskingLabel,
    super.key,
  });

  final Widget illustration;
  final VoidCallback onStartAsking;
  final String title;
  final String description;
  final String startAskingLabel;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final typography = context.textTheme.body;

    return KeyedSubtree(
      key: ConversationListKey.emptyState,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final horizontalInset = 16.w;
          final availableWidth = math.max(
            0.0,
            constraints.maxWidth - (horizontalInset * 2),
          );
          final contentWidth = math.min(358.w, availableWidth);
          final illustrationWidth = math.min(140.w, contentWidth);
          final illustrationHeight = illustrationWidth * (170.545455 / 140);
          final buttonWidth = math.min(290.w, contentWidth);

          return SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(
              horizontalInset,
              12.h,
              horizontalInset,
              24.h,
            ),
            child: Center(
              child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: contentWidth),
                child: Padding(
                  padding: EdgeInsets.symmetric(vertical: 48.h),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      //* Empty State Illustration Section: artwork supplied by the screen.
                      SizedBox(
                        key: ConversationListKey.emptyIllustration,
                        width: illustrationWidth,
                        height: illustrationHeight,
                        child: illustration,
                      ),
                      SizedBox(height: 12.h),
                      //* Empty State Copy Section: title and supporting description.
                      Text(
                        title,
                        key: ConversationListKey.emptyTitle,
                        textAlign: TextAlign.center,
                        style: typography.text1.copyWith(
                          color: colors.text.base.white,
                        ),
                      ),
                      SizedBox(height: 12.h),
                      ConstrainedBox(
                        constraints: BoxConstraints(maxWidth: 308.w),
                        child: Text(
                          description,
                          key: ConversationListKey.emptyDescription,
                          textAlign: TextAlign.center,
                          style: typography.text4Intrinsic.copyWith(
                            color: colors.text.base.whiteSecondary,
                          ),
                        ),
                      ),
                      SizedBox(height: 12.h),
                      //* Start Asking Section: primary action supplied by the screen.
                      SizedBox(
                        width: buttonWidth,
                        child: AppButton(
                          label: startAskingLabel,
                          onPressed: onStartAsking,
                          size: AppButtonSize.l,
                          leading: Assets.images.askLetterCompose.image(
                            width: 24.r,
                            height: 24.r,
                            fit: BoxFit.contain,
                            excludeFromSemantics: true,
                          ),
                          buttonKey: ConversationListKey.startAskingButton,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
