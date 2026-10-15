import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:lifelight/common/widgets/button/app_button.dart';
import 'package:lifelight/core/theme/app_colors.dart';
import 'package:lifelight/core/theme/app_spacing.dart';
import 'package:lifelight/core/theme/app_typography.dart';
import 'package:lifelight/gen/assets.gen.dart';
import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/presentation/onboarding/keys/onboarding_key.dart';
import 'package:lifelight/presentation/onboarding/widgets/onboarding_page_indicator.dart';

/// The introductory carousel shown before the birth-data onboarding steps.
class OnboardingCarousel extends StatefulWidget {
  const OnboardingCarousel({required this.onComplete, super.key});

  /// Called when the user skips or completes the final carousel slide.
  final VoidCallback onComplete;

  @override
  State<OnboardingCarousel> createState() => _OnboardingCarouselState();
}

class _OnboardingCarouselState extends State<OnboardingCarousel> {
  static const _artworkSize = Size(258, 409);

  late final PageController _pageController;
  late final ValueNotifier<int> _currentPage;

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
    _currentPage = ValueNotifier<int>(0);
  }

  @override
  void dispose() {
    _pageController.dispose();
    _currentPage.dispose();
    super.dispose();
  }

  List<_CarouselSlideData> _slides(AppLocalizations l10n) => [
    _CarouselSlideData(
      artwork: Assets.images.imageOnboardingPriest,
      title: l10n.onboardingSlide1Title,
      description: l10n.onboardingSlide1Description,
    ),
    _CarouselSlideData(
      artwork: Assets.images.imageOnboardingDestiny,
      title: l10n.onboardingSlide2Title,
      description: l10n.onboardingSlide2Description,
    ),
    _CarouselSlideData(
      artwork: Assets.images.imageOnboardingLetters,
      title: l10n.onboardingSlide3Title,
      description: l10n.onboardingSlide3Description,
    ),
    _CarouselSlideData(
      artwork: Assets.images.imageOnboardingBirthTime,
      title: l10n.onboardingSlide4Title,
      description: l10n.onboardingSlide4Description,
    ),
    _CarouselSlideData(
      artwork: Assets.images.imageOnboardingLetters,
      title: l10n.onboardingSlide5Title,
      description: l10n.onboardingSlide5Description,
    ),
    _CarouselSlideData(
      artwork: Assets.images.imageOnboardingLetters,
      title: l10n.onboardingSlide6Title,
      description: l10n.onboardingSlide6Description,
    ),
  ];

  void _onPageChanged(int index) {
    _currentPage.value = index;
  }

  void _onContinue(int slideCount) {
    if (_currentPage.value == slideCount - 1) {
      widget.onComplete();
      return;
    }

    _pageController.nextPage(
      duration: const Duration(milliseconds: 240),
      curve: Curves.easeOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final slides = _slides(l10n);

    return PageView.builder(
      key: OnboardingKey.carousel,
      controller: _pageController,
      itemCount: slides.length,
      onPageChanged: _onPageChanged,
      itemBuilder: (context, index) {
        final slide = slides[index];
        //* Onboarding Carousel Section: Introduce each feature before Profile.
        return _OnboardingCarouselPage(
          slide: slide,
          index: index,
          slideCount: slides.length,
          currentPageListenable: _currentPage,
          skipLabel: l10n.onboardingSkip,
          continueLabel: index == slides.length - 1
              ? l10n.onboardingGetStarted
              : l10n.onboardingContinue,
          onSkip: widget.onComplete,
          onContinue: () => _onContinue(slides.length),
        );
      },
    );
  }
}

final class _OnboardingCarouselPage extends StatelessWidget {
  const _OnboardingCarouselPage({
    required this.slide,
    required this.index,
    required this.slideCount,
    required this.currentPageListenable,
    required this.skipLabel,
    required this.continueLabel,
    required this.onSkip,
    required this.onContinue,
  });

