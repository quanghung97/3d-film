import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/common/widgets/refresh_wrapper.dart';
import 'package:lifelight/domain/journal/entities/journal_entry.dart';
import 'package:lifelight/presentation/nav_journal/journal_list/widgets/journal_entry_list_card.dart';
import 'package:lifelight/presentation/nav_journal/keys/nav_journal_key.dart';

/// The Chronicle List's scrollable, offset-paginated entries (G-10).
class JournalListContent extends StatelessWidget {
  const JournalListContent({
    required this.entries,
    required this.onOpenEntry,
    required this.onRefresh,
    required this.onLoadMore,
    required this.isLoadingMore,
    required this.canLoadMore,
    super.key,
  });

  final List<JournalEntry> entries;
  final ValueChanged<String> onOpenEntry;
  final RefreshCallback onRefresh;
  final VoidCallback onLoadMore;
  final bool isLoadingMore;
  final bool canLoadMore;

  @override
  Widget build(BuildContext context) {
    return RefreshWrapper(
      onRefresh: onRefresh,
      onLoadMore: onLoadMore,
      isLoadingMore: isLoadingMore,
      canLoadMore: canLoadMore,
      child: ListView.separated(
        key: NavJournalKey.listScrollable,
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
        itemCount: entries.length,
        separatorBuilder: (_, _) => SizedBox(height: 16.h),
        itemBuilder: (context, index) {
          final entry = entries[index];
          return JournalEntryListCard(
            key: NavJournalKey.entryCard(entry.id),
            entry: entry,
            onTap: () => onOpenEntry(entry.id),
          );
        },
      ),
    );
  }
}
