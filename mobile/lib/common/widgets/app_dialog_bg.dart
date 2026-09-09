import 'package:flutter/material.dart';
import 'package:lifelight/common/widgets/keys/app_dialog_bg_key.dart';
import 'package:lifelight/gen/assets.gen.dart';

/// The decorative notched frame behind selectable cards (Figma `DialogBg`).
///
/// Not interactive and carries no content of its own — the notched border is
/// boolean-op geometry in Figma, so it ships as an exported SVG per state
/// rather than being rebuilt with [BoxDecoration]. Stretches to fill whatever
/// bounded space its parent gives it.
class AppDialogBg extends StatelessWidget {
  const AppDialogBg({required this.active, super.key});

  /// Selected state: warm fill with the bronze border, versus the muted
  /// resting frame.
  final bool active;

  @override
  Widget build(BuildContext context) {
    final asset = active
        ? Assets.images.imageDialogBgActive
        : Assets.images.imageDialogBgDeactive;
    return SizedBox.expand(
      child: asset.svg(key: AppDialogBgKey.frame, fit: BoxFit.fill),
    );
  }
}
