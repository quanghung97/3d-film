import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:go_router/go_router.dart';
import 'package:lifelight/app/router/routes.dart';
import 'package:lifelight/common/failures/app_failure_display.dart';
import 'package:lifelight/common/widgets/app_ornate_modal.dart';
import 'package:lifelight/common/widgets/button/app_button.dart';
import 'package:lifelight/common/widgets/dialog_bottom_sheet/app_dialog_wrapper.dart';
import 'package:lifelight/common/widgets/loading/app_loading.dart';
import 'package:lifelight/common/widgets/toast/app_toast.dart';
import 'package:lifelight/core/bloc/app_bloc_status.dart';
import 'package:lifelight/core/theme/app_theme_assets.dart';
import 'package:lifelight/domain/journal/entities/journal_entry.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/nav_journal/journal_compose/bloc/journal_compose_bloc.dart';
import 'package:lifelight/presentation/nav_journal/journal_compose/widgets/journal_compose_editor.dart';
import 'package:lifelight/presentation/nav_journal/journal_compose/widgets/journal_compose_header.dart';
import 'package:lifelight/presentation/nav_journal/journal_list/bloc/journal_list_bloc.dart';
import 'package:lifelight/presentation/nav_journal/keys/nav_journal_key.dart';
import 'package:lifelight/presentation/nav_journal/widgets/app_timestamp_indicator.dart';

/// G-14..G-16 write/edit. Pass [entry] to edit an existing entry; omit it to
/// compose a new one. The [JournalComposeBloc] is provided by the router
/// (see `app_router.dart`), matching the rest of the app's screens.
class JournalComposeScreen extends StatefulWidget {
  const JournalComposeScreen({this.entry, this.now, super.key});

  final JournalEntry? entry;

  /// Injectable "now" for the auto-stamp, so captures and tests are stable.
  /// Defaults to [DateTime.now] — same pattern as `AppCalendarMonth.today`.
  final DateTime? now;

  @override
  State<JournalComposeScreen> createState() => _JournalComposeScreenState();
}

class _JournalComposeScreenState extends State<JournalComposeScreen> {
  late final TextEditingController _titleController;
  late final TextEditingController _bodyController;
  late final String _initialTitle;
  late final String _initialBody;
  late final DateTime _timestamp;

  bool get _isDirty =>
      _titleController.text != _initialTitle ||
      _bodyController.text != _initialBody;

  @override
  void initState() {
    super.initState();
    _initialTitle = widget.entry?.title ?? '';
    _initialBody = widget.entry?.body ?? '';
    _timestamp = widget.entry?.entryTimestamp ?? widget.now ?? DateTime.now();
    _titleController = TextEditingController(text: _initialTitle);
    _bodyController = TextEditingController(text: _initialBody);
    context.read<JournalComposeBloc>().add(
      JournalComposeEvent.started(entry: widget.entry),
    );
  }

  @override
  void dispose() {
    _titleController.dispose();
    _bodyController.dispose();
    super.dispose();
  }

  Future<void> _handleUnlockRequired() async {
    await context.push<void>(Routes.journalPin);
    if (!mounted) return;
    context.read<JournalComposeBloc>().add(
      const JournalComposeEvent.unlockAcknowledged(),
    );
  }

  Future<void> _handleBack() async {
    if (!_isDirty) {
      Navigator.of(context).pop();
      return;
    }
    // G-22 for a brand-new, never-saved entry ("Discard your Journal?" —
    // there is nothing to save back to); G-21 for an existing entry with
    // unsaved edits, offering to save them instead of only discarding.
    if (widget.entry == null) {
      await _showCancelModal();
    } else {
      await _showSaveConfirmModal();
    }
  }

  Future<void> _showCancelModal() async {
    final l10n = AppLocalizations.of(context)!;
    final discard = await AppDialogWrapper.showOrnamentalDialog<bool>(
      context: context,
      content: (dialogCtx) => AppOrnateModal(
        titleKey: NavJournalKey.cancelModal,
        title: l10n.journalCancelTitle,
        description: l10n.journalCancelDescription,
        actions: [
          AppOrnateModalAction(
            actionKey: NavJournalKey.cancelDiscardCta,
            label: l10n.journalCancelDiscardCta,
            onPressed: () => Navigator.of(dialogCtx).pop(true),
          ),
          AppOrnateModalAction(
            actionKey: NavJournalKey.cancelKeepWritingCta,
            label: l10n.journalCancelKeepWritingCta,
            variant: AppButtonVariant.link,
            onPressed: () => Navigator.of(dialogCtx).pop(false),
          ),
        ],
      ),
    );
    if (discard == true && mounted) Navigator.of(context).pop();
  }

