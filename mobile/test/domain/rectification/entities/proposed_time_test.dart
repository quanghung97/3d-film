import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/domain/rectification/entities/proposed_time.dart';
import 'package:lifelight/domain/rectification/entities/rectification_confidence_tier.dart';
import 'package:lifelight/domain/rectification/entities/time_window.dart';

void main() {
  group('ProposedTimeDisplayX.formattedTime', () {
    const base = ProposedTime(
      id: 'proposal-1',
      finalTime: '14:23:00',
      ascSign: 'Simha (Sư Tử)',
      confidenceTier: RectificationConfidenceTier.veryHigh,
      confidenceScore: 90,
      rationale: 'Phương án đang áp dụng',
    );

    test('renders the narrowed window when the engine reported one', () {
      final proposedTime = base.copyWith(
        narrowedWindow: const TimeWindow(start: '14:00', end: '14:30'),
      );
      expect(proposedTime.formattedTime, '14:00 — 14:30');
    });

    test('falls back to the single final pick truncated to "HH:MM" when no '
        'narrowed window is reported', () {
      expect(base.formattedTime, '14:23');
    });
  });

  group('RectificationAscendantResolutionPhaseWire', () {
    test('serializes every value to its exact backend wire string', () {
      expect(RectificationAscendantResolutionPhase.sign.wireValue, 'sign');
      expect(
        RectificationAscendantResolutionPhase.station.wireValue,
        'station',
      );
      expect(RectificationAscendantResolutionPhase.pada.wireValue, 'pada');
    });
  });

  group('RectificationAscendantResolutionPhaseParsing', () {
    test('parses every backend wire string back to its enum value', () {
      expect(
        'sign'.toRectificationAscendantResolutionPhase(),
        RectificationAscendantResolutionPhase.sign,
      );
      expect(
        'station'.toRectificationAscendantResolutionPhase(),
        RectificationAscendantResolutionPhase.station,
      );
      expect(
        'pada'.toRectificationAscendantResolutionPhase(),
        RectificationAscendantResolutionPhase.pada,
      );
    });

    test('throws on an unknown wire value', () {
      expect(
        () => 'bogus'.toRectificationAscendantResolutionPhase(),
        throwsArgumentError,
      );
    });
  });
}
