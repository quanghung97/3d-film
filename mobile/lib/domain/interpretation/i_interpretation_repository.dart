import 'package:lifelight/domain/interpretation/entities/interpretation.dart';
import 'package:lifelight/domain/interpretation/entities/interpretation_stream_event.dart';
import 'package:lifelight/domain/onboarding/entities/onboarding_options.dart';
import 'package:lifelight/domain/auth/entities/user_entity.dart';

/// Domain boundary for Home's life-map interpretation reads.
abstract interface class IInterpretationRepository {
  /// Gets today's deep-dive for [domain]. The data layer owns the fixed
  /// `scope=day` and current-date query required by the current Home flow.
  Future<Interpretation> getDeepDive({
    required InterpretationDomain domain,
    required UserEntity user,
  });

  /// Opens a cancellable stream for today's interpretation.
  Stream<InterpretationStreamEvent> streamDeepDive({
    required InterpretationDomain domain,
    required UserEntity user,
  });
}
