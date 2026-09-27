import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/common/failures/app_failure_display.dart';
import 'package:lifelight/common/scaffold/app_scaffold.dart';
import 'package:lifelight/common/widgets/app_dialog_bg.dart';
import 'package:lifelight/common/widgets/dialog_bottom_sheet/app_bottom_sheet.dart';
import 'package:lifelight/common/widgets/loading/app_circular_progress.dart';
import 'package:lifelight/common/widgets/toast/app_toast.dart';
import 'package:lifelight/common/widgets/toast/app_toast_type.dart';
import 'package:lifelight/core/bloc/app_bloc_status.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_spacing.dart';
import 'package:lifelight/core/theme/app_typography.dart';
import 'package:lifelight/domain/rectification/entities/proposed_time.dart';
import 'package:lifelight/domain/rectification/entities/rectification_message.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/rectification/bloc/rectification_qa_bloc/rectification_qa_bloc.dart';
import 'package:lifelight/presentation/rectification/keys/rectification_key.dart';
import 'package:lifelight/presentation/rectification/qa/widgets/rectification_apply_sheet.dart';
import 'package:lifelight/presentation/rectification/qa/widgets/rectification_priest_header.dart';
import 'package:lifelight/presentation/rectification/qa/widgets/rectification_qa_composer.dart';
import 'package:lifelight/presentation/rectification/qa/widgets/rectification_qa_message_row.dart';
import 'package:lifelight/presentation/rectification/qa/widgets/rectification_qa_pending_bubble.dart';
import 'package:lifelight/presentation/rectification/qa/widgets/rectification_qa_step_indicator.dart';
import 'package:lifelight/presentation/rectification/qa/widgets/rectification_result_card.dart';

/// Screen E3 of the rectification flow: the Q&A conversation with The
/// Priest, rendered as one screen with four states (Figma `293:1119` /
/// `316:1051` / `316:1488`) — loading the opening turn, an ordinary
/// back-and-forth conversation, the same conversation with the keyboard
/// raised, and the terminal result card once the engine converges.
class RectificationQaScreen extends StatefulWidget {
  const RectificationQaScreen({super.key});

  @override
  State<RectificationQaScreen> createState() => _RectificationQaScreenState();
}

class _RectificationQaScreenState extends State<RectificationQaScreen> {
  final _composerController = TextEditingController();
  final _scrollController = ScrollController();

