import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/common/widgets/keys/app_message_bubble_key.dart';
import 'package:lifelight/common/widgets/message_bubble/app_message_bubble_alignment.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_radius.dart';
import 'package:lifelight/core/theme/app_spacing.dart';
import 'package:lifelight/core/theme/app_typography.dart';

/// A chat bubble for the rectification Q&A conversation (Figma `303:1435`
/// assistant / `303:1439` user), with an optional caption outside the bubble.
///
/// [child] is opaque content — e.g. `AppStreamingMarkdownV2` for an assistant
/// turn, or a plain `Text` for a user turn — so this widget never renders
/// text itself.
///
enum MesageBubbleMode { light, dark }

class AppMessageBubble extends StatelessWidget {
  const AppMessageBubble({
    required this.child,
    required this.alignment,
    this.timestamp,
    this.bubbleMode = MesageBubbleMode.dark,
    super.key,
  });

  final Widget child;
  final AppMessageBubbleAlignment alignment;

  /// Optional caption shown outside the bubble, aligned to the same edge.
  final String? timestamp;

  /// Figma-specified cap on the assistant bubble's width (`303:1435`, fixed
  /// 290 inside a 310-wide row). The user bubble hugs its content instead.
  static const _assistantMaxWidth = 290.0;

  final MesageBubbleMode bubbleMode;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final isAssistant = alignment == AppMessageBubbleAlignment.assistant;
    final borderRadius = isAssistant
        ? BorderRadius.only(
            topLeft: Radius.circular(AppRadius.xs),
            topRight: Radius.circular(AppRadius.lg),
            bottomRight: Radius.circular(AppRadius.lg),
            bottomLeft: Radius.circular(AppRadius.lg),
          )
        : BorderRadius.only(
            topLeft: Radius.circular(AppRadius.lg),
            topRight: Radius.circular(AppRadius.xs),
            bottomRight: Radius.circular(AppRadius.lg),
            bottomLeft: Radius.circular(AppRadius.lg),
          );

    final fill = isAssistant
        ? Colors.white.withValues(alpha: 0.5)
        : colors.chip.selectedBackground;

    final bubble = DecoratedBox(
      key: AppMessageBubbleKey.bubble,
      decoration: BoxDecoration(
        color: fill,
        borderRadius: borderRadius,
        border: Border.all(color: colors.border.strong),
      ),
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          AppSpacing.lg,
          AppSpacing.md,
          AppSpacing.lg,
          AppSpacing.md,
        ),
        child: child,
      ),
    );

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: isAssistant
          ? CrossAxisAlignment.start
          : CrossAxisAlignment.end,
      children: [
        isAssistant
            ? ConstrainedBox(
                constraints: BoxConstraints(maxWidth: _assistantMaxWidth.w),
                child: bubble,
              )
            : bubble,
        if (timestamp != null) ...[
          SizedBox(height: AppSpacing.xs),
          Text(
            timestamp!,
            key: AppMessageBubbleKey.timestamp,
            style: context.textTheme.body.text6
                .copyWith(color: colors.text.muted)
                .fontNormal,
          ),
        ],
      ],
    );
  }
}
