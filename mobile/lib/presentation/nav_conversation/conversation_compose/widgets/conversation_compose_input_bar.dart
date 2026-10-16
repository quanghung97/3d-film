import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/common/widgets/loading/app_circular_progress.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_gradients.dart';
import 'package:lifelight/core/theme/app_typography.dart';
import 'package:lifelight/domain/conversation/entities/send_message_input.dart';
import 'package:lifelight/gen/assets.gen.dart';
import 'package:lifelight/l10n/app_localizations.dart';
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
    this.quote,
    this.onQuoteDismissed,
    super.key,
  });

  final TextEditingController controller;
  final ValueChanged<String>? onChanged;
  final VoidCallback? onSend;
  final String placeholder;
  final bool isSending;
  final bool enabled;
  final bool isLoading;

  /// The passage the question will quote, shown under "Asking the Priest"
  /// above the field (Figma `2174:28298`); null hides the header.
  final String? quote;

  /// Drops [quote] from the question.
  final VoidCallback? onQuoteDismissed;

  /// Height the quote header and its gap add above the field.
  static double get quoteHeaderExtent => 47.r + _quoteGap;

  static double get _quoteGap => 8.r;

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
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (quote case final quote?) ...[
            _QuoteHeader(quote: quote, onDismissed: onQuoteDismissed),
            SizedBox(height: _quoteGap),
          ],
          Row(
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
  });

  final double size;
  final bool enabled;
  final bool loading;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: size,
      child: IconButton(
        key: ConversationComposeKey.sendAction,
        onPressed: enabled && !loading ? onPressed : null,
        padding: EdgeInsets.zero,
        icon: Container(
          key: ConversationComposeKey.sendSurface,
          width: size - 8.r,
          height: size - 8.r,
          decoration: const BoxDecoration(
            shape: BoxShape.circle,
            gradient: AppGradients.subtleCardBorder,
          ),
          alignment: Alignment.center,
          child: loading
              ? AppCircularProgress(
                  key: ConversationComposeKey.sendLoading,
                  size: 20.r,
                )
              : Opacity(
                  opacity: enabled ? 1 : 0.5,
                  child: Assets.icons.iconSend.svg(width: 20.r, height: 20.r),
                ),
        ),
      ),
    );
  }
}