  Future<void> _showSaveConfirmModal() async {
    final l10n = AppLocalizations.of(context)!;
    final save = await AppDialogWrapper.showOrnamentalDialog<bool>(
      context: context,
      content: (dialogCtx) => AppOrnateModal(
        titleKey: NavJournalKey.saveConfirmModal,
        title: l10n.journalSaveConfirmTitle,
        description: l10n.journalSaveConfirmDescription,
        actions: [
          AppOrnateModalAction(
            actionKey: NavJournalKey.saveConfirmSaveCta,
            label: l10n.journalSaveConfirmSaveCta,
            onPressed: () => Navigator.of(dialogCtx).pop(true),
          ),
          AppOrnateModalAction(
            actionKey: NavJournalKey.saveConfirmDiscardCta,
            label: l10n.journalSaveConfirmDiscardCta,
            variant: AppButtonVariant.link,
            onPressed: () => Navigator.of(dialogCtx).pop(false),
          ),
        ],
      ),
    );
    if (!mounted || save == null) return;
    if (save) {
      _validateBodyAndTitleAndSave();
      return;
    }
    Navigator.of(context).pop();
  }

  void _validateBodyAndTitleAndSave() {
    // Localizations come from `context`, not the context-free global `l10n`:
    // that one resolves through `rootNavigatorKey.currentCtx!`, which is null
    // whenever this screen is mounted outside the running app — i.e. in every
    // widget test, where it threw before reaching the toast.
    final l10n = AppLocalizations.of(context)!;
    final bloc = context.read<JournalComposeBloc>();
    final state = bloc.state;
    if (state.body.trim().isEmpty) {
      AppToast.show(message: l10n.journalBodyCannotBeEmpty);
      return;
    }
    if (state.title.trim().isEmpty) {
      AppToast.show(message: l10n.journalTitleCannotBeEmpty);
      return;
    }
    bloc.add(const JournalComposeEvent.saveRequested());
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final bloc = context.read<JournalComposeBloc>();

    return BlocListener<JournalComposeBloc, JournalComposeState>(
      listenWhen: (previous, current) =>
          previous.saveStatus != current.saveStatus,
      listener: (context, state) {
        if (state.saveStatus.isLoading) {
          AppLoading.show();
        } else {
          AppLoading.dismiss(context);
          if (state.saveStatus.isSuccess) {
            AppToast.show(message: l10n.journalSaveSuccessMessage);
            context.read<JournalListBloc>().add(
              const JournalListEvent.refreshed(),
            );
            Navigator.of(context).pop(state.savedEntry);
          } else if (state.saveStatus.isFailure) {
            AppToast.show(message: state.error.displayMessageOrGeneric(l10n));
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
            return;
          }
        },
        child: Scaffold(
          resizeToAvoidBottomInset: true,
          key: NavJournalKey.composeScreen,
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
                      //* Header Section: back navigation, mode title, and the
                      //* save action stay grouped in one focused widget.
                      BlocBuilder<JournalComposeBloc, JournalComposeState>(
                        buildWhen: (previous, current) =>
                            previous.saveStatus != current.saveStatus ||
                            previous.body != current.body,
                        builder: (context, state) => JournalComposeHeader(
                          title: widget.entry == null
                              ? l10n.journalComposeWriteTitle
                              : l10n.journalComposeEditTitle,
                          saveLabel: l10n.journalComposeSave,
                          isSaveEnabled: state.body.trim().isNotEmpty,
                          onBackPressed: _handleBack,
                          onSavePressed: _validateBodyAndTitleAndSave,
                        ),
                      ),
                      24.verticalSpace,
                      //* Timestamp Section: shows when this entry is being
                      //* recorded without coupling the indicator to the bloc.
                      AppTimestampIndicator(
                        key: NavJournalKey.composeTimestamp,
                        timestamp: _timestamp,
                      ),
                      16.verticalSpace,
                      //* Editor Section: the paper and its two draft fields own
                      //* their layout while this screen supplies controllers
                      //* and bloc event callbacks.
                      Expanded(
                        child: JournalComposeEditor(
                          titleController: _titleController,
                          bodyController: _bodyController,
                          titlePlaceholder: l10n.journalComposeTitlePlaceholder,
                          bodyPlaceholder: l10n.journalComposeBodyPlaceholder,
                          onTitleChanged: (value) =>
                              bloc.add(JournalComposeEvent.titleChanged(value)),
                          onBodyChanged: (value) =>
                              bloc.add(JournalComposeEvent.bodyChanged(value)),
                        ),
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
