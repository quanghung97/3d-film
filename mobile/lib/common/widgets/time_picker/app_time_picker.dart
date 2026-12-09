import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:astara/common/widgets/date_picker/widgets/app_date_picker_wheel.dart';
import 'package:astara/common/widgets/keys/app_time_picker_key.dart';
import 'package:astara/common/widgets/time_picker/app_time_picker_tone.dart';
import 'package:astara/common/widgets/time_picker/cubit/app_time_picker_cubit.dart';
import 'package:astara/shared/extensions/num_extensions.dart';
import 'package:astara/core/theme/app_colors.dart';
import 'package:astara/core/theme/app_typography.dart';
import 'package:astara/l10n/app_localizations.dart';

/// Reusable smooth 24-hour picker with hour and minute wheels.
class AppTimePicker extends StatefulWidget {
  const AppTimePicker({
    this.initialTime = const TimeOfDay(hour: 16, minute: 0),
    this.onChanged,
    this.hourWheelKey,
    this.minuteWheelKey,
    this.hourSelectedValueKey,
    this.minuteSelectedValueKey,
    this.tone = AppTimePickerTone.light,
    this.showPeriod = false,
    this.amOptionKey,
    this.pmOptionKey,
    super.key,
  });

  final TimeOfDay initialTime;
  final ValueChanged<TimeOfDay>? onChanged;
  final Key? hourWheelKey;
  final Key? minuteWheelKey;
  final Key? hourSelectedValueKey;
  final Key? minuteSelectedValueKey;

  /// Which surface this picker is drawn for; see [AppTimePickerTone].
  final AppTimePickerTone tone;
  final bool showPeriod;
  final Key? amOptionKey;
  final Key? pmOptionKey;

  @override
  State<AppTimePicker> createState() => _AppTimePickerState();
}

class _AppTimePickerState extends State<AppTimePicker> {
  late final AppTimePickerCubit _cubit;
  late final FixedExtentScrollController _hourController;
  late final FixedExtentScrollController _minuteController;
  TimeOfDay? _notifiedTime;

  @override
  void initState() {
    super.initState();
    _cubit = AppTimePickerCubit(initialTime: widget.initialTime);
    _hourController = FixedExtentScrollController(
      initialItem: _hourIndex(_cubit.state.selectedTime),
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
            previous.selectedTime != current.selectedTime,
        listener: (context, state) {
          _syncControllers(state.selectedTime);
          if (_notifiedTime != state.selectedTime) {
            _notifiedTime = state.selectedTime;
            widget.onChanged?.call(state.selectedTime);
          }
        },
        buildWhen: (previous, current) =>
            previous.selectedTime != current.selectedTime,
        builder: (context, state) {
          final l10n = AppLocalizations.of(context)!;

          return SizedBox(
            width: context.w(widget.showPeriod ? 358 : 310),
            height: 150.r,
            child: Row(
              children: [
                Expanded(
                  child: SizedBox(
                    height: 102.r,
                    child: AppDatePickerWheel(
                      controller: _hourController,
                      values: List<int>.generate(
                        widget.showPeriod ? 12 : 24,
                        (index) => widget.showPeriod && index == 0 ? 12 : index,
                      ),
                      selectedIndex: _hourIndex(state.selectedTime),
                      tone: widget.tone,
                      uniformForeground: widget.showPeriod,
                      selectedWidth: 43,
                      itemExtent: 42,
                      squeeze: 1,
                      labelBuilder: _twoDigits,
                      onSelectedItemChanged: (index) => _cubit.selectHour(
                        widget.showPeriod
                            ? index +
                                  (state.selectedTime.period == DayPeriod.pm
                                      ? 12
                                      : 0)
                            : index,
                      ),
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
                      uniformForeground: widget.showPeriod,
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
                if (widget.showPeriod) ...[
                  SizedBox(width: context.w(12)),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      for (final period in DayPeriod.values)
                        TextButton(
                          key: period == DayPeriod.am
                              ? widget.amOptionKey ?? AppTimePickerKey.amOption
                              : widget.pmOptionKey ?? AppTimePickerKey.pmOption,
                          style: TextButton.styleFrom(
                            foregroundColor: period == state.selectedTime.period
                                ? context.appColors.text.onOverlay
                                : context.appColors.text.onOverlaySecondary,
                            backgroundColor: period == state.selectedTime.period
                                ? AppColors.onboardingSelectedFill
                                : Colors.transparent,
                            textStyle: context.textTheme.body.text4Intrinsic,
                            minimumSize: Size(context.w(42), context.h(36)),
                            padding: EdgeInsets.symmetric(
                              horizontal: context.w(4),
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(context.r(4)),
                            ),
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          ),
                          onPressed: () {
                            if (period == state.selectedTime.period) {
                              widget.onChanged?.call(state.selectedTime);
                            } else {
                              _cubit.selectHour(
                                (state.selectedTime.hour % 12) +
                                    (period == DayPeriod.pm ? 12 : 0),
                              );
                            }
                          },
                          child: Text(period == DayPeriod.am ? 'AM' : 'PM'),
                        ),
                    ],
                  ),
                ],
              ],
            ),
          );
        },
      ),
    );
  }

  int _hourIndex(TimeOfDay time) =>
      widget.showPeriod ? time.hour % 12 : time.hour;

  String _twoDigits(int value) => value.toTwoDigits;

  void _syncControllers(TimeOfDay selectedTime) {
    _jumpToItemIfNeeded(_hourController, _hourIndex(selectedTime));
    _jumpToItemIfNeeded(_minuteController, selectedTime.minute);
  }

  void _jumpToItemIfNeeded(FixedExtentScrollController controller, int item) {
    if (controller.hasClients && controller.selectedItem != item) {
      controller.jumpToItem(item);
    }
  }
}
