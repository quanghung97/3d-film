import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:go_router/go_router.dart';
import 'package:lifelight/app/router/routes.dart';
import 'package:lifelight/common/widgets/button/app_button.dart';
import 'package:lifelight/common/widgets/loading/app_circular_progress.dart';
import 'package:lifelight/core/bloc/app_bloc_status.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_spacing.dart';
import 'package:lifelight/core/theme/app_typography.dart';
import 'package:lifelight/domain/journal/entities/journal_entry.dart';
import 'package:lifelight/gen/assets.gen.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/nav_journal/journal_list/bloc/journal_list_bloc.dart';
import 'package:lifelight/presentation/nav_journal/journal_list/widgets/journal_list_content.dart';
import 'package:lifelight/presentation/nav_journal/journal_list/widgets/journal_list_empty_state.dart';
import 'package:lifelight/presentation/nav_journal/journal_list/widgets/journal_load_failed.dart';
import 'package:lifelight/presentation/nav_journal/keys/nav_journal_key.dart';

/// The Calendar tab's Journal sub-tab (Figma `2174:26374` empty, `2174:26499`
/// with entries): every entry, or only the picked day's, then the way to
/// write a new one.
///
/// The Calendar owns the month grid above it and supplies the shown [month]
/// and [selectedDay]; this widget keeps [JournalListBloc] in step with them.
/// It is only built once the PIN gate has let the visit in (see
/// `JournalShellScreen`), so nothing here reads the journal before that.
class JournalListScreen extends StatefulWidget {
  const JournalListScreen({
    required this.month,
    this.selectedDay,
    this.managedByHome = false,
    super.key,
  });

  /// Home owns reads and reauthentication for its persistent Journal visit.
  final bool managedByHome;

  /// First of the month the Calendar shows.
  final DateTime month;

  /// The day picked on the Calendar, or null to show every entry.
  final DateTime? selectedDay;

  @override
  State<JournalListScreen> createState() => _JournalListScreenState();
}

class _JournalListScreenState extends State<JournalListScreen> {
  JournalListBloc get _bloc => context.read<JournalListBloc>();

  @override
  void initState() {
    super.initState();
    if (widget.managedByHome) return;
    _bloc
      ..add(const JournalListEvent.started())
      ..add(JournalListEvent.calendarMonthShown(widget.month));
    _syncSelectedDay();
  }

