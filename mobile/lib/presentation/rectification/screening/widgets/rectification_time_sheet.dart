import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/common/widgets/app_dialog_bg.dart';
import 'package:lifelight/common/widgets/button/app_button.dart';
import 'package:lifelight/common/widgets/dialog_bottom_sheet/app_bottom_sheet.dart';
import 'package:lifelight/common/widgets/time_picker/app_time_picker.dart';
import 'package:lifelight/common/widgets/time_picker/app_time_picker_tone.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_spacing.dart';
import 'package:lifelight/core/theme/app_typography.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/rectification/keys/rectification_key.dart';

/// The dark 24-hour time sheet the screening range fields open.
///
/// Mirrors the synastry profile's `AppTimePickerSheet` but sits on the dark
/// dialog frame the rest of rectification uses. The chosen time is only
/// reported on Save, so dismissing the sheet leaves the field untouched.
class RectificationTimeSheet extends StatefulWidget {
  const RectificationTimeSheet({
    required this.title,
    required this.initial,
    required this.onSaved,
    super.key,
  });

  final String title;
  final TimeOfDay initial;
  final ValueChanged<TimeOfDay> onSaved;

  /// Opens the sheet and resolves once it is dismissed.
  static Future<void> show(
    BuildContext context, {
    required String title,
    required TimeOfDay initial,
    required ValueChanged<TimeOfDay> onSaved,
  }) {
    return AppBottomSheet.show<void>(
      context: context,
      builder: (_) => RectificationTimeSheet(
        title: title,
        initial: initial,
        onSaved: onSaved,
      ),
    );
  }

  @override
  State<RectificationTimeSheet> createState() => _RectificationTimeSheetState();
}

class _RectificationTimeSheetState extends State<RectificationTimeSheet> {
  late TimeOfDay _selected = widget.initial;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.appColors;

    return Padding(
      padding: EdgeInsets.all(AppSpacing.lg),
      child: Stack(
        children: [
          const Positioned.fill(child: AppDialogBg(isDark: true)),
          Padding(
            padding: EdgeInsets.symmetric(
              horizontal: AppSpacing.lg,
              vertical: AppSpacing.xl,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.title,
                  style: context.textTheme.body.text3Intrinsic.semibold
                      .copyWith(color: colors.text.base.white),
                ),
                SizedBox(height: AppSpacing.lg),
                Center(
                  child: AppTimePicker(
                    initialTime: _selected,
                    use24Hour: true,
                    tone: AppTimePickerTone.dark,
                    onChanged: (time) => _selected = time,
                  ),
                ),
                SizedBox(height: 20.r),
                AppButton(
                  buttonKey: RectificationKey.screeningTimeSheetSaveButton,
                  label: l10n.journalComposeSave,
                  onPressed: () {
                    widget.onSaved(_selected);
                    Navigator.of(context).pop();
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
