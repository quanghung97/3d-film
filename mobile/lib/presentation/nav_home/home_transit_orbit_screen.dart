import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:go_router/go_router.dart';
import 'package:lifelight/app/router/routes.dart';
import 'package:lifelight/common/widgets/button/app_button.dart';
import 'package:lifelight/common/display/transit_event_display.dart';
import 'package:lifelight/core/bloc/auth/auth_bloc.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_spacing.dart';
import 'package:lifelight/core/theme/app_theme_assets.dart';
import 'package:lifelight/core/theme/app_typography.dart';
import 'package:lifelight/domain/auth/entities/user_entity.dart';
import 'package:lifelight/domain/conversation/entities/conversation_transit.dart';
import 'package:lifelight/domain/conversation/entities/create_conversation_input.dart';
import 'package:lifelight/domain/transit/entities/transit_event.dart';
import 'package:lifelight/domain/transit/entities/upcoming_transit_timing.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/nav_conversation/conversation_detail/conversation_draft_args.dart';
import 'package:lifelight/presentation/nav_home/cubit/home_upcoming_transits_cubit.dart';
import 'package:lifelight/presentation/nav_home/keys/home_key.dart';
import 'package:lifelight/presentation/nav_home/transit_orbit_detail_screen.dart';
import 'package:lifelight/presentation/nav_home/widgets/home_header.dart';
import 'package:lifelight/presentation/nav_home/widgets/transit_orbit/home_transit_orbit.dart';
import 'package:lifelight/presentation/nav_home/widgets/transit_orbit/home_transit_orbit_backdrop.dart';
import 'package:lifelight/presentation/nav_home/widgets/transit_orbit/home_transit_orbit_scope.dart';
import 'package:lifelight/presentation/nav_home/widgets/transit_orbit/transit_orbit_skeleton.dart';
import 'package:lifelight/presentation/notification/cubit/notification_badge_cubit.dart';

/// The Home tab as the transit orbit (Figma `2174:27943`): the greeting
/// header over the orbit of the user's upcoming transits, on a sky tinted by
/// the focused planet.
///
/// Reads the transits from the shell's [HomeUpcomingTransitsCubit]; while
/// they load, or when there are none or they fail, the orbit area says so
/// instead.
class HomeTransitOrbitScreen extends StatelessWidget {
  const HomeTransitOrbitScreen({super.key});

  /// Opens the notification center and reloads the unread badge once the
  /// user returns, as `HomeScreen` does.
  Future<void> _onNotificationTap(BuildContext context) async {
    await context.push<void>(Routes.notifications);
    if (!context.mounted) return;
    context.read<NotificationBadgeCubit>().load();
  }

  /// Opens a new conversation on the transit's card, quoting [quote] when
  /// the user asks about a passage of it. Asking about the whole transit
  /// opens the composer on the card's suggested question; a quoted passage
  /// is itself the question's subject, so it opens blank.
  void _ask(
    BuildContext context,
    TransitEvent event, {
    String? quote,
    String? question,
  }) {
    final suggestion = question ?? event.chatQuestions.firstOrNull;
    context.push<void>(
      Routes.conversationDraft,
      extra: ConversationDraftArgs(
        transit: ConversationTransit(
          eventId: event.id,
          title: event.headline(
            AppLocalizations.of(context)!,
            context.appThemeAssets.mode,
          ),
          planet: event.planet,
          occursAt: event.occursAt,
          description: event.description,
          astroNote: event.astroNote,
          entryAt: event.entryAt,
          exitAt: event.exitAt,
        ),
        quote: quote == null
            ? null
            : CreateConversationInput.quoteFromSelection(quote),
        question: quote == null && suggestion != null
            ? CreateConversationInput.messageFromSuggestion(suggestion)
            : null,
      ),
    );
  }

