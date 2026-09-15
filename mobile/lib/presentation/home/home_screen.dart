import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:lifelight/app/router/routes.dart';
import 'package:lifelight/common/scaffold/home_scaffold.dart';
import 'package:lifelight/common/widgets/bottom_nav/app_bottom_nav.dart';
import 'package:lifelight/domain/auth/entities/user_entity.dart';
import 'package:lifelight/presentation/ask_letter_list/ask_letter_list_screen.dart';
import 'package:lifelight/presentation/home/cubit/home_page_controller_cubit.dart';
import 'package:lifelight/presentation/home/keys/home_key.dart';
import 'package:lifelight/presentation/home/widgets/home_header.dart';
import 'package:lifelight/presentation/notification/cubit/notification_badge_cubit.dart';

/// Post-auth landing screen.
class HomeScreen extends StatelessWidget {
  const HomeScreen({this.initialIndex = 0, this.user, super.key});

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

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<HomePageControllerCubit, int>(
      listener: (context, index) {
        if (!_pageController.hasClients ||
            _pageController.page?.round() == index) {
          return;
        }
        _pageController.animateToPage(
          index,
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeInOut,
        );
      },
      builder: (context, selectedIndex) {
        final tabBodies = [
          KeyedSubtree(
            key: HomeKey.tabBody(AppBottomNavDestination.home.name),
            child: BlocBuilder<NotificationBadgeCubit, bool>(
              builder: (context, hasUnreadNotifications) => HomeHeader(
                user: widget.user,
                hasUnreadNotifications: hasUnreadNotifications,
                onNotificationTap: () =>
                    context.push<void>(Routes.notifications),
              ),
            ),
          ),
          KeyedSubtree(
            key: HomeKey.tabBody(AppBottomNavDestination.ask.name),
            child: const AskLetterListScreen(),
          ),
          for (final destination in AppBottomNavDestination.values.skip(2))
            KeyedSubtree(
              key: HomeKey.tabBody(destination.name),
              child: const SizedBox.shrink(),
            ),
        ];

        return HomeScaffold(
          key: HomeKey.screen,
          body: PageView(
            key: HomeKey.content,
            controller: _pageController,
            onPageChanged: context.read<HomePageControllerCubit>().pageChanged,
            children: tabBodies,
          ),
          selectedIndex: selectedIndex,
          onNavigationTap: context.read<HomePageControllerCubit>().selectPage,
          backgroundKey: HomeKey.background,
        );
      },
    );
  }
}
