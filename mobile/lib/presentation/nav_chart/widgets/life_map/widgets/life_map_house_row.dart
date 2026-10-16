import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/common/widgets/shimmer/app_shimmer.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_typography.dart';
import 'package:lifelight/domain/astrology/entities/zodiac_sign.dart';
import 'package:lifelight/presentation/nav_chart/widgets/life_map/life_map_house_detail_content.dart';
import 'package:lifelight/presentation/nav_chart/keys/chart_key.dart';

/// One row in the Life Map house table (Figma `Row` `2174:27254`).
class LifeMapHouseRow extends StatelessWidget {
  const LifeMapHouseRow({
    required this.number,
    required this.label,
    required this.name,
    required this.meaning,
    required this.isFirst,
    this.sign,
    this.signLabel,
    this.sourceIndex,
    this.onTap,
    super.key,
  });

  /// Original house number, used for normal rows' test keys.
  final int? number;

  /// Original source position disambiguating missing or duplicate house numbers.
  final int? sourceIndex;

  /// Selects this house when its owner supplies an action.
  final VoidCallback? onTap;

  /// Localized house-number label.
  final String label;

  /// Backend-derived house title or sign label.
  final String name;

  /// Backend-derived free-form house meaning.
  final String meaning;

  /// Whether this is the first row, which Figma draws without a top rule.
  final bool isFirst;

  /// The house's real zodiac sign; null (or unknown) draws no glyph.
  final ZodiacSign? sign;

  /// Localized sign name announced for the glyph.
  final String? signLabel;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final body = context.textTheme.body;
    final primaryStyle = body.text5Intrinsic128.copyWith(
      color: colors.text.base.white,
    );
    final secondaryStyle = body.text5Intrinsic128.copyWith(
      color: colors.text.base.white,
    );

    final rowKey = ChartKey.lifeMapHouse(number, sourceIndex: sourceIndex);
    final row = _HouseRowFrame(
      frameKey: onTap == null ? rowKey : null,
      isFirst: isFirst,
      // Figma's house and name text is auto-width and runs into its cell's
      // 24pt trailing padding, so only the column width wraps it; the
      // fixed-width themes text does respect that padding.
      house: Text(label, style: primaryStyle),
      zodiac:
          sign?.lifeMapIconAsset?.svg(
            key: ChartKey.lifeMapHouseZodiac(number, sourceIndex: sourceIndex),
            width: 40.r,
            height: 40.r,
            semanticsLabel: signLabel,
          ) ??
          const SizedBox.shrink(),
      name: Text(
        name,
        key: ChartKey.lifeMapHouseName(number, sourceIndex: sourceIndex),
        style: primaryStyle,
      ),
      meaning: Text(
        meaning,
        key: ChartKey.lifeMapHouseThemes(number, sourceIndex: sourceIndex),
        style: secondaryStyle,
      ),
    );
    if (onTap == null) return row;

    return Semantics(
      button: true,
      child: GestureDetector(
        key: rowKey,
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: row,
      ),
    );
  }
}

/// A house row standing in for one that has not loaded (no Figma): the
/// row's own frame and rule, with shimmering bars on the lines where the
/// house, its name and a two-line meaning land.
class LifeMapHouseRowPlaceholder extends StatelessWidget {
  const LifeMapHouseRowPlaceholder({required this.isFirst, super.key});

  /// Whether this is the first row, which Figma draws without a top rule.
  final bool isFirst;

  @override
  Widget build(BuildContext context) {
    final white = context.appColors.text.base.white;

    return _HouseRowFrame(
      isFirst: isFirst,
      // Only the bars shimmer: the rule keeps its own faint colour.
      wrapCells: (cells) => AppShimmerV2(
        baseColor: white.withValues(alpha: 0.08),
        highlightColor: white.withValues(alpha: 0.24),
        child: cells,
      ),
      house: const _LineBar(width: 44),
      zodiac: const SizedBox.shrink(),
      name: const _LineBar(width: 72),
      meaning: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [_LineBar(), _LineBar(width: 84)],
      ),
    );
  }
}

/// The row's frame — its 46pt floor, top rule, padding and three columns —
/// shared by the row and its placeholder so the two line up exactly.
class _HouseRowFrame extends StatelessWidget {
  const _HouseRowFrame({
    required this.isFirst,
    required this.house,
    required this.zodiac,
    required this.name,
    required this.meaning,
    this.wrapCells,
    this.frameKey,
  });

  final bool isFirst;
  final Widget house;

  /// The fixed-width glyph slot, kept empty when the sign is unknown.
  final Widget zodiac;
  final Widget name;
  final Widget meaning;

  /// Wraps the three columns together, inside the padding and rule.
  final Widget Function(Widget cells)? wrapCells;
  final Key? frameKey;

  @override
  Widget build(BuildContext context) {
    final cells = Row(
      children: [
        Expanded(flex: 20, child: house),
        SizedBox(
          width: 50.r,
          child: Align(alignment: Alignment.centerLeft, child: zodiac),
        ),
        Expanded(
          flex: 35,
          child: Padding(
            padding: .only(top: 4.h),
            child: name,
          ),
        ),
        Expanded(
          flex: 45,
          child: Padding(
            padding: EdgeInsets.only(right: 24.w),
            child: meaning,
          ),
        ),
      ],
    );

    return Container(
      key: frameKey,
      // A floor rather than Figma's fixed 46pt, so three-line meanings and
      // large text grow the row instead of clipping. The rule is drawn
      // inside that 46pt, as Figma's INSIDE stroke is.
      constraints: BoxConstraints(minHeight: 46.h),
      decoration: isFirst
          ? null
          : BoxDecoration(
              border: Border(
                top: BorderSide(color: context.appColors.border.faint),
              ),
            ),
      // Two 15.36pt lines plus this padding still fit within the 46pt floor.
      padding: EdgeInsets.symmetric(vertical: 7.h),
      child: wrapCells?.call(cells) ?? cells,
    );
  }
}

/// One placeholder text line: a bar centred in a 15.36pt line box (12pt
/// type at 128%), [width] wide or the column's full width.
class _LineBar extends StatelessWidget {
  const _LineBar({this.width});

  final double? width;

  @override
  Widget build(BuildContext context) {
    final width = this.width;
    return SizedBox(
      height: 15.36.h,
      child: Align(
        alignment: Alignment.centerLeft,
        child: Container(
          width: width == null ? double.infinity : width.w,
          height: 10.h,
          decoration: BoxDecoration(
            // Any opaque fill: the shimmer paints over its shape.
            color: Colors.white,
            borderRadius: BorderRadius.circular(3.r),
          ),
        ),
      ),
    );
  }
}