  /// Opens the transit's detail over the orbit, where the user can ask about
  /// the whole transit or about a passage selected in it.
  void _onViewDetail(BuildContext context, TransitEvent event) {
    final cubit = context.read<HomeUpcomingTransitsCubit>();
    TransitEvent current() => switch (cubit.state) {
      HomeUpcomingTransitsSuccess(:final transits) => transits.firstWhere(
        (transit) => transit.id == event.id,
        orElse: () => event,
      ),
      _ => event,
    };
    Navigator.of(context).push(
      TransitOrbitDetailScreen.route(
        current(),
        eventUpdates: cubit.stream.expand(
          (state) => switch (state) {
            HomeUpcomingTransitsSuccess(:final transits) => transits.where(
              (transit) => transit.id == event.id,
            ),
            _ => const <TransitEvent>[],
          },
        ),
        onAsk: (question) => _ask(context, current(), question: question),
        onAskAboutSelection: (selection) =>
            _ask(context, current(), quote: selection),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthBloc, AuthState>(
      buildWhen: (previous, current) =>
          previous != current && current is AuthAuthenticated,
      builder: (context, state) {
        final user = (state as AuthAuthenticated).user;
        final l10n = AppLocalizations.of(context)!;

        return BlocBuilder<
          HomeUpcomingTransitsCubit,
          HomeUpcomingTransitsState
        >(
          builder: (context, transits) => HomeTransitOrbitScope(
            initialIndex: switch (transits) {
              HomeUpcomingTransitsSuccess(:final transits) =>
                transits
                    .indexWhere(
                      (event) => event.timing == UpcomingTransitTiming.ongoing,
                    )
                    .clamp(0, transits.length - 1),
              _ => 0,
            },
            // The scope prefers ongoing until the reader turns the orbit;
            // refreshed lists then preserve their choice by ID.
            sections: switch (transits) {
              HomeUpcomingTransitsSuccess(:final transits) => transits,
              _ => const <TransitEvent>[],
            },
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                //* Transit Backdrop Section: the sky behind Home, tinted by
                //* the focused transit's planet.
                Positioned(
                  // Reaches up behind the status bar, as the Figma frame does.
                  top: -MediaQuery.paddingOf(context).top,
                  left: 0,
                  right: 0,
                  height: MediaQuery.sizeOf(context).height,
                  child: const ClipRect(
                    key: HomeKey.transitOrbitBackdropClip,
                    child: HomeTransitOrbitBackdrop(),
                  ),
                ),
                Column(
                  children: [
                    //* Header Section: greeting, birth details and the
                    //* notification bell.
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 16.w),
                      child: HomeHeader(
                        user: user,
                        onNotificationTap: () => _onNotificationTap(context),
                      ),
                    ),
                    //* Transit Orbit Section: the transits on a swipeable
                    //* orbit filling the rest of the screen.
                    Expanded(
                      child: switch (transits) {
                        // Until the cache answers, an empty area: a cached
                        // list then appears without a skeleton first.
                        HomeUpcomingTransitsInitial() =>
                          const SizedBox.shrink(),
                        HomeUpcomingTransitsLoading() =>
                          const TransitOrbitSkeleton(
                            key: HomeKey.transitOrbitLoading,
                          ),
                        HomeUpcomingTransitsEmpty() => _OrbitStatus(
                          message: l10n.homeUpcomingTransitsEmpty,
                        ),
                        HomeUpcomingTransitsFailure() => _OrbitStatus(
                          message: l10n.homeUpcomingTransitsLoadFailed,
                          onRetry: () =>
                              context.read<HomeUpcomingTransitsCubit>().load(
                                ownerUserId: user.id,
                                mode: user.astrologyMode,
                                languageCode: Localizations.localeOf(
                                  context,
                                ).languageCode,
                              ),
                        ),
                        HomeUpcomingTransitsSuccess() => HomeTransitOrbit(
                          onViewDetail: (section) =>
                              _onViewDetail(context, section),
                          onAsk: (section) => _ask(context, section),
                        ),
                      },
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// What the orbit area says in place of the orbit, with a retry when
/// [onRetry] is given.
class _OrbitStatus extends StatelessWidget {
  const _OrbitStatus({required this.message, this.onRetry});

  final String message;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final retry = onRetry;

    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: AppSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              message,
              key: HomeKey.transitOrbitStatusMessage,
              textAlign: TextAlign.center,
              style: context.textTheme.body.text4Intrinsic.copyWith(
                color: context.appColors.text.base.whiteSecondary,
              ),
            ),
            if (retry != null) ...[
              SizedBox(height: AppSpacing.md),
              AppButton(
                buttonKey: HomeKey.transitOrbitRetryButton,
                label: AppLocalizations.of(context)!.tryAgain,
                onPressed: retry,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
