import 'package:flutter/material.dart';
import 'package:lifelight/common/widgets/keys/app_btn_bg_key.dart';
import 'package:lifelight/gen/assets.gen.dart';

/// The decorative double-ring background frame (Figma `BtnBg`). Not
/// interactive; stretches to fill whatever bounded space its parent gives
/// it, matching the Figma frame's `LEFT_RIGHT`/`TOP_BOTTOM` constraints.
class AppBtnBg extends StatelessWidget {
  const AppBtnBg({super.key});

  @override
  Widget build(BuildContext context) => SizedBox.expand(
    child: Assets.images.imageBtnBg.svg(
      key: AppBtnBgKey.background,
      fit: BoxFit.fill,
    ),
  );
}
