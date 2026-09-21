import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/common/widgets/keys/app_lifemap_cta_key.dart';
import 'package:lifelight/common/widgets/lifemap_cta/app_astrology_mode.dart';
import 'package:lifelight/common/widgets/lifemap_cta/widgets/app_lifemap_cta_illustration.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_gradients.dart';
import 'package:lifelight/core/theme/app_radius.dart';
import 'package:lifelight/core/theme/app_spacing.dart';
import 'package:lifelight/core/theme/app_typography.dart';

export 'app_astrology_mode.dart';

/// The life-map / rectification call-to-action card (Figma `lifemap-cta-vedic`
/// and `western-mode`).
///
/// Both Figma variants are the same card shell — gradient fill, gradient
/// border, warm drop shadow — differing only in illustration, so [mode]
/// selects the artwork rather than there being two widgets. Passing a
/// [subtitle] gives the taller two-line "rectification" form.
class AppLifemapCta extends StatelessWidget {
  const AppLifemapCta({
    required this.title,
    this.subtitle,
    this.mode = AppAstrologyMode.vedic,
    this.onTap,
    super.key,
  });

  final String title;
  final String? subtitle;
  final AppAstrologyMode mode;
  final VoidCallback? onTap;

  /// Dim applied while the card cannot be tapped.
  static const _disabledOpacity = 0.5;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final typography = AppTypography.of(context);
    final borderRadius = BorderRadius.circular(AppRadius.xxs);
    final isWestern = mode == AppAstrologyMode.western;

    return Opacity(
      // A null [onTap] already swallows the gesture; dimming makes that
      // refusal visible instead of leaving the card looking tappable.
      opacity: onTap == null ? _disabledOpacity : 1,
      child: GestureDetector(
        key: AppLifemapCtaKey.card,
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: DecoratedBox(
          decoration: BoxDecoration(
            gradient: AppGradients.subtleCardBorder,
            borderRadius: borderRadius,
            boxShadow: [
              BoxShadow(
                color: colors.border.strong.withValues(alpha: 0.12),
                blurRadius: 20,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          // The gradient border is painted by the parent; this inset reveals it.
          child: Padding(
            padding: EdgeInsets.all(1.5.r),
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: AppGradients.ctaCardBackground,
                borderRadius: borderRadius,
              ),
              child: Stack(
                // The western artwork extends past the card on purpose.
                clipBehavior: Clip.none,
                children: [
                  Padding(
                    padding: EdgeInsets.fromLTRB(
                      isWestern ? 73.r : AppSpacing.lg,
                      AppSpacing.lg,
                      AppSpacing.lg,
                      AppSpacing.lg,
                    ),
                    child: Row(
                      children: [
                        if (!isWestern) ...[
                          AppLifemapCtaIllustration(mode: mode),
                          SizedBox(width: AppSpacing.lg),
                        ],
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                title,
                                key: AppLifemapCtaKey.title,
                                style: typography.title.medium.copyWith(
                                  color: colors.text.accent,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              if (subtitle != null) ...[
                                SizedBox(height: 2.h),
                                Text(
                                  subtitle!,
                                  key: AppLifemapCtaKey.subtitle,
                                  style: typography.body.compact.medium
                                      .copyWith(color: colors.text.onOverlay),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ],
                          ),
                        ),
                        SizedBox(width: AppSpacing.sm),
                        Icon(
                          Icons.chevron_right,
                          size: 20.r,
                          color: colors.border.strong,
                        ),
                      ],
                    ),
                  ),
                  if (isWestern)
                    Positioned(
                      left: AppSpacing.sm,
                      top: -13.h,
                      bottom: -10.h,
                      child: AppLifemapCtaIllustration(mode: mode),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
