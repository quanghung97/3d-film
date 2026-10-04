import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:go_router/go_router.dart';
import 'package:lifelight/app/router/routes.dart';
import 'package:lifelight/common/widgets/app_bar_wrapper.dart';
import 'package:lifelight/common/widgets/app_calendar_month/app_calendar_month.dart';
import 'package:lifelight/common/widgets/app_segmented_tabs.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_typography.dart';
import 'package:lifelight/domain/conversation/entities/create_conversation_input.dart';
import 'package:lifelight/domain/journal/entities/journal_calendar_day.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/nav_calendar/cubit/calendar_view_cubit.dart';
import 'package:lifelight/presentation/nav_calendar/extensions/calendar_time_window_display.dart';
import 'package:lifelight/presentation/nav_calendar/keys/calendar_key.dart';
import 'package:lifelight/presentation/nav_calendar/widgets/personalized/calendar_personalized_mock.dart';
import 'package:lifelight/presentation/nav_calendar/widgets/personalized/calendar_personalized_view.dart';
import 'package:lifelight/presentation/nav_conversation/conversation_detail/conversation_draft_args.dart';
import 'package:lifelight/presentation/nav_journal/cubit/journal_tab_cubit.dart';
import 'package:lifelight/presentation/nav_journal/journal_list/bloc/journal_list_bloc.dart';
import 'package:lifelight/presentation/nav_journal/journal_list/journal_list_screen.dart';
import 'package:lifelight/presentation/nav_journal/journal_shell_screen.dart';

/// The Calendar tab (Figma `2174:26629` Personalized Calendar, `2174:26374` /
/// `2174:26499` Journal): a month grid over two sub-tabs.
///
/// Only the Journal sub-tab is PIN-locked. The home shell runs that gate (it
/// holds the journal lease), driven by [CalendarViewCubit]'s sub-tab; this
/// screen only renders what the gate allows.
class CalendarScreen extends StatelessWidget {
  const CalendarScreen({required this.onJournalUnlock, super.key});

  /// Reopens the PIN popup after it was dismissed without unlocking.
  final VoidCallback onJournalUnlock;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.appColors;
    final body = context.textTheme.body;

