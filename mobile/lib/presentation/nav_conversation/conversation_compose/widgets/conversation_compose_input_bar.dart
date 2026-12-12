import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:astara/common/widgets/loading/app_circular_progress.dart';
import 'package:astara/core/theme/app_colors.dart';
import 'package:astara/core/theme/app_gradients.dart';
import 'package:astara/core/theme/app_typography.dart';
import 'package:astara/domain/conversation/entities/send_message_input.dart';
import 'package:astara/gen/assets.gen.dart';
import 'package:astara/l10n/app_localizations.dart';
import 'package:astara/presentation/nav_conversation/conversation_compose/keys/conversation_compose_key.dart';

class ConversationComposeInputBar extends StatelessWidget {
  const ConversationComposeInputBar({
    required this.controller,
    required this.placeholder,
    this.onChanged,
    this.onSend,
    this.isSending = false,
    this.enabled = true,
    this.isLoading = false,
    this.quote,
    this.onQuoteDismissed,
    this.guideStyle = false,
    this.inline = false,
    this.fieldKey = ConversationComposeKey.questionField,
    this.sendKey = ConversationComposeKey.sendAction,
    super.key,
  });

  final TextEditingController controller;
  final ValueChanged<String>? onChanged;

  /// Returns whether sending was accepted so rejected drafts stay editable.
  final bool Function()? onSend;
  final String placeholder;
  final bool isSending;
  final bool enabled;
  final bool isLoading;
  final bool guideStyle;
  final bool inline;
  final Key fieldKey;
  final Key sendKey;

  /// The passage the question will quote, shown under "Asking the Priest"
  /// above the field (Figma `2174:28298`); null hides the header.
  final String? quote;

  /// Drops [quote] from the question.
  final VoidCallback? onQuoteDismissed;

  /// Height the quote header and its gap add above the field.
  static double get quoteHeaderExtent => 47.r + _quoteGap;

  static double get _quoteGap => 8.r;

  /// Shared height of the collapsed field and the send action.
  double _controlSize(BuildContext context) => context.r(guideStyle ? 52 : 48);

  bool get _fieldEnabled => enabled && !isSending;

  bool _canSendText(String text) =>
      _fieldEnabled &&
      !isLoading &&
      onSend != null &&
      text.trim().isNotEmpty &&
      text.length <= SendMessageInput.maxMessageLength;

  void _submit() {
    if (!_canSendText(controller.text)) return;

    if (onSend?.call() == true) controller.clear();
  }

