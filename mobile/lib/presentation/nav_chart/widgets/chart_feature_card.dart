import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_typography.dart';
import 'package:lifelight/gen/assets.gen.dart';

/// One of the Chart tab's entry cards (Figma `Frame 1000004508` Rectification
/// and `Frame 1000004509` Synastry): a notched `DialogBg` frame, a title and
/// subtitle on the leading side, and artwork the card clips on the trailing
/// side.
class ChartFeatureCard extends StatelessWidget {
  const ChartFeatureCard({
    required this.title,
    required this.subtitle,
    required this.artwork,
    this.titleKey,
    this.subtitleKey,
    this.onTap,
    super.key,
  });

  final String title;
  final String subtitle;

  /// A [Positioned] artwork layer. Figma lets it overhang the frame, and the
  /// card's `CardBg` clips it to the card's bounds.
  final Widget artwork;

  final Key? titleKey;
  final Key? subtitleKey;

  /// Null while the card cannot be tapped, which also dims it.
  final VoidCallback? onTap;

  /// Dim applied while the card cannot be tapped.
  static const _disabledOpacity = 0.5;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final body = context.textTheme.body;

    return Semantics(
      button: true,
      enabled: onTap != null,
      child: Opacity(
        opacity: onTap == null ? _disabledOpacity : 1,
        child: GestureDetector(
          onTap: onTap,
          behavior: HitTestBehavior.opaque,
          child: ClipRect(
            child: Stack(
              children: [
                Positioned.fill(
                  child: Assets.images.chart.imageChartCardBg.svg(
                    fit: BoxFit.fill,
                  ),
                ),
                artwork,
                ConstrainedBox(
                  constraints: BoxConstraints(
                    minWidth: double.infinity,
                    minHeight: 87.h,
                  ),
                  child: Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: 16.w,
                      vertical: 20.h,
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          title,
                          key: titleKey,
                          style: body.text3Intrinsic.semibold.copyWith(
                            color: colors.text.yellow.primary,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        SizedBox(height: 2.h),
                        Text(
                          subtitle,
                          key: subtitleKey,
                          style: body.text5Intrinsic128.copyWith(
                            color: colors.text.base.white,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
