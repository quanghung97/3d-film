import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/common/widgets/app_dialog_bg.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_spacing.dart';
import 'package:lifelight/core/theme/app_typography.dart';
import 'package:lifelight/presentation/nav_home/keys/home_key.dart';

/// One transit row on Home (Figma `847:8514` → `Frame 20`/`21`/`22`).
///
/// The parchment frame with its notched corners is the shared `CardBg`
/// component, so it ships as [AppCardBg] behind the copy rather than being
/// rebuilt with [BoxDecoration].
class HomeTransitCard extends StatelessWidget {
  const HomeTransitCard({
    required this.transitId,
    required this.title,
    required this.subtitle,
    required this.timing,
    super.key,
  });

  /// Stable identifier distinguishing this card from its siblings.
  final String transitId;

  /// The transit headline, e.g. "Moon in Rohini".
  final String title;

  /// The interpretation line under the headline.
  final String subtitle;

  /// The trailing window, e.g. "Active next 14h".
  final String timing;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final body = context.textTheme.body;

    return Stack(
      key: HomeKey.transitCard(transitId),
      children: [
        const Positioned.fill(child: AppCardBg(isActive: true)),
        Padding(
          padding: EdgeInsets.symmetric(
            horizontal: AppSpacing.lg,
            vertical: 20.h,
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      title,
                      key: HomeKey.transitCardTitle(transitId),
                      style: body.text3.semibold.copyWith(
                        color: colors.text.onPrimary,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    SizedBox(height: 2.h),
                    Text(
                      subtitle,
                      key: HomeKey.transitCardSubtitle(transitId),
                      style: body.text4.copyWith(color: colors.text.muted),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              SizedBox(width: AppSpacing.md),
              // Figma sizes this column to its own copy ("Active next 14h"
              // wraps onto two lines inside 66px) rather than sharing the row.
              ConstrainedBox(
                constraints: BoxConstraints(maxWidth: 70.w),
                child: Text(
                  timing,
                  key: HomeKey.transitCardTiming(transitId),
                  style: body.text5.copyWith(color: colors.text.muted),
                  textAlign: TextAlign.right,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
