import 'package:astara/common/widgets/loading/app_circular_progress.dart';
import 'package:astara/core/theme/app_colors.dart';
import 'package:astara/core/theme/app_radius.dart';
import 'package:astara/core/theme/app_typography.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

/// Film control variants share the resolved pill geometry from the design.
class FilmControl extends StatelessWidget {
  const FilmControl({
    required this.onTap,
    this.label,
    this.tooltip,
    this.icon,
    this.gold = false,
    this.compactGold = false,
    this.header = false,
    this.bare = false,
    this.controlKey,
    this.loading = false,
    this.loadingKey,
    super.key,
  });
  final VoidCallback? onTap;
  final String? label;
  final String? tooltip;
  final IconData? icon;
  final bool gold;
  final bool compactGold;
  final bool header;
  final bool bare;
  final Key? controlKey;

  /// Replaces the icon with a spinner while the control's action is pending.
  final bool loading;

  /// Stable key attached to the spinner shown while [loading].
  final Key? loadingKey;

  @override
  Widget build(BuildContext context) {
    final white = context.appColors.text.base.white;
    final radius = BorderRadius.circular(AppRadius.full);
    final ink = Material(
      color: Colors.transparent,
      child: InkWell(
        key: controlKey,
        onTap: onTap,
        borderRadius: radius,
        child: Container(
          constraints: BoxConstraints(
            minHeight: context.h(
              header
                  ? 32
                  : gold && label != null && !compactGold
                  ? 48
                  : 44,
            ),
            minWidth: icon == null ? 0 : context.r(header ? 32 : 44),
          ),
          padding: label == null
              ? null
              : EdgeInsets.symmetric(
                  horizontal: context.w(8),
                  vertical: context.h(9),
                ),
          decoration: BoxDecoration(
            borderRadius: radius,
            // Unexported Figma variables resolved directly from the instance.
            color: bare || gold
                ? null
                : header
                ? const Color(0x1AFFFFFF)
                : AppColors.onboardingSecondaryActionFill,
            border: bare
                ? null
                : Border.all(
                    color: gold
                        ? const Color(0x80DAB67C)
                        : const Color(0x42FFFFFF),
                    width: context.r(0.75),
                  ),
            gradient: gold
                ? (label == null
                      ? const RadialGradient(
                          center: Alignment.bottomLeft,
                          radius: 1.2,
                          colors: [
                            Color(0xFF80572C),
                            Color(0xFF17120F),
                            Color(0xFF08090B),
                          ],
                        )
                      : const LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Color(0xFF171618),
                            Color(0xFF63563C),
                            Color(0xFFBBA16A),
                          ],
                        ))
                : null,
          ),
          alignment: Alignment.center,
          child: label != null
              ? Text(
                  label!,
                  textAlign: TextAlign.center,
                  style: context.textTheme.body.text4Medium.copyWith(
                    color: white,
                  ),
                )
              : loading
              ? AppCircularProgress(
                  key: loadingKey,
                  size: context.r(header ? 16 : 24),
                )
              : Icon(icon, size: context.r(header ? 16 : 24), color: white),
        ),
      ),
    );
    final enabled = Opacity(opacity: onTap == null ? 0.45 : 1, child: ink);
    return tooltip == null || tooltip!.isEmpty
        ? enabled
        : Tooltip(message: tooltip, child: enabled);
  }
}
