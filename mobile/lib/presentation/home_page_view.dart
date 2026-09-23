import 'dart:async';

import 'package:lifelight/domain/astrology/entities/astrology_mode.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lifelight/app/di/injection.dart';
import 'package:go_router/go_router.dart';
import 'package:lifelight/app/router/routes.dart';
import 'package:lifelight/common/scaffold/home_scaffold.dart';
import 'package:lifelight/common/widgets/bottom_nav/app_bottom_nav.dart';
import 'package:lifelight/common/widgets/toast/app_toast.dart';
import 'package:lifelight/common/widgets/toast/app_toast_type.dart';
import 'package:lifelight/core/bloc/auth/auth_bloc.dart';
import 'package:lifelight/core/i18n/l10n.dart';
import 'package:lifelight/core/network/api_exception.dart';
import 'package:lifelight/core/bloc/user_profile/user_profile_bloc.dart';
import 'package:lifelight/domain/auth/entities/user_entity.dart';
import 'package:lifelight/domain/onboarding/entities/onboarding_options.dart';
import 'package:lifelight/presentation/nav_conversation/conversation_list/bloc/conversation_list_bloc.dart';
import 'package:lifelight/presentation/nav_conversation/conversation_list/conversation_list_screen.dart';
import 'package:lifelight/presentation/nav_home/bloc/home_transit_bloc/home_transit_bloc.dart';
import 'package:lifelight/presentation/nav_home/bloc/interpretation_deep_dive/interpretation_deep_dive_bloc.dart';
import 'package:lifelight/presentation/nav_home/cubit/home_page_controller_cubit.dart';
import 'package:lifelight/presentation/nav_home/home_screen.dart';
import 'package:lifelight/presentation/nav_home/keys/home_key.dart';
import 'package:lifelight/presentation/nav_journal/bloc/journal_gate_bloc.dart';
import 'package:lifelight/presentation/nav_journal/journal_shell_screen.dart';
import 'package:lifelight/presentation/nav_profile/profile_screen.dart';
import 'package:lifelight/presentation/onboarding/bloc/address_search_bloc/address_search_bloc.dart';
import 'package:lifelight/presentation/synastry/bloc/synastry_workflow_bloc.dart';
import 'package:lifelight/presentation/synastry/synastry_screen.dart';

/// Post-auth landing screen.
class HomePageView extends StatelessWidget {
  const HomePageView({this.initialIndex = 0, this.user, super.key});

  /// The page shown when the home shell is first built.
  final int initialIndex;

  /// Current authenticated profile, supplied by the route composition boundary.
  final UserEntity? user;

  @override
  Widget build(BuildContext context) {
    return BlocProvider<HomePageControllerCubit>(
      create: (_) => HomePageControllerCubit(initialPage: initialIndex),
      child: _HomeScreenView(user: user),
    );
  }
}

class _HomeScreenView extends StatefulWidget {
  const _HomeScreenView({this.user});

  final UserEntity? user;

  @override
  State<_HomeScreenView> createState() => _HomeScreenViewState();
}

class _HomeScreenViewState extends State<_HomeScreenView> {
  late final PageController _pageController;

  bool isFirstBuild = true;

