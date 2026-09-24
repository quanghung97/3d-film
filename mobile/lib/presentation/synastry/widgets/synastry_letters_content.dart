import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/common/widgets/loading/app_circular_progress.dart';
import 'package:lifelight/common/widgets/refresh_wrapper.dart';
import 'package:lifelight/domain/synastry/entities/synastry_turn.dart';
import 'package:lifelight/presentation/synastry/keys/synastry_key.dart';
import 'package:lifelight/presentation/synastry/mapper/synastry_letters_group_mapper.dart';
import 'package:lifelight/presentation/synastry/widgets/synastry_letters_date_group_section.dart';

/// Scrollable, grouped letters list with refresh/pagination and a one-time
/// scroll to the focused (notified) turn once it is present.
class SynastryLettersContent extends StatefulWidget {
  const SynastryLettersContent({
    required this.turns,
    required this.partnerNameFor,
    required this.focusedTurnId,
    required this.onOpenLetter,
    required this.onRefresh,
    required this.onLoadMore,
    required this.isLoadingMore,
    required this.canLoadMore,
    super.key,
  });

  final List<SynastryTurn> turns;
  final String? Function(String profileId) partnerNameFor;
  final String? focusedTurnId;
  final ValueChanged<String> onOpenLetter;
  final RefreshCallback onRefresh;
  final VoidCallback onLoadMore;
  final bool isLoadingMore;
  final bool canLoadMore;

  @override
  State<SynastryLettersContent> createState() =>
      _SynastryLettersContentState();
}

class _SynastryLettersContentState extends State<SynastryLettersContent> {
  final _rowKeys = <String, GlobalKey>{};
  String? _scrolledToTurnId;

  @override
  void didUpdateWidget(covariant SynastryLettersContent oldWidget) {
    super.didUpdateWidget(oldWidget);
    _maybeScrollToFocus();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _maybeScrollToFocus();
  }

  void _maybeScrollToFocus() {
    final turnId = widget.focusedTurnId;
    if (turnId == null || turnId == _scrolledToTurnId) return;
    if (!widget.turns.any((t) => t.id == turnId)) return;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final context = _rowKeys[turnId]?.currentContext;
      if (context == null) return;
      _scrolledToTurnId = turnId;
      Scrollable.ensureVisible(
        context,
        alignment: 0.5,
        duration: const Duration(milliseconds: 300),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final groups = SynastryLettersGroupMapper.groupByDate(widget.turns);

    return Stack(
      children: [
        RefreshWrapper(
          onRefresh: widget.onRefresh,
          onLoadMore: widget.onLoadMore,
          isLoadingMore: widget.isLoadingMore,
          canLoadMore: widget.canLoadMore,
          child: ListView(
            // Built eagerly (not `.separated`'s lazy builder) so a focused
            // row's `GlobalKey` resolves to a mounted context even when the
            // turn sits on a later page, off the initial viewport —
            // `Scrollable.ensureVisible` cannot target an unbuilt child.
            key: SynastryKey.lettersList,
            physics: const AlwaysScrollableScrollPhysics(),
            padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 24.h),
            children: [
              for (final group in groups) ...[
                SynastryLettersDateGroupSection(
                  group: group,
                  partnerNameFor: widget.partnerNameFor,
                  focusedTurnId: widget.focusedTurnId,
                  onOpenLetter: widget.onOpenLetter,
                  rowKeys: _rowKeys,
                ),
                SizedBox(height: 12.h),
              ],
            ],
          ),
        ),
        if (widget.isLoadingMore)
          Positioned(
            right: 0,
            bottom: 16.h,
            left: 0,
            child: const Center(child: AppCircularProgress(size: 28)),
          ),
      ],
    );
  }
}
