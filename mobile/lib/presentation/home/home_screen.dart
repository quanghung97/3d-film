import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lifelight/common/scaffold/home_scaffold.dart';
import 'package:lifelight/common/widgets/bottom_nav/app_bottom_nav.dart';
import 'package:lifelight/presentation/ask_letter_list/ask_letter_list_screen.dart';
import 'package:lifelight/presentation/home/cubit/home_page_controller_cubit.dart';
import 'package:lifelight/presentation/home/keys/home_key.dart';

/// Post-auth landing screen.
class HomeScreen extends StatelessWidget {
  const HomeScreen({this.initialIndex = 0, super.key});

  /// The page shown when the home shell is first built.
  final int initialIndex;

  @override
  Widget build(BuildContext context) {
    return BlocProvider<HomePageControllerCubit>(
      create: (_) => HomePageControllerCubit(initialPage: initialIndex),
      child: const _HomeScreenView(),
    );
  }
}

class _HomeScreenView extends StatefulWidget {
  const _HomeScreenView();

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
            child: const SizedBox.shrink(),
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