  @override
  void dispose() {
    _composerController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToLatest() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_scrollController.hasClients) return;
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOut,
      );
    });
  }

  void _onRetryRequested(RectificationMessage message) {
    if (message.deliveryStatus != MessageDeliveryStatus.failed) return;

    final bloc = context.read<RectificationQaBloc>();
    bloc.add(RectificationQaEvent.answerRetryRequested(message.id));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return BlocConsumer<RectificationQaBloc, RectificationQaState>(
      listenWhen: (previous, current) =>
          previous.messages.length != current.messages.length ||
          previous.hasResult != current.hasResult ||
          previous.error != current.error,
      listener: (context, state) {
        _scrollToLatest();
        _showErrorToast(context, state, l10n);
      },
      builder: (context, state) {
        final bloc = context.read<RectificationQaBloc>();
        // Arriving from screening, the user's own recap is already in
        // `messages` while the opening turn streams — showing the spinner
        // instead would hide the very message they just sent.
        final showsFirstTurnLoading =
            state.isLoadingFirstTurn && state.messages.isEmpty;
        final composerVisible = !showsFirstTurnLoading && !state.hasResult;
        // A quota refusal cannot be retried on this session, so the composer
        // locks the same way it does at REQ-RECT-05's max.
        final composerEnabled =
            !state.isComposerLocked &&
            !state.hasResult &&
            !state.isQuotaRefused;
        // Only once the turn has produced no assistant text yet — the real
        // streaming bubble takes over from the first `text_delta`.
        final showsPendingBubble =
            !showsFirstTurnLoading &&
            !state.hasResult &&
            state.isAwaitingAssistantTurn;

        return AppScaffold(
          key: RectificationKey.qaScreen,
          title: '',
          // Figma `268:1383` is 16px, not AppScaffold's default 24px — at 24
          // the title runs under the step indicator (`297:1310`).
          titleTextStyle: context.textTheme.body.text3.semibold.copyWith(
            color: context.appColors.text.base.white,
          ),
          trailing: RectificationQaStepIndicator(
            label: l10n.rectificationQaStepLabel,
          ),
          // `AppScaffold` does not expose `resizeToAvoidBottomInset` (unlike
          // the bare `Scaffold` `conversation_detail_screen.dart` uses), so
          // its inner `Scaffold` keeps the framework default (`true`) and
          // already resizes this body clear of the keyboard — no extra
          // `MediaQuery.viewInsets.bottom` handling is needed here, and
          // adding one would double-count the inset. See the handoff report.
          body: Stack(
            children: [
              const Positioned.fill(child: AppDialogBg()),
              Column(
                children: [
                  16.verticalSpace,
                  const RectificationPriestHeader(),
                  SizedBox(height: AppSpacing.lg),
                  //* Conversation Section: The Priest header, message
                  //* history, and (once converged) the result card, all
                  //* scrolling together (Figma `304:1479 Frame 29`).
                  Expanded(
                    child: showsFirstTurnLoading
                        ? const Center(child: AppCircularProgress())
                        : ListView(
                            padding: EdgeInsets.symmetric(
                              horizontal: AppSpacing.xl,
                            ),
                            key: RectificationKey.qaMessageList,
                            controller: _scrollController,
                            children: [
                              for (final message in state.messages) ...[
                                RectificationQaMessageRow(
                                  message: message,
                                  onRetry: () => _onRetryRequested(message),
                                ),
                                SizedBox(height: AppSpacing.lg),
                              ],
                              if (showsPendingBubble) ...[
                                const RectificationQaPendingBubble(),
                                SizedBox(height: AppSpacing.lg),
                              ],
                              if (state.hasResult &&
                                  state.topProposedTime != null)
                                RectificationResultCard(
                                  proposedTime: state.topProposedTime!,
                                  onApply: () => _openApplySheet(
                                    context,
                                    bloc,
                                    state.topProposedTime!,
                                  ),
                                  onSkip: () {
                                    // TODO(rectification): REQ-RECT-03
                                    // ("Bỏ qua") is a distinct workflow
                                    // (Proposed → Abandoned, no
                                    // BIRTH_DATA change) with no
                                    // IRectificationRepository method
                                    // yet — out of scope for Task 5's
                                    // apply confirm sheet. See the
                                    // handoff report.
                                  },
                                ),
                            ],
                          ),
                  ),
                  //* Composer Section: hidden while the first turn is
                  //* still loading or once a result has arrived; locked
                  //* (disabled) once SRS `REQ-RECT-05`'s max is reached.
                  if (composerVisible) ...[
                    RectificationQaComposer(
                      controller: _composerController,
                      enabled: composerEnabled,
                      isSending: state.isSending,
                      onSend: (text) =>
                          bloc.add(RectificationQaEvent.answerSubmitted(text)),
                    ),
                  ] else
                    24.verticalSpace,
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  /// Surfaces a turn failure as a toast.
  ///
  /// The backend returns one `QUOTA-001` for two opposite situations, told
  /// apart only by status, so each gets its own copy: at 402 the caller
  /// subscribes and has spent this month's allowance (wait, don't buy), at
  /// 429 their tier allows none at all (buy, waiting won't help). Every
  /// account's first session is free, so neither can be the first one. The
  /// apply round-trip is excluded because the apply sheet owns its toast.
  void _showErrorToast(
    BuildContext context,
    RectificationQaState state,
    AppLocalizations l10n,
  ) {
    final error = state.error;
    if (error == null || state.applyStatus == AppBlocStatus.failure) return;

    final message = switch (state) {
      _ when state.isQuotaExhausted => l10n.rectificationQaQuotaExhausted,
      _ when state.isUpgradeRequired => l10n.rectificationQaUpgradeRequired,
      _ => error.displayMessage(l10n),
    };
    AppToast.show(message: message, type: AppToastType.error);
  }

  /// Opens Screen E7's apply confirm sheet (Task 5), sharing [bloc] with the
  /// sheet via `BlocProvider.value` so `Xác nhận áp dụng` dispatches
  /// `REQ-RECT-02`'s apply through the same already-started
  /// `RectificationQaBloc` instance rather than resolving a new one.
  void _openApplySheet(
    BuildContext context,
    RectificationQaBloc bloc,
    ProposedTime proposedTime,
  ) {
    AppBottomSheet.show(
      context: context,
      builder: (_) => BlocProvider.value(
        value: bloc,
        child: RectificationApplySheet(proposedTime: proposedTime),
      ),
    );
  }
}
