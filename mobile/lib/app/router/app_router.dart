import 'package:astara/domain/film/i_film_repository.dart';
import 'package:astara/domain/film/i_film_sky_repository.dart';
import 'package:astara/domain/film/i_film_upcoming_repository.dart';
import 'package:astara/core/config/app_config.dart';
import 'package:chucker_flutter/chucker_flutter.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:astara/app/di/injection.dart';
import 'package:astara/app/router/go_router_refresh_stream.dart';
import 'package:astara/app/router/routes.dart';
import 'package:astara/domain/location/i_location_manager.dart';
import 'package:astara/domain/conversation/i_conversation_repository.dart';
import 'package:astara/presentation/nav_conversation/conversation_ask/cubit/conversation_ask_cubit.dart';
import 'package:astara/presentation/nav_conversation/conversation_list/conversation_list_screen.dart';
import 'package:astara/presentation/nav_conversation/conversation_questions/conversation_questions_page.dart';
import 'package:astara/common/widgets/bottom_nav/app_bottom_nav.dart';
// import 'package:astara/core/analytics/event_tracking_manager.dart';
import 'package:astara/core/analytics/analytics_screen.dart';
import 'package:astara/core/analytics/i_analytics_service.dart';
import 'package:astara/core/analytics/noop_analytics_service.dart';
import 'package:astara/core/analytics/screen_view_tracker.dart';
import 'package:astara/app/router/analytics_route_screens.dart';
import 'package:astara/core/bloc/auth/auth_bloc.dart';
import 'package:astara/core/i18n/app_language_manager.dart';
import 'package:astara/presentation/component_audit/component_audit_screen.dart';
// import 'package:astara/presentation/aha_moment/aha_moment_screen.dart';
// import 'package:astara/presentation/aha_moment/cubit/first_glimpse_cubit.dart';
// import 'package:astara/domain/onboarding/i_first_glimpse_repository.dart';
// import 'package:astara/core/bloc/app_bloc_status.dart';
import 'package:astara/core/bloc/user_profile/user_profile_bloc.dart';
import 'package:astara/domain/journal/i_journal_repository.dart';
import 'package:astara/presentation/home_dependencies.dart';
import 'package:astara/presentation/home_page_view.dart';
import 'package:astara/presentation/nav_chart/life_map_screen.dart';
import 'package:astara/presentation/nav_chart/cubit/life_map_basic_info_cubit.dart';
import 'package:astara/presentation/nav_chart/life_map_house_detail_screen.dart';
import 'package:astara/domain/astrology/entities/life_map_house_detail.dart';
import 'package:astara/domain/astrology/entities/life_map_planet_detail.dart';
import 'package:astara/presentation/nav_chart/life_map_planet_detail/life_map_planet_detail_screen.dart';
import 'package:astara/presentation/nav_calendar/cubit/calendar_muhurta_cubit.dart';
import 'package:astara/presentation/nav_calendar/cubit/calendar_month_cubit.dart';
import 'package:astara/presentation/nav_calendar/cubit/calendar_view_cubit.dart';
import 'package:astara/presentation/nav_home/bloc/interpretation_deep_dive/interpretation_deep_dive_bloc.dart';
import 'package:astara/presentation/nav_home/bloc/lifemap_chart_bloc/lifemap_chart_bloc.dart';
import 'package:astara/presentation/nav_home/cubit/home_upcoming_transits_cubit.dart';
import 'package:astara/presentation/notification/cubit/notification_status_cubit.dart';
import 'package:astara/presentation/rectification/bloc/rectification_entry_cubit/rectification_entry_cubit.dart';
import 'package:astara/presentation/synastry/bloc/synastry_workflow_bloc.dart';
import 'package:astara/domain/conversation/entities/conversation_accepted_seed.dart';
import 'package:astara/presentation/nav_conversation/conversation_detail/bloc/conversation_detail_bloc.dart';
import 'package:astara/presentation/nav_conversation/conversation_detail/conversation_draft_args.dart';
import 'package:astara/presentation/nav_conversation/conversation_detail/conversation_detail_screen.dart';
import 'package:astara/presentation/nav_conversation/conversation_detail/conversation_detail_visibility.dart';
import 'package:astara/presentation/nav_conversation/conversation_list/bloc/conversation_list_bloc.dart';
import 'package:astara/presentation/nav_profile/journal_change_pin/bloc/journal_change_pin_bloc.dart';
import 'package:astara/presentation/nav_profile/journal_change_pin/journal_change_pin_screen.dart';
import 'package:astara/presentation/nav_profile/widgets/settings/bloc/interpretation_preferences_bloc.dart';
import 'package:astara/presentation/nav_profile/widgets/settings/setting_reading_depth_screen.dart';
import 'package:astara/presentation/nav_profile/widgets/settings/setting_reading_voice_screen.dart';
import 'package:astara/presentation/notification/bloc/notification_list_bloc.dart';
import 'package:astara/presentation/notification/cubit/notification_badge_cubit.dart';
import 'package:astara/presentation/notification/notification_navigation_service.dart';
import 'package:astara/presentation/nav_conversation/conversation_list/conversation_list_arrival.dart';
import 'package:astara/presentation/notification/notification_screen.dart';
import 'package:astara/presentation/login/bloc/login_bloc/login_bloc.dart';
import 'package:astara/presentation/login/login_screen.dart';
import 'package:astara/presentation/onboarding/bloc/address_search_bloc/address_search_bloc.dart';
import 'package:astara/presentation/onboarding/bloc/onboarding_bloc/onboarding_bloc.dart';
import 'package:astara/presentation/onboarding/onboarding_screen.dart';
// import 'package:astara/presentation/synastry/bloc/synastry_letters_bloc.dart';
// import 'package:astara/domain/synastry/i_synastry_repository.dart';
// import 'package:astara/presentation/synastry/bloc/synastry_reading_flow_bloc.dart';
// import 'package:astara/presentation/synastry/cubit/synastry_reading_tab_cubit.dart';
// import 'package:astara/presentation/synastry/synastry_letters_screen.dart';
// import 'package:astara/presentation/synastry/synastry_reading_screen.dart';
// import 'package:astara/presentation/synastry/synastry_sealed_envelope_screen.dart';
import 'package:astara/domain/journal/entities/journal_entry.dart';
import 'package:astara/presentation/nav_journal/bloc/journal_gate_bloc.dart';
import 'package:astara/presentation/nav_journal/journal_compose/bloc/journal_compose_bloc.dart';
import 'package:astara/presentation/nav_journal/journal_compose/journal_compose_screen.dart';
import 'package:astara/presentation/nav_journal/journal_detail/journal_detail_screen.dart';
import 'package:astara/presentation/nav_journal/journal_list/bloc/journal_list_bloc.dart';
import 'package:astara/presentation/nav_journal/journal_pin/journal_pin_reauth_screen.dart';
import 'package:astara/presentation/nav_journal/journal_pin/journal_pin_screen.dart';
import 'package:astara/presentation/rectification/bloc/rectification_qa_bloc/rectification_qa_bloc.dart';
import 'package:astara/presentation/rectification/bloc/rectification_screening_bloc/rectification_screening_bloc.dart';
import 'package:astara/presentation/rectification/intro/rectification_intro_screen.dart';
import 'package:astara/presentation/rectification/bloc/rectification_swap_bloc/rectification_swap_bloc.dart';
import 'package:astara/presentation/rectification/qa/rectification_qa_screen.dart';
import 'package:astara/presentation/rectification/qa/rectification_qa_start_args.dart';
import 'package:astara/presentation/rectification/screening/rectification_screening_screen.dart';
import 'package:astara/presentation/rectification/swap/rectification_swap_screen.dart';
import 'package:astara/presentation/splash/splash_screen.dart';
import 'package:astara/presentation/current_subscription/current_subscription_screen.dart';
import 'package:astara/presentation/paywall/bloc/paywall_bloc/paywall_bloc.dart';
import 'package:astara/presentation/paywall/paywall_screen.dart';
import 'package:astara/presentation/paywall/restore_purchase_confirm_screen.dart';
import 'package:astara/domain/auth/entities/user_entity.dart';
import 'package:astara/domain/paywall/entities/paywall_result.dart';
import 'package:astara/l10n/app_localizations.dart';

