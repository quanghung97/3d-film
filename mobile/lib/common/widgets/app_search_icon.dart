import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/common/widgets/keys/app_search_icon_key.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/gen/assets.gen.dart';

/// The search glyph (Figma `search`), tinted with [AppIconColors.secondary].
class AppSearchIcon extends StatelessWidget {
  const AppSearchIcon({this.size = 16, super.key});

  final double size;

  @override
  Widget build(BuildContext context) => Assets.icons.iconSearch.svg(
    key: AppSearchIconKey.icon,
    width: size.r,
    height: size.r,
    colorFilter: ColorFilter.mode(
      context.appColors.icon.secondary,
      BlendMode.srcIn,
    ),
  );
}
