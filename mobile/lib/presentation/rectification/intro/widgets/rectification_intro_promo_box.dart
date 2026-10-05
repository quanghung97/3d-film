import 'package:flutter/material.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_typography.dart';

/// The first-session-free line under Screen E1's Start button (Figma
/// `2174:24797`).
///
/// The earlier design framed this as a bordered box with a leading glyph;
/// `2174:24795 bottom-cta` holds a bare centred caption instead, so the frame
/// and icon are gone while the key and copy stay.
class RectificationIntroPromoBox extends StatelessWidget {
  const RectificationIntroPromoBox({required this.text, super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      textAlign: TextAlign.center,
      style: context.textTheme.body.text5Intrinsic128.copyWith(
        color: context.appColors.text.yellow.primary,
      ),
    );
  }
}
