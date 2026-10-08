import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/common/widgets/button/app_button.dart';
import 'package:lifelight/common/widgets/time_picker/app_time_picker.dart';
import 'package:lifelight/core/theme/app_typography.dart';

class AppTimePickerSheet extends StatefulWidget {
  final ValueChanged<TimeOfDay> onSaved;
  final TimeOfDay? initial;
  final Key? saveButtonKey;

  const AppTimePickerSheet({
    required this.onSaved,
    super.key,
    this.initial,
    this.saveButtonKey,
  });

  @override
  State<AppTimePickerSheet> createState() => _AppTimePickerSheetState();
}

class _AppTimePickerSheetState extends State<AppTimePickerSheet> {
  late final ValueNotifier<TimeOfDay> _selectedTime;

  @override
  void initState() {
    super.initState();
    _selectedTime = ValueNotifier<TimeOfDay>(widget.initial ?? TimeOfDay.now());
  }

  @override
  void dispose() {
    _selectedTime.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 24.w),
        child: Column(
          crossAxisAlignment: .start,
          children: [
            32.verticalSpace,
            Text(
              l10n.synastryBirthTimeLabel,
              style: context.textTheme.body.text1.semibold,
            ),
            16.verticalSpace,
            Expanded(
              child: ValueListenableBuilder(
                valueListenable: _selectedTime,
                builder: (context, value, child) {
                  return AppTimePicker(
                    initialTime: value,
                    onChanged: (time) {
                      _selectedTime.value = time;
                    },
                  );
                },
              ),
            ),
            40.verticalSpace,
            AppButton(
              buttonKey: widget.saveButtonKey,
              label: l10n.journalComposeSave,
              onPressed: () {
                widget.onSaved(_selectedTime.value);
                Navigator.of(context).pop();
              },
            ),
          ],
        ),
      ),
    );
  }
}
