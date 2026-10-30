import 'package:flutter/material.dart';
import 'package:astara/common/widgets/bottom_nav/app_bottom_nav.dart';
import 'package:astara/core/theme/app_theme_assets.dart';

/// Shared visual frame for the authenticated Home tab shell.
class HomeScaffold extends StatelessWidget {
  const HomeScaffold({
    required this.body,
    required this.selectedIndex,
    required this.onNavigationTap,
    this.backgroundKey,
    this.background,
    this.busyIndex,
    super.key,
  });

  /// Content rendered above the bottom navigation bar.
  final Widget body;

  /// Index of the currently selected [AppBottomNavDestination].
  final int selectedIndex;

  /// Called when a destination in the common bottom bar is tapped.
  final ValueChanged<int> onNavigationTap;

  /// Optional key forwarded to the background image for feature-level tests.
  final Key? backgroundKey;

  /// Optional destination-owned sky; other destinations retain the shared sky.
  final Widget? background;

  /// Tab still resolving whether it can be opened — see [AppBottomNav.busyIndex].
  final int? busyIndex;

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        background ??
            context.appThemeAssets.backgroundImage.image(
              key: backgroundKey,
              fit: BoxFit.cover,
            ),
        Scaffold(
          backgroundColor: Colors.transparent,
          extendBody: true,
          body: SafeArea(
            top: false,
            child: Padding(
              padding: EdgeInsets.only(top: MediaQuery.of(context).padding.top),
              child: body,
            ),
          ),
          bottomNavigationBar: AppBottomNav(
            selectedIndex: selectedIndex,
            busyIndex: busyIndex,
            onTap: onNavigationTap,
          ),
        ),
      ],
    );
  }
}