/// Root navigator key shared across the app.
///
/// Exposed at top level so context-free accessors (`l10n`, `AppLoading`,
/// `AppToast`) can reach the navigator's `BuildContext`.
final GlobalKey<NavigatorState> rootNavigatorKey = GlobalKey<NavigatorState>();

extension NavigatorKeyContext on GlobalKey<NavigatorState> {
  /// The navigator context used by context-free app accessors.
  ///
  /// Call only after the navigator has been mounted.
  BuildContext get currentCtx => currentContext!;
}

/// The unauthenticated-reachable paths — freely navigable without the
/// redirect bouncing an unauthenticated user back to Welcome/Onboarding.
const Set<String> _unauthenticatedPaths = {
  Routes.login,
  Routes.componentAudit,
  Routes.paywall,
  Routes.journalPin,
};

const Set<String> _authenticatedReachable = {
  Routes.home,
  Routes.birthChart,
  Routes.lifeMap,
  Routes.lifeMapHouseDetail,
  Routes.lifeMapPlanetDetail,
  Routes.conversationList,
  Routes.conversationHistory,
  Routes.conversationQuestions,
  Routes.notifications,
  Routes.conversationDetail,
  Routes.paywall,
  Routes.restorePurchaseConfirm,
  Routes.componentAudit,
  Routes.journalPin,
  Routes.journalPinReauth,
  Routes.journalChangePin,
  Routes.journalCompose,
  Routes.journalDetail,
  Routes.settingReadingVoice,
  Routes.settingReadingDepth,
  Routes.rectification,
  Routes.rectificationScreening,
  Routes.rectificationQaStart,
  Routes.rectificationQa,
  Routes.rectificationSwap,
};

