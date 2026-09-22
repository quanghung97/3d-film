import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:go_router/go_router.dart';
import 'package:lifelight/app/router/routes.dart';
import 'package:lifelight/common/widgets/app_bar_wrapper.dart';
import 'package:lifelight/common/widgets/app_segmented_tabs.dart';
import 'package:lifelight/common/widgets/loading/app_circular_progress.dart';
import 'package:lifelight/core/bloc/app_bloc_status.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_spacing.dart';
import 'package:lifelight/core/theme/app_typography.dart';
import 'package:lifelight/gen/assets.gen.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/nav_journal/journal_list/bloc/journal_list_bloc.dart';
import 'package:lifelight/presentation/nav_journal/journal_list/widgets/journal_calendar_view.dart';
import 'package:lifelight/presentation/nav_journal/journal_list/widgets/journal_list_content.dart';
import 'package:lifelight/presentation/nav_journal/journal_list/widgets/journal_list_empty_state.dart';
import 'package:lifelight/presentation/nav_journal/journal_list/widgets/journal_load_failed.dart';
import 'package:lifelight/presentation/nav_journal/keys/nav_journal_key.dart';

/// G-10..G-13: Chronicle List + Time Wheel. Rendered **in-tab** — Figma draws
/// a `bottom-nav` on every one of these frames (audit §5.3), so this screen
/// composes only its own content and relies on the hosting `HomeScaffold`
/// (provided by `home_page_view.dart`, wired in PR7) for the background,
/// safe area, and bottom navigation bar. It never builds its own `Scaffold`.
class JournalListScreen extends StatefulWidget {
  const JournalListScreen({super.key});

  @override
  State<JournalListScreen> createState() => _JournalListScreenState();
}

class _JournalListScreenState extends State<JournalListScreen> {
  @override
  void initState() {
    super.initState();
    context.read<JournalListBloc>().add(const JournalListEvent.started());
  }

  void _gotToJournalCompose() => context.push(Routes.journalCompose);

  /// Same shape as `journal_compose_screen.dart`: send the user to the PIN
  /// screen, then tell the bloc to retry the read that re-locked.
  Future<void> _handleUnlockRequired() async {
    await context.push<void>(Routes.journalPin);
    if (!mounted) return;
    context.read<JournalListBloc>().add(
      const JournalListEvent.unlockAcknowledged(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final bloc = context.read<JournalListBloc>();

    return BlocListener<JournalListBloc, JournalListState>(
      listenWhen: (previous, current) =>
          !previous.unlockRequired && current.unlockRequired,
      listener: (context, state) => _handleUnlockRequired(),
      child: _buildBody(context, l10n, bloc),
    );
  }

  Widget _buildBody(
    BuildContext context,
    AppLocalizations l10n,
    JournalListBloc bloc,
  ) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      child: Column(
        key: NavJournalKey.listScreen,
        children: [
          AppBarWrapper(
            hasLeading: false,
            // Figma `332:9769`: the top bar runs y=44..129 around content at
            // y=60 h=53 — 16dp above and below, not the shared default of
            // 12/24.
            padding: EdgeInsets.symmetric(vertical: 16.h),
            title: l10n.journalListTitle,
            description: l10n.journalListSubtitle,
            titleStyle: context.textTheme.body.text1Intrinsic.medium.copyWith(
              color: context.appColors.text.base.white,
            ),
            trailing: GestureDetector(
              onTap: _gotToJournalCompose,
              child: Assets.icons.iconJournalQuillTopbar.image(
                width: 41.w,
                height: 53.h,
              ),
            ),
          ),
          // Figma `332:9769`: the top bar ends at y=129 and the view selector
          // starts at y=141.
          SizedBox(height: AppSpacing.md),
          BlocBuilder<JournalListBloc, JournalListState>(
            buildWhen: (previous, current) => previous != current,
            builder: (context, state) => AppSegmentedTabs(
              items: [
                AppSegmentedTabItem(
                  label: l10n.journalTabChronicleList,
                  itemKey: NavJournalKey.tabChronicle,
                ),
                AppSegmentedTabItem(
                  label: l10n.journalTabTimeWheel,
                  itemKey: NavJournalKey.tabTimeWheel,
                ),
              ],
              selectedIndex: state.tab.index,
              onChanged: (index) => bloc.add(
                JournalListEvent.tabChanged(JournalListTab.values[index]),
              ),
            ),
          ),
          SizedBox(height: AppSpacing.xl),
          Expanded(
            child: BlocBuilder<JournalListBloc, JournalListState>(
              buildWhen: (previous, current) => previous != current,
              builder: (context, state) => switch (state.tab) {
                JournalListTab.chronicle => _ChronicleBody(
                  state: state,
                  bloc: bloc,
                  gotToJournalCompose: _gotToJournalCompose,
                ),
                JournalListTab.calendar => JournalCalendarView(
                  month: state.month,
                  calendarDays: state.calendarDays,
                  calendarStatus: state.calendarStatus,
                  selectedDay: state.selectedDay,
                  dayEntriesStatus: state.dayEntriesStatus,
                  dayEntries: state.dayEntries,
                  onRetryCalendar: () =>
                      bloc.add(const JournalListEvent.refreshed()),
                  onDaySelected: (day) =>
                      bloc.add(JournalListEvent.calendarDaySelected(day)),
                  onPrevMonth: () =>
                      bloc.add(const JournalListEvent.calendarMonthChanged(-1)),
                  onNextMonth: () =>
                      bloc.add(const JournalListEvent.calendarMonthChanged(1)),
                  gotToJournalCompose: _gotToJournalCompose,
                ),
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _ChronicleBody extends StatelessWidget {
  const _ChronicleBody({
    required this.state,
    required this.bloc,
    required this.gotToJournalCompose,
  });

  final JournalListState state;
  final JournalListBloc bloc;
  final VoidCallback gotToJournalCompose;

  @override
  Widget build(BuildContext context) {
    // Resolved from `context`, not the context-free global `l10n`: that one
    // reads through `rootNavigatorKey.currentCtx`, which is null whenever this
    // widget is mounted outside the real app — i.e. in every widget test.
    final l10n = AppLocalizations.of(context)!;

    if (state.status.isLoading && state.entries.isEmpty) {
      return const Center(child: AppCircularProgress(size: 28));
    }
    if (state.entries.isNotEmpty) {
      return JournalListContent(
        entries: state.entries,
        onOpenEntry: (entry) {
          context.push(Routes.journalDetail, extra: entry);
        },
        onRefresh: () async {
          final completed = bloc.stream.firstWhere((s) => !s.status.isLoading);
          bloc.add(const JournalListEvent.refreshed());
          await completed;
        },
        onLoadMore: () => bloc.add(const JournalListEvent.loadMoreRequested()),
        isLoadingMore: state.isLoadingMore,
        canLoadMore: state.hasNextPage && !state.status.isLoading,
      );
    }
    if (state.status.isSuccess) {
      return JournalListEmptyState(
        title: l10n.journalEmptyTitle,
        description: l10n.journalEmptyDescription,
        ctaLabel: l10n.journalEmptyCta,
        onCta: gotToJournalCompose,
      );
    }
    if (state.status.isFailure) {
      // Previously `SizedBox.shrink()` — a blank body with nothing to tap.
      return JournalLoadFailed(
        key: NavJournalKey.listError,
        message: l10n.journalLoadFailedMessage,
        retryLabel: l10n.journalRetryCta,
        retryButtonKey: NavJournalKey.listRetryButton,
        onRetry: () => bloc.add(const JournalListEvent.refreshed()),
      );
    }
    return const SizedBox.shrink();
  }
}
