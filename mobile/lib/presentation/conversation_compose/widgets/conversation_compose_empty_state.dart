import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_typography.dart';
import 'package:lifelight/presentation/conversation_compose/keys/conversation_compose_key.dart';

/// Empty compose content rendered above the composer input bar.
class ConversationComposeEmptyState extends StatelessWidget {
  const ConversationComposeEmptyState({
    required this.illustration,
    required this.description,
    super.key,
  });

  final Widget illustration;
  final String description;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final typography = AppTypography.of(context);

    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        key: ConversationComposeKey.content,
        constraints: BoxConstraints(maxWidth: 358.r, minHeight: 358.r),
        child: SizedBox(
          width: double.infinity,
          child: Padding(
            padding: EdgeInsets.all(24.r),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                //* Illustration Section: Center the supplied priest artwork.
                SizedBox(width: 143.r, height: 254.r, child: illustration),
                SizedBox(height: 20.r),
                //* Description Section: Explain how to begin a conversation.
                Text(
                  description,
                  key: ConversationComposeKey.description,
                  textAlign: TextAlign.center,
                  style: typography.body.text4Intrinsic.copyWith(
                    color: colors.text.base.white.withValues(alpha: 0.8),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
