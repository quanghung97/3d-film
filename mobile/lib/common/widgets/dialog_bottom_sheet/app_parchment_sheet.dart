import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/common/widgets/keys/app_parchment_sheet_key.dart';
import 'package:lifelight/core/theme/app_spacing.dart';
import 'package:lifelight/gen/assets.gen.dart';

/// The reusable torn-parchment bottom-sheet shell (Figma `1154:11479`).
///
/// Content-agnostic: it lays out an arbitrary, scrollable [child] over a
/// full-bleed parchment background with a close button pinned above it, and
/// stretches to fill whatever bounded space its parent gives it — the same
/// convention as [AppBtnBg]/[AppDialogBg]. Host it inside an existing
/// presentation helper such as [AppBottomSheet.show]; it does not present
/// itself.
///
/// This generalises the shape `lifemap_table_sheet.dart` and
/// `notification_detail_sheet.dart` each build by hand, and reuses their
/// parchment: Figma's `1154:11413` is the same node, with the same
/// `imageRef`, in all three sheets.
///
/// Figma's instance also carries a vertical rule (`1154:11435`) fixed at a
/// content-relative offset partway down the frame. That offset assumes the
/// specific event-detail layout this shell happens to host in Figma, not a
/// property of the shell itself, so it is intentionally left out here rather
/// than hard-coded — a shell holding very short or very long content would
/// otherwise show a stray line floating over or under nothing.
class AppParchmentSheet extends StatelessWidget {
  const AppParchmentSheet({
    required this.onClose,
    required this.child,
    this.fixedHeader,
    super.key,
  });

  /// Invoked when the close button is tapped. This widget does not pop a
  /// route itself — the caller decides what "close" means.
  final VoidCallback onClose;

  /// Arbitrary content laid out below the torn top edge. Scrolls when it
  /// exceeds the available height.
  final Widget child;

  /// Optional content pinned above the scrollable [child].
  ///
  /// This is intended for sheet headers such as a ribbon that must remain
  /// visible while the detail body scrolls.
  final Widget? fixedHeader;

  @override
  Widget build(BuildContext context) {
    final header = fixedHeader;
    final scrollable = SingleChildScrollView(
      key: AppParchmentSheetKey.scrollable,
      padding: EdgeInsets.only(bottom: AppSpacing.xl),
      child: child,
    );

    return SizedBox.expand(
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned.fill(
            // `BoxFit.fill`, not `cover`: the torn top edge is the point of
            // this asset, and `cover` crops it away whenever the sheet is
            // shorter or narrower than the raster's own aspect ratio.
            // `lifemap_table_sheet.dart` and `notification_detail_sheet.dart`
            // stretch this same image for the same reason.
            child: Assets.images.notificationDetailParchmentBackground.image(
              key: AppParchmentSheetKey.parchment,
              fit: BoxFit.fill,
              excludeFromSemantics: true,
            ),
          ),
          Padding(
            // Figma `1154:11479`'s content slot (`875:8412`) starts at
            // (20, 75) relative to the frame — 20pt side insets clear the
            // frame edge, 75pt top clears the torn edge. Neither matches an
            // AppSpacing token (sm=8, md=12, lg=16, xl=24), so these are
            // literal responsive values, same as the 10pt gap documented in
            // `synastry_reading_koota_panel.dart`.
            padding: EdgeInsets.fromLTRB(20.w, 75.h, 20.w, 0),
            // The sheet reaches the bottom of the screen, so its content has
            // to clear the home indicator itself — the parchment behind it
            // deliberately does not. Mirrors `lifemap_table_sheet.dart`.
            child: SafeArea(
              top: false,
              child: SizedBox.expand(
                child: header == null
                    ? scrollable
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          header,
                          Expanded(child: scrollable),
                        ],
                      ),
              ),
            ),
          ),
          Positioned(
            // Matches the close-button offset already established for this
            // exact HexTech badge in transit_detail_bottom_sheet.dart,
            // lifemap_table_sheet.dart and notification_detail_sheet.dart.
            top: 0,
            right: 12.w,
            child: Semantics(
              button: true,
              label: MaterialLocalizations.of(context).closeButtonLabel,
              child: GestureDetector(
                key: AppParchmentSheetKey.closeButton,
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
