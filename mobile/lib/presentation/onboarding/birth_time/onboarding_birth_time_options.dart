import 'package:lifelight/l10n/app_localizations.dart';

/// The user's confidence about knowing their exact birth time.
enum BirthTimeKnowledge { known, unknown }

extension BirthTimeKnowledgeDisplayName on BirthTimeKnowledge {
  String displayName(AppLocalizations l10n) => switch (this) {
    BirthTimeKnowledge.known => l10n.onboardingBirthTimeKnownTitle,
    BirthTimeKnowledge.unknown => l10n.onboardingBirthTimeUnknownTitle,
  };
}
