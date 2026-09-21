import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:go_router/go_router.dart';
import 'package:lifelight/app/router/routes.dart';
import 'package:lifelight/common/widgets/app_back_button.dart';
import 'package:lifelight/common/widgets/app_ornate_modal.dart';
import 'package:lifelight/common/widgets/button/app_button.dart';
import 'package:lifelight/common/widgets/dialog_bottom_sheet/app_dialog_wrapper.dart';
import 'package:lifelight/common/widgets/toast/app_toast.dart';
import 'package:lifelight/core/bloc/app_bloc_status.dart';
import 'package:lifelight/core/network/api_exception.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_spacing.dart';
import 'package:lifelight/core/theme/app_typography.dart';
import 'package:lifelight/domain/journal/entities/journal_entry.dart';
import 'package:lifelight/gen/assets.gen.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/nav_journal/journal_compose/bloc/journal_compose_bloc.dart';
import 'package:lifelight/presentation/nav_journal/keys/nav_journal_key.dart';
import 'package:lifelight/presentation/nav_journal/widgets/app_journal_paper_sheet.dart';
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
      content: AppOrnateModal(
        titleKey: NavJournalKey.cancelModal,
        title: l10n.journalCancelTitle,
        description: l10n.journalCancelDescription,
        actions: [
          AppOrnateModalAction(
            actionKey: NavJournalKey.cancelDiscardCta,
            label: l10n.journalCancelDiscardCta,
            onPressed: () => Navigator.of(context).pop(true),
          ),
          AppOrnateModalAction(
            actionKey: NavJournalKey.cancelKeepWritingCta,
            label: l10n.journalCancelKeepWritingCta,
            variant: AppButtonVariant.secondary,
            onPressed: () => Navigator.of(context).pop(false),
          ),
        ],
      ),
    );
    if (discard == true && mounted) Navigator.of(context).pop();
  }

  Future<void> _showSaveConfirmModal() async {
    final l10n = AppLocalizations.of(context)!;
    final bloc = context.read<JournalComposeBloc>();
    final save = await AppDialogWrapper.showOrnamentalDialog<bool>(
      context: context,
      content: AppOrnateModal(
        titleKey: NavJournalKey.saveConfirmModal,
        title: l10n.journalSaveConfirmTitle,
        description: l10n.journalSaveConfirmDescription,
        actions: [
          AppOrnateModalAction(
            actionKey: NavJournalKey.saveConfirmSaveCta,
            label: l10n.journalSaveConfirmSaveCta,
            onPressed: () => Navigator.of(context).pop(true),
          ),
          AppOrnateModalAction(
            actionKey: NavJournalKey.saveConfirmDiscardCta,
            label: l10n.journalSaveConfirmDiscardCta,
            variant: AppButtonVariant.secondary,
            onPressed: () => Navigator.of(context).pop(false),
          ),
        ],
      ),
    );
    if (!mounted || save == null) return;
    if (save) {
      bloc.add(const JournalComposeEvent.saveRequested());
      return;
    }
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final bloc = context.read<JournalComposeBloc>();

    return BlocListener<JournalComposeBloc, JournalComposeState>(
      listenWhen: (previous, current) =>
          (!previous.unlockRequired && current.unlockRequired) ||
          (previous.saveStatus != current.saveStatus &&
              current.saveStatus.isSuccess) ||
          (previous.saveStatus != current.saveStatus &&
              current.saveStatus.isFailure),
      listener: (context, state) {
        if (state.unlockRequired) {
          _handleUnlockRequired();
          return;
        }
        if (state.saveStatus.isSuccess) {
          Navigator.of(context).pop(state.savedEntry);
          return;
        }
        if (state.saveStatus.isFailure) {
          AppToast.show(message: state.error.displayErrorWithNull);
        }
      },
      child: Scaffold(
        key: NavJournalKey.composeScreen,
        body: Stack(
          children: [
            Positioned.fill(
              child: Assets.images.pinSetupBackground.image(fit: BoxFit.cover),
            ),
            SafeArea(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 16.w),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    16.verticalSpace,
                    Row(
                      children: [
                        AppBackButton(
                          key: NavJournalKey.composeBackButton,
                          onPressed: _handleBack,
                        ),
                        Expanded(
                          child: Center(
                            child: Text(
                              widget.entry == null
                                  ? l10n.journalComposeWriteTitle
                                  : l10n.journalComposeEditTitle,
                              style: context
                                  .textTheme
                                  .body
                                  .text2Intrinsic
                                  .semibold
                                  .copyWith(
                                    color: context.appColors.text.base.white,
                                  ),
                            ),
                          ),
                        ),
                        BlocBuilder<JournalComposeBloc, JournalComposeState>(
                          buildWhen: (previous, current) =>
                              previous.saveStatus != current.saveStatus ||
                              previous.body != current.body,
                          builder: (context, state) => TextButton(
                            key: NavJournalKey.composeSaveButton,
                            onPressed: state.body.trim().isEmpty
                                ? null
                                : () => bloc.add(
                                    const JournalComposeEvent.saveRequested(),
                                  ),
                            child: Text(
                              l10n.journalComposeSave,
                              style: context.textTheme.body.text4Medium
                                  .copyWith(
                                    color: context.appColors.text.base.white,
                                  ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    24.verticalSpace,
                    AppTimestampIndicator(
                      key: NavJournalKey.composeTimestamp,
                      timestamp: _timestamp,
                    ),
                    16.verticalSpace,
                    Expanded(
                      child: AppJournalPaperSheet(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            TextField(
                              key: NavJournalKey.composeTitleField,
                              controller: _titleController,
                              onChanged: (value) => bloc.add(
                                JournalComposeEvent.titleChanged(value),
                              ),
                              style: context.textTheme.body.text2Intrinsic
                                  .copyWith(
                                    color:
                                        context.appColors.text.darkBlue.primary,
                                  ),
                              decoration: InputDecoration(
                                isCollapsed: true,
                                border: InputBorder.none,
                                hintText: l10n.journalComposeTitlePlaceholder,
                              ),
                            ),
                            SizedBox(height: AppSpacing.sm),
                            Expanded(
                              child: TextField(
                                key: NavJournalKey.composeBodyField,
                                controller: _bodyController,
                                maxLines: null,
                                expands: true,
                                textAlignVertical: TextAlignVertical.top,
                                onChanged: (value) => bloc.add(
                                  JournalComposeEvent.bodyChanged(value),
                                ),
                                style: context.textTheme.body.text5Intrinsic128
                                    .copyWith(
                                      color: context.appColors.text.muted,
                                    ),
                                decoration: InputDecoration(
                                  isCollapsed: true,
                                  border: InputBorder.none,
                                  hintText: l10n.journalComposeBodyPlaceholder,
                                ),
                              ),
                            ),
                          ],
                        ),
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
    );
  }
}
