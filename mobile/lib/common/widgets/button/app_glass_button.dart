import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:astara/core/theme/app_colors.dart';
import 'package:astara/core/theme/app_radius.dart';
import 'package:astara/core/theme/app_typography.dart';

/// The gold glass action used in the welcome flow, based on Figma's card component.
class AppGlassButton extends StatelessWidget {
  const AppGlassButton({
    required this.label,
    required this.onPressed,
    required this.buttonKey,
    this.labelKey,
    super.key,
  });

  final String label;
  final VoidCallback? onPressed;
  final Key buttonKey;
  final Key? labelKey;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(AppRadius.full);
    return Opacity(
      opacity: onPressed == null ? 0.5 : 1,
      child: SizedBox(
        height: context.h(52),
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: radius,
            gradient: const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xFF141417), Color(0xFF000000)],
            ),
            boxShadow: [
              BoxShadow(
                color: const Color(0x66FFDA7C),
                blurRadius: context.r(24.43),
                spreadRadius: -context.r(14.66),
                offset: Offset(0, context.h(12.21)),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: radius,
            child: Stack(
              fit: StackFit.expand,
              children: [
                const DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Color(0x00FFAC7C), Color(0xCCFFAC7C)],
                      stops: [0.25, 1],
                    ),
                  ),
                ),
                DecoratedBox(
                  decoration: BoxDecoration(
                    borderRadius: radius,
                    border: Border.all(
                      color: const Color(0x59FFDA7C),
                      width: context.r(0.73),
                    ),
                  ),
                ),
                Material(
                  color: Colors.transparent,
                  child: InkWell(
                    key: buttonKey,
                    onTap: onPressed,
                    borderRadius: radius,
                    child: Center(
                      child: Text(
                        label,
                        key: labelKey,
                        textAlign: TextAlign.center,
                        style: context.textTheme.body.text3Intrinsic.copyWith(
                          color: context.appColors.text.onOverlay,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
