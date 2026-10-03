import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:go_router/go_router.dart';
import 'package:lifelight/app/router/routes.dart';
import 'package:lifelight/common/display/transit_event_display.dart';
import 'package:lifelight/core/bloc/auth/auth_bloc.dart';
import 'package:lifelight/core/theme/app_theme_assets.dart';
import 'package:lifelight/domain/conversation/entities/conversation_transit.dart';
import 'package:lifelight/domain/conversation/entities/create_conversation_input.dart';
import 'package:lifelight/domain/transit/entities/transit_event.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/nav_conversation/conversation_detail/conversation_draft_args.dart';
import 'package:lifelight/presentation/nav_home/transit_orbit_detail_screen.dart';
import 'package:lifelight/presentation/nav_home/widgets/home_header.dart';
import 'package:lifelight/presentation/nav_home/widgets/transit_orbit/home_transit_orbit.dart';
import 'package:lifelight/presentation/nav_home/widgets/transit_orbit/home_transit_orbit_backdrop.dart';
import 'package:lifelight/presentation/nav_home/widgets/transit_orbit/home_transit_orbit_mock.dart';
import 'package:lifelight/presentation/nav_home/widgets/transit_orbit/home_transit_orbit_scope.dart';
import 'package:lifelight/presentation/notification/cubit/notification_badge_cubit.dart';

/// The Home tab as the transit orbit mockup alone (Figma `2174:27943`): the
/// greeting header over the planet orbit, on a sky tinted by the focused
/// planet.
///
/// Temporarily stands in for `HomeScreen` in the Home tab, which keeps the
/// transit list, rectification and Life Map sections for when they return.
class HomeTransitOrbitScreen extends StatelessWidget {
  const HomeTransitOrbitScreen({super.key});

  /// Opens the notification center and reloads the unread badge once the
  /// user returns, as `HomeScreen` does.
  Future<void> _onNotificationTap(BuildContext context) async {
    await context.push<void>(Routes.notifications);
    if (!context.mounted) return;
    context.read<NotificationBadgeCubit>().load();
  }

  /// Opens the transit's detail over the orbit. Asking about the transit,
  /// or about a passage selected in it, opens a new conversation on the
  /// transit's card, quoting the passage when there is one.
  void _onViewDetail(BuildContext context, TransitEvent event) {
    final transit = ConversationTransit(
      eventId: event.id,
      title: event.headline(
        AppLocalizations.of(context)!,
        context.appThemeAssets.mode,
      ),
      planet: event.planet,
      occursAt: event.occursAt,
      description: event.description,
    );
    void ask({String? quote}) => context.push<void>(
      Routes.conversationDraft,
      extra: ConversationDraftArgs(
        transit: transit,
        quote: quote == null
            ? null
            : CreateConversationInput.quoteFromSelection(quote),
      ),
    );
    Navigator.of(context).push(
      TransitOrbitDetailScreen.route(
        event,
        onAsk: ask,
        onAskAboutSelection: (selection) => ask(quote: selection),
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

        return HomeTransitOrbitScope(
          sections: HomeTransitOrbitMock.sections,
          initialIndex: HomeTransitOrbitMock.initialIndex,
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
                child: const HomeTransitOrbitBackdrop(),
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
                    child: HomeTransitOrbit(
                      onViewDetail: (section) =>
                          _onViewDetail(context, section),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}
