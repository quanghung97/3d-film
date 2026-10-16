import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/common/widgets/markdown/app_streaming_markdown_v2.dart';
import 'package:lifelight/common/widgets/message_bubble/app_message_bubble.dart';
import 'package:lifelight/common/widgets/message_bubble/app_message_bubble_alignment.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_typography.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/rectification/keys/rectification_key.dart';

/// The placeholder assistant bubble shown while a rectification turn is
/// streaming but has yielded no text yet.
///
/// Mirrors the conversation-detail waiting state: an empty
/// [AppStreamingMarkdownV2] whose `waitingLabel` renders the animated dots
/// beside status copy, so an in-flight SSE round-trip reads as The Priest
/// composing a reply rather than as a frozen screen. It disappears the
/// moment the first `text_delta` lands and the real keyed bubble takes over.
class RectificationQaPendingBubble extends StatelessWidget {
  const RectificationQaPendingBubble({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Column(
      crossAxisAlignment: .start,
      children: [
        Text(
          l10n.conversationDetailPriestReadingLabel,
          style: context.textTheme.body.text4Intrinsic.medium.copyWith(
            color: context.appColors.text.base.white,
          ),
        ),

        SizedBox(height: 4.h),
        AppMessageBubble(
          key: RectificationKey.qaPendingBubble,
          alignment: AppMessageBubbleAlignment.assistant,
          child: AppStreamingMarkdownV2(
            surface: AppMarkdownSurface.dark,
            text: '',
            isStreaming: true,
            waitingLabel: l10n.rectificationQaWaitingLabel,
            indicatorColor: context.appColors.text.base.white,
          ),
        ),
      ],
    );
  }
}