/// Paths an authenticated user still completing onboarding may access.
const Set<String> _onboardingRequiredPaths = {
  Routes.onboarding,
  Routes.paywall,
  Routes.restorePurchaseConfirm,
  Routes.componentAudit,
};

/// Builds the central [GoRouter], driven by [authBloc] for the redirect.
GoRouter buildAppRouter(
  AuthBloc authBloc, {
  IAnalyticsService analytics = const NoopAnalyticsService(),
}) {
  final screenTracking = ScreenViewTracker(
    analytics,
    resolveScreen: (settings) {
      if (settings.name == Routes.paywall &&
          authBloc.state.user?.isPro == true) {
        return AnalyticsScreen.currentSubscription;
      }
      return analyticsRouteScreens[settings.name];
    },
  );
  return GoRouter(
    navigatorKey: rootNavigatorKey,
    observers: [
      screenTracking,
      // Lets the LOG button open the inspector over the root navigator, which
      // already owns rootNavigatorKey.
      // ignore: deprecated_member_use
      if (AppConfig.showChucker) ChuckerFlutter.navigatorObserver,
    ],
    initialLocation: Routes.splash,
    // Redirects depend on session phase, not profile/language/entitlement
    // updates. Reparsing a platform report for those updates discards transient
    // route extras (including onboarding's Continue-to-paywall contract).
    refreshListenable: GoRouterRefreshStream(
      Stream<AuthState>.multi((controller) {
        controller.add(authBloc.state);
        final subscription = authBloc.stream.listen(controller.add);
        controller.onCancel = subscription.cancel;
      }).distinct(
        (previous, current) =>
            _redirectPhase(previous) == _redirectPhase(current),
      ),
    ),
    redirect: (context, state) => _resolveRedirect(authBloc, state.uri.path),
    routes: <RouteBase>[
      GoRoute(
        path: Routes.splash,
        name: Routes.splash,
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: Routes.onboarding,
        name: Routes.onboarding,
        builder: (context, state) => MultiBlocProvider(
          providers: [
            BlocProvider<OnboardingBloc>(create: (_) => sl<OnboardingBloc>()),
            BlocProvider<AddressSearchBloc>(
              create: (_) => sl<AddressSearchBloc>(),
            ),
          ],
          child: OnboardingScreen(locationManager: sl<ILocationManager>()),
        ),
      ),
      GoRoute(
        path: Routes.login,
        name: Routes.login,
        builder: (context, state) => BlocProvider<LoginBloc>(
          create: (_) => sl<LoginBloc>(),
          child: LoginScreen(
            returnLocation: state.extra == Routes.paywall
                ? Routes.paywall
                : null,
          ),
        ),
      ),
      // Home, the Conversation list, and the detail route share one
      // `ConversationListBloc`, so the detail can refresh the list as soon as a
      // generation completes instead of only when the user navigates back.
      // The shell adds no chrome: the detail keeps its own full-screen
      // Scaffold, and the bottom nav stays inside `HomePageView`.
      ShellRoute(
        builder: (context, state, child) => MultiBlocProvider(
          key: ValueKey<String>(authBloc.state.user?.id ?? ''),
          providers: [
            BlocProvider<ConversationListBloc>(
              create: (_) => sl<ConversationListBloc>(
                param1: authBloc.state.user?.id ?? '',
                param2: authBloc,
              )..add(const ConversationListEvent.started()),
            ),
            BlocProvider<NotificationBadgeCubit>(
              create: (_) => sl<NotificationBadgeCubit>()..load(),
            ),
            BlocProvider<JournalGateBloc>(create: (_) => sl<JournalGateBloc>()),
            BlocProvider<JournalListBloc>(create: (_) => sl<JournalListBloc>()),
          ],
          child: ConversationRootRouteScope(
            route: ModalRoute.of(context),
            isCurrent: ModalRoute.isCurrentOf(context) ?? true,
            child: child,
          ),
        ),
        routes: <RouteBase>[
          ShellRoute(
            builder: (_, state, child) => BlocProvider(
              create: (_) => sl<LifeMapBasicInfoCubit>(),
              child: child,
            ),
            routes: [
              GoRoute(
                path: Routes.lifeMap,
                name: Routes.lifeMap,
                builder: (context, state) => BlocProvider<LifeMapChartBloc>(
                  create: (_) =>
                      sl<LifeMapChartBloc>()
                        ..add(const LifeMapChartEvent.started()),
                  child: const LifeMapScreen(),
                ),
              ),
              GoRoute(
                path: Routes.lifeMapHouseDetail,
                name: Routes.lifeMapHouseDetail,
                builder: (context, state) {
                  final detail = state.extra;
                  if (detail is! LifeMapHouseDetail) {
                    return _PlaceholderScreen(
                      AppLocalizations.of(
                        context,
                      )!.routeNotFound(state.uri.toString()),
                    );
                  }
                  return LifeMapHouseDetailScreen(detail: detail);
                },
              ),
              GoRoute(
                path: Routes.lifeMapPlanetDetail,
                name: Routes.lifeMapPlanetDetail,
                builder: (context, state) {
                  final detail = state.extra;
                  if (detail is! LifeMapPlanetDetail) {
                    return _PlaceholderScreen(
                      AppLocalizations.of(
                        context,
                      )!.routeNotFound(state.uri.toString()),
                    );
                  }
                  return LifeMapPlanetDetailScreen(detail: detail);
                },
              ),
            ],
          ),
          GoRoute(
            path: Routes.home,
            name: Routes.home,
            builder: (context, state) => _homeRoute(
              authBloc: authBloc,
              screenTracking: screenTracking,
              user: authBloc.state.user,
            ),
          ),
          GoRoute(
            path: Routes.birthChart,
            name: Routes.birthChart,
            builder: (context, state) => _homeRoute(
              authBloc: authBloc,
              screenTracking: screenTracking,
              initialIndex: AppBottomNavDestination.film.index,
              user: authBloc.state.user,
            ),
          ),
          GoRoute(
            path: Routes.conversationList,
            name: Routes.conversationList,
            builder: (context, state) => RefreshConversationListOnArrival(
              arrival: state.extra is ConversationListArrival
                  ? state.extra! as ConversationListArrival
                  : null,
              child: _homeRoute(
                authBloc: authBloc,
                screenTracking: screenTracking,
                initialIndex: AppBottomNavDestination.ask.index,
                user: authBloc.state.user,
              ),
            ),
            routes: [
              GoRoute(
                path: ':conversationId',
                name: Routes.conversationDetail,
                builder: _conversationDetailRoute,
              ),
            ],
          ),
          GoRoute(
            path: Routes.conversationHistory,
            name: Routes.conversationHistory,
            builder: (context, state) => RefreshConversationListOnArrival(
              arrival: state.extra is ConversationListArrival
                  ? state.extra! as ConversationListArrival
                  : null,
              child: ConversationListScreen(
                onBack: () => context.canPop()
                    ? context.pop()
                    : context.go(Routes.conversationList),
              ),
            ),
          ),
          GoRoute(
            path: Routes.conversationQuestions,
            name: Routes.conversationQuestions,
            builder: (context, state) => ConversationQuestionsPage(
              onBack: () =>
                  context.canPop() ? context.pop() : context.go(Routes.home),
              onQuestionSelected: (question) async {
                if (!(ModalRoute.isCurrentOf(context) ?? true)) return;
                await context.push<void>(
                  Routes.conversationDraft,
                  extra: ConversationDraftArgs(
                    question: question,
                    submitImmediately: true,
                  ),
                );
              },
            ),
          ),
          // Retired: calendar tab route now falls back to Home via the redirect.
          // GoRoute(
          //   path: Routes.calendarTab,
          //   name: Routes.calendarTab,
          //   builder: (context, state) => _homeRoute(
          //     authBloc: authBloc,
          //     screenTracking: screenTracking,
          //     initialIndex: AppBottomNavDestination.calendar.index,
          //     user: authBloc.state.user,
          //   ),
          // ),
          // Retired: journal tab route now falls back to Home via the redirect.
          // GoRoute(
          //   path: Routes.journalTab,
          //   name: Routes.journalTab,
          //   // Practice reminders land on the journal: the Calendar tab,
          //   // opened on its PIN-locked Journal sub-tab.
          //   builder: (context, state) => _homeRoute(
          //     authBloc: authBloc,
          //     screenTracking: screenTracking,
          //     initialIndex: AppBottomNavDestination.calendar.index,
          //     initialCalendarTab: CalendarTab.journal,
          //     user: authBloc.state.user,
          //   ),
          // ),
          GoRoute(
            path: Routes.journalCompose,
            name: Routes.journalCompose,
            builder: (context, state) {
              final entry = state.extra is JournalEntry
                  ? state.extra! as JournalEntry
                  : null;
              return BlocProvider<JournalComposeBloc>(
                create: (_) => sl<JournalComposeBloc>(),
                child: JournalComposeScreen(entry: entry),
              );
            },
          ),
          GoRoute(
            path: Routes.journalDetail,
            name: Routes.journalDetail,
            // Every other route here guards `extra` with an `is` check rather
            // than a bare cast: a deep link or a state restore reaches the
            // builder with no `extra` at all, and a cast would crash the app.
            // The detail screen cannot render without its entry (Q-5 — it
            // never re-fetches), so send those arrivals back to the journal
            // gate.
            redirect: (context, state) =>
                state.extra is JournalEntry ? null : Routes.journalPin,
            builder: (context, state) => BlocProvider<JournalComposeBloc>(
              create: (_) => sl<JournalComposeBloc>(),
              child: JournalDetailScreen(entry: state.extra! as JournalEntry),
            ),
          ),
        ],
      ),
      GoRoute(
        path: Routes.notifications,
        name: Routes.notifications,
        builder: (context, state) => BlocProvider<NotificationListBloc>(
          create: (_) =>
              sl<NotificationListBloc>()
                ..add(const NotificationListEvent.started()),
          child: NotificationScreen(
            navigationService: sl<NotificationNavigationService>(),
          ),
        ),
      ),
      // Retired: Synastry letters, envelope, launch and reading routes fall back
      // to Home via the redirect.
      // // S-10-02: the letters inbox. `turnId` focuses a notified turn, once
      // // found, even when it is beyond the first page.
      // GoRoute(
      //   path: Routes.synastryLetters,
      //   name: Routes.synastryLetters,
      //   builder: (context, state) => BlocProvider<SynastryLettersBloc>(
      //     create: (_) => sl<SynastryLettersBloc>()
      //       ..add(
      //         SynastryLettersEvent.started(
      //           turnId: state.uri.queryParameters['turnId'],
      //         ),
      //       ),
      //     child: const SynastryLettersScreen(),
      //   ),
      // ),
      // // F-06 → F-07 share one `SynastryReadingFlowBloc`, provided here above
      // // both routes rather than in either builder. F-06 opens the envelope and
      // // starts the narrative stream, then `pushReplacement`s into F-07 — which
      // // would close a route-owned bloc and cancel the subscription mid-reading.
      // // Same reasoning as the home shell's `ConversationListBloc` above.
      // ShellRoute(
      //   builder: (context, state, child) =>
      //       BlocProvider<SynastryReadingFlowBloc>(
      //         create: (_) => sl<SynastryReadingFlowBloc>(),
      //         child: child,
      //       ),
      //   routes: <RouteBase>[
      //     // F-06: the sealed envelope for one answered turn, opened from a
      //     // letters inbox row. `extra` carries the metadata the inbox already
      //     // resolved (see the `synastryLetters` route above); a direct/deep-link
      //     // arrival with no `extra` still opens with just the id.
      //     GoRoute(
      //       path: Routes.synastryResult,
      //       name: Routes.synastryResult,
      //       builder: (context, state) {
      //         final turnId = state.pathParameters['turnId'];
      //         if (turnId == null || turnId.trim().isEmpty) {
      //           return _PlaceholderScreen(
      //             AppLocalizations.of(
      //               context,
      //             )!.routeNotFound(state.uri.toString()),
      //           );
      //         }
      //         final args = state.extra is SynastrySealedEnvelopeArgs
      //             ? state.extra! as SynastrySealedEnvelopeArgs
      //             : null;
      //         return SynastrySealedEnvelopeScreen(
      //           turnId: turnId,
      //           relationshipIntent: args?.relationshipIntent,
      //           partnerName: args?.partnerName,
      //           // Replace rather than push: the envelope has been opened, so
      //           // going "back" to an unopened seal would be a lie, and the
      //           // shared bloc survives the replacement.
      //           onOpened: (turn) {
      //             args?.onOpened?.call(turn);
      //             context.pushReplacement(
      //               Routes.synastryReading,
      //               extra: SynastryReadingArgs(
      //                 turn: turn,
      //                 partnerName: args?.partnerName,
      //               ),
      //             );
      //           },
      //         );
      //       },
      //     ),
      //     GoRoute(
      //       path: Routes.synastryReadingLaunch,
      //       name: Routes.synastryReadingLaunch,
      //       builder: (context, state) {
      //         final turnId = state.pathParameters['turnId'];
      //         if (turnId == null || turnId.trim().isEmpty) {
      //           return _PlaceholderScreen(
      //             AppLocalizations.of(
      //               context,
      //             )!.routeNotFound(state.uri.toString()),
      //           );
      //         }
      //         return SynastryReadingLaunchScreen(
      //           turnId: turnId,
      //           loadTurn: sl<ISynastryRepository>().getTurn,
      //         );
      //       },
      //     ),
      //     // F-07: the opened reading, replacing F-06 above. The opened
      //     // `SynastryTurn` arrives only through `extra` (never re-fetched, see
      //     // `SynastryReadingScreen`'s doc comment); an arrival without it — a
      //     // bare deep link — cannot render and goes back to the letters inbox.
      //     // Its narrative comes from the shell's bloc while the stream runs.
      //     GoRoute(
      //       path: Routes.synastryReading,
      //       name: Routes.synastryReading,
      //       redirect: (context, state) => state.extra is SynastryReadingArgs
      //           ? null
      //           : Routes.synastryLetters,
      //       builder: (context, state) {
      //         final readingArgs = state.extra! as SynastryReadingArgs;
      //         // Tab selection belongs to this screen alone, so unlike the
      //         // shell's stream bloc it is created per route and disposed with
      //         // it — reopening the reading starts on the overview tab.
      //         return BlocProvider<SynastryReadingTabCubit>(
      //           create: (_) => SynastryReadingTabCubit(),
      //           child: SynastryReadingScreen(
      //             turn: readingArgs.turn,
      //             partnerName: readingArgs.partnerName,
      //           ),
      //         );
      //       },
      //     ),
      //   ],
      // ),
      GoRoute(
        path: Routes.paywall,
        name: Routes.paywall,
        builder: (context, state) {
          final trigger = state.extra is PaywallTrigger
              ? state.extra! as PaywallTrigger
              : PaywallTrigger.ordinary;
          // Every route into the paywall lands here, so gating on the
          // entitlement once covers all of them: a Pro user is shown what
          // they already have instead of an offer to buy it again.
          final isPro = authBloc.state.user?.isPro ?? false;
          return BlocProvider<PaywallBloc>(
            create: (_) =>
                sl<PaywallBloc>()..add(const PaywallEvent.productsRequested()),
            child: isPro
                ? const CurrentSubscriptionScreen()
                : PaywallScreen(trigger: trigger),
          );
        },
      ),
      GoRoute(
        path: Routes.restorePurchaseConfirm,
        name: Routes.restorePurchaseConfirm,
        builder: (context, state) => BlocProvider(
          create: (_) => sl<PaywallBloc>(),
          child: const RestorePurchaseConfirmScreen(),
        ),
      ),
      // Retired: the Aha moment route falls back to Home via the redirect.
      // GoRoute(
      //   path: Routes.ahaMoment,
      //   name: Routes.ahaMoment,
      //   builder: (context, state) {
      //     final args = state.extra is AhaMomentRouteArgs
      //         ? state.extra! as AhaMomentRouteArgs
      //         : null;
      //     // Notification/deep-link entry has no transient onboarding extras.
      //     // Continue returns Home when nothing sits below this route.
      //     Future<void> leave() async {
      //       if (!context.mounted) return;
      //       if (context.canPop()) {
      //         context.pop();
      //       } else {
      //         context.go(Routes.home);
      //       }
      //     }
      //
      //     if (args == null) {
      //       final repository = sl<IFirstGlimpseRepository>();
      //       final tracking = sl<EventTrackingManager>();
      //       return BlocBuilder<AuthBloc, AuthState>(
      //         buildWhen: (previous, current) =>
      //             previous.user?.id != current.user?.id ||
      //             previous.user?.language != current.user?.language,
      //         builder: (context, authState) => BlocProvider(
      //           key: ValueKey((authState.user?.id, authState.user?.language)),
      //           create: (_) => FirstGlimpseCubit(repository)..load(),
      //           child: BlocBuilder<FirstGlimpseCubit, FirstGlimpseState>(
      //             buildWhen: (previous, current) =>
      //                 previous.status != current.status ||
      //                 previous.signatures != current.signatures,
      //             builder: (context, reading) => AhaMomentScreen(
      //               eventTracking: tracking,
      //               signatures: reading.signatures,
      //               loading: reading.status == AppBlocStatus.loading,
      //               onRetry: context.read<FirstGlimpseCubit>().load,
      //               onContinue: leave,
      //             ),
      //           ),
      //         ),
      //       );
      //     }
      //
      //     return AhaMomentScreen(
      //       eventTracking: sl<EventTrackingManager>(),
      //       firstFreeView: args.firstFreeView,
      //       signatures: args.signatures,
      //       onContinue: () async {
      //         if (!args.openPaywallOnContinue) {
      //           await leave();
      //           return;
      //         }
      //         final result = await context.push<PaywallResult>(
      //           Routes.paywall,
      //           extra: PaywallTrigger.onboarding,
      //         );
      //         if (!context.mounted) return;
      //         if (context.canPop()) {
      //           context.pop(result);
      //         } else {
      //           context.go(Routes.home);
      //         }
      //       },
      //     );
      //   },
      // ),
      GoRoute(
        path: Routes.journalPin,
        name: Routes.journalPin,
        builder: (context, state) => BlocProvider<JournalGateBloc>(
          // `extra: true` opens straight on re-auth, for callers that already
          // know the session is locked — Settings' change-PIN countdown sends
          // the user here precisely to escape that lockout, and probing again
          // would just re-derive `AUTH-004` and show them the same screen.
          create: (_) => sl<JournalGateBloc>()
            ..add(
              state.extra == true
                  ? const JournalGateEvent.forgotPinRequested()
                  : state.extra == 'tab'
                  ? const JournalGateEvent.started(requirePin: true)
                  : const JournalGateEvent.started(),
            ),
          child: JournalPinScreen(fromSettings: state.extra == true),
        ),
      ),
      GoRoute(
        path: Routes.journalPinReauth,
        name: Routes.journalPinReauth,
        redirect: (context, state) =>
            state.extra is JournalGateBloc ? null : Routes.journalPin,
        builder: (context, state) => BlocProvider.value(
          value: state.extra! as JournalGateBloc,
          child: const JournalPinReauthScreen(),
        ),
      ),
      GoRoute(
        path: Routes.journalChangePin,
        name: Routes.journalChangePin,
        builder: (context, state) => BlocProvider<JournalChangePinBloc>(
          create: (_) =>
              sl<JournalChangePinBloc>()
                ..add(const JournalChangePinEvent.started()),
          child: const JournalChangePinScreen(),
        ),
      ),
      GoRoute(
        path: Routes.componentAudit,
        name: Routes.componentAudit,
        builder: (context, state) => const ComponentAuditScreen(),
      ),
      GoRoute(
        path: Routes.settingReadingVoice,
        name: Routes.settingReadingVoice,
        builder: (context, state) => SettingReadingVoiceScreen(
          createPreferences: sl.call<InterpretationPreferencesBloc>,
        ),
      ),
      GoRoute(
        path: Routes.settingReadingDepth,
        name: Routes.settingReadingDepth,
        builder: (context, state) => SettingReadingDepthScreen(
          createPreferences: sl.call<InterpretationPreferencesBloc>,
        ),
      ),
      GoRoute(
        path: Routes.rectification,
        name: Routes.rectification,
        builder: (context, state) => const RectificationIntroScreen(),
      ),
      GoRoute(
        path: Routes.rectificationScreening,
        name: Routes.rectificationScreening,
        builder: (context, state) => BlocProvider<RectificationScreeningBloc>(
          create: (_) => sl<RectificationScreeningBloc>(),
          child: const RectificationScreeningScreen(),
        ),
      ),
      GoRoute(
        path: Routes.rectificationQaStart,
        name: Routes.rectificationQaStart,
        builder: (context, state) {
          final args = state.extra;
          if (args is! RectificationQaStartArgs) {
            return _PlaceholderScreen(
              AppLocalizations.of(context)!.routeNotFound(state.uri.toString()),
            );
          }
          return BlocProvider<RectificationQaBloc>(
            create: (_) =>
                sl<RectificationQaBloc>()
                  ..add(RectificationQaEvent.sessionRequested(args)),
            child: const RectificationQaScreen(),
          );
        },
      ),
      GoRoute(
        path: Routes.rectificationQa,
        name: Routes.rectificationQa,
        builder: (context, state) {
          final sessionId = state.pathParameters['sessionId'];
          if (sessionId == null || sessionId.trim().isEmpty) {
            return _PlaceholderScreen(
              AppLocalizations.of(context)!.routeNotFound(state.uri.toString()),
            );
          }
          return BlocProvider<RectificationQaBloc>(
            create: (_) =>
                sl<RectificationQaBloc>()
                  ..add(RectificationQaEvent.started(sessionId)),
            child: const RectificationQaScreen(),
          );
        },
      ),
      GoRoute(
        path: Routes.rectificationSwap,
        name: Routes.rectificationSwap,
        builder: (context, state) {
          return BlocProvider<RectificationSwapBloc>(
            create: (_) =>
                sl<RectificationSwapBloc>()
                  ..add(const RectificationSwapEvent.started()),
            child: const RectificationSwapScreen(),
          );
        },
      ),
    ],
    errorBuilder: (context, state) => _PlaceholderScreen(
      AppLocalizations.of(context)!.routeNotFound(state.uri.toString()),
    ),
  );
}

