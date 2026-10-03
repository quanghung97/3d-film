import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_typography.dart';

/// Underlined text action under the focused orbit section (Figma
/// `Frame 1000004543` / `Frame 1000004544`: Manjari 400/14 at 140%,
/// underlined, `Text/tx-base-white-secondary`, 4px vertical padding).
///
/// The underline is a bottom border rather than [TextDecoration.underline]:
/// Manjari has no Vietnamese letters such as ế, ề, ậ or ỏ, and a text
/// decoration breaks wherever a fallback font takes over those glyphs. A
/// border stays one continuous line under the whole label.
class TransitOrbitLink extends StatelessWidget {
  const TransitOrbitLink({
    required this.label,
    required this.onTap,
    this.labelKey,
    super.key,
  });

  final String label;

  /// Null renders the link without an action.
  final VoidCallback? onTap;

  /// Key for the label text, which tests read and tap.
  final Key? labelKey;

  @override
  Widget build(BuildContext context) {
    final color = context.appColors.text.base.whiteSecondary;
    return Semantics(
      button: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: 4.r),
          child: DecoratedBox(
            decoration: BoxDecoration(
              border: Border(bottom: BorderSide(color: color)),
            ),
            child: Text(
              label,
              key: labelKey,
              textAlign: TextAlign.right,
              style: context.textTheme.body.text4Normal140.fontNormal.copyWith(
                color: color,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
