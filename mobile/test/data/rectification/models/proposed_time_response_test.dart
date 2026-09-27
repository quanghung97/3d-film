import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/data/rectification/models/responses/proposed_time_response.dart';
import 'package:lifelight/domain/rectification/entities/rectification_confidence_tier.dart';

void main() {
  group('ProposedTimeResponse.fromJson / toEntity', () {
    Map<String, dynamic> baseJson({Object? confidenceScore}) => {
      'id': 'proposal-1',
      'finalTime': '14:23:00',
      'ascSign': 'Simha (Sư Tử)',
      'confidenceTier': 'Very High',
      'rationale': 'Phương án đang áp dụng',
      'confidenceScore': ?confidenceScore,
    };

    test('maps "Very High" to the veryHigh enum value', () {
      final response = ProposedTimeResponse.fromJson(baseJson());

      expect(response.confidenceTier, RectificationConfidenceTier.veryHigh);
    });

    test('fails fast for unknown confidence tier and resolution phase', () {
      expect(
        () => ProposedTimeResponse.fromJson(
          baseJson()..['confidenceTier'] = 'Certain',
        ),
        throwsA(isA<Error>()),
      );
      expect(
        () => ProposedTimeResponse.fromJson(
          baseJson()..['ascendantResolutionPhase'] = 'degree',
        ),
        throwsA(isA<Error>()),
      );
    });

    test('falls back to the tier-derived default score when confidenceScore '
        'is absent (pre-A1 backend)', () {
      final entity = ProposedTimeResponse.fromJson(baseJson()).toEntity();

      expect(entity.confidenceScore, 90);
    });

    test('honours an explicit confidenceScore when the backend sends one '
        '(post-A1)', () {
      final entity = ProposedTimeResponse.fromJson(
        baseJson(confidenceScore: 88),
      ).toEntity();

      expect(entity.confidenceScore, 88);
    });

    test('decodes an SSE result frame by merging the sibling proposedTimeId '
        'into the event map as id', () {
      final frame = {
        'kind': 'result',
        'proposedTimeId': 'proposal-9',
        'event': {
          'finalTime': '15:07:00',
          'ascSign': 'Simha (Sư Tử)',
          'confidenceTier': 'High',
          'rationale': 'Khớp hạn thiên di gia đình',
        },
      };

      final response = ProposedTimeResponse.fromJson({
        ...frame['event']! as Map<String, dynamic>,
        'id': frame['proposedTimeId'],
      });

      expect(response.id, 'proposal-9');
      expect(response.confidenceTier, RectificationConfidenceTier.high);
    });

    test('ignores extra wire keys not modelled by the domain entity', () {
      final response = ProposedTimeResponse.fromJson({
        ...baseJson(confidenceScore: 90),
        'remainingCandidateCount': 2,
        'truncated': false,
        'proposedAt': '2026-01-01T00:00:00.000Z',
      });

      expect(response.id, 'proposal-1');
    });
  });
}
