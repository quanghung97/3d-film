import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_gradients.dart';
import 'package:lifelight/core/theme/app_spacing.dart';
import 'package:lifelight/core/theme/app_typography.dart';
import 'package:lifelight/gen/assets.gen.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/rectification/keys/rectification_key.dart';

/// Screen E4's `bottom-input-bar` (Figma `2174:25044`): the text field and
/// send action for one Q&A answer turn.
///
/// SRS `REQ-RECT-05`: [enabled] is `false` once the session's dynamic Q&A
/// field is locked (`answeredCount == RectificationConstants.maxQuestions`)
/// or a result has already arrived — see `RectificationQaScreen`.
class RectificationQaComposer extends StatelessWidget {
  const RectificationQaComposer({
    required this.controller,
    required this.enabled,
    required this.isSending,
    required this.onSend,
    super.key,
  });

  final TextEditingController controller;
  final bool enabled;
  final bool isSending;
  final ValueChanged<String> onSend;

  /// Figma `2174:25044`: the field and the send button are both 52 tall, the
  /// field fully rounded at 26.
  static const _controlSize = 52.0;

  bool _canSend(String text) {
    return enabled && !isSending && text.trim().isNotEmpty;
  }

  void _submit() {
    final text = controller.text;

    if (!_canSend(text)) return;

    onSend(text);
    controller.clear();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.appColors;
    final body = context.textTheme.body;

    final hintStyle = body.text4Intrinsic.copyWith(
      color: AppColors.rectificationComposerPlaceholder,
    );

    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.rectificationComposerBarFill,
        border: Border(top: BorderSide(color: colors.stroke.strokeColor3)),
      ),
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          AppSpacing.md,
          AppSpacing.md,
          AppSpacing.xxl,
          AppSpacing.md,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(
              child: ConstrainedBox(
                key: RectificationKey.qaComposerFieldWrapper,
                constraints: BoxConstraints(minHeight: _controlSize.r),
                child: TextField(
                  key: RectificationKey.qaComposerField,
                  controller: controller,
                  enabled: enabled,
                  minLines: 1,
                  maxLines: 4,
                  textInputAction: TextInputAction.send,
                  onSubmitted: (_) => _submit(),
                  onTapOutside: (_) {
                    FocusScope.of(context).unfocus();
                  },
                  style: body.text4Intrinsic.copyWith(
                    color: colors.text.base.white,
                  ),
                  decoration: InputDecoration(
                    isCollapsed: true,
                    filled: true,
                    fillColor: AppColors.rectificationComposerFieldFill,
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: AppSpacing.lg,
                      vertical: 17.r,
                    ),
                    hintMaxLines: 1,
                    hintText: l10n.rectificationQaComposerPlaceholder,
                    hintStyle: hintStyle,
                    prefixIcon: Padding(
                      padding: EdgeInsets.only(left: AppSpacing.lg),
                      child: Assets.icons.iconRectificationComposerSparkle
                          .image(width: 24.r, height: 24.r),
                    ),
                    prefixIconConstraints: BoxConstraints(
                      minWidth: 24.r,
                      minHeight: 24.r,
                    ),
                    border: _border(colors.border.faint),
                    enabledBorder: _border(colors.border.faint),
                    disabledBorder: _border(colors.border.faint),
                    focusedBorder: _border(colors.border.strong),
                  ),
                ),
              ),
            ),
            SizedBox(width: AppSpacing.sm),
            ValueListenableBuilder<TextEditingValue>(
              valueListenable: controller,
              builder: (_, value, _) {
                return _SendButton(
                  enabled: _canSend(value.text),
                  onPressed: _submit,
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  OutlineInputBorder _border(Color color) => OutlineInputBorder(
    borderRadius: BorderRadius.circular(_controlSize.r / 2),
    borderSide: BorderSide(color: color),
  );
}

/// The round gradient send affordance (Figma `2174:25044` `send-btn`).
class _SendButton extends StatelessWidget {
  const _SendButton({required this.enabled, required this.onPressed});

  final bool enabled;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return Opacity(
      opacity: enabled ? 1 : 0.5,
      child: SizedBox(
        width: RectificationQaComposer._controlSize.r,
        height: RectificationQaComposer._controlSize.r,
        child: DecoratedBox(
          decoration: const BoxDecoration(
            shape: BoxShape.circle,
            gradient: AppGradients.subtleCardBorder,
          ),
          child: Material(
            color: Colors.transparent,
            shape: const CircleBorder(),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              key: RectificationKey.qaComposerSendButton,
              onTap: enabled ? onPressed : null,
              child: Center(
                child: Assets.icons.iconSend.svg(
                  width: 24.r,
                  height: 24.r,
                  colorFilter: ColorFilter.mode(
                    colors.text.darkBlue.primary,
                    BlendMode.srcIn,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
