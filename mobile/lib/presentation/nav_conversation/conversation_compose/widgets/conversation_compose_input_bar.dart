import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/common/widgets/loading/app_circular_progress.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_gradients.dart';
import 'package:lifelight/core/theme/app_typography.dart';
import 'package:lifelight/domain/conversation/entities/send_message_input.dart';
import 'package:lifelight/gen/assets.gen.dart';
import 'package:lifelight/presentation/nav_conversation/conversation_compose/keys/conversation_compose_key.dart';

class ConversationComposeInputBar extends StatelessWidget {
  const ConversationComposeInputBar({
    required this.controller,
    required this.placeholder,
    this.onChanged,
    this.onSend,
    this.isSending = false,
    this.enabled = true,
    this.isLoading = false,
    super.key,
  });

  final TextEditingController controller;
  final ValueChanged<String>? onChanged;
  final VoidCallback? onSend;
  final String placeholder;
  final bool isSending;
  final bool enabled;
  final bool isLoading;

  /// Shared height of the collapsed field and the send action.
  static double get _controlSize => 48.r;

  bool get _fieldEnabled => enabled && !isSending;

  bool _canSendText(String text) =>
      _fieldEnabled &&
      !isLoading &&
      onSend != null &&
      text.trim().isNotEmpty &&
      text.length <= SendMessageInput.maxMessageLength;

  void _submit() {
    if (!_canSendText(controller.text)) return;

    onSend?.call();
    controller.clear();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      key: ConversationComposeKey.inputBar,
      padding: EdgeInsets.fromLTRB(12.r, 16.r, 12.r, 16.r),
      decoration: BoxDecoration(
        color: context.appColors.input.wrapBackground,
        border: Border(
          top: BorderSide(color: context.appColors.input.border, width: 1.r),
        ),
      ),
      child: Row(
        children: [
          Expanded(child: _buildTextField(context)),
          8.horizontalSpace,
          ValueListenableBuilder<TextEditingValue>(
            valueListenable: controller,
            builder: (_, value, _) => _SendButton(
              size: _controlSize,
              enabled: _canSendText(value.text),
              loading: isLoading || isSending,
              onPressed: _submit,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTextField(BuildContext context) {
    final typography = AppTypography.of(context);

    return ConstrainedBox(
      constraints: BoxConstraints(minHeight: _controlSize, maxHeight: 96.r),
      child: TextField(
        key: ConversationComposeKey.questionField,
        controller: controller,
        enabled: _fieldEnabled,
        minLines: 1,
        maxLines: 3,
        maxLength: SendMessageInput.maxMessageLength,
        textInputAction: TextInputAction.send,
        onChanged: onChanged,
        onSubmitted: (_) => _submit(),
        onTapOutside: (_) => FocusScope.of(context).unfocus(),
        buildCounter:
            (_, {required currentLength, required isFocused, maxLength}) =>
                null,
        style: typography.body.text4.copyWith(
          color: context.appColors.text.base.white,
        ),
        decoration: InputDecoration(
          hintText: placeholder,
          hintStyle: typography.body.text4.copyWith(
            color: const Color(0xFF8E8E93),
          ),
          filled: true,
          fillColor: const Color(0xFF1D1F20),
          contentPadding: EdgeInsets.symmetric(
            horizontal: 16.r,
            vertical: 10.r,
          ),

          // Figma node 1402:12193.
          prefixIcon: Padding(
            padding: EdgeInsets.only(left: 16.r, right: 10.r, bottom: 2.h),
            child: Assets.icons.iconMessageStar.image(
              width: 30.r,
              height: 30.r,
              fit: BoxFit.cover,
            ),
          ),
          prefixIconConstraints: BoxConstraints(
            minWidth: 30.r,
            minHeight: 30.r,
          ),
          border: _border(context),
          enabledBorder: _border(context),
          focusedBorder: _border(context, isFocused: true),
          disabledBorder: _border(context),
        ),
      ),
    );
  }

  OutlineInputBorder _border(BuildContext context, {bool? isFocused = false}) =>
      OutlineInputBorder(
        borderRadius: BorderRadius.circular(26.r),
        borderSide: BorderSide(
          color: isFocused!
              ? context.appColors.text.base.white.withValues(alpha: 0.5)
              : context.appColors.input.wrapBackground,
          width: 1.r,
        ),
      );
}

class _SendButton extends StatelessWidget {
  const _SendButton({
    required this.size,
    required this.enabled,
    required this.loading,
    required this.onPressed,
  });

  final double size;
  final bool enabled;
  final bool loading;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: size,
      child: DecoratedBox(
        decoration: const BoxDecoration(
          shape: BoxShape.circle,
          // Nếu bạn download chính background của send-btn từ Figma
          // thì thay phần này bằng DecorationImage.
          gradient: AppGradients.subtleCardBorder,
        ),
        child: IconButton(
          key: ConversationComposeKey.sendAction,
          onPressed: enabled && !loading ? onPressed : null,
          padding: EdgeInsets.zero,
          icon: loading
              ? AppCircularProgress(
                  key: ConversationComposeKey.sendLoading,
                  size: 20.r,
                )
              : Opacity(
                  opacity: enabled ? 1 : 0.5,
                  child: Assets.icons.iconSend.svg(width: 24.r, height: 24.r),
                ),
        ),
      ),
    );
  }
}
