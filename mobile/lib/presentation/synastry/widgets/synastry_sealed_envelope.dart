import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/common/widgets/app_dialog_bg.dart';
import 'package:lifelight/common/widgets/loading/app_circular_progress.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_typography.dart';
import 'package:lifelight/gen/assets.gen.dart';
import 'package:lifelight/presentation/synastry/keys/synastry_key.dart';

/// The F-06 sealed envelope artwork (Figma `424:8023`, `368x456`): envelope
/// art, a wax-sealed dialog band, and the two-line "tap to open" copy.
///
/// A tap is disabled (but the art stays visible) while [isLoading].
class SynastrySealedEnvelope extends StatelessWidget {
  const SynastrySealedEnvelope({
    required this.title,
    required this.subtitle,
    required this.isLoading,
    required this.onTap,
    this.semanticsLabel,
    super.key,
  });

  final String title;
  final String subtitle;
  final bool isLoading;
  final VoidCallback onTap;

  /// Accessible partner/intent context. Figma's sealed frame (`424:8023`)
  /// deliberately shows no partner name or intent text — the mystery is the
  /// point — so that metadata is exposed only through semantics rather than
  /// an invented visible line.
  final String? semanticsLabel;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final typography = context.textTheme;

    return Semantics(
      label: semanticsLabel,
      button: true,
      child: GestureDetector(
        key: SynastryKey.sealedEnvelope,
        onTap: isLoading ? null : onTap,
        child: Center(
          child: OverflowBox(
            minWidth: 368.w,
            maxWidth: 368.w,
            minHeight: 456.h,
            maxHeight: 456.h,
            child: SizedBox(
              width: 368.w,
              height: 456.h,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Positioned(
                    left: 3.w,
                    top: 0,
                    child: Assets.images.synastry.imageSynastryEnvelope.image(
                      width: 371.66.w,
                      height: 456.02.h,
                    ),
                  ),
                  Positioned(
                    left: 0,
                    top: 89.h,
                    child: _DialogBand(width: 358.w, height: 221.h),
                  ),
                  Positioned(
                    left: 6.w,
                    top: 343.h,
                    width: 346.w,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          title,
                          textAlign: TextAlign.center,
                          style: typography.body.text3Intrinsic.copyWith(
                            color: colors.text.base.white,
                          ),
                        ),
                        SizedBox(height: 6.h),
                        Text(
                          subtitle,
                          textAlign: TextAlign.center,
                          style: typography.body.text5Intrinsic128.copyWith(
                            color: colors.text.yellow.primary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (isLoading)
                    const Positioned.fill(
                      child: Center(
                        child: AppCircularProgress(
                          key: SynastryKey.sealedLoading,
                        ),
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

/// The envelope's paper flap and wax seal (Figma `424:8025`, `358x221`).
///
/// Only the flap is opaque. Figma's `DialogBg` node here is the card's gold
/// frame, not a filled surface, so painting [AppDialogBg] across this band
/// would cover the maroon envelope body behind it — which is most of what
/// the frame shows.
class _DialogBand extends StatelessWidget {
  const _DialogBand({required this.width, required this.height});

  final double width;
  final double height;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      height: height,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned(
            left: 0,
            top: 0,
            width: 358.w,
            height: 120.h,
            child: Assets.images.synastry.imageSynastryWaxBand.image(
              width: 358.w,
              height: 120.h,
              fit: BoxFit.fill,
            ),
          ),
          Positioned(
            left: 141.w,
            top: 68.5.h,
            width: 76.w,
            height: 84.h,
            child: Assets.images.synastry.imageSynastryWaxSeal.image(
              fit: BoxFit.contain,
            ),
          ),
        ],
      ),
    );
  }
}
