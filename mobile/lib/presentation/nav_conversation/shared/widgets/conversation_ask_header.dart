import 'package:astara/common/widgets/app_back_button.dart';
import 'package:astara/common/widgets/keys/app_bar_wrapper_key.dart';
import 'package:astara/presentation/nav_conversation/shared/widgets/conversation_ask_history_action.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

/// Back and History controls from the Ask header (Figma 3208:7718).
class ConversationAskHeader extends StatelessWidget {
  const ConversationAskHeader({
    required this.onHistory,
    this.onBack,
    this.hasUnreadReply = false,
    super.key,
  });

  final VoidCallback? onBack;
  final VoidCallback onHistory;
  final bool hasUnreadReply;

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.only(left: context.w(20), right: context.w(11)),
    child: ConstrainedBox(
      constraints: BoxConstraints(minHeight: context.h(72)),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          if (onBack != null)
            AppBackButton(key: AppBarWrapperKey.backButton, onPressed: onBack)
          else
            const SizedBox.shrink(),
          ConversationAskHistoryAction(
            hasUnreadReply: hasUnreadReply,
            onPressed: onHistory,
          ),
        ],
      ),
    ),
  );
}
