import 'package:lifelight/l10n/app_localizations.dart';
import 'package:lifelight/domain/onboarding/entities/onboarding_options.dart';

export 'package:lifelight/domain/onboarding/entities/onboarding_options.dart'
    show BirthTimeKnowledge;

extension BirthTimeKnowledgeDisplayName on BirthTimeKnowledge {
  String displayName(AppLocalizations l10n) => switch (this) {
    BirthTimeKnowledge.known => l10n.onboardingBirthTimeKnownTitle,
    BirthTimeKnowledge.unknown => l10n.onboardingBirthTimeUnknownTitle,
  };
}
