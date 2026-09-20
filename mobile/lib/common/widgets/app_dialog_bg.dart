import 'package:flutter/material.dart';
import 'package:lifelight/common/widgets/keys/app_card_bg_key.dart';
import 'package:lifelight/common/widgets/keys/app_dialog_bg_key.dart';
import 'package:lifelight/common/widgets/shimmer/app_shimmer.dart';
import 'package:lifelight/gen/assets.gen.dart';

/// The decorative notched dialog frame from Figma's `DialogBg` component set.
///
/// The component has normal and lighter variants. It is not interactive and
/// carries no content of its own, so the boolean-op geometry ships as an
/// exported SVG rather than being rebuilt with [BoxDecoration]. It stretches
/// to fill whatever bounded space its parent gives it.
class AppDialogBg extends StatelessWidget {
  const AppDialogBg({this.isLighter = false, super.key});

  /// Whether to render the lighter variant instead of the normal variant.
  final bool isLighter;

  @override
  Widget build(BuildContext context) {
    final asset = isLighter
        ? Assets.images.imageDialogBgLighter
        : Assets.images.imageDialogBgDefault;
    return SizedBox.expand(
      child: asset.svg(key: AppDialogBgKey.frame, fit: BoxFit.fill),
    );
  }
}

/// The decorative card frame from Figma's `Card-select` component set.
///
/// The card has active and deactive variants and stretches to fill whatever
/// bounded space its parent gives it.
class AppCardBg extends StatelessWidget {
  const AppCardBg({
    required this.isActive,
    this.frameKey,
    this.shimmer = false,
    super.key,
  });

  /// Whether to render the active variant; false renders the deactive variant.
  final bool isActive;

  /// Optional key for the rendered frame when multiple cards are visible.
  final Key? frameKey;

  /// Whether to apply shimmer to the card background.
  ///
  /// Requires an [AppShimmer] ancestor.
  final bool shimmer;

  @override
  Widget build(BuildContext context) {
    final asset = isActive
        ? Assets.images.imageCardActive
        : Assets.images.imageCardDeactive;

    final frame = SizedBox.expand(
      child: asset.svg(key: frameKey ?? AppCardBgKey.frame, fit: BoxFit.fill),
    );

    if (!shimmer) {
      return frame;
    }

    final animation = AppShimmer.of(context);

    return AnimatedBuilder(
      animation: animation,
      child: frame,
      builder: (context, child) {
        final position = -3.0 + animation.value * 6.0;

        return ShaderMask(
          blendMode: BlendMode.srcATop,
          shaderCallback: (bounds) {
            return LinearGradient(
              begin: Alignment(position - 1, 0),
              end: Alignment(position + 1, 0),
              colors: const [
                Color(0x005C4A3A),
                Color(0x33FFF6D8),
                Color(0x005C4A3A),
              ],
              stops: const [0.35, 0.5, 0.65],
            ).createShader(bounds);
          },
          child: child,
        );
      },
    );
  }
}
