import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/core/theme/app_colors.dart';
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
            notification.sentAt ?? notification.createdAt,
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
          // The card fill is hidden in Figma; a bottom stroke separates rows.
          // Painted by a DecoratedBox so, like Figma's inside stroke, it does
          // not add to the row's padding.
          child: DecoratedBox(
            key: NotificationKey.turnDivider(notification.id),
            decoration: BoxDecoration(
              border: Border(
                bottom: BorderSide(
                  color: context.appColors.stroke.strokeColor3,
                  width: unread ? 1.5 : 1,
                ),
              ),
            ),
            child: Padding(
              padding: EdgeInsets.fromLTRB(12.w, 16.h, 12.w, 24.h),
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
                            key: NotificationKey.turnEnvelope(notification.id),
                            width: 36.w,
                            height: unread ? 28.86.h : 28.h,
                            fit: unread ? BoxFit.cover : BoxFit.fill,
                            excludeFromSemantics: true,
                          ),
                      if (unread)
                        Positioned(
                          top: -2.568.h,
                          right: 3.w,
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
                                key: NotificationKey.turnTitle(notification.id),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: body.text4Medium.copyWith(
                                  color: textColors.yellow.primary,
                                ),
                              ),
                            ),
                            SizedBox(width: 10.w),
                            Text(
                              metadata,
                              key: NotificationKey.turnMetadata(
                                notification.id,
                              ),
                              style: body.text5Intrinsic.copyWith(
                                color: textColors.base.whiteSecondary,
                              ),
                            ),
                          ],
                        ),
                        if (preview.isNotEmpty) ...[
                          SizedBox(height: 4.h),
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
