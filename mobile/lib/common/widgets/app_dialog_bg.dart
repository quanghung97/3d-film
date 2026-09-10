import 'package:flutter/material.dart';
import 'package:lifelight/common/widgets/keys/app_card_bg_key.dart';
import 'package:lifelight/common/widgets/keys/app_dialog_bg_key.dart';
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
  const AppCardBg({required this.isActive, this.frameKey, super.key});

  /// Whether to render the active variant; false renders the deactive variant.
  final bool isActive;

  /// Optional key for the rendered frame when multiple cards are visible.
  final Key? frameKey;

  @override
  Widget build(BuildContext context) {
    final asset = isActive
        ? Assets.images.imageCardActive
        : Assets.images.imageCardDeactive;
    return SizedBox.expand(
      child: asset.svg(key: frameKey ?? AppCardBgKey.frame, fit: BoxFit.fill),
    );
  }
}
