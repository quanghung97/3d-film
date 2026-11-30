import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:astara/common/widgets/app_bar_wrapper.dart';
import 'package:astara/core/theme/app_colors.dart';
import 'package:astara/core/theme/app_spacing.dart';
import 'package:astara/core/theme/app_theme_assets.dart';
import 'package:astara/core/theme/app_typography.dart';
import 'package:astara/gen/assets.gen.dart';

/// Shared page scaffold: gradient background, optional back button, and a
/// consistent safe-area padded body. Every screen composes this instead of a
/// bare `Scaffold` so the background/padding stay consistent app-wide.
class OnboardingScaffold extends StatelessWidget {
  const OnboardingScaffold({
    required this.body,
    this.showBackButton = false,
    this.onBack,
    this.padding,
    this.resizeToAvoidBottomInset,
    this.backgroundImage,
    this.safeArenaTop = true,
    this.safeArenaBottom = true,
    super.key,
  });

  /// Main page content.
  final Widget body;

  /// Whether to show the leading back button.
  final bool showBackButton;

  /// Invoked when the back button is tapped. Defaults to `Navigator.pop`.
  final VoidCallback? onBack;

  /// Page inset. Defaults to [AppSpacing.lg] on all sides.
  final EdgeInsets? padding;

  final bool? resizeToAvoidBottomInset;

  final ImageProvider? backgroundImage;

  final bool safeArenaTop;
  final bool safeArenaBottom;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: resizeToAvoidBottomInset,
      body: DecoratedBox(
        decoration: BoxDecoration(
          image: backgroundImage != null
              ? DecorationImage(image: backgroundImage!, fit: BoxFit.fill)
              : null,
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              context.appColors.surface.background,
              context.appColors.surface.card,
            ],
          ),
        ),
        child: SafeArea(
          top: safeArenaTop,
          bottom: safeArenaBottom,
          child: Padding(
            padding: padding ?? EdgeInsets.all(AppSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (showBackButton)
                  IconButton(
                    onPressed: onBack ?? () => Navigator.of(context).pop(),
                    padding: EdgeInsets.zero,
                    alignment: Alignment.centerLeft,
                    icon: Icon(
                      Icons.arrow_back,
                      color: context.appColors.text.primary,
                    ),
                  ),
                Expanded(child: body),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class AppScaffold extends StatelessWidget {
  const AppScaffold({
    required this.body,
    required this.title,
    this.subtitle,
    this.titleTextStyle,
    this.backgroundKey,
    this.background,
    this.trailing,
    this.paddingAll,
    this.paddingAppBar,
    this.appBarContentPadding,
    this.hasAppBarLeading = true,
    this.onBack,
    this.hasAppBar = true,
    this.showGlowSpot = false,
    super.key,
  });

  final Widget body;
  final String title;
  final String? subtitle;
  final TextStyle? titleTextStyle;
  final EdgeInsets? paddingAll;
  final EdgeInsets? paddingAppBar;

  /// Optional content inset for screens with a compact design app bar.
  final EdgeInsetsGeometry? appBarContentPadding;

  /// Whether the app bar shows its leading back button.
  final bool hasAppBarLeading;

  /// Optional key forwarded to the background image for feature-level tests.
  final Key? backgroundKey;

  /// Screen-specific decoration; the theme background remains the default.
  final Widget? background;

  /// Optional trailing widget forwarded to [AppBarWrapper] (e.g.
  /// rectification's step-progress indicator).
  final Widget? trailing;

  final bool showGlowSpot;
  final bool hasAppBar;

  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true,
      body: Stack(
        fit: StackFit.expand,
        children: [
          background ??
              context.appThemeAssets.backgroundImage.image(
                key: backgroundKey,
                fit: BoxFit.cover,
              ),
          if (showGlowSpot)
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: ImageFiltered(
                imageFilter: ImageFilter.blur(sigmaX: 100, sigmaY: 100),
                child: Assets.images.imgGlowSpot2.svg(),
              ),
            ),

          SafeArea(
            child: Padding(
              padding: paddingAll ?? EdgeInsets.symmetric(horizontal: 20.w),
              child: Column(
                children: [
                  // Appbar
                  if (hasAppBar)
                    Padding(
                      padding: paddingAppBar ?? EdgeInsets.zero,
                      child: AppBarWrapper(
                        padding: appBarContentPadding,
                        title: title,
                        description: subtitle,
                        trailing: trailing,
                        onBack: onBack,
                        hasLeading: hasAppBarLeading,
                        titleStyle:
                            titleTextStyle ??
                            context.textTheme.body.text1.medium.copyWith(
                              color: context.appColors.text.base.white,
                            ),
                      ),
                    ),
                  // Main page content
                  Expanded(child: body),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
