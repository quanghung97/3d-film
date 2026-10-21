import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:go_router/go_router.dart';
import 'package:lifelight/app/router/routes.dart';
import 'package:lifelight/common/widgets/app_bar_wrapper.dart';
import 'package:lifelight/common/widgets/app_calendar_month/app_calendar_month.dart';
import 'package:lifelight/common/widgets/app_segmented_tabs.dart';
import 'package:lifelight/common/widgets/button/app_button.dart';
import 'package:lifelight/common/widgets/refresh_wrapper.dart';
import 'package:lifelight/core/bloc/auth/auth_bloc.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_typography.dart';
import 'package:lifelight/domain/calendar/entities/muhurta_purpose.dart';
import 'package:lifelight/domain/journal/entities/journal_calendar_day.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/nav_calendar/cubit/calendar_muhurta_cubit.dart';
import 'package:lifelight/presentation/nav_calendar/cubit/calendar_month_cubit.dart';
import 'package:lifelight/domain/calendar/entities/calendar_day_summary.dart';
import 'package:lifelight/presentation/nav_calendar/widgets/personalized/calendar_phase_markers.dart';
import 'package:lifelight/presentation/nav_calendar/widgets/personalized/calendar_month_guidance.dart';
import 'package:lifelight/presentation/nav_calendar/cubit/calendar_view_cubit.dart';
import 'package:lifelight/presentation/nav_calendar/extensions/calendar_time_window_display.dart';
import 'package:lifelight/presentation/nav_calendar/keys/calendar_key.dart';
import 'package:lifelight/presentation/nav_calendar/widgets/personalized/calendar_personalized_view.dart';
import 'package:lifelight/presentation/nav_calendar/widgets/personalized/calendar_purpose_chips.dart';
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
  const CalendarScreen({
    required this.onJournalUnlock,
    this.managedJournal = false,
    super.key,
  });

  /// Home owns the hosted journal's read lifecycle and single PIN gate.
  final bool managedJournal;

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
          key: CalendarKey.headerRegion,
          padding: EdgeInsets.symmetric(horizontal: 24.w),
          child: AppBarWrapper(
            key: CalendarKey.header,
            hasLeading: false,
            // Figma `top-bar` `2174:26651`: 16pt above and below the title.
            padding: EdgeInsets.symmetric(vertical: 16.r),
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
            buildWhen: (previous, current) =>
                previous.tab != current.tab ||
                previous.month != current.month ||
                previous.selectedDay != current.selectedDay,
            builder: (context, view) {
              final header = SliverPadding(
                padding: EdgeInsets.fromLTRB(16.w, 12.r, 16.w, 24.r),
                sliver: SliverToBoxAdapter(
                  child: Column(
                    children: [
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
                          vertical: 12.r,
                        ),
                        selectedIndex: view.tab.index,
                        onChanged: (index) => context
                            .read<CalendarViewCubit>()
                            .tabSelected(CalendarTab.values[index]),
                      ),
                      SizedBox(height: 24.r),
                      //* Month Section: personalized statuses or authorized Journal markers.
                      _CalendarMonthSection(view: view),
                      if (view.tab == CalendarTab.personalized)
                        //* Status legend and selected-day phase times.
                        CalendarMonthGuidance(
                          month: view.month,
                          selectedDay: view.selectedDay ?? _today(),
                        ),
                      //* Purpose Filter Section: the muhurta purpose chips,
                      //* Personalized Calendar only.
                      if (view.tab == CalendarTab.personalized) ...[
                        SizedBox(height: 24.r),
                        BlocSelector<
                          CalendarMuhurtaCubit,
                          CalendarMuhurtaState,
                          MuhurtaPurpose
                        >(
                          selector: (state) => state.purpose,
                          builder: (context, purpose) => CalendarPurposeChips(
                            selected: purpose,
                            onSelected: context
                                .read<CalendarMuhurtaCubit>()
                                .purposeSelected,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              );
              final content = Padding(
                padding: EdgeInsets.symmetric(horizontal: 16.w),
                child: switch (view.tab) {
                  //* Personalized Calendar Section.
                  CalendarTab.personalized => _PersonalizedSection(
                    day: view.selectedDay ?? _today(),
                  ),
                  //* Journal Section: PIN-gated entries.
                  CalendarTab.journal => KeyedSubtree(
                    key: CalendarKey.journalView,
                    child: BlocBuilder<JournalTabCubit, JournalTabState>(
                      buildWhen: (previous, current) =>
                          previous.phase != current.phase ||
                          previous.hasLoaded != current.hasLoaded,
                      builder: (context, gate) => JournalShellScreen(
                        authorized: gate.authorized,
                        concealed: gate.concealed,
                        hasLoaded: gate.hasLoaded,
                        onUnlock: gate.dismissed ? onJournalUnlock : null,
                        child: JournalListScreen(
                          month: view.month,
                          selectedDay: view.selectedDay,
                          managedByHome: managedJournal,
                        ),
                      ),
                    ),
                  ),
                },
              );
              if (view.tab == CalendarTab.journal) {
                return KeyedSubtree(
                  key: CalendarKey.screen,
                  child: NestedScrollView(
                    key: const PageStorageKey(CalendarTab.journal),
                    headerSliverBuilder: (context, _) => [header],
                    body: KeyedSubtree(
                      key: const PageStorageKey('calendar.journalContent'),
                      child: content,
                    ),
                  ),
                );
              }
              return RefreshWrapper(
                onRefresh: () async {
                  await Future.wait([
                    context.read<CalendarMonthCubit>().refresh(),
                    context.read<CalendarMuhurtaCubit>().refresh(),
                  ]);
                },
                child: KeyedSubtree(
                  key: CalendarKey.screen,
                  child: CustomScrollView(
                    key: CalendarKey.personalizedScroll,
                    physics: const AlwaysScrollableScrollPhysics(),
                    slivers: [
                      header,
                      SliverToBoxAdapter(child: content),
                    ],
                  ),
                ),
              );
            },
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

/// The [day]'s hours for the selected purpose; Ask Priest opens a draft
/// quoting them. Asks [CalendarMuhurtaCubit] for the day whenever it changes,
/// which reads only what it has not already read for that day.
class _PersonalizedSection extends StatefulWidget {
  const _PersonalizedSection({required this.day});

  final DateTime day;

  @override
  State<_PersonalizedSection> createState() => _PersonalizedSectionState();
}

class _PersonalizedSectionState extends State<_PersonalizedSection> {
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _show();
  }

  @override
  void didUpdateWidget(_PersonalizedSection oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.day != widget.day) _show();
  }

  void _show() {
    final auth = context.read<AuthBloc>();
    final user = auth.state.user;
    if (user == null || auth.isEndingSession) {
      context.read<CalendarMuhurtaCubit>().reset();
      return;
    }
    context.read<CalendarMuhurtaCubit>().show(
      day: widget.day,
      user: user,
      sessionRevision: auth.cacheSessionRevision,
      languageCode: Localizations.localeOf(context).languageCode,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final languageCode = Localizations.localeOf(context).languageCode;
    final user = context.read<AuthBloc>().state.user;
    final currentTimezone = user?.timezone?.trim();
    final timezone = currentTimezone == null || currentTimezone.isEmpty
        ? user?.birthTimezone?.trim()
        : currentTimezone;
    final summary = context.select<CalendarMonthCubit, CalendarDaySummary?>(
      (cubit) =>
          cubit.state.days.where((day) => day.date == widget.day).firstOrNull,
    );
    return BlocListener<AuthBloc, AuthState>(
      listener: (context, _) => _show(),
      child: BlocBuilder<CalendarMuhurtaCubit, CalendarMuhurtaState>(
        buildWhen: (previous, current) =>
            previous.day != current.day ||
            previous.languageCode != current.languageCode ||
            previous.purpose != current.purpose ||
            previous.selectedWindows != current.selectedWindows ||
            previous.selectedFailure != current.selectedFailure,
        builder: (context, state) {
          if (state.languageCode != languageCode) {
            return const CalendarPersonalizedPlaceholder();
          }
          if (state.selectedFailure case final failure?) {
            return _MuhurtaMessage(
              message: switch (failure) {
                CalendarMuhurtaFailure.noLocation =>
                  l10n.calendarMuhurtaNoLocation,
                CalendarMuhurtaFailure.loadFailed =>
                  l10n.calendarMuhurtaLoadFailed,
              },
              onRetry: context.read<CalendarMuhurtaCubit>().retry,
            );
          }
          final windows = state.selectedWindows;
          if (windows == null) {
            return const CalendarPersonalizedPlaceholder();
          }
          return CalendarPersonalizedView(
            windows: windows,
            onAskPriest: () => context.go(
              Routes.conversationDraft,
              extra: ConversationDraftArgs(
                quote: windows.askPriestQuote(
                  day: widget.day,
                  l10n: l10n,
                  summary: summary,
                  purpose: state.purpose,
                  timezone: timezone,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

/// Why the hours are missing, and the way to read them again.
class _MuhurtaMessage extends StatelessWidget {
  const _MuhurtaMessage({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return ListView(
      primary: false,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: EdgeInsets.only(bottom: 24.r),
      children: [
        Text(
          message,
          key: CalendarKey.muhurtaMessage,
          textAlign: TextAlign.center,
          style: context.textTheme.body.text4Intrinsic.copyWith(
            color: colors.text.base.whiteSecondary,
          ),
        ),
        SizedBox(height: 16.r),
        AppButton(
          buttonKey: CalendarKey.muhurtaRetry,
          variant: AppButtonVariant.secondary,
          label: AppLocalizations.of(context)!.tryAgain,
          onPressed: onRetry,
        ),
      ],
    );
  }
}

/// The month grid. Journal markers show only on the Journal sub-tab of an
/// unlocked visit: they come from the journal itself, which is locked.
class _CalendarMonthSection extends StatefulWidget {
  const _CalendarMonthSection({required this.view});

  final CalendarViewState view;

  @override
  State<_CalendarMonthSection> createState() => _CalendarMonthSectionState();
}

class _CalendarMonthSectionState extends State<_CalendarMonthSection> {
  CalendarViewState get view => widget.view;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _showMonth();
  }

  @override
  void didUpdateWidget(_CalendarMonthSection oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.view.month != view.month || oldWidget.view.tab != view.tab) {
      _showMonth();
    }
  }

  void _showMonth() {
    final auth = context.read<AuthBloc>();
    final user = auth.state.user;
    if (user == null || auth.isEndingSession) {
      context.read<CalendarMonthCubit>().reset();
      return;
    }
    if (view.tab != CalendarTab.personalized) return;
    context.read<CalendarMonthCubit>().show(
      month: view.month,
      user: user,
      languageCode: Localizations.localeOf(context).languageCode,
      sessionRevision: auth.cacheSessionRevision,
    );
  }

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

    return BlocListener<AuthBloc, AuthState>(
      listener: (context, _) => _showMonth(),
      child: BlocBuilder<CalendarMonthCubit, CalendarMonthState>(
        buildWhen: (previous, current) =>
            previous.month != current.month || previous.days != current.days,
        builder: (context, monthState) => AppCalendarMonth(
          key: CalendarKey.month,
          month: view.month,
          hasJournalDays: {
            for (final day in journalDays)
              if (day.hasJournal) ?_parseDay(day.day),
          },
          markerBuilder: (context, day) {
            if (view.tab != CalendarTab.personalized ||
                monthState.month != view.month) {
              return null;
            }
            final summary = monthState.days
                .where((item) => item.date == day)
                .firstOrNull;
            if (summary == null || summary.dayTags.isEmpty) return null;
            return CalendarPhaseMarkers(summary: summary);
          },
          selectedDay: view.selectedDay,
          onDaySelected: cubit.dayTapped,
          onPrevMonth: () => cubit.monthChanged(-1),
          onNextMonth: () => cubit.monthChanged(1),
          prevMonthKey: CalendarKey.prevMonth,
          nextMonthKey: CalendarKey.nextMonth,
          dayKeyBuilder: CalendarKey.day,
          journalMarkerKeyBuilder: CalendarKey.journalMarker,
        ),
      ),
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
