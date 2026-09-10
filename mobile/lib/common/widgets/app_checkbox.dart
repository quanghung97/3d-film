import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/common/widgets/keys/app_checkbox_key.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_gradients.dart';
import 'package:lifelight/core/theme/app_radius.dart';

/// A 20x20 checkbox with a brand-gradient border, matching Figma's
/// `checkbox` (On/Off) component. Off is an outline over a faint fill;
/// On fills the whole box with the gradient and draws a white checkmark.
class AppCheckbox extends StatelessWidget {
  const AppCheckbox({required this.value, required this.onChanged, super.key});

  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final borderRadius = BorderRadius.circular(AppRadius.xs);
    final size = 20.r;

    return Semantics(
      checked: value,
      child: GestureDetector(
        key: AppCheckboxKey.checkbox,
        onTap: () => onChanged(!value),
        child: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            // Both states stroke with the brand gradient; only the inner
            // fill differs (see below), so the border is unconditional.
            gradient: AppGradients.primaryBorder,
            borderRadius: borderRadius,
          ),
          padding: EdgeInsets.all(1.5.r),
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: value ? null : colors.surface.muted,
              gradient: value ? AppGradients.primaryBorder : null,
              borderRadius: BorderRadius.circular(AppRadius.xs - 1.5.r),
            ),
            child: value
                ? Icon(
                    Icons.check,
                    size: size * 0.5,
                    color: colors.text.onOverlay,
                  )
                : null,
          ),
        ),
      ),
    );
  }
}
