import 'package:lifelight/domain/interpretation/entities/interpretation.dart';
import 'package:lifelight/domain/onboarding/entities/onboarding_options.dart';

/// Domain boundary for Home's life-map interpretation reads.
abstract interface class IInterpretationRepository {
  /// Gets today's deep-dive for [domain]. The data layer owns the fixed
  /// `scope=day` and current-date query required by the current Home flow.
  Future<Interpretation> getDeepDive({required InterpretationDomain domain});
}
