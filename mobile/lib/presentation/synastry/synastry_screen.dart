import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:go_router/go_router.dart';
import 'package:astara/app/router/routes.dart';
import 'package:astara/core/analytics/analytics_screen.dart';
import 'package:astara/common/failures/app_failure_display.dart';
import 'package:astara/common/scaffold/app_scaffold.dart';
import 'package:astara/common/widgets/app_back_button.dart';
import 'package:astara/common/widgets/dialog_bottom_sheet/app_bottom_sheet.dart';
import 'package:astara/common/widgets/loading/app_loading.dart';
import 'package:astara/common/widgets/toast/app_toast.dart';
import 'package:astara/common/wrapper/common_bloc_listener.dart';
import 'package:astara/core/bloc/app_bloc_status.dart';
import 'package:astara/core/bloc/auth/auth_bloc.dart';
import 'package:astara/core/theme/app_spacing.dart';
import 'package:astara/domain/auth/entities/user_entity.dart';
import 'package:astara/domain/synastry/entities/synastry_profile.dart';
import 'package:astara/domain/synastry/entities/synastry_turn.dart';
import 'package:astara/domain/synastry/entities/synastry_wallet.dart';
import 'package:astara/l10n/app_localizations.dart';
import 'package:astara/presentation/synastry/synastry_screen/widgets/synastry_card_shimmers.dart';
import 'package:astara/presentation/onboarding/bloc/address_search_bloc/address_search_bloc.dart';
import 'package:astara/presentation/synastry/bloc/synastry_workflow_bloc.dart';
import 'package:astara/presentation/synastry/keys/synastry_key.dart';
import 'package:astara/presentation/synastry/profile_list/synastry_profile_list.dart';
import 'package:astara/presentation/synastry/profile_sheet/synastry_profile_sheet.dart';
import 'package:astara/presentation/synastry/chart_pair/synastry_chart_pair.dart';
import 'package:astara/presentation/synastry/overview/widgets/synastry_overview_header.dart';
import 'package:astara/presentation/synastry/synastry_pending_screen.dart';
import 'package:astara/presentation/synastry/synastry_reading_screen.dart';
import 'package:astara/presentation/synastry/synastry_sealed_envelope_screen.dart';
import 'package:astara/presentation/synastry/widgets/synastry_feature_panel.dart';

/// Synastry: saved partner, relationship intent and submitted readings.
class SynastryScreen extends StatelessWidget {
  const SynastryScreen({super.key});

  /// Opens Synastry above the home shell, from the Chart tab's Synastry card.
  ///
  /// The shell owns [workflow], so saved partners and the wallet survive
  /// closing and reopening the screen; the address search lives as long as
  /// the route.
  static Route<void> route({
    required SynastryWorkflowBloc workflow,
    required AddressSearchBloc Function() createAddressSearch,
  }) => MaterialPageRoute<void>(
    settings: RouteSettings(name: AnalyticsScreen.synastry.screenName),
    builder: (_) => MultiBlocProvider(
      providers: [
        BlocProvider<SynastryWorkflowBloc>.value(value: workflow),
        BlocProvider<AddressSearchBloc>(create: (_) => createAddressSearch()),
      ],
      child: const SynastryScreen(),
    ),
  );

