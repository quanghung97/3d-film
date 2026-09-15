import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:lifelight/common/widgets/app_bar_wrapper.dart';
import 'package:lifelight/common/widgets/loading/app_loading.dart';
import 'package:lifelight/common/widgets/toast/app_toast.dart';
import 'package:lifelight/common/widgets/toast/app_toast_type.dart';
import 'package:lifelight/core/bloc/app_bloc_status.dart';
import 'package:lifelight/core/network/api_exception.dart';
import 'package:lifelight/core/theme/app_spacing.dart';
import 'package:lifelight/gen/assets.gen.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/ask_priest/bloc/ask_priest_bloc.dart';
import 'package:lifelight/presentation/ask_priest/keys/ask_priest_key.dart';
import 'package:lifelight/presentation/ask_priest/widgets/ask_priest_actions.dart';
import 'package:lifelight/presentation/ask_priest/widgets/ask_processing_overlay.dart';
import 'package:lifelight/presentation/ask_priest/widgets/ask_priest_reply_note.dart';
import 'package:lifelight/presentation/ask_priest/widgets/sacred_letter_card.dart';

class AskThePriestScreen extends StatefulWidget {
  const AskThePriestScreen({super.key});

  @override
  State<AskThePriestScreen> createState() => _AskThePriestScreenState();
}

class _AskThePriestScreenState extends State<AskThePriestScreen> {
  var _question = '';

  Future<void> _listener(BuildContext context, AskPriestState state) async {
    if (state.status.isLoading) {
      AppLoading.show();
      return;
    }

    await AppLoading.dismiss(context);
    if (!context.mounted) return;

    if (state.status.isSuccess && state.submittedTurn != null) {
      await showDialog<void>(
        context: context,
        barrierDismissible: false,
        builder: (dialogContext) => AskProcessingOverlay(
          onBackToList: () {
            Navigator.of(dialogContext).pop();
            context.pop(true);
          },
        ),
      );
    } else if (state.status.isFailure &&
        state.error?.kind != ApiExceptionKind.client) {
      final l10n = AppLocalizations.of(context)!;
      AppToast.show(
        message: state.error?.displayError(l10n) ?? l10n.apiErrorGeneric,
        type: AppToastType.error,
      );
    }
  }

  void _onSendLetter() {
    if (_question.trim().isEmpty) {
      AppToast.show(
        message: AppLocalizations.of(context)!.askPriestEmptyQuestionError,
        type: AppToastType.error,
      );
      return;
    }

    context.read<AskPriestBloc>().add(AskPriestEvent.submitted(_question));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return BlocListener<AskPriestBloc, AskPriestState>(
      listenWhen: (previous, current) => previous.status != current.status,
      listener: _listener,
      child: Scaffold(
        key: AskPriestKey.screen,
        resizeToAvoidBottomInset: true,
        body: Stack(
          fit: StackFit.expand,
          children: [
            Assets.images.imageOnboardingBackground.image(fit: BoxFit.cover),
            SafeArea(
              child: Column(
                children: [
                  //* Top Bar Section: centered title and remaining allowance.
                  AppBarWrapper(
                    title: l10n.askPriestTitle,
                    description: l10n.askPriestRemainingToday,
                  ),
                  Expanded(
                    child: SingleChildScrollView(
                      padding: EdgeInsets.fromLTRB(
                        AppSpacing.lg,
                        AppSpacing.md,
                        AppSpacing.lg,
                        AppSpacing.xl,
                      ),
                      child: Column(
                        children: [
                          //* Sacred Letter Section: Figma's paper, frame, quill, and editor.
                          SacredLetterCard(
                            onChanged: (value) => _question = value,
                          ),
                          SizedBox(height: AppSpacing.sm),
                          //* Letter Actions Section: submits through the compose BLoC.
                          AskPriestActions(
                            onSend: _onSendLetter,
                            onCancel: () => Navigator.of(context).maybePop(),
                          ),
                          SizedBox(height: AppSpacing.sm),
                          //* Reply Note Section: sealed-reply illustration and helper copy.
                          AskPriestReplyNote(text: l10n.askPriestReplyNote),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
