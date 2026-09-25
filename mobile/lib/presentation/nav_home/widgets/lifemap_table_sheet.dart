import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/common/widgets/curved_ribbon_caption.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_typography.dart';
import 'package:lifelight/gen/assets.gen.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/nav_home/keys/home_key.dart';

/// The chart-house reference table opened from the Home Life Map card.
/// Figma `363:13381` (sheet `1154:11376`, table `377:1662`).
class LifemapTableSheet extends StatelessWidget {
  const LifemapTableSheet({required this.onClose, super.key});

  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.appColors;
    final body = context.textTheme.body;
    final names = [
      l10n.lifeMapHouseName1,
      l10n.lifeMapHouseName2,
      l10n.lifeMapHouseName3,
      l10n.lifeMapHouseName4,
      l10n.lifeMapHouseName5,
      l10n.lifeMapHouseName6,
      l10n.lifeMapHouseName7,
      l10n.lifeMapHouseName8,
      l10n.lifeMapHouseName9,
      l10n.lifeMapHouseName10,
      l10n.lifeMapHouseName11,
      l10n.lifeMapHouseName12,
    ];
    final themes = [
      l10n.lifeMapHouseThemes1,
      l10n.lifeMapHouseThemes2,
      l10n.lifeMapHouseThemes3,
      l10n.lifeMapHouseThemes4,
      l10n.lifeMapHouseThemes5,
      l10n.lifeMapHouseThemes6,
      l10n.lifeMapHouseThemes7,
      l10n.lifeMapHouseThemes8,
      l10n.lifeMapHouseThemes9,
      l10n.lifeMapHouseThemes10,
      l10n.lifeMapHouseThemes11,
      l10n.lifeMapHouseThemes12,
    ];
    return FractionallySizedBox(
      key: HomeKey.lifeMapTableSheet,
      heightFactor: 0.95,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          //* Parchment Section: Figma's torn-paper sheet surface.
          Positioned.fill(
            child: Assets.images.notificationDetailParchmentBackground.image(
              fit: BoxFit.fill,
              excludeFromSemantics: true,
            ),
          ),
          //* House Glossary Section: twelve descriptive rows in three columns.
          Positioned.fill(
            top: 180.h,
            child: SafeArea(
              top: false,
              child: SingleChildScrollView(
                key: HomeKey.lifeMapTableScrollable,
                padding: EdgeInsets.fromLTRB(27.w, 0, 27.w, 40.h),
                child: Column(
                  key: HomeKey.lifeMapTable,
                  children: [
                    for (var index = 0; index < names.length; index++)
                      _HouseRow(
                        number: index + 1,
                        label: l10n.lifeMapHouseNumber(index + 1),
                        name: names[index],
                        themes: themes[index],
                        primaryStyle: body.text5Intrinsic128.copyWith(
                          color: colors.text.darkBlue.primary,
                        ),
                        secondaryStyle: body.text5Intrinsic128.copyWith(
                          color: colors.text.muted,
                        ),
                        borderColor: colors.border.strong,
                      ),
                  ],
                ),
              ),
            ),
          ),
          //* Title Ribbon Section: a localized caption on the existing curved banner.
          Positioned(
            top: 65.h,
            left: 0,
            right: 0,
            child: Center(
              child: CurvedRibbonCaption(
                key: HomeKey.lifeMapTableBanner,
                caption: l10n.lifeMapTableTitle,
                ribbon: Assets.images.notificationDetailRibbonBanner,
                width: 233.w,
                height: 112.h,
                style: body.text2.medium.copyWith(
                  color: colors.text.darkBlue.primary,
                ),
              ),
            ),
          ),
          //* Close Section: the HexTech badge remains above scrolling content.
          Positioned(
            top: 12.h,
            right: 22.w,
            child: Semantics(
              button: true,
              label: l10n.lifeMapTableClose,
              child: GestureDetector(
                key: HomeKey.lifeMapTableClose,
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

class _HouseRow extends StatelessWidget {
  const _HouseRow({
    required this.number,
    required this.label,
    required this.name,
    required this.themes,
    required this.primaryStyle,
    required this.secondaryStyle,
    required this.borderColor,
  });

  final int number;
  final String label;
  final String name;
  final String themes;
  final TextStyle primaryStyle;
  final TextStyle secondaryStyle;
  final Color borderColor;

  @override
  Widget build(BuildContext context) => Container(
    key: HomeKey.lifeMapHouse(number),
    constraints: BoxConstraints(minHeight: 48.h),
    decoration: number == 12
        ? null
        : BoxDecoration(
            border: Border(bottom: BorderSide(color: borderColor)),
          ),
    child: Padding(
      padding: EdgeInsets.symmetric(vertical: 8.h),
      child: Row(
        children: [
          Expanded(flex: 20, child: Text(label, style: primaryStyle.medium)),
          Expanded(
            flex: 35,
            child: Text(
              name,
              key: HomeKey.lifeMapHouseName(number),
              style: primaryStyle.medium,
            ),
          ),
          Expanded(
            flex: 45,
            child: Text(
              themes,
              key: HomeKey.lifeMapHouseThemes(number),
              style: secondaryStyle.medium,
            ),
          ),
        ],
      ),
    ),
  );
}
