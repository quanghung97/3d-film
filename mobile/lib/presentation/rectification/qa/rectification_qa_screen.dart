import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/common/scaffold/app_scaffold.dart';
import 'package:lifelight/common/widgets/app_dialog_bg.dart';
import 'package:lifelight/common/widgets/dialog_bottom_sheet/app_bottom_sheet.dart';
import 'package:lifelight/common/widgets/loading/app_circular_progress.dart';
import 'package:lifelight/common/widgets/markdown/app_streaming_markdown.dart';
import 'package:lifelight/common/widgets/message_bubble/app_message_bubble.dart';
import 'package:lifelight/common/widgets/message_bubble/app_message_bubble_alignment.dart';
import 'package:lifelight/common/widgets/progress/app_segmented_progress.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_spacing.dart';
import 'package:lifelight/core/theme/app_typography.dart';
import 'package:lifelight/domain/rectification/entities/proposed_time.dart';
import 'package:lifelight/domain/rectification/entities/rectification_message.dart';
import 'package:lifelight/domain/rectification/rectification_constants.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/rectification/bloc/rectification_qa_bloc/rectification_qa_bloc.dart';
import 'package:lifelight/presentation/rectification/keys/rectification_key.dart';
import 'package:lifelight/presentation/rectification/qa/widgets/rectification_apply_sheet.dart';
import 'package:lifelight/presentation/rectification/qa/widgets/rectification_priest_header.dart';
import 'package:lifelight/presentation/rectification/qa/widgets/rectification_qa_composer.dart';
import 'package:lifelight/presentation/rectification/qa/widgets/rectification_result_card.dart';
import 'package:lifelight/shared/extensions/datetime_extensions.dart';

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

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return BlocConsumer<RectificationQaBloc, RectificationQaState>(
      listenWhen: (previous, current) =>
          previous.messages.length != current.messages.length ||
          previous.hasResult != current.hasResult,
      listener: (context, state) => _scrollToLatest(),
      builder: (context, state) {
        final bloc = context.read<RectificationQaBloc>();
        final composerVisible = !state.isLoadingFirstTurn && !state.hasResult;
        final composerEnabled = !state.isComposerLocked && !state.hasResult;

        return AppScaffold(
          key: RectificationKey.qaScreen,
          title: l10n.rectificationScreenTitle,
          // Figma `268:1383` is 16px, not AppScaffold's default 24px — at 24
          // the title runs under the step indicator (`297:1310`).
          titleTextStyle: context.textTheme.body.text3.semibold.copyWith(
            color: context.appColors.text.base.white,
          ),
          trailing: _StepIndicator(
            label: l10n.rectificationQaStepLabel(
              state.answeredCount,
              RectificationConstants.maxQuestions,
            ),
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
              Padding(
                padding: EdgeInsets.fromLTRB(
                  AppSpacing.xl,
                  AppSpacing.xl,
                  AppSpacing.xl,
                  AppSpacing.md,
                ),
                child: Column(
                  children: [
                    //* Conversation Section: The Priest header, message
                    //* history, and (once converged) the result card, all
                    //* scrolling together (Figma `304:1479 Frame 29`).
                    Expanded(
                      child: state.isLoadingFirstTurn
                          ? const Center(child: AppCircularProgress())
                          : ListView(
                              key: RectificationKey.qaMessageList,
                              controller: _scrollController,
                              children: [
                                const RectificationPriestHeader(),
                                SizedBox(height: AppSpacing.lg),
                                for (final message in state.messages) ...[
                                  _MessageRow(message: message),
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
                      SizedBox(height: AppSpacing.lg),
                      RectificationQaComposer(
                        controller: _composerController,
                        enabled: composerEnabled,
                        isSending: state.isSending,
                        onSend: (text) => bloc.add(
                          RectificationQaEvent.answerSubmitted(text),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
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

/// Figma `Frame 27` (`297:1305`), same shell as the screening screen's step
/// indicator but with the SRS `REQ-RECT-05` `n/14` counter folded into
/// [label] — Figma has no counter element (see the handoff report).
class _StepIndicator extends StatelessWidget {
  const _StepIndicator({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          const AppSegmentedProgress(total: 3, current: 2),
          SizedBox(height: 6.h),
          Text(
            label,
            key: RectificationKey.qaStepLabel,
            style: context.textTheme.normal.text4Caption.copyWith(
              color: context.appColors.text.base.white,
            ),
          ),
        ],
      ),
    );
  }
}

/// One [RectificationMessage] as a keyed [AppMessageBubble] row.
class _MessageRow extends StatelessWidget {
  const _MessageRow({required this.message});

  final RectificationMessage message;

  @override
  Widget build(BuildContext context) {
    final isAssistant = message.author == RectificationMessageAuthor.assistant;

    return AppMessageBubble(
      key: RectificationKey.qaMessageBubble(message.id),
      alignment: isAssistant
          ? AppMessageBubbleAlignment.assistant
          : AppMessageBubbleAlignment.user,
      timestamp: message.createdAt.toHHMM,
      child: isAssistant
          ? _AssistantBubbleContent(message: message)
          : Text(
              message.content,
              style: context.textTheme.body.text4.medium.copyWith(
                color: context.appColors.text.darkBlue.primary,
              ),
            ),
    );
  }
}

/// An assistant bubble's content. Renders through [AppStreamingMarkdown];
/// when [RectificationMessage.content] carries a two-run marker (`\n---\n`,
/// a standard markdown thematic break), the runs are separated by Figma's
/// `316:1484` in-bubble divider — `AppMessageBubble` deliberately has no
/// opinion on this, so it is composed here.
///
/// The fake repository's scripted turns never emit this marker today; no
/// two-run message currently reaches this screen outside a test fixture —
/// see the handoff report.
class _AssistantBubbleContent extends StatelessWidget {
  const _AssistantBubbleContent({required this.message});

  final RectificationMessage message;

  static final _dividerPattern = RegExp(r'\n\s*---\s*\n');

  @override
  Widget build(BuildContext context) {
    final parts = message.content.split(_dividerPattern);
    final styleSheet = _markdownStyle(context);
    if (parts.length < 2) {
      return AppStreamingMarkdown(
        text: message.content,
        revealText: false,
        styleSheet: styleSheet,
      );
    }

    final dividerColor = context.appColors.border.strong.withValues(alpha: 0.3);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < parts.length; i++) ...[
          if (i > 0)
            Padding(
              padding: EdgeInsets.symmetric(vertical: AppSpacing.xs),
              child: DecoratedBox(
                key: RectificationKey.qaMessageDivider(message.id),
                decoration: BoxDecoration(
                  border: Border(top: BorderSide(color: dividerColor)),
                ),
                child: const SizedBox(height: 0, width: double.infinity),
              ),
            ),
          AppStreamingMarkdown(
            text: parts[i],
            revealText: false,
            styleSheet: styleSheet,
          ),
        ],
      ],
    );
  }

  /// The assistant bubble (`app_message_bubble.dart`) fills white, unlike
  /// the dark conversation bubble, so its markdown text — including table
  /// cells, which carry no background of their own — stays the same dark
  /// blue as the rest of the app's on-white copy instead of the streaming
  /// default's `onPrimary` colour.
  MarkdownStyleSheet _markdownStyle(BuildContext context) {
    final textColor = context.appColors.text.darkBlue.primary;
    final body = context.textTheme.body.text4.medium.copyWith(
      color: textColor,
    );
    return MarkdownStyleSheet.fromTheme(Theme.of(context)).copyWith(
      p: body,
      pPadding: EdgeInsets.zero,
      tableHead: body.semibold,
      tableBody: body,
    );
  }
}
