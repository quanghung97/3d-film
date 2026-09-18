import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/common/widgets/ask_priest_app_bar.dart';
import 'package:lifelight/gen/assets.gen.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/nav_conversation/conversation_compose/widgets/conversation_compose_empty_state.dart';

/// Background, header, and empty content for the Conversation composer.
class ConversationComposeBody extends StatelessWidget {
  const ConversationComposeBody({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Stack(
      fit: StackFit.expand,
      children: [
        Positioned.fill(
          child: Assets.images.imageOnboardingBackground.image(
            fit: BoxFit.cover,
          ),
        ),
        SafeArea(
          bottom: false,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              //* Conversation Header Section: back navigation, title, and quota copy.
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 20.w),
                child: const AskPriestAppBar(),
              ),
             
              //* Empty Composer Section: priest illustration and guidance.
              Expanded(
                child: Container(
                  alignment: Alignment.center,
                  child: ConversationComposeEmptyState(
                    illustration: Assets.images.conversationComposeEmpty.image(
                      fit: BoxFit.contain,
                      excludeFromSemantics: true,
                    ),
                    description: l10n.conversationComposeDescription,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
