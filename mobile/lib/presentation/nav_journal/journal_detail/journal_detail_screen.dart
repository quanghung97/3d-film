import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:go_router/go_router.dart';
import 'package:lifelight/app/router/routes.dart';
import 'package:lifelight/common/widgets/app_ornate_modal.dart';
import 'package:lifelight/common/widgets/button/app_button.dart';
import 'package:lifelight/common/widgets/dialog_bottom_sheet/app_dialog_wrapper.dart';
import 'package:lifelight/common/widgets/loading/app_loading.dart';
import 'package:lifelight/common/widgets/toast/app_toast.dart';
import 'package:lifelight/common/widgets/toast/app_toast_type.dart';
import 'package:lifelight/core/bloc/app_bloc_status.dart';
import 'package:lifelight/core/network/api_exception.dart';
import 'package:lifelight/core/theme/app_theme_assets.dart';
import 'package:lifelight/domain/journal/entities/journal_entry.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/nav_journal/journal_compose/bloc/journal_compose_bloc.dart';
import 'package:lifelight/presentation/nav_journal/journal_detail/widgets/journal_detail_edit_button.dart';
import 'package:lifelight/presentation/nav_journal/journal_detail/widgets/journal_detail_entry_content.dart';
import 'package:lifelight/presentation/nav_journal/journal_detail/widgets/journal_detail_header.dart';
import 'package:lifelight/presentation/nav_journal/journal_list/bloc/journal_list_bloc.dart';
import 'package:lifelight/presentation/nav_journal/keys/nav_journal_key.dart';
import 'package:lifelight/presentation/nav_journal/widgets/app_timestamp_indicator.dart';

/// G-17 — read-only entry detail. [entry] arrives via the route `extra`
/// (Q-5): the screen never re-fetches it. The [JournalComposeBloc] is
/// provided by the router purely for the delete action reachable from the
/// "more" button's confirm modal (G-20) — this screen never dispatches
/// `saveRequested`.
class JournalDetailScreen extends StatefulWidget {
  const JournalDetailScreen({required this.entry, super.key});

  final JournalEntry entry;

  @override
  State<JournalDetailScreen> createState() => _JournalDetailScreenState();
}

class _JournalDetailScreenState extends State<JournalDetailScreen> {
  @override
  void initState() {
    super.initState();
    context.read<JournalComposeBloc>().add(
      JournalComposeEvent.started(entry: widget.entry),
    );
  }

  Future<void> _handleUnlockRequired() async {
    await context.push<void>(Routes.journalPin);
    if (!mounted) return;
    context.read<JournalComposeBloc>().add(
      const JournalComposeEvent.unlockAcknowledged(),
    );
  }

  Future<void> _handleDelete() async {
    final l10n = AppLocalizations.of(context)!;
    final bloc = context.read<JournalComposeBloc>();
    await AppDialogWrapper.showOrnamentalDialog<void>(
      context: context,
      content: (dialogCtx) => AppOrnateModal(
        titleKey: NavJournalKey.deleteConfirmModal,
        title: l10n.journalDeleteConfirmTitle,
        description: l10n.journalDeleteConfirmDescription,
        // Figma `355:11549` puts Cancel and Delete side by side (two 150dp
        // buttons at x=42/200), unlike the save-confirm and cancel modals
        // which stack theirs.
        axis: Axis.horizontal,
        actions: [
          AppOrnateModalAction(
            actionKey: NavJournalKey.deleteConfirmCancelCta,
            label: l10n.journalDeleteConfirmCancelCta,
            variant: AppButtonVariant.secondary,
            onPressed: () => Navigator.of(dialogCtx).pop(),
          ),
          AppOrnateModalAction(
            actionKey: NavJournalKey.deleteConfirmCta,
            label: l10n.journalDeleteConfirmCta,
            onPressed: () {
              Navigator.of(dialogCtx).pop();
              bloc.add(const JournalComposeEvent.deleteRequested());
            },
          ),
        ],
      ),
    );
  }

  Future<void> _handleEdit() async {
    final saved = await context.push<JournalEntry>(
      Routes.journalCompose,
      extra: widget.entry,
    );
    if (saved != null && mounted) {
      Navigator.of(context).pop(saved);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return BlocListener<JournalComposeBloc, JournalComposeState>(
      listenWhen: (previous, current) =>
          previous.deleteStatus != current.deleteStatus,
      listener: (context, state) {
        if (state.deleteStatus.isLoading) {
          AppLoading.show();
          return;
        } else {
          AppLoading.dismiss(context);
          if (state.deleteStatus.isSuccess) {
            context.read<JournalListBloc>().add(
              const JournalListEvent.refreshed(),
            );
            Navigator.of(context).pop(true);
            return;
          } else if (state.deleteStatus.isFailure) {
            AppToast.show(
              message: state.error.displayErrorWithNull,
              type: AppToastType.error,
            );
            return;
          }
        }
      },
      child: BlocListener<JournalComposeBloc, JournalComposeState>(
        listenWhen: (previous, current) =>
            !previous.unlockRequired && current.unlockRequired,

        listener: (context, state) {
          if (state.unlockRequired) {
            _handleUnlockRequired();
          }
        },
        child: Scaffold(
          key: NavJournalKey.detailScreen,
          body: Stack(
            children: [
              //* Background Section: keeps the journal's ambient artwork behind
              //* the safe-area content.
              Positioned.fill(
                child: context.appThemeAssets.backgroundImage.image(
                  fit: BoxFit.cover,
                ),
              ),
              SafeArea(
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16.w),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      //* Header Section: back navigation, detail title, and
                      //* delete action stay grouped in one focused widget.
                      JournalDetailHeader(
                        title: l10n.journalDetailTitle,
                        onDeletePressed: _handleDelete,
                      ),
                      // Figma `355:11501`: the top-bar row ends at y=92 and the
                      // timestamp starts at y=120; the timestamp ends at y=144
                      // and the paper sheet starts at y=168.
                      28.verticalSpace,
                      //* Timestamp Section: identifies when the entry was
                      //* recorded.
                      AppTimestampIndicator(
                        key: NavJournalKey.detailTimestamp,
                        timestamp: widget.entry.entryTimestamp,
                      ),
                      24.verticalSpace,
                      //* Entry Section: the paper surface owns its scrollable
                      //* title/body layout and keeps this screen compositional.
                      Expanded(
                        child: JournalDetailEntryContent(entry: widget.entry),
                      ),
                      // Figma: the sheet ends at y=739 and the Edit button
                      // occupies y=763..815 — 24dp above, 52dp tall.
                      24.verticalSpace,
                      //* Edit Section: keeps the route transition action at the
                      //* bottom of the detail layout.
                      JournalDetailEditButton(
                        label: l10n.journalDetailEditCta,
                        onPressed: _handleEdit,
                      ),
                      16.verticalSpace,
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