  @override
  void initState() {
    super.initState();
    _pageController = PageController(
      initialPage: context.read<HomePageControllerCubit>().state.page,
    );

    final user = context.read<AuthBloc>().state.user;

    if (user == null) {
      AppToast.error(message: l10n.userNotAuthenticated);
      return;
    }

    context.read<InterpretationDeepDiveBloc>().add(
      InterpretationDeepDiveEvent.started(
        domain: InterpretationDomain.summary,
        user: user,
      ),
    );
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _onPageChanged(int index) {
    context.read<HomePageControllerCubit>().pageChanged(index);

    if (index == AppBottomNavDestination.ask.index) {
      if (!isFirstBuild) {
        context.read<ConversationListBloc>().add(
          const ConversationListEvent.refreshed(),
        );
      }
      isFirstBuild = false;
    }
  }

  /// Resolves the journal PIN gate *before* the tab is allowed to open.
  ///
  /// Idle journal sessions re-lock after 15 minutes, so every entry re-probes
  /// rather than trusting the last-seen state. The page only changes once the
  /// probe reports an unlocked session: a locked one sends the user to the PIN
  /// route from wherever they are, so cancelling leaves them on the tab they
  /// were already reading instead of on an empty journal.
  Future<void> _openJournalTab() async {
    final pages = context.read<HomePageControllerCubit>();
    const journalIndex = AppBottomNavDestination.journal;
    if (pages.state.busyIndex != null) return;
    pages.markBusy(journalIndex.index);
    try {
      final gate = context.read<JournalGateBloc>();
      gate.add(const JournalGateEvent.started());
      final settled = await gate.stream.firstWhere(
        (state) => state is! JournalGateChecking,
      );
      if (!mounted) return;

      if (settled is JournalGateNetworkError) {
        AppToast.show(
          message: settled.error.displayErrorWithNull,
          type: AppToastType.error,
        );
        return;
      }

      if (settled is! JournalGateUnlocked) {
        // Cleared before the push, not after it: the PIN screen is now what
        // the user is looking at, so a spinner still turning on the tab behind
        // it would claim this tab is loading for as long as they take to type.
        pages.clearBusy();

        final unlocked = await context.push<bool>(Routes.journalPin);
        if (!mounted || unlocked == false) return;

        pages.markBusy(journalIndex.index);
        // The pushed route resolves the gate through its own bloc instance,
        // so this one has to re-probe to learn the outcome.
        gate.add(const JournalGateEvent.started());
        final afterPin = await gate.stream.firstWhere(
          (state) => state is! JournalGateChecking,
        );
        if (!mounted || afterPin is! JournalGateUnlocked) return;
      }

      pages.selectPage(journalIndex.index);
    } finally {
      if (mounted) pages.clearBusy();
    }
  }

  void _onNavigationTap(int index) {
    if (index == AppBottomNavDestination.journal.index) {
      unawaited(_openJournalTab());
      return;
    }
    context.read<HomePageControllerCubit>().selectPage(index);
  }

  void _gotoPreviousPage() {
    final cubit = context.read<HomePageControllerCubit>();
    final currentIndex = cubit.state.page;
    if (currentIndex > 0) {
      cubit.selectPage(currentIndex - 1);
    }
    _pageController.jumpToPage(cubit.state.page);
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider<HomeTransitBloc>(
      create: (context) => sl<HomeTransitBloc>()
        ..add(
          HomeTransitEvent.started(
            context.read<AuthBloc>().state.user?.mode ??
                AstrologyMode.western,
          ),
        ),
      child: BlocConsumer<HomePageControllerCubit, HomePageControllerState>(
        listenWhen: (previous, current) => previous.page != current.page,
        listener: (context, state) {
          if (!_pageController.hasClients ||
              _pageController.page?.round() == state.page) {
            return;
          }
          _pageController.jumpToPage(state.page);
        },
        builder: (context, pageState) {
          final tabBodies = [
            KeyedSubtree(
              key: HomeKey.tabBody(AppBottomNavDestination.home.name),
              child: const HomeScreen(),
            ),
            KeyedSubtree(
              key: HomeKey.tabBody(AppBottomNavDestination.ask.name),
              child: const ConversationListScreen(),
            ),
            KeyedSubtree(
              key: HomeKey.tabBody(AppBottomNavDestination.journal.name),
              child: JournalShellScreen(goToPreviousPage: _gotoPreviousPage),
            ),
            KeyedSubtree(
              key: HomeKey.tabBody(AppBottomNavDestination.synastry.name),
              child: MultiBlocProvider(
                providers: [
                  BlocProvider<SynastryWorkflowBloc>(
                    create: (context) => sl<SynastryWorkflowBloc>()
                      ..add(
                        SynastryWorkflowEvent.modeSelected(
                          context.read<AuthBloc>().state.user?.mode ??
                              AstrologyMode.western,
                        ),
                      )
                      ..add(const SynastryWorkflowEvent.started()),
                  ),
                  BlocProvider<AddressSearchBloc>(
                    create: (_) => sl<AddressSearchBloc>(),
                  ),
                ],
                child: const SynastryScreen(),
              ),
            ),
            KeyedSubtree(
              key: HomeKey.tabBody(AppBottomNavDestination.profile.name),
              child: BlocProvider(
                create: (ctx) => sl<UserProfileBloc>()
                  ..add(
                    UserProfileEvent.started(
                      initialUser: ctx.read<AuthBloc>().state.user,
                      needFetch: true,
                    ),
                  ),
                child: const ProfileScreen(),
              ),
            ),
          ];

          return HomeScaffold(
            key: HomeKey.screen,
            body: PageView(
              key: HomeKey.content,
              controller: _pageController,
              onPageChanged: _onPageChanged,
              children: tabBodies,
            ),
            selectedIndex: pageState.page,
            busyIndex: pageState.busyIndex,
            onNavigationTap: _onNavigationTap,
            backgroundKey: HomeKey.background,
          );
        },
      ),
    );
  }
}
