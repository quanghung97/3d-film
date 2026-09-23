import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:go_router/go_router.dart';
import 'package:lifelight/app/router/routes.dart';
import 'package:lifelight/common/widgets/app_chip.dart';
import 'package:lifelight/common/widgets/button/app_button.dart';
import 'package:lifelight/common/widgets/dialog_bottom_sheet/app_bottom_sheet.dart';
import 'package:lifelight/common/widgets/loading/app_circular_progress.dart';
import 'package:lifelight/core/bloc/app_bloc_status.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_spacing.dart';
import 'package:lifelight/core/theme/app_typography.dart';
import 'package:lifelight/domain/synastry/entities/synastry_profile.dart';
import 'package:lifelight/domain/synastry/entities/synastry_turn.dart';
import 'package:lifelight/domain/synastry/entities/synastry_wallet.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/onboarding/bloc/address_search_bloc/address_search_bloc.dart';
import 'package:lifelight/presentation/synastry/bloc/synastry_workflow_bloc.dart';
import 'package:lifelight/presentation/synastry/keys/synastry_key.dart';
import 'package:lifelight/presentation/synastry/widgets/synastry_profile_sheet.dart';

/// Synastry tab: saved partner, relationship intent and submitted readings.
class SynastryScreen extends StatelessWidget {
  const SynastryScreen({super.key});

  Future<void> _addProfile(BuildContext context) async {
    final bloc = context.read<SynastryWorkflowBloc>();
    await AppBottomSheet.show<void>(
      context: context,
      builder: (_) => MultiBlocProvider(
        providers: [
          BlocProvider.value(value: context.read<AddressSearchBloc>()),
          BlocProvider.value(value: bloc),
        ],
        // Creation is asynchronous, so the sheet closes on the confirmed
        // result rather than on the tap: a rejected save keeps the entered
        // birth data on screen next to its error.
        child: BlocListener<SynastryWorkflowBloc, SynastryWorkflowState>(
          listenWhen: (previous, current) =>
              previous.profileCreatedId != current.profileCreatedId &&
              current.profileCreatedId != null,
          listener: (listenerContext, _) =>
              Navigator.of(listenerContext).pop(),
          child: SynastryProfileSheet(
            onSave: (input, window) => bloc
              ..add(SynastryWorkflowEvent.windowSelected(window))
              ..add(SynastryWorkflowEvent.profileCreated(input)),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.appColors;
    final typography = AppTypography.of(context);

    return BlocBuilder<SynastryWorkflowBloc, SynastryWorkflowState>(
        builder: (context, state) {
          if (state.status.isLoading && state.profiles.isEmpty) {
            return const Center(
              child: AppCircularProgress(key: SynastryKey.loading),
            );
          }
          final wallet = state.wallet;
          return ListView(
            key: SynastryKey.screen,
            padding: EdgeInsets.symmetric(horizontal: AppSpacing.lg),
            children: [
              SizedBox(height: AppSpacing.xl),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      l10n.bottomNavSynastry,
                      style: typography.title.medium.copyWith(
                        color: colors.text.base.white,
                      ),
                    ),
                  ),
                  AppButton(
                    label: l10n.bottomNavSynastry,
                    buttonKey: SynastryKey.lettersButton,
                    variant: AppButtonVariant.link,
                    onPressed: () => context.push(Routes.synastryLetters),
                  ),
                ],
              ),
              SizedBox(height: AppSpacing.xl),
              if (state.profiles.isEmpty)
                Text(
                  l10n.synastryEmptyProfiles,
                  key: SynastryKey.emptyProfiles,
                  style: typography.body.compact.copyWith(
                    color: colors.text.base.whiteSecondary,
                  ),
                )
              else
                ...state.profiles.map(
                  (profile) => Padding(
                    padding: EdgeInsets.only(bottom: AppSpacing.sm),
                    child: AppButton(
                      label: profile.name,
                      buttonKey: SynastryKey.profile(profile.id),
                      variant: state.selectedProfileId == profile.id
                          ? AppButtonVariant.primary
                          : AppButtonVariant.secondary,
                      enabled: profile.status == SynastryProfileStatus.active,
                      onPressed: profile.status == SynastryProfileStatus.active
                          ? () => context.read<SynastryWorkflowBloc>().add(
                                SynastryWorkflowEvent.profileSelected(profile.id),
                              )
                          : null,
                    ),
                  ),
                ),
              if (wallet?.canCreateProfile == true)
                Padding(
                  padding: EdgeInsets.only(top: AppSpacing.md),
                  child: AppButton(
                    label: l10n.synastryAddProfile,
                    buttonKey: SynastryKey.addProfile,
                    variant: AppButtonVariant.outline,
                    onPressed: () => _addProfile(context),
                  ),
                ),
              if (wallet?.tier == SynastryTier.free &&
                  wallet?.canCreateProfile == false &&
                  state.profiles.isEmpty)
                AppButton(
                  label: l10n.synastryAddProfile,
                  buttonKey: SynastryKey.addProfile,
                  onPressed: () => _addProfile(context),
                ),
              if (state.profiles.isNotEmpty) ...[
                SizedBox(height: AppSpacing.xl),
                Text(l10n.synastryIntentLabel,
                    style: typography.body.compact.copyWith(
                      color: colors.text.base.white,
                    )),
                Wrap(spacing: 8.w, runSpacing: 8.h, children: [
                  for (final intent in SynastryRelationshipIntent.values)
                    KeyedSubtree(
                      key: SynastryKey.intent(intent.name),
                      child: AppChip(
                        label: switch (intent) {
                          SynastryRelationshipIntent.love => l10n.synastryIntentLove,
                          SynastryRelationshipIntent.friendship => l10n.synastryIntentFriendship,
                          SynastryRelationshipIntent.partnership => l10n.synastryIntentPartnership,
                        },
                        selected: state.relationshipIntent == intent,
                        onTap: () => context.read<SynastryWorkflowBloc>().add(
                          SynastryWorkflowEvent.intentSelected(intent),
                        ),
                      ),
                    ),
                ]),
                SizedBox(height: AppSpacing.xl),
                AppButton(
                  label: l10n.synastrySubmit,
                  buttonKey: SynastryKey.submit,
                  enabled: state.canSubmit,
                  onPressed: state.canSubmit
                      ? () => context.read<SynastryWorkflowBloc>().add(
                          const SynastryWorkflowEvent.submissionRequested(),
                        )
                      : null,
                ),
              ],
              if (wallet != null)
                Padding(
                  padding: EdgeInsets.only(top: AppSpacing.lg),
                  child: Text(
                    l10n.synastryRemaining(wallet.turnsRemaining),
                    style: typography.body.compact.copyWith(
                      color: colors.text.base.whiteSecondary,
                    ),
                  ),
                ),
          if (state.isSubmitting || state.pendingTurn != null)
                const AppCircularProgress(key: SynastryKey.pending),
              if (state.error != null)
                Text(
                  state.error!.displayError(l10n),
                  key: SynastryKey.error,
                  style: typography.body.compact.copyWith(
                    color: colors.status.error,
                  ),
                ),
            ],
          );
        },
    );
  }
}
