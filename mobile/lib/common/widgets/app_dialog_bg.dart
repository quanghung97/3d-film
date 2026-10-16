import 'package:flutter/material.dart';
import 'package:lifelight/common/widgets/keys/app_card_bg_key.dart';
import 'package:lifelight/common/widgets/keys/app_dialog_bg_key.dart';
import 'package:lifelight/common/widgets/shimmer/app_shimmer.dart';
import 'package:lifelight/gen/assets.gen.dart';

/// The decorative notched dialog frame from Figma's `DialogBg` component set.
///
/// The component has normal and lighter variants. It is not interactive and
/// carries no content of its own, so the boolean-op geometry ships as an
/// exported SVG rather than being rebuilt with [BoxDecoration]. Its middle
/// section stretches to fill the available height while the notched corners
/// remain at their design size.
class AppDialogBg extends StatelessWidget {
  const AppDialogBg({
    this.isSynastry = false,
    this.isLighter = false,
    this.isDark = false,
    this.isDarkSynastry = false,
    super.key,
  });

  /// Whether to render the lighter variant instead of the normal variant.
  final bool isLighter;
  final bool isSynastry;
  final bool isDark;

  /// Whether to render the dark Synastry variant (Figma `2174:29917`): the
  /// `#363636 -> #161616` fill inside the same `#D2BFA1` notched border the
  /// light [isSynastry] frame uses.
  final bool isDarkSynastry;

  @override
  Widget build(BuildContext context) {
    final asset = isDarkSynastry
        ? Assets.images.dialogBgDarkSynastry
        : isDark
        ? Assets.images.dialogBgDark
        : isSynastry
        ? Assets.images.dialogBgSynastry
        : isLighter
        ? Assets.images.imageDialogBgLighter
        : Assets.images.dialogBgDefault;
    return SizedBox.expand(
      key: AppDialogBgKey.surface,
      child: _ResizableSvgFrame(
        asset: asset,
        sourceHeight: isLighter
            ? 307
            : isDarkSynastry
            ? 332
            : 392,
      ),
    );
  }
}

class _ResizableSvgFrame extends StatelessWidget {
  const _ResizableSvgFrame({required this.asset, required this.sourceHeight});

  static const _sliceHeight = 16.0;

  final SvgGenImage asset;
  final double sourceHeight;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final height = constraints.maxHeight;

        if (!height.isFinite || height <= _sliceHeight * 2) {
          return asset.svg(key: AppDialogBgKey.frame, fit: BoxFit.fill);
        }

        // Stretch only the source's straight-sided interior. Scaling the whole
        // frame to the target height would pull its notches into this slice.
        final middleScale =
            (height - _sliceHeight * 2) / (sourceHeight - _sliceHeight * 2);
        final middleSvgHeight = sourceHeight * middleScale;

        return Stack(
          fit: StackFit.expand,
          children: [
            Positioned(
              top: _sliceHeight,
              left: 0,
              right: 0,
              bottom: _sliceHeight,
              child: ClipRect(
                key: AppDialogBgKey.middleSlice,
                child: OverflowBox(
                  alignment: Alignment.topCenter,
                  minWidth: width,
                  maxWidth: width,
                  minHeight: middleSvgHeight,
                  maxHeight: middleSvgHeight,
                  child: Transform.translate(
                    offset: Offset(0, -_sliceHeight * middleScale),
                    child: asset.svg(
                      key: AppDialogBgKey.frame,
                      width: width,
                      height: middleSvgHeight,
                      fit: BoxFit.fill,
                    ),
                  ),
                ),
              ),
            ),
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              height: _sliceHeight,
              child: ClipRect(
                key: AppDialogBgKey.topSlice,
                child: OverflowBox(
                  alignment: Alignment.topCenter,
                  minWidth: width,
                  maxWidth: width,
                  minHeight: sourceHeight,
                  maxHeight: sourceHeight,
                  child: asset.svg(
                    width: width,
                    height: sourceHeight,
                    fit: BoxFit.fill,
                  ),
                ),
              ),
            ),
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              height: _sliceHeight,
              child: ClipRect(
                key: AppDialogBgKey.bottomSlice,
                child: OverflowBox(
                  alignment: Alignment.topCenter,
                  minWidth: width,
                  maxWidth: width,
                  minHeight: sourceHeight,
                  maxHeight: sourceHeight,
                  child: Transform.translate(
                    offset: Offset(0, -(sourceHeight - _sliceHeight)),
                    child: asset.svg(
                      width: width,
                      height: sourceHeight,
                      fit: BoxFit.fill,
                    ),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

/// The decorative card frame from Figma's `Card-select` component set.
///
/// The card has active and deactive variants and stretches to fill whatever
/// bounded space its parent gives it.
class AppCardBg extends StatelessWidget {
  const AppCardBg({
    this.isActive = true,
    this.isDark = false,
    this.frameKey,
    this.frameAsset,
    this.shimmer = false,
    super.key,
  });

  /// Whether to render the active variant; false renders the deactive variant.
  final bool isActive;

  /// Optional key for the rendered frame when multiple cards are visible.
  final Key? frameKey;

  /// A resolved design variant with a different native frame geometry.
  final SvgGenImage? frameAsset;

  /// Whether to apply shimmer to the card background.
  ///
  /// Requires an [AppShimmer] ancestor.
  final bool shimmer;

  final bool isDark;

  factory AppCardBg.dark({Key? key, bool isActive = true}) {
    return AppCardBg(key: key, isActive: isActive, isDark: true);
  }

  @override
  Widget build(BuildContext context) {
    final asset =
        frameAsset ??
        (isDark
            ? Assets.images.chart.imageChartCardBg
            : isActive
            ? Assets.images.cardBgActive
            : Assets.images.imageCardDeactive);

    final frame = SizedBox.expand(
      child: asset.svg(key: frameKey ?? AppCardBgKey.frame, fit: BoxFit.fill),
    );

    if (!shimmer) {
      return frame;
    }

    final animation = AppShimmer.of(context);

    return AnimatedBuilder(
      animation: animation,
      child: frame,
      builder: (context, child) {
        final position = -3.0 + animation.value * 6.0;

        return ShaderMask(
          blendMode: BlendMode.srcATop,
          shaderCallback: (bounds) {
            return LinearGradient(
              begin: Alignment(position - 1, 0),
              end: Alignment(position + 1, 0),
              colors: const [
                Color(0x005C4A3A),
                Color(0x33FFF6D8),
                Color(0x005C4A3A),
              ],
              stops: const [0.35, 0.5, 0.65],
            ).createShader(bounds);
          },
          child: child,
        );
      },
    );
  }
}