  final _CarouselSlideData slide;
  final int index;
  final int slideCount;
  final ValueListenable<int> currentPageListenable;
  final String skipLabel;
  final String continueLabel;
  final VoidCallback onSkip;
  final VoidCallback onContinue;

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        Positioned.fill(
          child: Assets.images.imageWelcomeBackground.image(fit: BoxFit.cover),
        ),
        Column(
          children: [
            44.verticalSpace,
            SizedBox(
              height: 30.h,
              child: Padding(
                padding: EdgeInsets.only(top: 12.h, right: 24.w),
                child: Align(
                  alignment: Alignment.topRight,
                  child: TextButton(
                    key: OnboardingKey.carouselSkipButton,
                    onPressed: onSkip,
                    style: TextButton.styleFrom(
                      foregroundColor: AppColors.colorA39E93,
                      minimumSize: Size.zero,
                      padding: EdgeInsets.zero,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    child: Text(
                      skipLabel,
                      style: AppTypography.of(context).body.compact.copyWith(
                        color: AppColors.colorA39E93,
                        fontWeight: FontWeight.w500,
                        fontSize: 14.sp,
                        height: 17.92 / 14,
                      ),
                    ),
                  ),
                ),
              ),
            ),
            Expanded(
              child: Padding(
                padding: EdgeInsets.fromLTRB(24.w, 12.h, 24.w, 48.h),
                child: Column(
                  children: [
                    Expanded(
                      child: _OnboardingCarouselSlide(
                        artwork: slide.artwork,
                        artworkSize: _OnboardingCarouselState._artworkSize,
                        title: slide.title,
                        description: slide.description,
                        titleKey: OnboardingKey.carouselTitle(index),
                        descriptionKey: OnboardingKey.carouselDescription(
                          index,
                        ),
                        artworkKey: OnboardingKey.carouselArtwork(index),
                      ),
                    ),
                    SizedBox(height: AppSpacing.xl),
                    Column(
                      children: [
                        ValueListenableBuilder<int>(
                          valueListenable: currentPageListenable,
                          builder: (context, currentPage, child) =>
                              OnboardingPageIndicator(
                                pageCount: slideCount,
                                currentPage: currentPage,
                              ),
                        ),
                        SizedBox(height: AppSpacing.xl),
                        SizedBox(
                          width: double.infinity,
                          child: AppButton(
                            label: continueLabel,
                            buttonKey: OnboardingKey.carouselContinueButton,
                            size: AppButtonSize.l,
                            onPressed: onContinue,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

final class _CarouselSlideData {
  const _CarouselSlideData({
    required this.artwork,
    required this.title,
    required this.description,
  });

  final AssetGenImage artwork;
  final String title;
  final String description;
}

final class _OnboardingCarouselSlide extends StatelessWidget {
  const _OnboardingCarouselSlide({
    required this.artwork,
    required this.artworkSize,
    required this.title,
    required this.description,
    required this.titleKey,
    required this.descriptionKey,
    required this.artworkKey,
  });

  final AssetGenImage artwork;
  final Size artworkSize;
  final String title;
  final String description;
  final Key titleKey;
  final Key descriptionKey;
  final Key artworkKey;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final titleStyle = AppTypography.of(context).title.display.copyWith(
          color: const Color(0xFFE8E3D9),
          fontWeight: FontWeight.w400,
          fontSize: 32.sp,
          height: 40.96 / 32,
        );
        final descriptionStyle = AppTypography.of(context).body.regular
            .copyWith(
              color: context.appColors.text.onOverlaySecondary,
              fontSize: 16.sp,
              height: 20.48 / 16,
            );
        final textDirection = Directionality.of(context);
        final textScaler = MediaQuery.textScalerOf(context);
        final titlePainter = TextPainter(
          text: TextSpan(text: title, style: titleStyle),
          textAlign: TextAlign.center,
          textDirection: textDirection,
          textScaler: textScaler,
        )..layout(maxWidth: constraints.maxWidth);
        final descriptionPainter = TextPainter(
          text: TextSpan(text: description, style: descriptionStyle),
          textAlign: TextAlign.center,
          textDirection: textDirection,
          textScaler: textScaler,
        )..layout(maxWidth: constraints.maxWidth);
        final textHeight =
            titlePainter.height + AppSpacing.lg + descriptionPainter.height;
        final textSectionHeight = textHeight + AppSpacing.xs;
        final artworkHeight = (constraints.maxHeight - 24.h - textSectionHeight)
            .clamp(0.0, artworkSize.height.h);

        return Column(
          children: [
            SizedBox(
              height: artworkHeight,
              width: double.infinity,
              child: FittedBox(
                alignment: Alignment.topCenter,
                child: SizedBox(
                  width: artworkSize.width.w,
                  height: artworkSize.height.h,
                  child: artwork.image(
                    key: artworkKey,
                    fit: BoxFit.contain,
                    excludeFromSemantics: true,
                  ),
                ),
              ),
            ),
            SizedBox(height: AppSpacing.xl),
            SizedBox(
              height: textSectionHeight,
              width: double.infinity,
              child: Column(
                children: [
                  Text(
                    title,
                    key: titleKey,
                    textAlign: TextAlign.center,
                    style: titleStyle,
                  ),
                  AppSpacing.lg.verticalSpace,
                  Text(
                    description,
                    key: descriptionKey,
                    textAlign: TextAlign.center,
                    style: descriptionStyle,
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}