Widget _conversationDetailRoute(BuildContext context, GoRouterState state) {
  final authBloc = context.read<AuthBloc>();
  final conversationId = state.pathParameters['conversationId'];
  if (conversationId == null || conversationId.trim().isEmpty) {
    return _PlaceholderScreen(
      AppLocalizations.of(context)!.routeNotFound(state.uri.toString()),
    );
  }
  final acceptedSeed = state.extra is ConversationAcceptedSeed
      ? state.extra! as ConversationAcceptedSeed
      : null;
  final startEvent = conversationId == Routes.draftConversationId
      ? switch (state.extra) {
          ConversationDraftArgs(:final transit, :final quote, :final mode) =>
            ConversationDetailEvent.draftStarted(
              transit: transit,
              quote: quote,
              mode: mode,
            ),
          _ => const ConversationDetailEvent.draftStarted(),
        }
      : ConversationDetailEvent.started(
          conversationId,
          acceptedSeed: acceptedSeed,
        );
  return BlocProvider<ConversationDetailBloc>(
    create: (_) => sl<ConversationDetailBloc>(
      param1: authBloc.state.user?.id ?? '',
      param2: authBloc,
    )..add(startEvent),
    child: ConversationDetailScreen(
      initialMessage: switch (state.extra) {
        ConversationDraftArgs(:final question) => question,
        _ => null,
      },
      isDraft: conversationId == Routes.draftConversationId,
      fromFilm:
          state.extra is ConversationDraftArgs &&
          (state.extra! as ConversationDraftArgs).fromFilm,
      autoSubmitInitialMessage: switch (state.extra) {
        ConversationDraftArgs(:final submitImmediately) => submitImmediately,
        _ => false,
      },
    ),
  );
}

