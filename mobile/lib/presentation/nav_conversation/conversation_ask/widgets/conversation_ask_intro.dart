import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_typography.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/nav_conversation/conversation_compose/keys/conversation_compose_key.dart';

/// Introduction from Figma text nodes 2830:7034 and 2830:7035.
class ConversationAskIntro extends StatelessWidget {
  const ConversationAskIntro({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final body = context.textTheme.body;
    final colors = context.appColors.text.base;
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: context.w(4)),
      child: Column(
        children: [
          Text(
            l10n.conversationAskTitle,
            key: ConversationComposeKey.askTitle,
            textAlign: TextAlign.center,
            style: body.text1Intrinsic.medium.copyWith(color: colors.white),
          ),
          SizedBox(height: context.h(4)),
          Text(
            l10n.conversationAskDescription,
            key: ConversationComposeKey.askDescription,
            textAlign: TextAlign.center,
            style: body.text5Intrinsic128.copyWith(
              color: colors.whiteSecondary,
            ),
          ),
        ],
      ),
    );
  }
}
