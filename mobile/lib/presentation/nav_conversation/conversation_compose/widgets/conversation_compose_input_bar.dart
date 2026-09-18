import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/common/widgets/loading/app_circular_progress.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_radius.dart';
import 'package:lifelight/core/theme/app_typography.dart';
import 'package:lifelight/domain/conversation/entities/send_message_input.dart';
import 'package:lifelight/presentation/nav_conversation/conversation_compose/keys/conversation_compose_key.dart';

/// Bottom composer input that delegates text and submit behavior to its owner.
class ConversationComposeInputBar extends StatefulWidget {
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

  /// Whether the composer is waiting on the data that decides if it can send.
  ///
  /// Shows a spinner on the send action; the field itself stays usable so the
  /// reader can type while the entitlement resolves.
  final bool isLoading;

  @override
  State<ConversationComposeInputBar> createState() =>
      _ConversationComposeInputBarState();
}

class _ConversationComposeInputBarState
    extends State<ConversationComposeInputBar> {
  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_handleControllerChanged);
  }

  @override
  void didUpdateWidget(covariant ConversationComposeInputBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller == widget.controller) return;
    oldWidget.controller.removeListener(_handleControllerChanged);
    widget.controller.addListener(_handleControllerChanged);
  }

  @override
  void dispose() {
    widget.controller.removeListener(_handleControllerChanged);
    super.dispose();
  }

  void _handleControllerChanged() {
    if (mounted) setState(() {});
  }

  bool get _fieldEnabled => widget.enabled && !widget.isSending;

  bool get _canSend =>
      _fieldEnabled &&
      !widget.isLoading &&
      widget.onSend != null &&
      widget.controller.text.trim().isNotEmpty &&
      widget.controller.text.length <= SendMessageInput.maxMessageLength;

  void _submit() {
    if (_canSend) widget.onSend?.call();
    widget.controller.clear();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final typography = AppTypography.of(context);
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom > 0
        ? 12.r
        : math.max(32.r, MediaQuery.viewPaddingOf(context).bottom);
    final inputStyle = typography.body.text4Medium.copyWith(
      color: colors.text.onPrimary,
    );
    final placeholderStyle = inputStyle.copyWith(
      color: colors.text.placeholder,
    );

    return Container(
      key: ConversationComposeKey.inputBar,
      decoration: BoxDecoration(
        // Figma's bottom-input-bar fill is an unbound resolved value.
        color: const Color(0xFFFEF6DF),
        border: Border.all(color: colors.border.strong, width: 1.r),
      ),
      padding: EdgeInsets.only(
        // The one-pixel border is painted inside the Figma frame.
        top: 11.r,
        right: 16.r,
        bottom: bottomInset - 1.r,
        left: 16.r,
      ),
      child: Row(
        children: [
          //* Question Field Section: Capture the localized user question.
          Expanded(
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: 44.r, maxHeight: 96.r),
              child: TextField(
                key: ConversationComposeKey.questionField,
                controller: widget.controller,
                enabled: _fieldEnabled,
                minLines: 1,
                maxLines: 3,
                maxLength: SendMessageInput.maxMessageLength,
                buildCounter:
                    (
                      _, {
                      required currentLength,
                      required isFocused,
                      maxLength,
                    }) => null,
                onChanged: widget.onChanged,
                onSubmitted: (_) => _submit(),
                onTapOutside: (_) => FocusScope.of(context).unfocus(),
                textInputAction: TextInputAction.send,
                style: inputStyle,
                decoration: InputDecoration(
                  hintText: widget.placeholder,
                  hintStyle: placeholderStyle,
                  filled: true,
                  fillColor: Colors.white,
                  contentPadding: EdgeInsets.symmetric(horizontal: 16.r),
                  border: _defaultInputBorder(),
                  enabledBorder: _defaultInputBorder(),
                  focusedBorder: _defaultInputBorder(),
                  disabledBorder: _defaultInputBorder(),
                ),
              ),
            ),
          ),
          SizedBox(width: 8.r),
          //* Send Action Section: Submit only a non-empty question.
          DecoratedBox(
            decoration: BoxDecoration(
              color: colors.action.primary,
              borderRadius: BorderRadius.circular(AppRadius.xs / 2),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x33D4AF37),
                  offset: Offset(0, 4),
                  blurRadius: 12,
                ),
              ],
            ),
            child: SizedBox(
              width: 44.r,
              height: 44.r,
              child: IconButton(
                key: ConversationComposeKey.sendAction,
                onPressed: _canSend ? _submit : null,
                padding: EdgeInsets.zero,
                constraints: BoxConstraints.tightFor(width: 44.r, height: 44.r),
                icon: widget.isLoading
                    ? AppCircularProgress(
                        key: ConversationComposeKey.sendLoading,
                        size: 20.r,
                      )
                    : Icon(
                        Icons.north_east,
                        size: 24.r,
                        color: colors.text.onPrimary.withValues(
                          alpha: _canSend ? 1 : 0.5,
                        ),
                      ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  OutlineInputBorder _defaultInputBorder() {
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppRadius.xs / 2),
      borderSide: BorderSide.none,
    );
  }
}
