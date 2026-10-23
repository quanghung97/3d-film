import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/common/widgets/app_bar_wrapper.dart';
import 'package:lifelight/core/theme/app_typography.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/nav_conversation/conversation_list/keys/conversation_list_key.dart';

/// Compact History header from Figma node 2830:23771.
class ConversationListHeader extends StatelessWidget {
  const ConversationListHeader({required this.onBack, super.key});

  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Padding(
      key: ConversationListKey.header,
      padding: EdgeInsets.symmetric(horizontal: context.w(20)),
      child: AppBarWrapper(
        title: l10n.conversationHistoryTitle,
        titleStyle: context.textTheme.body.text2Intrinsic.medium,
        padding: EdgeInsets.symmetric(vertical: context.h(16)),
        onBack: onBack,
        backButtonKey: ConversationListKey.backButton,
      ),
    );
  }
}
