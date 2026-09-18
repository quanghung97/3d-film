import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/common/widgets/app_bar_wrapper.dart';
import 'package:lifelight/gen/assets.gen.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/nav_conversation/conversation_list/keys/conversation_list_key.dart';

/// Header for the Conversation list with an affordance to compose a message.
class ConversationListHeader extends StatelessWidget {
  const ConversationListHeader({required this.onCompose, super.key});

  final VoidCallback onCompose;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 24.w),
      child: AppBarWrapper(
        hasLeading: false,
        title: l10n.askLetterListTitle,
        description: l10n.askLetterListSubtitle,
        trailing: Semantics(
          label: l10n.askLetterListComposeSemantics,
          button: true,
          child: InkWell(
            key: ConversationListKey.composeButton,
            onTap: onCompose,
            child: Assets.images.askLetterCompose.image(
              width: 30.w,
              height: 39.h,
              fit: BoxFit.contain,
              excludeFromSemantics: true,
            ),
          ),
        ),
      ),
    );
  }
}