    return Column(
      children: [
        //* Header Section: the tab's title and subtitle.
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 24.w),
          child: AppBarWrapper(
            key: CalendarKey.header,
            hasLeading: false,
            // Figma `top-bar` `2174:26651`: 16pt above and below the title.
            padding: EdgeInsets.symmetric(vertical: 16.h),
            title: l10n.calendarTitle,
            description: l10n.calendarSubtitle,
            titleStyle: body.text1Intrinsic.medium.copyWith(
              color: colors.text.base.white,
            ),
            descriptionStyle: body.text4Normal140.fontNormal.copyWith(
              color: colors.text.base.white,
            ),
          ),
        ),
        Expanded(
          child: BlocBuilder<CalendarViewCubit, CalendarViewState>(
            builder: (context, view) => NestedScrollView(
              key: CalendarKey.screen,
              // The month and the selector scroll away first, then the
              // sub-tab's own list scrolls, so the journal keeps its paging
              // and pull-to-refresh.
              headerSliverBuilder: (context, _) => [
                SliverPadding(
                  padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 24.h),
                  sliver: SliverToBoxAdapter(
                    child: Column(
                      children: [
                        //* Month Section: the month grid, journal markers
                        //* included once the journal is open.
                        _CalendarMonthSection(view: view),
                        SizedBox(height: 24.h),
                        //* View Selector Section: the two sub-tabs.
                        AppSegmentedTabs(
                          items: [
                            AppSegmentedTabItem(
                              label: l10n.calendarTabPersonalized,
                              itemKey: CalendarKey.personalizedTab,
                              isExpanded: true,
                            ),
                            AppSegmentedTabItem(
                              label: l10n.calendarTabJournal,
                              itemKey: CalendarKey.journalTab,
                              isExpanded: true,
                            ),
                          ],
                          // Figma `view-selector` is 52pt tall with 10pt inside
                          // each tab, so "Personalized Calendar" fits without
                          // an ellipsis.
                          itemPadding: EdgeInsets.symmetric(
                            horizontal: 10.w,
                            vertical: 12.h,
                          ),
                          selectedIndex: view.tab.index,
                          onChanged: (index) => context
                              .read<CalendarViewCubit>()
                              .tabSelected(CalendarTab.values[index]),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
              body: Padding(
                padding: EdgeInsets.symmetric(horizontal: 16.w),
                child: switch (view.tab) {
                  //* Personalized Calendar Section.
                  CalendarTab.personalized => _personalizedView(
                    context,
                    view.selectedDay ?? _today(),
                  ),
                  //* Journal Section: PIN-gated entries.
                  CalendarTab.journal => KeyedSubtree(
                    key: CalendarKey.journalView,
                    child: BlocBuilder<JournalTabCubit, JournalTabState>(
                      builder: (context, gate) => JournalShellScreen(
                        authorized: gate.authorized,
                        concealed: gate.concealed,
                        hasLoaded: gate.hasLoaded,
                        onUnlock: gate.dismissed ? onJournalUnlock : null,
                        child: JournalListScreen(
                          month: view.month,
                          selectedDay: view.selectedDay,
                        ),
                      ),
                    ),
                  ),
                },
              ),
            ),
          ),
        ),
      ],
    );
  }
}

DateTime _today() {
  final now = DateTime.now();
  return DateTime(now.year, now.month, now.day);
}

/// The [day]'s windows; Ask Priest opens a draft quoting them.
Widget _personalizedView(BuildContext context, DateTime day) {
  final windows = CalendarPersonalizedMock.windowsFor(day);
  return CalendarPersonalizedView(
    windows: windows,
    onAskPriest: () => context.push<void>(
      Routes.conversationDraft,
      extra: ConversationDraftArgs(
        quote: CreateConversationInput.quoteFromSelection(
          windows.askPriestQuote(day: day, l10n: AppLocalizations.of(context)!),
        ),
      ),
    ),
  );
}

/// The month grid. Journal markers show only on the Journal sub-tab of an
/// unlocked visit: they come from the journal itself, which is locked.
class _CalendarMonthSection extends StatelessWidget {
  const _CalendarMonthSection({required this.view});

  final CalendarViewState view;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<CalendarViewCubit>();
    final authorized = context.select<JournalTabCubit, bool>(
      (cubit) => cubit.state.authorized,
    );
    final loadedDays = context
        .select<JournalListBloc, List<JournalCalendarDay>>(
          (bloc) => bloc.state.month == view.month
              ? bloc.state.calendarDays
              : const [],
        );
    final journalDays = view.tab == CalendarTab.journal && authorized
        ? loadedDays
        : const <JournalCalendarDay>[];

    return AppCalendarMonth(
      key: CalendarKey.month,
      month: view.month,
      hasJournalDays: {
        for (final day in journalDays)
          if (day.hasJournal) ?_parseDay(day.day),
      },
      selectedDay: view.selectedDay,
      onDaySelected: cubit.dayTapped,
      onPrevMonth: () => cubit.monthChanged(-1),
      onNextMonth: () => cubit.monthChanged(1),
      prevMonthKey: CalendarKey.prevMonth,
      nextMonthKey: CalendarKey.nextMonth,
      dayKeyBuilder: CalendarKey.day,
      journalMarkerKeyBuilder: CalendarKey.journalMarker,
    );
  }

  /// `YYYY-MM-DD` from the journal calendar, at local midnight.
  static DateTime? _parseDay(String value) {
    final parts = value.split('-');
    if (parts.length != 3) return null;
    final year = int.tryParse(parts[0]);
    final month = int.tryParse(parts[1]);
    final day = int.tryParse(parts[2]);
    if (year == null || month == null || day == null) return null;
    return DateTime(year, month, day);
  }
}
