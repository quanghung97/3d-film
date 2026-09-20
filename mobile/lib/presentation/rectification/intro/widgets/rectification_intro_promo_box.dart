import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_radius.dart';
import 'package:lifelight/core/theme/app_spacing.dart';
import 'package:lifelight/core/theme/app_typography.dart';
import 'package:lifelight/gen/assets.gen.dart';

/// Promo strip that highlights the first free rectification session.
class RectificationIntroPromoBox extends StatelessWidget {
  const RectificationIntroPromoBox({required this.text, super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.surface.overlay,
        borderRadius: BorderRadius.circular(AppRadius.xs),
        border: Border.all(
          color: const Color(0xFFE5C185).withValues(alpha: 0.15),
        ),
      ),
      child: Padding(
        padding: EdgeInsets.all(AppSpacing.md),
        child: Row(
          children: [
            Assets.icons.iconRectificationPromo.svg(width: 16.r, height: 16.r),
            SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Text(
                text,
                textAlign: TextAlign.center,
                style: context.textTheme.body.text4Medium.copyWith(
                  color: colors.text.yellow.primary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
