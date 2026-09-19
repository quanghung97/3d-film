import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_gradients.dart';
import 'package:lifelight/core/theme/app_typography.dart';
import 'package:lifelight/domain/notification/entities/notification_entity.dart';
import 'package:lifelight/gen/assets.gen.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/notification/keys/notification_key.dart';
import 'package:lifelight/presentation/notification/widgets/notification_turn_timestamp_mapper.dart';

/// Figma's notification-center treatment for one in-app notification.
///
/// Component set `1093:12084`: the unread variant (`1093:12046`) shows a dot
/// and a two-line preview, the opened variant (`1093:12083`) drops the dot and
/// shows three lines.
class NotificationCard extends StatelessWidget {
  const NotificationCard({
    required this.notification,
    required this.onTap,
    super.key,
  });

  final NotificationEntity notification;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final unread = notification.readAt == null;
    final preview = notification.body.trim();
    final l10n = AppLocalizations.of(context)!;
    final metadata = unread
        ? l10n.notificationNew
        : NotificationTurnTimestampMapper.fromTimestamp(
            notification.createdAt,
            l10n,
          );
    final textColors = context.appColors.text;
    final body = context.textTheme.body;

    return Semantics(
      button: true,
      label: notification.title,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          key: NotificationKey.turnItem(notification.id),
          onTap: onTap,
          child: Container(
            decoration: BoxDecoration(
              gradient: AppGradients.subtleCardBorder,
              borderRadius: BorderRadius.circular(2.r),
              boxShadow: [
                BoxShadow(
                  color: textColors.yellow.primary.withValues(alpha: 0.12),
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
                      // Figma ships two distinct images: a sealed envelope for
                      // the unread variant and opened artwork for the read one.
                      // Neither contains the dot — it is drawn below.
                      (unread
                              ? Assets.images.notificationEnvelopeSealed
                              : Assets.images.notificationEnvelopeOpened)
                          .image(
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
                            key: NotificationKey.turnUnreadDot(notification.id),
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
                                notification.title,
                                key: NotificationKey.turnTitle(
                                  notification.id,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: body.text4Medium.copyWith(
                                  color: textColors.yellow.primary,
                                ),
                              ),
                            ),
                            SizedBox(width: 8.w),
                            Text(
                              metadata,
                              key: NotificationKey.turnMetadata(
                                notification.id,
                              ),
                              style: body.text5Intrinsic.copyWith(
                                color: textColors.muted,
                              ),
                            ),
                          ],
                        ),
                        if (preview.isNotEmpty) ...[
                          SizedBox(height: 2.h),
                          Text(
                            preview,
                            key: NotificationKey.turnPreview(notification.id),
                            maxLines: unread ? 2 : 3,
                            overflow: TextOverflow.ellipsis,
                            style: body.text5Intrinsic.copyWith(
                              color: textColors.base.whiteSecondary,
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
