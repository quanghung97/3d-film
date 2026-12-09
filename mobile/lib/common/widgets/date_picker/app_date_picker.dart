import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:astara/common/widgets/date_picker/cubit/app_date_picker_cubit.dart';
import 'package:astara/common/widgets/date_picker/widgets/app_date_picker_wheel.dart';
import 'package:astara/common/widgets/keys/app_date_picker_key.dart';
import 'package:astara/l10n/app_localizations.dart';
import 'package:astara/common/widgets/time_picker/app_time_picker_tone.dart';

/// A reusable date picker made of three synchronized wheel columns.
class AppDatePicker extends StatefulWidget {
  const AppDatePicker({
    this.initialDate,
    this.firstDate,
    this.lastDate,
    this.onChanged,
    this.onDarkSurface = false,
    this.dayWheelKey,
    this.monthWheelKey,
    this.yearWheelKey,
    this.daySelectedValueKey,
    this.monthSelectedValueKey,
    this.yearSelectedValueKey,
    super.key,
  });

  /// The date centered when the picker is first mounted.
  final DateTime? initialDate;

  /// The inclusive lower bound for the selectable date range.
  final DateTime? firstDate;

  /// The inclusive upper bound for the selectable date range.
  final DateTime? lastDate;

  /// Called after a wheel selection changes the complete date.
  final ValueChanged<DateTime>? onChanged;
  final bool onDarkSurface;

  /// Optional key for the day wheel's scrollable control.
  final Key? dayWheelKey;

  /// Optional key for the month wheel's scrollable control.
  final Key? monthWheelKey;

  /// Optional key for the year wheel's scrollable control.
  final Key? yearWheelKey;

  /// Optional key for the currently selected day label.
  final Key? daySelectedValueKey;

  /// Optional key for the currently selected month label.
  final Key? monthSelectedValueKey;

  /// Optional key for the currently selected year label.
  final Key? yearSelectedValueKey;

  @override
  State<AppDatePicker> createState() => _AppDatePickerState();
}

class _AppDatePickerState extends State<AppDatePicker> {
  late final AppDatePickerCubit _cubit;
  late FixedExtentScrollController _dayController;
  late FixedExtentScrollController _monthController;
  late FixedExtentScrollController _yearController;
  double? _rowExtent;

  @override
  void initState() {
    super.initState();
    _cubit = AppDatePickerCubit(
      initialDate: widget.initialDate,
      firstDate: widget.firstDate,
      lastDate: widget.lastDate,
    );
    _createControllers();
  }

