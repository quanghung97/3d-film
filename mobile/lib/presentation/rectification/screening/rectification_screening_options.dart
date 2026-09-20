import 'package:lifelight/domain/rectification/entities/birth_period.dart';
import 'package:lifelight/domain/rectification/entities/birth_time_knowledge_case.dart';
import 'package:lifelight/l10n/app_localizations.dart';

export 'package:lifelight/domain/rectification/entities/birth_period.dart';
export 'package:lifelight/domain/rectification/entities/birth_time_knowledge_case.dart';

/// SRS `V-05`'s three screening cases, per the ARB copy Task 0 already
/// reconciled against the Figma copy bug (`G-06`) — do not read Figma's
/// literal option text.
extension BirthTimeKnowledgeCaseDisplayName on BirthTimeKnowledgeCase {
  String displayName(AppLocalizations l10n) => switch (this) {
    BirthTimeKnowledgeCase.knownTime =>
      l10n.rectificationScreeningOptionKnownExactly,
    BirthTimeKnowledgeCase.estimatedWindow =>
      l10n.rectificationScreeningOptionApproximateWindow,
    BirthTimeKnowledgeCase.unknown => l10n.rectificationScreeningOptionUnknown,
  };
}

/// The six `chips-grid-time` birth-period labels.
extension BirthPeriodDisplayName on BirthPeriod {
  String displayName(AppLocalizations l10n) => switch (this) {
    BirthPeriod.dawn => l10n.rectificationPeriodDawn,
    BirthPeriod.morning => l10n.rectificationPeriodMorning,
    BirthPeriod.noon => l10n.rectificationPeriodNoon,
    BirthPeriod.afternoon => l10n.rectificationPeriodAfternoon,
    BirthPeriod.evening => l10n.rectificationPeriodEvening,
    BirthPeriod.lateNight => l10n.rectificationPeriodLateNight,
  };
}
