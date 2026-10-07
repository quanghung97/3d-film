import 'package:flutter/material.dart';
import 'package:lifelight/common/widgets/input/app_input.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_spacing.dart';
import 'package:lifelight/core/theme/app_typography.dart';
import 'package:lifelight/shared/extensions/datetime_extensions.dart';

/// One labelled, read-only time field of the screening range.
///
/// The value reads as 12-hour `hh:mm AM|PM` (like the synastry profile's
/// birth-time field) while the sheet it opens works in 24 hours.
class RectificationRangeField extends StatelessWidget {
  const RectificationRangeField({
    required this.label,
    required this.value,
    required this.fieldKey,
    required this.onTap,
    super.key,
  });

  final String label;
  final TimeOfDay? value;
  final Key fieldKey;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final locale = Localizations.localeOf(context);
    final time = value;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          label,
          style: context.textTheme.body.text4Intrinsic.medium.copyWith(
            color: context.appColors.text.base.white,
          ),
        ),
        SizedBox(height: AppSpacing.xs),
        AppInput(
          type: AppInputType.time,
          tone: AppInputTone.dark,
          fieldKey: fieldKey,
          readOnly: true,
          placeholder: '--:--',
          initialValue: time == null
              ? ''
              : DateTime(
                  2000,
                  1,
                  1,
                  time.hour,
                  time.minute,
                ).toLocaleTimeWithPeriod(locale: locale),
          onTap: onTap,
        ),
      ],
    );
  }
}