  void _createControllers() {
    final state = _cubit.state;
    _dayController = FixedExtentScrollController(
      initialItem: state.selectedDate.day - 1,
      keepScrollOffset: false,
    );
    _monthController = FixedExtentScrollController(
      initialItem: state.selectedDate.month - 1,
      keepScrollOffset: false,
    );
    _yearController = FixedExtentScrollController(
      initialItem: state.selectedDate.year - state.firstDate.year,
      keepScrollOffset: false,
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final rowExtent = context.r(36);
    final previousExtent = _rowExtent;
    _rowExtent = rowExtent;
    if (previousExtent == null || previousExtent == rowExtent) return;

    // The old pixel offsets refer to rows at the old size. Reopen the wheels
    // at their selected date instead of treating a resize as a scroll.
    final oldControllers = [_dayController, _monthController, _yearController];
    _createControllers();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      for (final controller in oldControllers) {
        controller.dispose();
      }
    });
  }

  @override
  void dispose() {
    _dayController.dispose();
    _monthController.dispose();
    _yearController.dispose();
    _cubit.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: _cubit,
      child: BlocConsumer<AppDatePickerCubit, AppDatePickerState>(
        listener: (_, state) {
          _syncControllers(state.selectedDate);
          widget.onChanged?.call(state.selectedDate);
        },
        builder: (context, state) {
          final l10n = AppLocalizations.of(context)!;

          return LayoutBuilder(
            builder: (context, constraints) {
              final maxWidth = 310.w;
              final width = constraints.maxWidth.isFinite
                  ? math.min(constraints.maxWidth, maxWidth)
                  : maxWidth;

              return SizedBox(
                width: width,
                height: context.h(180),
                child: Row(
                  key: ValueKey(_rowExtent),
                  children: [
                    Expanded(
                      child: AppDatePickerWheel(
                        uniformForeground: widget.onDarkSurface,
                        squeeze: widget.onDarkSurface ? 1 : 1.45,
                        tone: widget.onDarkSurface
                            ? AppTimePickerTone.dark
                            : AppTimePickerTone.light,
                        controller: _dayController,
                        values: List<int>.generate(
                          DateUtils.getDaysInMonth(
                            state.selectedDate.year,
                            state.selectedDate.month,
                          ),
                          (index) => index + 1,
                        ),
                        selectedIndex: state.selectedDate.day - 1,
                        selectedWidth: 43,
                        labelBuilder: (value) => value.toString(),
                        onSelectedItemChanged: _cubit.selectDay,
                        wheelKey:
                            widget.dayWheelKey ?? AppDatePickerKey.dayWheel,
                        selectedValueKey:
                            widget.daySelectedValueKey ??
                            AppDatePickerKey.selectedDay,
                        semanticLabel: l10n.onboardingDatePickerDay,
                      ),
                    ),
                    SizedBox(width: 12.w),
                    Expanded(
                      child: AppDatePickerWheel(
                        uniformForeground: widget.onDarkSurface,
                        squeeze: widget.onDarkSurface ? 1 : 1.45,
                        tone: widget.onDarkSurface
                            ? AppTimePickerTone.dark
                            : AppTimePickerTone.light,
                        controller: _monthController,
                        values: List<int>.generate(12, (index) => index + 1),
                        selectedIndex: state.selectedDate.month - 1,
                        selectedWidth: 94,
                        labelBuilder: (value) => _monthText(l10n, value),
                        onSelectedItemChanged: _cubit.selectMonth,
                        wheelKey:
                            widget.monthWheelKey ?? AppDatePickerKey.monthWheel,
                        selectedValueKey:
                            widget.monthSelectedValueKey ??
                            AppDatePickerKey.selectedMonth,
                        selectedValueContainerKey:
                            AppDatePickerKey.selectedMonthContainer,
                        semanticLabel: l10n.onboardingDatePickerMonth,
                      ),
                    ),
                    SizedBox(width: 12.w),
                    Expanded(
                      child: AppDatePickerWheel(
                        uniformForeground: widget.onDarkSurface,
                        squeeze: widget.onDarkSurface ? 1 : 1.45,
                        tone: widget.onDarkSurface
                            ? AppTimePickerTone.dark
                            : AppTimePickerTone.light,
                        controller: _yearController,
                        values: state.years,
                        selectedIndex:
                            state.selectedDate.year - state.firstDate.year,
                        selectedWidth: 66,
                        labelBuilder: (value) => value.toString(),
                        onSelectedItemChanged: _cubit.selectYear,
                        wheelKey:
                            widget.yearWheelKey ?? AppDatePickerKey.yearWheel,
                        selectedValueKey:
                            widget.yearSelectedValueKey ??
                            AppDatePickerKey.selectedYear,
                        semanticLabel: l10n.onboardingDatePickerYear,
                      ),
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }

  String _monthText(AppLocalizations l10n, int month) => switch (month) {
    1 => l10n.onboardingMonthJanuary,
    2 => l10n.onboardingMonthFebruary,
    3 => l10n.onboardingMonthMarch,
    4 => l10n.onboardingMonthApril,
    5 => l10n.onboardingMonthMay,
    6 => l10n.onboardingMonthJune,
    7 => l10n.onboardingMonthJuly,
    8 => l10n.onboardingMonthAugust,
    9 => l10n.onboardingMonthSeptember,
    10 => l10n.onboardingMonthOctober,
    11 => l10n.onboardingMonthNovember,
    12 => l10n.onboardingMonthDecember,
    _ => '',
  };

  void _syncControllers(DateTime selectedDate) {
    _jumpToItemIfNeeded(_dayController, selectedDate.day - 1);
    _jumpToItemIfNeeded(_monthController, selectedDate.month - 1);
    _jumpToItemIfNeeded(
      _yearController,
      selectedDate.year - _cubit.state.firstDate.year,
    );
  }

  void _jumpToItemIfNeeded(FixedExtentScrollController controller, int item) {
    if (controller.hasClients && controller.selectedItem != item) {
      controller.jumpToItem(item);
    }
  }
}
