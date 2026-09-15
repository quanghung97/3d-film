import 'package:flutter/material.dart';
import 'package:lifelight/common/widgets/loading/app_loading.dart';
import 'package:lifelight/core/bloc/app_bloc_status.dart';
import 'package:lifelight/core/network/api_exception.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_typography.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/ask_read_reply/bloc/ask_read_reply_bloc.dart';
import 'package:lifelight/presentation/ask_read_reply/keys/ask_read_reply_key.dart';
import 'package:lifelight/presentation/ask_read_reply/widgets/ask_read_reply_letter_section.dart';
import 'package:share_plus/share_plus.dart';

/// Renders the async reply state and native-sharing action.
class AskReadReplyContent extends StatelessWidget {
  const AskReadReplyContent({required this.state, this.sharePlus, super.key});

  final AskReadReplyState state;
  final SharePlus? sharePlus;

  @override
  Widget build(BuildContext context) {
    final turn = state.turn;
    if (turn == null && state.status.isLoading) {
      return const _AskReadReplyLoadingState();
    }
    if (turn == null) return _AskReadReplyErrorState(error: state.error);

    return AskReadReplyLetterSection(turn: turn, sharePlus: sharePlus);
  }
}

class _AskReadReplyLoadingState extends StatelessWidget {
  const _AskReadReplyLoadingState();

  @override
  Widget build(BuildContext context) =>
      const Center(child: AppCircularPropgress(key: AskReadReplyKey.loading));
}

class _AskReadReplyErrorState extends StatelessWidget {
  const _AskReadReplyErrorState({this.error});

  final ApiException? error;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Center(
      child: Text(
        error?.displayError(l10n) ?? l10n.apiErrorGeneric,
        key: AskReadReplyKey.errorMessage,
        style: context.textTheme.body.compact.copyWith(
          color: context.appColors.text.base.white,
        ),
        textAlign: TextAlign.center,
      ),
    );
  }
}
