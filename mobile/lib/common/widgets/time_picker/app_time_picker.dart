import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/common/widgets/date_picker/widgets/app_date_picker_wheel.dart';
import 'package:lifelight/common/widgets/keys/app_time_picker_key.dart';
import 'package:lifelight/common/widgets/time_picker/app_time_picker_period.dart';
import 'package:lifelight/common/widgets/time_picker/app_time_picker_tone.dart';
import 'package:lifelight/common/widgets/time_picker/cubit/app_time_picker_cubit.dart';
import 'package:lifelight/common/widgets/time_picker/widgets/app_time_picker_period_toggle.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/l10n/app_localizations.dart';

/// Reusable smooth hour/minute picker with an AM/PM selector.
class AppTimePicker extends StatefulWidget {
  const AppTimePicker({
    this.initialTime = const TimeOfDay(hour: 16, minute: 0),
    this.onChanged,
    this.onPeriodChanged,
    this.hourWheelKey,
    this.minuteWheelKey,
    this.hourSelectedValueKey,
    this.minuteSelectedValueKey,
    this.amKey,
    this.pmKey,
    this.tone = AppTimePickerTone.light,
    this.use24Hour = false,
    super.key,
  });

  final TimeOfDay initialTime;
  final ValueChanged<TimeOfDay>? onChanged;
  final ValueChanged<AppTimePickerPeriod>? onPeriodChanged;
  final Key? hourWheelKey;
  final Key? minuteWheelKey;
  final Key? hourSelectedValueKey;
  final Key? minuteSelectedValueKey;
  final Key? amKey;
  final Key? pmKey;

  /// Which surface this picker is drawn for; see [AppTimePickerTone].
  final AppTimePickerTone tone;

  /// Shows a 0–23 hour wheel and hides the AM/PM toggle.
  final bool use24Hour;

  @override
  State<AppTimePicker> createState() => _AppTimePickerState();
}

class _AppTimePickerState extends State<AppTimePicker> {
  late final AppTimePickerCubit _cubit;
  late final FixedExtentScrollController _hourController;
  late final FixedExtentScrollController _minuteController;
  TimeOfDay? _notifiedTime;
  AppTimePickerPeriod? _notifiedPeriod;

  @override
  void initState() {
    super.initState();
    _cubit = AppTimePickerCubit(
      initialTime: widget.initialTime,
      use24Hour: widget.use24Hour,
    );
    _hourController = FixedExtentScrollController(
      initialItem: _hourWheelIndex(_cubit.state.selectedTime),
    );
    _minuteController = FixedExtentScrollController(
      initialItem: _cubit.state.selectedTime.minute,
    );
  }

  @override
  void dispose() {
    _hourController.dispose();
    _minuteController.dispose();
    _cubit.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: _cubit,
      child: BlocConsumer<AppTimePickerCubit, AppTimePickerState>(
        listenWhen: (previous, current) =>
            previous.selectedTime != current.selectedTime ||
            previous.period != current.period,
        listener: (context, state) {
          _syncControllers(state.selectedTime);
          if (_notifiedTime != state.selectedTime) {
            _notifiedTime = state.selectedTime;
            widget.onChanged?.call(state.selectedTime);
          }
          if (_notifiedPeriod != state.period) {
            _notifiedPeriod = state.period;
            widget.onPeriodChanged?.call(state.period);
          }
        },
        buildWhen: (previous, current) =>
            previous.selectedTime != current.selectedTime ||
            previous.period != current.period,
        builder: (context, state) {
          final l10n = AppLocalizations.of(context)!;

          return SizedBox(
            width: 310.w,
            height: 150.r,
            child: Row(
              children: [
                Expanded(
                  child: SizedBox(
                    height: 102.r,
                    child: AppDatePickerWheel(
                      controller: _hourController,
                      values: widget.use24Hour
                          ? List<int>.generate(24, (index) => index)
                          : List<int>.generate(12, (index) => index + 1),
                      selectedIndex: _hourWheelIndex(state.selectedTime),
                      tone: widget.tone,
                      selectedWidth: 43,
                      itemExtent: 42,
                      squeeze: 1,
                      labelBuilder: _twoDigits,
                      onSelectedItemChanged: _cubit.selectHour,
                      wheelKey:
                          widget.hourWheelKey ?? AppTimePickerKey.hourWheel,
                      selectedValueKey:
                          widget.hourSelectedValueKey ??
                          AppTimePickerKey.selectedHour,
                      semanticLabel: l10n.onboardingTimePickerHour,
                    ),
                  ),
                ),
                SizedBox(width: 12.r),
                Text(
                  ':',
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    color: widget.tone.selectedValueColor(context.appColors),
                    fontSize: 20.sp,
                  ),
                ),
                SizedBox(width: 12.r),
                Expanded(
                  child: SizedBox(
                    height: 102.r,
                    child: AppDatePickerWheel(
                      controller: _minuteController,
                      values: List<int>.generate(60, (index) => index),
                      selectedIndex: state.selectedTime.minute,
                      tone: widget.tone,
                      selectedWidth: 49,
                      itemExtent: 42,
                      squeeze: 1,
                      labelBuilder: _twoDigits,
                      onSelectedItemChanged: _cubit.selectMinute,
                      wheelKey:
                          widget.minuteWheelKey ?? AppTimePickerKey.minuteWheel,
                      selectedValueKey:
                          widget.minuteSelectedValueKey ??
                          AppTimePickerKey.selectedMinute,
                      semanticLabel: l10n.onboardingTimePickerMinute,
                    ),
                  ),
                ),
                if (!widget.use24Hour) ...[
                  SizedBox(width: 12.r),
                  AppTimePickerPeriodToggle(
                    selected: state.period,
                    onChanged: _cubit.selectPeriod,
                    amKey: widget.amKey,
                    pmKey: widget.pmKey,
                    tone: widget.tone,
                  ),
                ],
              ],
            ),
          );
        },
      ),
    );
  }

  String _twoDigits(int value) => value.toString().padLeft(2, '0');

  void _syncControllers(TimeOfDay selectedTime) {
    _jumpToItemIfNeeded(_hourController, _hourWheelIndex(selectedTime));
    _jumpToItemIfNeeded(_minuteController, selectedTime.minute);
  }

  int _hourWheelIndex(TimeOfDay time) => widget.use24Hour
      ? time.hour
      : AppTimePickerPeriod.displayHourFor(time.hour) - 1;

  void _jumpToItemIfNeeded(FixedExtentScrollController controller, int item) {
    if (controller.hasClients && controller.selectedItem != item) {
      controller.jumpToItem(item);
    }
  }
}
