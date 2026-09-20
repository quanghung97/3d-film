import 'package:flutter/material.dart';
import 'package:lifelight/common/widgets/keys/app_input_key.dart';
import 'package:lifelight/core/design_system/tokens/generated/app_token_font_families.g.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_typography.dart';
import 'package:lifelight/l10n/app_localizations.dart';

/// The live character count rendered below a multi-line [AppInput].
class AppInputCounter extends StatelessWidget {
  const AppInputCounter({
    required this.controller,
    required this.maxLength,
    this.textKey,
    super.key,
  });

  final TextEditingController controller;
  final int maxLength;

  /// Optional key for the rendered [Text], overriding the shared
  /// [AppInputKey.counter] when a screen mounts more than one textarea.
  final Key? textKey;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final typography = AppTypography.of(context);
    final l10n = AppLocalizations.of(context)!;
    return ValueListenableBuilder<TextEditingValue>(
      valueListenable: controller,
      builder: (context, value, _) => Text(
        l10n.inputCharacterCount(value.text.characters.length, maxLength),
        key: textKey ?? AppInputKey.counter,
        textAlign: TextAlign.right,
        style: typography.label.small.copyWith(
          fontFamily: AppTokenFontFamilies.normal,
          color: colors.text.muted,
        ),
      ),
    );
  }
}