/// Builds the home shell. `ConversationListBloc` and `NotificationBadgeCubit`
/// are provided by the enclosing [ShellRoute], which also covers the detail
/// route; everything the five tabs own is resolved here, in [_homeDependencies],
/// so nothing below this boundary touches the container.
Widget _homeRoute({
  required AuthBloc authBloc,
  required ScreenViewTracker screenTracking,
  int? initialIndex,
  CalendarTab initialCalendarTab = CalendarTab.personalized,
  UserEntity? user,
}) => HomePageView(
  dependencies: _homeDependencies(authBloc),
  screenTracking: screenTracking,
  notificationNavigation: sl.isRegistered<NotificationNavigationService>()
      ? sl<NotificationNavigationService>()
      : null,
  initialIndex: initialIndex,
  sidebarNavigation: true,
  initialCalendarTab: initialCalendarTab,
  user: user,
);

/// The single place Home's dependencies are resolved from the container.
///
/// Factories rather than instances: the tabs own controllers with different
/// lifetimes, and each provider still decides when to create and close what it
/// owns. `IJournalRepository` is the exception — a lazy singleton holding the
/// session's lease, which the journal tab renews rather than re-creates.
HomeDependencies _homeDependencies(AuthBloc auth) => HomeDependencies(
  createNotificationStatus: sl.call<NotificationStatusCubit>,
  createConversationAsk: () {
    final owner = auth.state.user?.id;
    final revision = auth.cacheSessionRevision;
    return ConversationAskCubit(
      sl<IConversationRepository>(),
      sl<ILocationManager>(),
      isSessionCurrent: () =>
          !auth.isEndingSession &&
          auth.state.user?.id == owner &&
          auth.cacheSessionRevision == revision,
    );
  },
  createUpcomingTransits: sl.call<HomeUpcomingTransitsCubit>,
  createCalendarMuhurta: sl.call<CalendarMuhurtaCubit>,
  createCalendarMonth: sl.call<CalendarMonthCubit>,
  // Temporarily suspend Life Aspect interpretation requests in the app.
  createDeepDive: (domain) =>
      sl<InterpretationDeepDiveBloc>(param1: domain, param2: false),
  createRectificationEntry: sl.call<RectificationEntryCubit>,
  createSynastryWorkflow: sl.call<SynastryWorkflowBloc>,
  createAddressSearch: sl.call<AddressSearchBloc>,
  createLifeMapChart: sl.call<LifeMapChartBloc>,
  filmRepository: sl<IFilmRepository>(),
  filmSkyRepository: sl<IFilmSkyRepository>(),
  filmUpcomingRepository: sl<IFilmUpcomingRepository>(),
  createUserProfile: sl.call<UserProfileBloc>,
  journalRepository: sl<IJournalRepository>(),
  forceLocalizedRefresh: sl<AppLanguageManager>().contentRevision > 0,
);

