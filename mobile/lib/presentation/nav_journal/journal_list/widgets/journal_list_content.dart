import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/common/widgets/refresh_wrapper.dart';
import 'package:lifelight/domain/journal/entities/journal_entry.dart';
import 'package:lifelight/presentation/nav_journal/journal_list/widgets/journal_entry_list_card.dart';
import 'package:lifelight/presentation/nav_journal/keys/nav_journal_key.dart';

/// The journal's scrollable entries, offset-paginated when every entry shows,
/// with an optional [footer] after the last one.
class JournalListContent extends StatelessWidget {
  const JournalListContent({
    required this.entries,
    required this.onOpenEntry,
    required this.onRefresh,
    required this.onLoadMore,
    required this.isLoadingMore,
    required this.canLoadMore,
    this.footer,
    super.key,
  });

  final List<JournalEntry> entries;
  final ValueChanged<JournalEntry> onOpenEntry;
  final RefreshCallback onRefresh;
  final VoidCallback onLoadMore;
  final bool isLoadingMore;
  final bool canLoadMore;

  /// Built after the last entry, e.g. the button that writes a new one.
  final Widget? footer;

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
        // Figma `2174:26499` spaces the entries, and the button after them,
        // 24pt apart.
        padding: EdgeInsets.only(bottom: 24.h),
        itemCount: entries.length + (footer == null ? 0 : 1),
        separatorBuilder: (_, _) => SizedBox(height: 24.h),
        itemBuilder: (context, index) {
          if (index == entries.length) return footer!;
          final entry = entries[index];
          return JournalEntryListCard(
            key: NavJournalKey.entryCard(entry.id),
            entry: entry,
            onTap: () => onOpenEntry(entry),
          );
        },
      ),
    );
  }
}
