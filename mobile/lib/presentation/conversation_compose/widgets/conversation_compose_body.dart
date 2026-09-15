import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/common/widgets/app_bar_wrapper.dart';
import 'package:lifelight/gen/assets.gen.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/conversation_compose/widgets/conversation_compose_empty_state.dart';

/// Background, header, and empty content for the Conversation composer.
class ConversationComposeBody extends StatelessWidget {
  const ConversationComposeBody({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Stack(
      fit: StackFit.expand,
      children: [
        Assets.images.imageOnboardingBackground.image(fit: BoxFit.cover),
        SafeArea(
          bottom: false,
          child: Column(
            children: [
              //* Conversation Header Section: back navigation, title, and quota copy.
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 20.w),
                child: AppBarWrapper(
                  title: l10n.askPriestTitle,
                  description: l10n.askPriestRemainingToday,
                ),
              ),
              //* Empty Composer Section: priest illustration and guidance.
              Expanded(
                child: Padding(
                  padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 0),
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
