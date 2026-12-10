import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:astara/core/theme/app_colors.dart';
import 'package:astara/core/theme/app_gradients.dart';
import 'package:astara/core/theme/app_typography.dart';
import 'package:astara/presentation/onboarding/carousel/onboarding_carousel_slide_data.dart';
import 'package:astara/presentation/onboarding/carousel/widgets/onboarding_carousel_video.dart';
import 'package:astara/presentation/onboarding/keys/onboarding_key.dart';

/// Artwork and copy from the two supplied Figma onboarding-carousel frames.
class OnboardingCarouselSlide extends StatelessWidget {
  const OnboardingCarouselSlide({
    required this.slide,
    required this.index,
    required this.active,
    required this.viewportHeight,
    super.key,
  });

  final OnboardingCarouselSlideData slide;
  final int index;
  final bool active;
  final double viewportHeight;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        // Ratios operate on measured constraints; the design cap scales once.
        final artworkHeight = math.min(
          constraints.maxWidth * 504 / 390,
          math.min(context.h(504), viewportHeight * 504 / 844),
        );
        final compact = constraints.maxWidth > constraints.maxHeight;
        return Column(
          children: [
            //* Artwork Section: Play the active slide's decorative video.
            Flexible(
              child: SizedBox(
                height: artworkHeight,
                width: double.infinity,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    OnboardingCarouselVideo(
                      key: OnboardingKey.carouselArtwork(index),
                      videoReadyKey: OnboardingKey.carouselVideoReady(index),
                      asset: slide.artwork,
                      scale: slide.artworkScale,
                      alignment: slide.artworkAlignment,
                      active: active,
                    ),
                    Positioned.fill(
                      child: Align(
                        alignment: Alignment.bottomCenter,
                        child: FractionallySizedBox(
                          widthFactor: 1,
                          heightFactor: 145 / 504,
                          child: DecoratedBox(
                            key: OnboardingKey.carouselArtworkFade(index),
                            decoration: const BoxDecoration(
                              gradient: AppGradients.onboardingArtworkFade,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            //* Copy Section: Explain the feature in the selected locale.
            Flexible(
              flex: compact ? 1 : 0,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: SizedBox(
                  width: constraints.maxWidth,
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(
                      context.w(24),
                      compact ? 0 : context.h(27),
                      context.w(24),
                      0,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          slide.title,
                          key: OnboardingKey.carouselTitle(index),
                          textAlign: TextAlign.center,
                          style: context.textTheme.title.displayRegular
                              .copyWith(color: AppColors.firstGlimpseTitle),
                        ),
                        SizedBox(height: compact ? 0 : context.h(16)),
                        Text(
                          slide.description,
                          key: OnboardingKey.carouselDescription(index),
                          textAlign: TextAlign.center,
                          style: context.textTheme.body.text3Intrinsic.copyWith(
                            color: context.appColors.text.onOverlaySecondary,
                          ),
                        ),
                      ],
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
