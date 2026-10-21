import 'package:flutter/material.dart';
import 'package:lifelight/gen/assets.gen.dart';
import 'package:lifelight/core/theme/app_gradients.dart';
import 'package:lifelight/presentation/nav_calendar/keys/calendar_key.dart';

/// Sky layers from Figma `2174:26630`–`2174:26634`, scaled uniformly
/// from the 390pt canvas with the shade extended behind the status bar.
class CalendarBackground extends StatelessWidget {
  const CalendarBackground({super.key});

  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: LayoutBuilder(
      builder: (context, constraints) {
        final scale = constraints.maxWidth / 390;
        return ClipRect(
          child: Stack(
            fit: StackFit.expand,
            children: [
              const DecoratedBox(
                decoration: BoxDecoration(gradient: AppGradients.calendarSky),
              ),
              Positioned(
                left: -64 * scale,
                top: 164 * scale,
                width: 519 * scale,
                height: 898 * scale,
                child: Assets.images.calendar.calendarSkyClouds.image(
                  fit: BoxFit.fill,
                ),
              ),
              Positioned(
                left: -49 * scale,
                top: 164 * scale,
                width: 488 * scale,
                height: 844 * scale,
                child: Assets.images.calendar.calendarSkyTexture.image(
                  fit: BoxFit.fill,
                ),
              ),
              Positioned(
                left: -128 * scale,
                top: 0,
                width: 644 * scale,
                height: 1115 * scale,
                child: Assets.images.calendar.calendarSkyShade.image(
                  key: CalendarKey.backgroundShade,
                  fit: BoxFit.fill,
                ),
              ),
              Positioned(
                left: 0,
                top: 0,
                width: 390 * scale,
                height: 1005 * scale,
                child: Assets.images.calendar.calendarSkyStars.svg(),
              ),
            ],
          ),
        );
      },
    ),
  );
}
