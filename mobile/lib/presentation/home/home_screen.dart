import 'package:flutter/material.dart';
import 'package:lifelight/common/scaffold/home_scaffold.dart';
import 'package:lifelight/common/widgets/bottom_nav/app_bottom_nav.dart';
import 'package:lifelight/presentation/home/keys/home_key.dart';

/// Post-auth landing screen.
class HomeScreen extends StatefulWidget {
  const HomeScreen({this.onAskPressed, super.key});

  final VoidCallback? onAskPressed;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  var _selectedIndex = AppBottomNavDestination.home.index;

  @override
  Widget build(BuildContext context) {
    final tabBodies = [
      for (final destination in AppBottomNavDestination.values)
        SizedBox.shrink(key: HomeKey.tabBody(destination.name)),
    ];

    return HomeScaffold(
      key: HomeKey.screen,
      body: IndexedStack(
        key: HomeKey.content,
        index: _selectedIndex,
        children: tabBodies,
      ),
      selectedIndex: _selectedIndex,
      onNavigationTap: _selectDestination,
      backgroundKey: HomeKey.background,
    );
  }

  void _selectDestination(int index) {
    if (index == AppBottomNavDestination.ask.index &&
        widget.onAskPressed != null) {
      widget.onAskPressed!();
      return;
    }
    if (index == _selectedIndex) {
      return;
    }
    setState(() => _selectedIndex = index);
  }
}
