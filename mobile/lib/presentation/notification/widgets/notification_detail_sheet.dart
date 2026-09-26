import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/common/widgets/curved_ribbon_caption.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_typography.dart';
import 'package:lifelight/domain/notification/entities/notification_entity.dart';
import 'package:lifelight/gen/assets.gen.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/notification/keys/notification_key.dart';

/// Parchment bottom sheet showing one notification's full text.
///
/// Figma `537:13418`. The sheet is 770 of the design's 844 tall, i.e. the
/// requested 0.9 height factor.
class NotificationDetailSheet extends StatelessWidget {
  const NotificationDetailSheet({required this.notification, super.key});

  /// Fraction of the available height the sheet occupies.
  static const heightFactor = 0.9;

  final NotificationEntity notification;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final textColors = context.appColors.text;
    final body = context.textTheme.body;

    return FractionallySizedBox(
      key: NotificationKey.detailSheet,
      heightFactor: heightFactor,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          //* Sheet Background Section: torn parchment sheet filling the surface.
          Positioned.fill(
            child: Assets.images.notificationDetailParchmentBackground.image(
              fit: BoxFit.fill,
              excludeFromSemantics: true,
            ),
          ),
          SafeArea(
            top: false,
            child: SizedBox.expand(
              child: Column(
                crossAxisAlignment: .start,
                children: [
                  //* Ribbon Banner Section: engraved ribbon carrying the sheet title.
                  Padding(
                    padding: EdgeInsets.fromLTRB(29.w, 57.h, 29.w, 0),
                    child: Center(
                      child: _RibbonBanner(
                        label: l10n.notificationDetailBannerLabel,
                      ),
                    ),
                  ),
                  SizedBox(height: 20.h),
                  Expanded(
                    child: SingleChildScrollView(
                      key: NotificationKey.detailScrollable,
                      physics: const ClampingScrollPhysics(),
                      padding: EdgeInsets.fromLTRB(29.w, 0, 29.w, 32.h),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Center(
                            child: Text(
                              notification.title,
                              key: NotificationKey.detailTitle,
                              style: body.text3Intrinsic.semibold.copyWith(
                                color: textColors.darkBlue.primary,
                              ),
                              textAlign: .center,
                            ),
                          ),
                          SizedBox(height: 24.h),
                          //* Notice Body Section: the notification's full localized text.
                          Text(
                            notification.body,
                            key: NotificationKey.detailBody,
                            style: body.text4Intrinsic.copyWith(
                              color: textColors.darkBlue.primary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          //* Close Section: HexTech badge dismissing the sheet.
          Positioned(
            top: 12.h,
            right: 22.w,
            child: Semantics(
              button: true,
              label: l10n.notificationDetailClose,
              child: GestureDetector(
                key: NotificationKey.detailCloseButton,
                onTap: () => Navigator.of(context).pop(),
                behavior: HitTestBehavior.opaque,
                child: Padding(
                  padding: EdgeInsets.all(6.r),
                  child: Assets.icons.hexTechClose.svg(
                    width: 29.r,
                    height: 29.r,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Ribbon graphic with its title laid along the ribbon's curved writing
/// panel.
///
/// Figma draws the title as a curved `TEXT_PATH` (`537:13674`);
/// [CurvedRibbonCaption] reproduces that curve for a real localized label.
class _RibbonBanner extends StatelessWidget {
  const _RibbonBanner({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return CurvedRibbonCaption(
      key: NotificationKey.detailBanner,
      labelKey: NotificationKey.detailBannerLabel,
      caption: label,
      ribbon: Assets.images.notificationDetailRibbonBanner,
      width: 233.w,
      height: 112.h,
      style: context.textTheme.body.text3Intrinsic.copyWith(
        color: context.appColors.text.darkBlue.primary,
      ),
    );
  }
}