  Future<void> _addProfile(
    BuildContext context, {
    required SynastryWallet? wallet,
  }) async {
    if (wallet?.canCreateProfile == true) {
      final bloc = context.read<SynastryWorkflowBloc>();
      await AppBottomSheet.show<void>(
        useSafeArea: false,
        context: context,
        builder: (_) => MultiBlocProvider(
          providers: [
            BlocProvider.value(value: context.read<AddressSearchBloc>()),
            BlocProvider.value(value: bloc),
          ],
          // Creation is asynchronous, so the sheet closes on the confirmed
          // result rather than on the tap: a rejected save keeps the entered
          // birth data on screen next to its error.
          // Saving also sends the reading, so the sheet closes as soon as the
          // partner exists and the tab's own listener takes over from there. A
          // rejected save keeps the entered birth data on screen next to its
          // error.
          child: BlocListener<SynastryWorkflowBloc, SynastryWorkflowState>(
            listenWhen: (previous, current) =>
                previous.createProfileStatus != current.createProfileStatus,
            listener: (listenerContext, state) => CommonBlocListener.handle(
              context: context,
              status: state.createProfileStatus,
              onSuccess: () => Navigator.pop(listenerContext),
              onFailure: () {
                AppToast.error(
                  message: state.error.displayMessageOrGeneric(
                    AppLocalizations.of(listenerContext)!,
                  ),
                );
              },
            ),
            child: SynastryProfileSheet(
              onSave: (input, intent, window) => bloc.add(
                SynastryWorkflowEvent.partnerSaved(
                  input: input,
                  intent: intent,
                  windowPreset: window,
                ),
              ),
            ),
          ),
        ),
      );
    } else {
      if (context.read<AuthBloc>().state.user?.isPro != true) {
        context.push(Routes.paywall).then((val) {
          if (context.mounted) {
            context.read<SynastryWorkflowBloc>().add(
              const SynastryWorkflowEvent.refreshed(),
            );
          }
        });
      }
    }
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
    // Figma `synastry` `2174:27887`: a full page over the home shell, its
    // `top-bar` holding only the back button.
    return AppScaffold(
      title: AppLocalizations.of(context)!.synastryScreenTitle,
      hasAppBar: false,
      paddingAll: EdgeInsets.zero,
      body: Column(
        children: [
          //* Top Bar Section: back to the Chart tab.
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 16.h),
            child: const Align(
              alignment: Alignment.centerLeft,
              child: AppBackButton(key: SynastryKey.backButton),
            ),
          ),
          Expanded(child: _buildContent()),
        ],
      ),
    );
  }

  Widget _buildContent() {
    return BlocListener<SynastryWorkflowBloc, SynastryWorkflowState>(
      listenWhen: (previous, current) =>
          previous.submitStatus != current.submitStatus &&
          current.submitStatus.isSuccess &&
          current.pendingTurn != null,
      // F-05: a still-pending submission opens the full-screen pending view;
      // an already-answered response goes straight to F-06. Re-provide this
      // bloc since a pushed route sits outside the tab's own provider scope.
      listener: (listenerContext, state) {
        AppLoading.dismiss(listenerContext);
        if (ModalRoute.isCurrentOf(listenerContext) == false) return;
        final bloc = listenerContext.read<SynastryWorkflowBloc>();
        final turn = state.pendingTurn!;
        if (turn.status == SynastryTurnStatus.answeredSealed) {
          // The server can finish a short reading before the 202 response
          // reaches the client. In that case there is no pending phase to
          // show; go straight to the deliberate envelope reveal.
          bloc.add(const SynastryWorkflowEvent.submissionHandled());
          listenerContext.push(
            Routes.synastryResultPath(turn.id),
            extra: SynastrySealedEnvelopeArgs(
              relationshipIntent: turn.relationshipIntent,
              partnerName: _selectedProfile(state)?.name,
              onOpened: (_) {
                if (!bloc.isClosed) {
                  bloc.add(const SynastryWorkflowEvent.refreshed());
                }
              },
            ),
          );
          return;
        }
        if (turn.status.isAnswered) {
          bloc.add(const SynastryWorkflowEvent.submissionHandled());
          listenerContext
              .push(
                Routes.synastryReading,
                extra: SynastryReadingArgs(
                  turn: turn,
                  partnerName: _selectedProfile(state)?.name,
                ),
              )
              .then((_) {
                if (!bloc.isClosed) {
                  bloc.add(const SynastryWorkflowEvent.refreshed());
                }
              });
          return;
        }

        Navigator.of(listenerContext).push<void>(
          MaterialPageRoute<void>(
            settings: RouteSettings(
              name: AnalyticsScreen.synastryPending.screenName,
            ),
            builder: (_) => BlocProvider.value(
              value: bloc,
              child: const SynastryPendingScreen(),
            ),
          ),
        );
      },
      child: BlocConsumer<SynastryWorkflowBloc, SynastryWorkflowState>(
        listenWhen: (previous, current) =>
            previous.submitStatus != current.submitStatus,
        listener: (context, state) {
          if (state.isSubmitting) {
            AppLoading.show();
          } else {
            AppLoading.dismiss(context);
            // An accepted reading needs no toast: the pending view opening is
            // the confirmation, and it says more than a line of text could.
            if (state.submitStatus.isFailure && state.error != null) {
              AppToast.error(
                message: state.error.displayMessageOrGeneric(
                  AppLocalizations.of(context)!,
                ),
              );
            }
          }
        },
        builder: (context, state) {
          return BlocBuilder<SynastryWorkflowBloc, SynastryWorkflowState>(
            buildWhen: (previous, current) => previous != current,
            builder: (context, state) {
              final wallet = state.wallet;

              return ListView(
                key: SynastryKey.screen,
                // Figma's content frame pads 64pt below the top bar.
                padding: EdgeInsets.fromLTRB(
                  AppSpacing.lg,
                  64.h,
                  AppSpacing.lg,
                  AppSpacing.xl,
                ),
                children: [
                  const SynastryOverviewHeader(),
                  SizedBox(height: AppSpacing.xl),
                  SynastryChartPair(
                    // Saved partners open from the list; this slot keeps Add.
                    partner: null,
                    onAddPartner: () => _addProfile(context, wallet: wallet),
                  ),
                  SizedBox(height: AppSpacing.xl),
                  if (state.status.isLoading && state.profiles.isEmpty)
                    const SynastryCardShimmers()
                  else ...[
                    if (state.profiles.isEmpty)
                      const KeyedSubtree(
                        key: SynastryKey.emptyProfiles,
                        child: SynastryFeaturePanel(),
                      ),
                    if (state.profiles.isNotEmpty ||
                        (wallet != null &&
                            wallet.profilesUsed >= wallet.profileCap))
                      // Tapping a saved partner sends their reading straight
                      // away, the same step saving a new partner performs, so
                      // the tab needs no goal or CTA of its own.
                      SynastryProfileList(
                        state: state,
                        onUpgrade: () => _addProfile(context, wallet: wallet),
                        onSelect: (id) => context
                            .read<SynastryWorkflowBloc>()
                            .add(SynastryWorkflowEvent.profileOpened(id)),
                      ),
                  ],
                ],
              );
            },
          );
        },
      ),
    );
  }
}
