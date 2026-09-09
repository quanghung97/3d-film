import 'package:flutter/material.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_spacing.dart';

/// Shared page scaffold: gradient background, optional back button, and a
/// consistent safe-area padded body. Every screen composes this instead of a
/// bare `Scaffold` so the background/padding stay consistent app-wide.
class AppScaffold extends StatelessWidget {
  const AppScaffold({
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
