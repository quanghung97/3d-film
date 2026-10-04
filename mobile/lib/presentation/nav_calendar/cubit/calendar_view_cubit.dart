import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// The Calendar tab's sub-tabs (Figma `view-selector`).
enum CalendarTab { personalized, journal }

@immutable
class CalendarViewState {
  const CalendarViewState({
    required this.tab,
    required this.month,
    this.selectedDay,
  });

  final CalendarTab tab;

  /// First of the displayed month, at local midnight.
  final DateTime month;

  /// The picked day at local midnight, or null when none is picked.
  final DateTime? selectedDay;

  @override
  bool operator ==(Object other) =>
      other is CalendarViewState &&
      other.tab == tab &&
      other.month == month &&
      other.selectedDay == selectedDay;

  @override
  int get hashCode => Object.hash(tab, month, selectedDay);
}

/// What the Calendar tab is showing: its sub-tab, month and picked day.
///
/// The home shell owns it rather than the tab, because the journal's PIN gate
/// follows the sub-tab: only the Journal sub-tab is locked.
class CalendarViewCubit extends Cubit<CalendarViewState> {
  CalendarViewCubit({
    CalendarTab initialTab = CalendarTab.personalized,
    DateTime? now,
  }) : super(
         CalendarViewState(
           tab: initialTab,
           month: _monthOf(now ?? DateTime.now()),
         ),
       );

  static DateTime _monthOf(DateTime value) => DateTime(value.year, value.month);

  static DateTime _dayOf(DateTime value) =>
      DateTime(value.year, value.month, value.day);

  void tabSelected(CalendarTab tab) {
    if (tab == state.tab) return;
    emit(
      CalendarViewState(
        tab: tab,
        month: state.month,
        selectedDay: state.selectedDay,
      ),
    );
  }

  /// Turns the month by [delta]; a picked day would no longer show, so it is
  /// cleared.
  void monthChanged(int delta) => emit(
    CalendarViewState(
      tab: state.tab,
      month: DateTime(state.month.year, state.month.month + delta),
    ),
  );

  /// Picks [day], or clears the pick when [day] is already picked.
  void dayTapped(DateTime day) {
    final picked = _dayOf(day);
    emit(
      CalendarViewState(
        tab: state.tab,
        month: state.month,
        selectedDay: picked == state.selectedDay ? null : picked,
      ),
    );
  }
}
