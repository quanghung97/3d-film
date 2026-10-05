import 'package:flutter/material.dart';
import 'package:lifelight/common/widgets/keys/app_btn_bg_key.dart';
import 'package:lifelight/gen/assets.gen.dart';

/// The decorative double-ring background frame (Figma `BtnBg`). Not
/// interactive; stretches to fill whatever bounded space its parent gives
/// it, matching the Figma frame's `LEFT_RIGHT`/`TOP_BOTTOM` constraints.
class AppBtnBg extends StatelessWidget {
  const AppBtnBg({this.isDark = false, super.key});

  /// Whether to paint the dark variant (Figma `2174:29720`: a `#363636 ->
  /// #161616` fill under the same `#D2BFA1` rings) instead of the light
  /// parchment one.
  final bool isDark;

  @override
  Widget build(BuildContext context) => SizedBox.expand(
    child: (isDark ? Assets.images.imageBtnBgDark : Assets.images.imageBtnBg)
        .svg(key: AppBtnBgKey.background, fit: BoxFit.fill),
  );
}
