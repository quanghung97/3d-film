import 'package:flutter/widgets.dart';

final class OnboardingCarouselSlideData {
  const OnboardingCarouselSlideData({
    required this.artwork,
    required this.artworkScale,
    required this.artworkAlignment,
    required this.title,
    required this.description,
  });

  final String artwork;
  final double artworkScale;
  final Alignment artworkAlignment;
  final String title;
  final String description;
}
