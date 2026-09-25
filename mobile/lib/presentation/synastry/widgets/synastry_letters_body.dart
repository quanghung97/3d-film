import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lifelight/common/widgets/loading/app_circular_progress.dart';
import 'package:lifelight/core/bloc/app_bloc_status.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_typography.dart';
import 'package:lifelight/domain/synastry/entities/synastry_turn.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/synastry/bloc/synastry_letters_bloc.dart';
import 'package:lifelight/presentation/synastry/keys/synastry_key.dart';
import 'package:lifelight/presentation/synastry/widgets/synastry_letters_content.dart';
import 'package:lifelight/presentation/synastry/widgets/synastry_letters_error_state.dart';

/// Selects the loading, empty, error and paginated letters list views.
class SynastryLettersBody extends StatelessWidget {
  const SynastryLettersBody({required this.onOpenLetter, super.key});

  final ValueChanged<SynastryTurn> onOpenLetter;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return BlocBuilder<SynastryLettersBloc, SynastryLettersState>(
      builder: (context, state) {
        if (state.status.isLoading && state.turns.isEmpty) {
          return const Center(
            child: AppCircularProgress(key: SynastryKey.lettersLoading),
          );
        }

        if (state.turns.isNotEmpty) {
          return SynastryLettersContent(
            turns: state.turns,
            partnerNameFor: state.partnerNameFor,
            focusedTurnId: state.focusedTurnId,
            onOpenLetter: onOpenLetter,
            onRefresh: () => _refresh(context),
            onLoadMore: () => context.read<SynastryLettersBloc>().add(
              const SynastryLettersEvent.loadMoreRequested(),
            ),
            isLoadingMore: state.isLoadingMore,
            canLoadMore: state.hasNextPage && !state.status.isLoading,
          );
        }

        if (state.status.isFailure) {
          return SynastryLettersErrorState(
            title: l10n.synastryLettersErrorTitle,
            description: l10n.synastryLettersErrorDescription,
            retryLabel: l10n.synastryLettersRetry,
            onRetry: () => _refresh(context),
          );
        }

        if (state.status.isSuccess) {
          return Center(
            child: Text(
              l10n.synastryLettersEmpty,
              key: SynastryKey.lettersEmpty,
              textAlign: TextAlign.center,
              style: context.textTheme.body.text4Intrinsic.copyWith(
                color: context.appColors.text.base.whiteSecondary,
              ),
            ),
          );
        }

        return const SizedBox.shrink();
      },
    );
  }

  Future<void> _refresh(BuildContext context) async {
    final bloc = context.read<SynastryLettersBloc>();
    final completed = bloc.stream.firstWhere(
      (state) => !state.status.isLoading,
    );
    bloc.add(const SynastryLettersEvent.refreshed());
    await completed;
  }
}
