import 'dart:ui' show ImageFilter;

import 'package:astara/core/theme/app_radius.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

/// Tinted panel shared by the native Film states (Figma 3215:7893, 3225:15302).
class FilmSurface extends StatelessWidget {
  const FilmSurface({
    required this.child,
    this.safeBottom = true,
    this.roundedBottom = false,
    super.key,
  });

  final bool safeBottom;
  final bool roundedBottom;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    ScreenUtilPlus.of(context);
    final corner = Radius.circular(AppRadius.xl);
    final radius = BorderRadius.vertical(
      top: corner,
      bottom: roundedBottom ? corner : Radius.zero,
    );
    return ClipRRect(
      borderRadius: radius,
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: context.r(12), sigmaY: context.r(12)),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: const Color(0x99080B11),
            borderRadius: radius,
            border: Border.all(
              color: const Color(0x80FFFFFF),
              width: context.r(0.75),
            ),
          ),
          child: Material(
            type: MaterialType.transparency,
            child: SafeArea(
              top: false,
              bottom: safeBottom,
              left: false,
              right: false,
              child: child,
            ),
          ),
        ),
      ),
    );
  }
}
