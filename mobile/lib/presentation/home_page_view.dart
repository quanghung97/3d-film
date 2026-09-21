import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lifelight/app/di/injection.dart';
import 'package:lifelight/common/scaffold/home_scaffold.dart';
import 'package:lifelight/common/widgets/bottom_nav/app_bottom_nav.dart';
import 'package:lifelight/core/bloc/auth/auth_bloc.dart';
import 'package:lifelight/core/bloc/user_profile/user_profile_bloc.dart';
import 'package:lifelight/domain/auth/entities/user_entity.dart';
import 'package:lifelight/presentation/nav_conversation/conversation_list/bloc/conversation_list_bloc.dart';
import 'package:lifelight/presentation/nav_conversation/conversation_list/conversation_list_screen.dart';
import 'package:lifelight/presentation/nav_home/bloc/home_transit_bloc/home_transit_bloc.dart';
import 'package:lifelight/presentation/nav_home/cubit/home_page_controller_cubit.dart';
import 'package:lifelight/presentation/nav_home/home_screen.dart';
import 'package:lifelight/presentation/nav_home/keys/home_key.dart';
import 'package:lifelight/presentation/nav_journal/bloc/journal_gate_bloc.dart';
import 'package:lifelight/presentation/nav_journal/journal_shell_screen.dart';
import 'package:lifelight/presentation/nav_profile/profile_screen.dart';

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

  /// Guards the journal tab's re-check the same way [isFirstBuild] guards
  /// the ask tab's: skip the very first visit, since `JournalGateBloc`
  /// already probes once when the Home shell is created.
  bool _journalFirstVisit = true;

  @override
  void initState() {
    super.initState();
    _pageController = PageController(
      initialPage: context.read<HomePageControllerCubit>().state,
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

    if (index == AppBottomNavDestination.journal.index) {
      if (!_journalFirstVisit) {
        // Idle journal sessions re-lock after 15 minutes; re-probe on every
        // return to the tab rather than trusting the last-seen state.
        context.read<JournalGateBloc>().add(const JournalGateEvent.started());
      }
      _journalFirstVisit = false;
    }
  }

  void _gotoPreviousPage() {
    final cubit = context.read<HomePageControllerCubit>();
    final currentIndex = cubit.state;
    if (currentIndex > 0) {
      cubit.selectPage(currentIndex - 1);
    }
    _pageController.jumpToPage(cubit.state);
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider<HomeTransitBloc>(
      create: (context) =>
          sl<HomeTransitBloc>()..add(const HomeTransitEvent.started()),
      child: BlocConsumer<HomePageControllerCubit, int>(
        listener: (context, index) {
          if (!_pageController.hasClients ||
              _pageController.page?.round() == index) {
            return;
          }
          _pageController.jumpToPage(index);
        },
        builder: (context, selectedIndex) {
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
              child: const SizedBox.shrink(),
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
            selectedIndex: selectedIndex,
            onNavigationTap: context.read<HomePageControllerCubit>().selectPage,
            backgroundKey: HomeKey.background,
          );
        },
      ),
    );
  }
}
