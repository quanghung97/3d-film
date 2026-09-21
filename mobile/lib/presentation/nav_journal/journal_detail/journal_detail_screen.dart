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
      content: AppOrnateModal(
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
            onPressed: () => Navigator.of(context).pop(),
          ),
          AppOrnateModalAction(
            actionKey: NavJournalKey.deleteConfirmCta,
            label: l10n.journalDeleteConfirmCta,
            onPressed: () {
              Navigator.of(context).pop();
              bloc.add(const JournalComposeEvent.deleteRequested());
            },
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return BlocListener<JournalComposeBloc, JournalComposeState>(
      listenWhen: (previous, current) =>
          (!previous.unlockRequired && current.unlockRequired) ||
          (previous.deleteStatus != current.deleteStatus &&
              current.deleteStatus.isSuccess) ||
          (previous.deleteStatus != current.deleteStatus &&
              current.deleteStatus.isFailure),
      listener: (context, state) {
        if (state.unlockRequired) {
          _handleUnlockRequired();
          return;
        }
        if (state.deleteStatus.isSuccess) {
          Navigator.of(context).pop();
          return;
        }
        if (state.deleteStatus.isFailure) {
          AppToast.show(message: state.error.displayErrorWithNull);
        }
      },
      child: Scaffold(
        key: NavJournalKey.detailScreen,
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
                        const AppBackButton(
                          key: NavJournalKey.detailBackButton,
                        ),
                        Expanded(
                          child: Center(
                            child: Text(
                              l10n.journalDetailTitle,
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
                        GestureDetector(
                          key: NavJournalKey.detailMoreButton,
                          onTap: _handleDelete,
                          child: Assets.icons.iconJournalMoreHorizontal.svg(
                            width: 24.r,
                            height: 24.r,
                            colorFilter: ColorFilter.mode(
                              context.appColors.icon.white,
                              BlendMode.srcIn,
                            ),
                          ),
                        ),
                      ],
                    ),
                    // Figma `355:11501`: the top-bar row ends at y=92 and the
                    // timestamp starts at y=120; the timestamp ends at y=144
                    // and the paper sheet starts at y=168.
                    28.verticalSpace,
                    AppTimestampIndicator(
                      key: NavJournalKey.detailTimestamp,
                      timestamp: widget.entry.entryTimestamp,
                    ),
                    24.verticalSpace,
                    Expanded(
                      child: AppJournalPaperSheet(
                        child: SingleChildScrollView(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              if (widget.entry.title case final title?
                                  when title.isNotEmpty)
                                Text(
                                  title,
                                  key: NavJournalKey.detailTitle,
                                  style: context.textTheme.body.text2Intrinsic
                                      .copyWith(
                                        color: context
                                            .appColors
                                            .text
                                            .darkBlue
                                            .primary,
                                      ),
                                ),
                              if (widget.entry.title case final title?
                                  when title.isNotEmpty)
                                SizedBox(height: AppSpacing.sm),
                              Text(
                                widget.entry.body,
                                key: NavJournalKey.detailBody,
                                style: context.textTheme.body.text5Intrinsic128
                                    .copyWith(
                                      color: context.appColors.text.muted,
                                    ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    // Figma: the sheet ends at y=739 and the Edit button
                    // occupies y=763..815 — 24dp above, 52dp tall.
                    24.verticalSpace,
                    SizedBox(
                      width: double.infinity,
                      height: 52.h,
                      child: TextButton(
                        key: NavJournalKey.detailEditButton,
                        onPressed: () async {
                          final saved = await context.push<JournalEntry>(
                            Routes.journalCompose,
                            extra: widget.entry,
                          );
                          if (saved != null && context.mounted) {
                            Navigator.of(context).pop(saved);
                          }
                        },
                        child: Text(
                          l10n.journalDetailEditCta,
                          style: context.textTheme.body.text4Medium.copyWith(
                            color: context.appColors.text.base.white,
                          ),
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