  @override
  Widget build(BuildContext context) {
    final keyboardVisible = MediaQuery.viewInsetsOf(context).bottom > 0;
    final controlSize = _controlSize(context);
    return Container(
      key: ConversationComposeKey.inputBar,
      padding: inline
          ? EdgeInsets.zero
          : guideStyle
          ? EdgeInsets.fromLTRB(
              context.w(12),
              context.h(12),
              context.w(12),
              keyboardVisible
                  ? context.h(12)
                  : math.max(
                      context.h(32),
                      MediaQuery.paddingOf(context).bottom,
                    ),
            )
          : EdgeInsets.fromLTRB(12.r, 16.r, 12.r, 16.r),
      decoration: BoxDecoration(
        color: inline ? null : context.appColors.input.wrapBackground,
        border: inline || guideStyle
            ? null
            : Border(
                top: BorderSide(
                  color: context.appColors.input.border,
                  width: 1.r,
                ),
              ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (quote case final quote?) ...[
            _QuoteHeader(quote: quote, onDismissed: onQuoteDismissed),
            SizedBox(height: _quoteGap),
          ],
          Row(
            children: [
              Expanded(child: _buildTextField(context, controlSize)),
              8.horizontalSpace,
              ValueListenableBuilder<TextEditingValue>(
                valueListenable: controller,
                builder: (_, value, _) => _SendButton(
                  buttonKey: sendKey,
                  size: controlSize,
                  guideStyle: guideStyle,
                  enabled: _canSendText(value.text),
                  loading: isLoading || isSending,
                  onPressed: _submit,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTextField(BuildContext context, double controlSize) {
    final typography = AppTypography.of(context);
    final inputStyle = inline
        ? typography.body.text4Mono
        : typography.body.text4;

    return ConstrainedBox(
      constraints: BoxConstraints(
        minHeight: controlSize,
        maxHeight: guideStyle ? math.max(controlSize, context.h(96)) : 96.r,
      ),
      child: TextField(
        key: fieldKey,
        controller: controller,
        enabled: _fieldEnabled,
        minLines: 1,
        maxLines: 3,
        maxLength: SendMessageInput.maxMessageLength,
        maxLengthEnforcement: guideStyle ? MaxLengthEnforcement.none : null,
        textInputAction: TextInputAction.send,
        onChanged: onChanged,
        onSubmitted: (_) => _submit(),
        onTapOutside: (_) => FocusScope.of(context).unfocus(),
        buildCounter:
            (_, {required currentLength, required isFocused, maxLength}) =>
                null,
        style: inputStyle.copyWith(color: context.appColors.text.base.white),
        decoration: InputDecoration(
          isDense: guideStyle,
          hintText: placeholder,
          hintStyle:
              (guideStyle && !inline
                      ? typography.body.text4Intrinsic
                      : inputStyle)
                  .copyWith(color: AppColors.conversationComposerPlaceholder),
          filled: true,
          fillColor: guideStyle
              ? context.appColors.text.base.white.withValues(alpha: 0.1)
              : AppColors.conversationComposerFieldFill,
          contentPadding: guideStyle
              ? EdgeInsets.only(
                  right: context.w(12),
                  top: context.h(6),
                  bottom: context.h(6),
                )
              : EdgeInsets.symmetric(horizontal: 16.r, vertical: 10.r),

          // Figma node 1402:12193.
          prefixIcon: Padding(
            padding: guideStyle
                ? EdgeInsets.symmetric(horizontal: context.w(12))
                : EdgeInsets.only(left: 16.r, right: 10.r, bottom: 2.h),
            child: Center(
              widthFactor: 1,
              heightFactor: 1,
              child: Assets.icons.iconMessageStar.image(
                width: context.r(guideStyle ? 32 : 30),
                height: context.r(guideStyle ? 32 : 30),
                fit: BoxFit.cover,
              ),
            ),
          ),
          prefixIconConstraints: BoxConstraints(
            minWidth: context.r(30),
            minHeight: guideStyle ? controlSize : context.r(30),
          ),
          border: _border(context),
          enabledBorder: _border(context),
          focusedBorder: _border(context, isFocused: true),
          disabledBorder: _border(context),
        ),
      ),
    );
  }

  OutlineInputBorder _border(BuildContext context, {bool isFocused = false}) =>
      OutlineInputBorder(
        borderRadius: BorderRadius.circular(context.r(guideStyle ? 80 : 26)),
        borderSide: BorderSide(
          color: isFocused
              ? context.appColors.text.base.white.withValues(alpha: 0.5)
              : guideStyle
              ? context.appColors.text.base.white.withValues(alpha: 0.18)
              : context.appColors.input.wrapBackground,
          width: 1.r,
        ),
      );
}

/// "Asking the Priest" over the quoted passage, with a × that drops it:
/// Lora 400/14 at 140% and Lora italic 400/12 at 140% in `tx-base-white`,
/// the × a 12px cross in `stroke-color 2`.
class _QuoteHeader extends StatelessWidget {
  const _QuoteHeader({required this.quote, required this.onDismissed});

  final String quote;
  final VoidCallback? onDismissed;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.appColors;
    final body = context.textTheme.body;

    return Padding(
      key: ConversationComposeKey.quoteHeader,
      padding: EdgeInsets.symmetric(vertical: 2.r),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  l10n.conversationComposeQuoteLabel,
                  key: ConversationComposeKey.quoteLabel,
                  style: body.text4Normal140.copyWith(
                    color: colors.text.base.white,
                  ),
                ),
                SizedBox(height: 6.r),
                Text(
                  '“$quote”',
                  key: ConversationComposeKey.quoteText,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: body.text5Normal140.copyWith(
                    fontStyle: FontStyle.italic,
                    color: colors.text.base.white,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(width: 10.r),
          Semantics(
            button: true,
            label: l10n.conversationComposeQuoteDismiss,
            excludeSemantics: true,
            child: GestureDetector(
              key: ConversationComposeKey.quoteDismiss,
              behavior: HitTestBehavior.opaque,
              onTap: onDismissed,
              child: SizedBox.square(
                dimension: 24.r,
                child: Center(
                  child: CustomPaint(
                    size: Size.square(12.r),
                    painter: _CrossPainter(color: colors.border.secondary),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// A 2px × filling its square.
class _CrossPainter extends CustomPainter {
  const _CrossPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;
    canvas
      ..drawLine(Offset.zero, Offset(size.width, size.height), paint)
      ..drawLine(Offset(size.width, 0), Offset(0, size.height), paint);
  }

  @override
  bool shouldRepaint(_CrossPainter oldDelegate) => color != oldDelegate.color;
}

class _SendButton extends StatelessWidget {
  const _SendButton({
    required this.size,
    required this.enabled,
    required this.loading,
    required this.onPressed,
    required this.buttonKey,
    required this.guideStyle,
  });

  final double size;
  final bool enabled;
  final bool loading;
  final VoidCallback onPressed;
  final Key buttonKey;
  final bool guideStyle;

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: size,
      child: IconButton(
        key: buttonKey,
        tooltip: AppLocalizations.of(context)!.conversationAskSendSemantics,
        onPressed: enabled && !loading ? onPressed : null,
        padding: EdgeInsets.zero,
        icon: Container(
          key: ConversationComposeKey.sendSurface,
          width: guideStyle ? size : size - 8.r,
          height: guideStyle ? size : size - 8.r,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: guideStyle
                ? AppGradients.conversationGuideSend
                : AppGradients.subtleCardBorder,
          ),
          alignment: Alignment.center,
          child: loading
              ? AppCircularProgress(
                  key: ConversationComposeKey.sendLoading,
                  size: 20.r,
                )
              : Opacity(
                  opacity: guideStyle || enabled ? 1 : 0.5,
                  child: Assets.icons.iconSend.svg(
                    width: context.r(guideStyle ? 24 : 20),
                    height: context.r(guideStyle ? 24 : 20),
                  ),
                ),
        ),
      ),
    );
  }
}
