import 'package:astara/domain/onboarding/entities/onboarding_options.dart';
import 'package:astara/l10n/app_localizations.dart';

export 'package:astara/domain/onboarding/entities/onboarding_options.dart';

extension OnboardingInterestDisplayName on InterpretationDomain {
  String displayName(AppLocalizations l10n) => switch (this) {
    InterpretationDomain.health => l10n.onboardingInterestHealth,
    InterpretationDomain.career => l10n.onboardingInterestCareer,
    InterpretationDomain.finance => l10n.onboardingInterestFinance,
    InterpretationDomain.spiritual => l10n.onboardingInterestSpirituality,
    InterpretationDomain.love => l10n.onboardingInterestLovePartnership,
    InterpretationDomain.summary => l10n.overview,
  };
}
