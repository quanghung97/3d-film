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
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/onboarding/bloc/address_search_bloc/address_search_bloc.dart';
import 'package:lifelight/presentation/synastry/bloc/synastry_workflow_bloc.dart';
import 'package:lifelight/presentation/synastry/keys/synastry_key.dart';
import 'package:lifelight/presentation/synastry/synastry_pending_screen.dart';
import 'package:lifelight/presentation/synastry/widgets/synastry_chart_pair.dart';
import 'package:lifelight/presentation/synastry/widgets/synastry_feature_panel.dart';
import 'package:lifelight/presentation/synastry/widgets/synastry_profile_list.dart';
import 'package:lifelight/presentation/synastry/widgets/synastry_profile_sheet.dart';

/// Height of Figma's `top-bar` frame (`I412:4401;393:2361`), which sits
/// between the status bar and the content column and renders empty.
const _figmaTopBarHeight = 63.0;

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

  /// The selected partner, resolved from [state.selectedProfileId], or null
  /// when none is selected.
  SynastryProfile? _selectedProfile(SynastryWorkflowState state) {
    final id = state.selectedProfileId;
    if (id == null) return null;
    for (final profile in state.profiles) {
      if (profile.id == id) return profile;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.appColors;
    final typography = AppTypography.of(context);

    return BlocListener<SynastryWorkflowBloc, SynastryWorkflowState>(
      listenWhen: (previous, current) =>
          previous.submitStatus != current.submitStatus &&
          current.submitStatus.isSuccess &&
          current.pendingTurn != null,
      // F-05: an accepted submission opens the full-screen pending view,
      // re-providing this bloc since a pushed route sits outside the tab's
      // own provider scope (mirrors `_addProfile`'s bottom sheet).
      listener: (listenerContext, state) {
        final bloc = listenerContext.read<SynastryWorkflowBloc>();
        Navigator.of(listenerContext).push<void>(
          MaterialPageRoute<void>(
            builder: (_) => BlocProvider.value(
              value: bloc,
              child: const SynastryPendingScreen(),
            ),
          ),
        );
      },
      child: BlocBuilder<SynastryWorkflowBloc, SynastryWorkflowState>(
        builder: (context, state) {
          if (state.status.isLoading && state.profiles.isEmpty) {
            return const Center(
              child: AppCircularProgress(key: SynastryKey.loading),
            );
          }
          final wallet = state.wallet;

          return ListView(
            key: SynastryKey.screen,
            // Figma stacks a 44pt status bar and a 63pt top bar above the
            // content frame's own 12pt padding. `SafeArea` already covers the
            // status bar, so the top bar's band is spacing this screen supplies.
            padding: EdgeInsets.fromLTRB(
              AppSpacing.lg,
              AppSpacing.md + _figmaTopBarHeight,
              AppSpacing.lg,
              AppSpacing.xl,
            ),
            children: [
              Text(
                l10n.synastryScreenTitle,
                key: SynastryKey.title,
                textAlign: TextAlign.center,
                style: typography.body.text1Intrinsic.medium.copyWith(
                  color: colors.text.base.white,
                ),
              ),
              SizedBox(height: AppSpacing.sm),
              Text(
                l10n.synastryScreenSubtitle,
                key: SynastryKey.subtitle,
                textAlign: TextAlign.center,
                style: typography.body.text5Intrinsic128.copyWith(
                  color: colors.text.base.whiteSecondary,
                ),
              ),
              SizedBox(height: AppSpacing.xl),
              SynastryChartPair(
                partner: _selectedProfile(state),
                canAddPartner: wallet?.canCreateProfile == true,
                onAddPartner: () => _addProfile(context),
              ),
              SizedBox(height: AppSpacing.xl),
              if (state.profiles.isEmpty)
                const KeyedSubtree(
                  key: SynastryKey.emptyProfiles,
                  child: SynastryFeaturePanel(),
                )
              else ...[
                // F-04 runs chart pair -> goal -> CTA once a partner is chosen,
                // and keeps the saved list underneath. With none chosen there is
                // nothing to aim at, so only the list shows.
                if (state.selectedProfileId != null) ...[
                  Text(
                    l10n.synastryIntentLabel,
                    style: typography.body.compact.copyWith(
                      color: colors.text.base.white,
                    ),
                  ),
                  SizedBox(height: AppSpacing.sm),
                  Wrap(
                    spacing: 8.w,
                    runSpacing: 8.h,
                    children: [
                      for (final intent in SynastryRelationshipIntent.values)
                        KeyedSubtree(
                          key: SynastryKey.intent(intent.name),
                          child: AppChip(
                            label: switch (intent) {
                              SynastryRelationshipIntent.love =>
                                l10n.synastryIntentLove,
                              SynastryRelationshipIntent.friendship =>
                                l10n.synastryIntentFriendship,
                              SynastryRelationshipIntent.partnership =>
                                l10n.synastryIntentPartnership,
                            },
                            selected: state.relationshipIntent == intent,
                            // These chips sit on the tab's dark ground, not on
                            // a light sheet like the chip's default assumes.
                            unselectedLabelColor: colors.text.base.white,
                            onTap: () =>
                                context.read<SynastryWorkflowBloc>().add(
                                  SynastryWorkflowEvent.intentSelected(intent),
                                ),
                          ),
                        ),
                    ],
                  ),
                  SizedBox(height: AppSpacing.xl),
                  AppButton(
                    label: l10n.synastrySubmit,
                    buttonKey: SynastryKey.submit,
                    size: AppButtonSize.l,
                    enabled: state.canSubmit,
                    onPressed: state.canSubmit
                        ? () => context.read<SynastryWorkflowBloc>().add(
                            const SynastryWorkflowEvent.submissionRequested(),
                          )
                        : null,
                  ),
                  SizedBox(height: AppSpacing.xl),
                ],
                SynastryProfileList(
                  state: state,
                  onSelect: (id) => context.read<SynastryWorkflowBloc>().add(
                    SynastryWorkflowEvent.profileSelected(id),
                  ),
                ),
                // Figma has no frame for this entry, but S-10-02 is only
                // reachable from here and from a notification, so keep it.
                AppButton(
                  label: l10n.bottomNavSynastry,
                  buttonKey: SynastryKey.lettersButton,
                  variant: AppButtonVariant.link,
                  onPressed: () => context.push(Routes.synastryLetters),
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
      ),
    );
  }
}