int _redirectPhase(AuthState state) => switch (state) {
  AuthInitial() || AuthLoading() => 0,
  AuthAuthenticated() => 1,
  AuthUnauthenticated() => 2,
  AuthOnboardingRequired() => 3,
};

/// Pure redirect decision, extracted so it is unit-testable without a widget.
String? _resolveRedirect(AuthBloc authBloc, String location) {
  return switch (authBloc.state) {
    AuthInitial() || AuthLoading() => Routes.splash,
    AuthAuthenticated() when location == Routes.onboarding => Routes.birthChart,
    AuthAuthenticated() =>
      _isAuthenticatedReachable(location) ? null : Routes.home,
    AuthUnauthenticated() => () {
      if (_unauthenticatedPaths.contains(location)) {
        return null;
      }
      return Routes.login;
    }(),

    AuthOnboardingRequired() =>
      _onboardingRequiredPaths.contains(location) ? null : Routes.onboarding,
  };
}

bool _isAuthenticatedReachable(String location) =>
    _authenticatedReachable.contains(location) ||
    Routes.isConversationDetailPath(location) ||
    Routes.isRectificationQaPath(location);

/// Temporary route target shown until a real screen task fills its builder.
class _PlaceholderScreen extends StatelessWidget {
  const _PlaceholderScreen(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    return Scaffold(body: Center(child: Text(label)));
  }
}
