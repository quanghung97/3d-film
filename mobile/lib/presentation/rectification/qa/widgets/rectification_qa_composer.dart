import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_radius.dart';
import 'package:lifelight/core/theme/app_spacing.dart';
import 'package:lifelight/core/theme/app_typography.dart';
import 'package:lifelight/gen/assets.gen.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/rectification/keys/rectification_key.dart';

/// Screen E3's `bottom-input-bar` (Figma `304:1467`): the text field and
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

    final inactiveBorder = _inputBorder(color: Colors.transparent);

    final focusedBorder = _inputBorder(color: colors.border.strong);

    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: AppSpacing.xs,
      ).copyWith(bottom: AppSpacing.xs),
      child: ClipRect(
        child: Container(
          padding: EdgeInsets.symmetric(
            horizontal: AppSpacing.lg,
            vertical: AppSpacing.md,
          ),
          decoration: BoxDecoration(
            border: Border.all(color: colors.border.strong, width: 1.r),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: ConstrainedBox(
                  key: RectificationKey.qaComposerFieldWrapper,
                  constraints: BoxConstraints(minHeight: 44.r),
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
                    style: body.text4Medium.copyWith(
                      color: colors.text.darkBlue.primary,
                    ),
                    decoration: InputDecoration(
                      isCollapsed: true,
                      filled: true,
                      fillColor: colors.input.background,
                      contentPadding: EdgeInsets.fromLTRB(
                        12.r,
                        12.r,
                        16.r,
                        12.r,
                      ),
                      hintMaxLines: 1,
                      hintText: l10n.rectificationQaComposerPlaceholder,
                      hintStyle: body.text4Medium.copyWith(
                        color: colors.text.placeholder,
                      ),
                      border: inactiveBorder,
                      enabledBorder: inactiveBorder,
                      disabledBorder: inactiveBorder,
                      focusedBorder: focusedBorder,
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
      ),
    );
  }

  OutlineInputBorder _inputBorder({required Color color}) {
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppRadius.xxs),
      borderSide: BorderSide(color: color, width: 1.r),
    );
  }
}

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
        width: 44.r,
        height: 44.r,
        child: Material(
          color: colors.action.primary,
          borderRadius: BorderRadius.circular(AppRadius.xxs),
          child: InkWell(
            key: RectificationKey.qaComposerSendButton,
            borderRadius: BorderRadius.circular(AppRadius.xxs),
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
    );
  }
}
