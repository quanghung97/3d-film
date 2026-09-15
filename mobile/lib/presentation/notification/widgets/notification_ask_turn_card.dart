import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_gradients.dart';
import 'package:lifelight/core/theme/app_typography.dart';
import 'package:lifelight/domain/ask/entities/ask_turn_entity.dart';
import 'package:lifelight/gen/assets.gen.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/notification/keys/notification_key.dart';
import 'package:lifelight/presentation/notification/widgets/notification_turn_timestamp_mapper.dart';

/// Figma's notification-center treatment for an Ask letter.
class NotificationAskTurnCard extends StatelessWidget {
  const NotificationAskTurnCard({
    required this.turn,
    required this.onTap,
    super.key,
  });

  final AskTurnEntity turn;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final unread = turn.envelopeOpenedAt == null;
    final preview = turn.answer?.trim();
    final l10n = AppLocalizations.of(context)!;
    final metadata = unread
        ? l10n.notificationNew
        : NotificationTurnTimestampMapper.fromTimestamp(turn.createdAt, l10n);

    return Semantics(
      button: true,
      label: turn.question,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          key: NotificationKey.turnItem(turn.id),
          onTap: onTap,
          child: Container(
            decoration: BoxDecoration(
              gradient: AppGradients.subtleCardBorder,
              borderRadius: BorderRadius.circular(2.r),
              boxShadow: [
                BoxShadow(
                  color: context.appColors.text.yellow.primary.withValues(
                    alpha: 0.12,
                  ),
                  blurRadius: 20.r,
                  offset: Offset(0, 8.h),
                ),
              ],
            ),
            padding: EdgeInsets.all(1.5.r),
            child: Container(
              decoration: BoxDecoration(
                gradient: AppGradients.ctaCardBackground,
                borderRadius: BorderRadius.circular(.5.r),
              ),
              padding: EdgeInsets.all(18.5.r),
              child: Row(
                children: [
                  Stack(
                    clipBehavior: Clip.none,
                    children: [
                      Assets.images.notificationEnvelope.image(
                        width: 36.w,
                        height: 29.h,
                        fit: BoxFit.contain,
                        excludeFromSemantics: true,
                      ),
                      if (unread)
                        Positioned(
                          top: -2.r,
                          right: 2.r,
                          child: Container(
                            key: NotificationKey.turnUnreadDot(turn.id),
                            width: 6.r,
                            height: 6.r,
                            decoration: BoxDecoration(
                              color: context.appColors.status.error,
                              shape: BoxShape.circle,
                            ),
                          ),
                        ),
                    ],
                  ),
                  SizedBox(width: 8.w),
                  Expanded(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                turn.question,
                                key: NotificationKey.turnTitle(turn.id),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: context.textTheme.body.text4Medium
                                    .copyWith(
                                      color:
                                          context.appColors.text.yellow.primary,
                                    ),
                              ),
                            ),
                            SizedBox(width: 8.w),
                            Text(
                              metadata,
                              key: NotificationKey.turnMetadata(turn.id),
                              style: context.textTheme.body.text5Intrinsic
                                  .copyWith(
                                    color: context.appColors.text.muted,
                                  ),
                            ),
                          ],
                        ),
                        if (preview != null && preview.isNotEmpty) ...[
                          SizedBox(height: 2.h),
                          Text(
                            preview,
                            key: NotificationKey.turnPreview(turn.id),
                            maxLines: unread ? 2 : 3,
                            overflow: TextOverflow.ellipsis,
                            style: context.textTheme.body.text5Intrinsic
                                .copyWith(
                                  color: context
                                      .appColors
                                      .text
                                      .base
                                      .whiteSecondary,
                                ),
                          ),
                        ],
                      ],
                    ),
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
