import 'package:lifelight/l10n/app_localizations.dart';

/// The life domains available for the interests step.
enum OnboardingInterest {
  health,
  career,
  finance,
  spirituality,
  lovePartnership,
  family,
  fengShuiLifestyle,
}

extension OnboardingInterestDisplayName on OnboardingInterest {
  String displayName(AppLocalizations l10n) => switch (this) {
    OnboardingInterest.health => l10n.onboardingInterestHealth,
    OnboardingInterest.career => l10n.onboardingInterestCareer,
    OnboardingInterest.finance => l10n.onboardingInterestFinance,
    OnboardingInterest.spirituality => l10n.onboardingInterestSpirituality,
    OnboardingInterest.lovePartnership =>
      l10n.onboardingInterestLovePartnership,
    OnboardingInterest.family => l10n.onboardingInterestFamily,
    OnboardingInterest.fengShuiLifestyle =>
      l10n.onboardingInterestFengShuiLifestyle,
  };
}
