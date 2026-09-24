import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_spacing.dart';
import 'package:lifelight/core/theme/app_theme_assets.dart';
import 'package:lifelight/core/theme/app_typography.dart';
import 'package:lifelight/domain/transit/entities/transit_aspect.dart';
import 'package:lifelight/domain/transit/entities/transit_event.dart';
import 'package:lifelight/domain/transit/entities/western_equivalent_aspect_type.dart';
import 'package:lifelight/domain/astrology/entities/astrology_mode.dart';
import 'package:lifelight/gen/assets.gen.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/nav_home/keys/home_key.dart';
import 'package:lifelight/presentation/nav_home/widgets/transit_detail_reading.dart';

/// Detail of the event or Drishti aspect tapped on Home. Figma `1154:11364`
/// defines the parchment/close shell only; the copy is localized from the
/// selected typed Home-feed row rather than claiming a text layout in Figma.
class TransitDetailBottomSheet extends StatelessWidget {
  const TransitDetailBottomSheet({
    required this.title,
    required this.summary,
    required this.timing,
    required this.onClose,
    this.event,
    this.aspect,
    super.key,
  }) : assert(
         (event == null) != (aspect == null),
         'Supply exactly one transit event or aspect',
       );

  final TransitEvent? event;
  final TransitAspect? aspect;
  final String title;
  final String summary;
  final String timing;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final mode = context.appThemeAssets.mode;
    final colors = context.appColors;
    final body = context.textTheme.body;
    final transitEvent = event;
    final transitAspect = aspect;
    final reading = transitEvent != null
        ? transitEvent.detailInterpretation(l10n, mode)
        : transitAspect!.detailInterpretation(
            l10n,
            mode,
            locale: Localizations.localeOf(context),
          );

    return FractionallySizedBox(
      key: HomeKey.transitDetailSheet,
      heightFactor: 0.9,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          //* Parchment Section: the torn-paper surface of Figma `1154:11364`.
          Positioned.fill(
            child: Assets.images.notificationDetailParchmentBackground.image(
              fit: BoxFit.fill,
              excludeFromSemantics: true,
            ),
          ),
          SafeArea(
            top: false,
            child: SingleChildScrollView(
              key: HomeKey.transitDetailScrollable,
              padding: EdgeInsets.fromLTRB(32.w, 64.h, 32.w, 40.h),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  //* Transit Heading Section: identify the selected Home row.
                  Text(
                    title,
                    key: HomeKey.transitDetailTitle,
                    style: body.text1.semibold.copyWith(
                      color: colors.text.darkBlue.primary,
                    ),
                  ),
                  SizedBox(height: AppSpacing.sm),
                  Text(
                    timing,
                    key: HomeKey.transitDetailTiming,
                    style: body.text5Intrinsic.copyWith(
                      color: colors.text.muted,
                    ),
                  ),
                  SizedBox(height: AppSpacing.xl),
                  //* Observed Transit Section: facts carried by the feed.
                  Text(
                    summary,
                    key: HomeKey.transitDetailSummary,
                    style: body.text3Intrinsic.copyWith(
                      color: colors.text.darkBlue.primary,
                    ),
                  ),
                  SizedBox(height: AppSpacing.xl),
                  Divider(color: colors.border.secondary),
                  SizedBox(height: AppSpacing.xl),
                  //* Interpretation Section: conditional localized reading.
                  Text(
                    l10n.transitDetailReadingLabel,
                    style: body.text3.semibold.copyWith(
                      color: colors.text.darkBlue.primary,
                    ),
                  ),
                  SizedBox(height: AppSpacing.md),
                  Text(
                    reading,
                    key: HomeKey.transitDetailInterpretation,
                    style: body.text4Intrinsic.copyWith(
                      color: colors.text.darkBlue.primary,
                    ),
                  ),
                  SizedBox(height: AppSpacing.xl),
                  //* Guidance Section: reflective, non-predictive next step.
                  Text(
                    l10n.transitDetailGuidanceLabel,
                    style: body.text3.semibold.copyWith(
                      color: colors.text.darkBlue.primary,
                    ),
                  ),
                  SizedBox(height: AppSpacing.md),
                  Text(
                    transitEvent != null
                        ? transitEvent.detailGuidance(l10n, mode)
                        : transitAspect!.detailGuidance(l10n, mode),
                    key: HomeKey.transitDetailGuidance,
                    style: body.text4Intrinsic.copyWith(
                      color: colors.text.darkBlue.primary,
                    ),
                  ),
                  if (transitAspect != null &&
                      mode == AstrologyMode.western &&
                      transitAspect.westernEquivalentAspectType !=
                          WesternEquivalentAspectType.unknown) ...[
                    SizedBox(height: AppSpacing.xl),
                    Text(
                      l10n.transitDetailAspectMethodNote,
                      key: HomeKey.transitDetailMethodNote,
                      style: body.text5Intrinsic.copyWith(
                        color: colors.text.muted,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
          //* Close Section: existing HexTech badge from the Figma instance.
          Positioned(
            top: 12.h,
            right: 22.w,
            child: Semantics(
              button: true,
              label: l10n.transitDetailClose,
              child: GestureDetector(
                key: HomeKey.transitDetailClose,
                behavior: HitTestBehavior.opaque,
                onTap: onClose,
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
