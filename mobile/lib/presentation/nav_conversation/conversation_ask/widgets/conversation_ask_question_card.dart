import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_radius.dart';
import 'package:lifelight/core/theme/app_typography.dart';
import 'package:lifelight/domain/conversation/entities/send_message_input.dart';
import 'package:lifelight/gen/assets.gen.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/nav_conversation/conversation_compose/keys/conversation_compose_key.dart';

/// Multiline question card from Figma field 2830:7113 and send 2830:7122.
class ConversationAskQuestionCard extends StatelessWidget {
  const ConversationAskQuestionCard({
    required this.controller,
    required this.canAsk,
    required this.onSubmitted,
    super.key,
  });

  final TextEditingController controller;
  final bool canAsk;
  final ValueChanged<String> onSubmitted;

  bool _canSubmit(String text) =>
      canAsk &&
      text.trim().isNotEmpty &&
      text.length <= SendMessageInput.maxMessageLength;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final white = context.appColors.text.base.white;
    final body = context.textTheme.body;
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: context.w(4)),
      child: Container(
        constraints: BoxConstraints(minHeight: context.h(120)),
        decoration: BoxDecoration(
          color: AppColors.conversationComposerFieldFill,
          borderRadius: BorderRadius.circular(AppRadius.lg),
          border: Border.all(color: context.appColors.text.base.whiteFaint),
        ),
        padding: EdgeInsets.fromLTRB(
          context.w(16),
          context.h(16),
          context.w(4),
          context.h(4),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              key: ConversationComposeKey.askQuestionField,
              controller: controller,
              enabled: canAsk,
              minLines: 2,
              maxLines: 5,
              maxLength: SendMessageInput.maxMessageLength,
              maxLengthEnforcement: MaxLengthEnforcement.none,
              keyboardType: TextInputType.multiline,
              textInputAction: TextInputAction.newline,
              onTapOutside: (_) => FocusScope.of(context).unfocus(),
              style: body.text4Intrinsic.copyWith(color: white),
              decoration: InputDecoration(
                hintText: l10n.conversationAskPlaceholder,
                hintStyle: body.text4Intrinsic.copyWith(
                  color: AppColors.conversationComposerPlaceholder,
                ),
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                disabledBorder: InputBorder.none,
                isDense: true,
                contentPadding: EdgeInsets.zero,
                counterText: '',
              ),
            ),
            SizedBox(height: context.h(16)),
            Align(
              alignment: Alignment.bottomRight,
              child: ValueListenableBuilder<TextEditingValue>(
                valueListenable: controller,
                builder: (context, value, child) => IconButton(
                  key: ConversationComposeKey.askSend,
                  tooltip: l10n.conversationAskSendSemantics,
                  onPressed: _canSubmit(value.text)
                      ? () => onSubmitted(controller.text)
                      : null,
                  icon: Assets.icons.iconSend.svg(
                    width: context.r(24),
                    height: context.r(24),
                    colorFilter: ColorFilter.mode(white, BlendMode.srcIn),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
