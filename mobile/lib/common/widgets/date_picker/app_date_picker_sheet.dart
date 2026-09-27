import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/common/widgets/button/app_button.dart';
import 'package:lifelight/common/widgets/date_picker/app_date_picker.dart';
import 'package:lifelight/core/theme/app_typography.dart';

class AppDatePickerSheet extends StatefulWidget {
  final ValueChanged<DateTime> onSaved;
  final DateTime? initial;

  const AppDatePickerSheet({required this.onSaved, super.key, this.initial});

  @override
  State<AppDatePickerSheet> createState() => _AppDatePickerSheetState();
}

class _AppDatePickerSheetState extends State<AppDatePickerSheet> {
  late final ValueNotifier<DateTime> _selectedDate;

  @override
  void initState() {
    super.initState();
    _selectedDate = ValueNotifier<DateTime>(widget.initial ?? DateTime(2000));
  }

  @override
  void dispose() {
    _selectedDate.dispose();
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
              l10n.synastryBirthDateLabel,
              style: context.textTheme.body.text1.semibold,
            ),
            16.verticalSpace,
            Expanded(
              child: ValueListenableBuilder(
                valueListenable: _selectedDate,
                builder: (context, value, child) {
                  return AppDatePicker(
                    initialDate: value,
                    onChanged: (date) {
                      _selectedDate.value = date;
                    },
                  );
                },
              ),
            ),
            40.verticalSpace,
            AppButton(
              label: l10n.journalComposeSave,
              onPressed: () {
                widget.onSaved(_selectedDate.value);
                Navigator.of(context).pop();
              },
            ),
          ],
        ),
      ),
    );
  }
}