  @override
  void didUpdateWidget(covariant JournalListScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.managedByHome) return;
    if (widget.month != oldWidget.month) {
      _bloc.add(JournalListEvent.calendarMonthShown(widget.month));
    }
    if (widget.selectedDay != oldWidget.selectedDay) _syncSelectedDay();
  }

  void _syncSelectedDay() {
    final day = widget.selectedDay;
    _bloc.add(
      day == null
          ? const JournalListEvent.calendarDayCleared()
          : JournalListEvent.calendarDaySelected(day),
    );
  }

  void _goToJournalCompose() => context.push(Routes.journalCompose);

  void _openEntry(JournalEntry entry) =>
      context.push(Routes.journalDetail, extra: entry);

  /// Same shape as `journal_compose_screen.dart`: send the user to the PIN
  /// screen, then tell the bloc to retry the read that re-locked.
  Future<void> _handleUnlockRequired() async {
    await context.push<void>(Routes.journalPin);
    if (!mounted) return;
    _bloc.add(const JournalListEvent.unlockAcknowledged());
  }

  Future<void> _refresh() async {
    final completed = _bloc.stream.firstWhere(
      (s) => !s.status.isLoading && !s.dayEntriesStatus.isLoading,
    );
    _bloc.add(const JournalListEvent.refreshed());
    await completed;
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<JournalListBloc, JournalListState>(
      listenWhen: (previous, current) =>
          !widget.managedByHome &&
          !previous.unlockRequired &&
          current.unlockRequired,
      listener: (context, state) => _handleUnlockRequired(),
      child: KeyedSubtree(
        key: NavJournalKey.listScreen,
        child: BlocBuilder<JournalListBloc, JournalListState>(
          buildWhen: (previous, current) => previous != current,
          builder: (context, state) => widget.selectedDay == null
              ? _buildEveryEntry(context, state)
              : _buildDayEntries(context, state),
        ),
      ),
    );
  }

  Widget _buildEveryEntry(BuildContext context, JournalListState state) {
    final l10n = AppLocalizations.of(context)!;

    if (state.status.isLoading && state.entries.isEmpty) {
      return const Center(child: AppCircularProgress(size: 28));
    }
    if (state.entries.isNotEmpty) {
      return JournalListContent(
        entries: state.entries,
        onOpenEntry: _openEntry,
        onRefresh: _refresh,
        onLoadMore: () => _bloc.add(const JournalListEvent.loadMoreRequested()),
        isLoadingMore: state.isLoadingMore,
        canLoadMore: state.hasNextPage && !state.status.isLoading,
        footer: _WriteJournalButton(onPressed: _goToJournalCompose),
      );
    }
    if (state.status.isSuccess) {
      return JournalListEmptyState(
        title: l10n.journalEmptyTitle,
        description: l10n.journalEmptyDescription,
        ctaLabel: l10n.journalEmptyCta,
        onCta: _goToJournalCompose,
        showMainImage: false,
      );
    }
    if (state.status.isFailure) {
      return JournalLoadFailed(
        key: NavJournalKey.listError,
        message: l10n.journalLoadFailedMessage,
        retryLabel: l10n.journalRetryCta,
        retryButtonKey: NavJournalKey.listRetryButton,
        onRetry: () => _bloc.add(const JournalListEvent.refreshed()),
      );
    }
    return const SizedBox.shrink();
  }

  Widget _buildDayEntries(BuildContext context, JournalListState state) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.appColors;
    final writeButton = _WriteJournalButton(onPressed: _goToJournalCompose);

    if (state.dayEntriesStatus.isLoading || state.dayEntriesStatus.isInitial) {
      return const Center(child: AppCircularProgress(size: 24));
    }
    // Before the empty check: a failed day read leaves `dayEntries` empty too,
    // and telling the user "no entries on this day" when we simply could not
    // fetch them is a lie they cannot act on.
    if (state.dayEntriesStatus.isFailure) {
      return JournalLoadFailed(
        key: NavJournalKey.calendarError,
        message: l10n.journalLoadFailedMessage,
        retryLabel: l10n.journalRetryCta,
        retryButtonKey: NavJournalKey.calendarRetryButton,
        onRetry: _syncSelectedDay,
      );
    }
    if (state.dayEntries.isEmpty) {
      // Named for the picked day, not the whole journal: "your journal is
      // waiting" would read as though nothing was ever written.
      return ListView(
        padding: EdgeInsets.symmetric(vertical: AppSpacing.lg),
        children: [
          Text(
            l10n.journalCalendarDayEmpty,
            key: NavJournalKey.calendarDayEntriesEmpty,
            textAlign: TextAlign.center,
            style: context.textTheme.body.text4.copyWith(
              color: colors.text.base.white,
            ),
          ),
          SizedBox(height: AppSpacing.xl),
          writeButton,
        ],
      );
    }
    return JournalListContent(
      entries: state.dayEntries,
      onOpenEntry: _openEntry,
      onRefresh: _refresh,
      onLoadMore: () {},
      isLoadingMore: false,
      canLoadMore: false,
      footer: writeButton,
    );
  }
}

/// The button under the entries that opens a new one (Figma `Button`
/// `2174:26607`).
class _WriteJournalButton extends StatelessWidget {
  const _WriteJournalButton({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return AppButton(
      buttonKey: NavJournalKey.writeCta,
      leading: Padding(
        padding: EdgeInsets.only(bottom: 2.h),
        child: Assets.icons.iconJournalQuillTopbar.image(height: 24.h),
      ),
      label: AppLocalizations.of(context)!.journalWriteCta,
      onPressed: onPressed,
    );
  }
}
