import 'dart:convert';
import 'dart:io';

import 'package:astara/domain/astrology/entities/astrology_mode.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:astara/domain/auth/entities/interpretation_preferences.dart';
import 'package:astara/data/synastry/models/requests/create_synastry_turn_request.dart';
import 'package:astara/data/synastry/models/requests/create_synastry_profile_request.dart';
import 'package:astara/data/synastry/models/responses/synastry_profile_response.dart';
import 'package:astara/data/synastry/models/responses/synastry_dasha_timeline_response.dart';
import 'package:astara/data/synastry/models/responses/synastry_result_response.dart';
import 'package:astara/data/synastry/models/responses/synastry_turn_response.dart';
import 'package:astara/data/synastry/models/responses/synastry_wallet_response.dart';
import 'package:astara/domain/synastry/entities/synastry_profile.dart';
import 'package:astara/domain/synastry/entities/synastry_turn.dart';
import 'package:astara/domain/synastry/entities/synastry_wallet.dart';
import 'package:astara/domain/astrology/entities/astrology_planet.dart';
import 'package:astara/domain/astrology/entities/zodiac_sign.dart';

void main() {
  test('parses the production-backend serialized Free preview fixture', () {
    final wire =
        jsonDecode(
              File(
                'test/fixtures/synastry/backend-preview.json',
              ).readAsStringSync(),
            )
            as Map<String, dynamic>;
    final preview = SynastryTurnResponse.fromJson(wire).toEntity();
    expect(preview.contentAccess, SynastryContentAccess.preview);
    expect(preview.progressPercent, 100);
    expect(preview.result!.ashtaKoota.scores.map((s) => s.vedicFactor.name), [
      'varna',
      'vashya',
      'tara',
      'yoni',
    ]);
    expect(preview.result!.ashtaKoota.total, 28.5);
    expect(preview.result!.synastry.lagnaComparison, isNull);
    expect(preview.result!.synastry.houseOverlay, isEmpty);
    expect(preview.result!.synastry.crossAspects, isEmpty);
    expect(preview.result!.synastry.tightConjunctions, isEmpty);
    expect(preview.resultText, isNull);
    expect(preview.dashaTimeline, isNull);
    expect(wire.containsKey('resultText'), isFalse);
    expect(wire.containsKey('dashaTimeline'), isFalse);
  });
  test('maps generation milestones and defaults older responses to zero', () {
    final json = <String, dynamic>{
      'id': 't1',
      'profileId': 'p1',
      'relationshipIntent': 'love',
      'astrologyMode': 'western',
      'dashaWindowPreset': '3y',
      'status': 'pending',
      'createdAt': '2026-10-27T00:00:00Z',
    };
    expect(SynastryTurnResponse.fromJson(json).toEntity().progressPercent, 0);
    for (final progress in [0, 45, 90, 100]) {
      final response = SynastryTurnResponse.fromJson({
        ...json,
        'progressPercent': progress,
      });
      expect(response.toEntity().progressPercent, progress);
      expect(response.toJson()['progressPercent'], progress);
    }
  });
  test(
    'preserves fractional compatibility totals in JSON and domain mapping',
    () {
      final response = SynastryAshtaKootaResponse.fromJson({
        'scores': [
          {
            'factor': 'Tara',
            'score': 1.5,
            'maxScore': 3,
            'detail': 'Birth-star compatibility',
            'detailLabel': 'Độ tương hợp sao sinh',
          },
        ],
        'total': 19.5,
        'maxTotal': 36.0,
      });

      expect(response.total, 19.5);
      expect(response.toJson()['total'], 19.5);
      expect(response.toJson()['maxTotal'], 36);
      final entity = response.toEntity();
      expect(entity.total, 19.5);
      expect(entity.maxTotal, 36);
      expect(entity.scores.single.score, 1.5);
      expect(entity.scores.single.detail, 'Độ tương hợp sao sinh');
    },
  );

  test(
    'serializes separate intent, astrology mode and every window preset',
    () {
      for (final intent in SynastryRelationshipIntent.values) {
        for (final mode in AstrologyMode.values) {
          for (final window in SynastryWindowPreset.values) {
            final request = CreateSynastryTurnRequest(
              profileId: 'p1',
              relationshipIntent: intent,
              astrologyMode: mode,
              dashaWindowPreset: window,
              readingVoice: ReadingVoiceEnum.beginnerFriendly,
            );
            final wire = request.toJson();
            expect(wire['relationshipIntent'], intent.name);
            expect(wire['astrologyMode'], mode.name);
            expect(wire['readingVoice'], 'beginner_friendly');
            expect(
              wire['dashaWindowPreset'],
              {
                SynastryWindowPreset.oneYear: '1y',
                SynastryWindowPreset.threeYears: '3y',
                SynastryWindowPreset.sevenYears: '7y',
              }[window],
            );
          }
        }
      }
    },
  );

  test('serializes complete partner birth data without unexpected fields', () {
    const input = CreateSynastryProfile(
      name: 'Anjali',
      birthDate: '1992-04-18',
      birthTime: '07:30:00',
      birthCity: 'Hanoi',
      timezone: 'Asia/Ho_Chi_Minh',
      latitude: 21.0285,
      longitude: 105.8542,
      gender: SynastryProfileGender.other,
      astrologyMode: AstrologyMode.vedic,
    );
    expect(input.toRequest().toJson(), {
      'name': 'Anjali',
      'birthDate': '1992-04-18',
      'birthTime': '07:30:00',
      'birthCity': 'Hanoi',
      'timezone': 'Asia/Ho_Chi_Minh',
      'latitude': 21.0285,
      'longitude': 105.8542,
      'gender': 'other',
      'astrologyMode': 'vedic',
    });
  });

  test('ignores obsolete response orientation and retains gender other', () {
    final response = SynastryProfileResponse.fromJson({
      'id': 'p1',
      'name': 'Anjali',
      'birthDate': '1992-04-18',
      'birthTime': '07:30:00',
      'birthCity': 'Hanoi',
      'timezone': 'Asia/Ho_Chi_Minh',
      'latitude': 21.0285,
      'longitude': 105.8542,
      'gender': 'other',
      'status': 'active',
      'createdAt': '2026-10-08T00:00:00Z',
      'sexualOrientation': 'retired-value',
    });
    expect(response.toEntity().gender, SynastryProfileGender.other);
    expect(response.toJson(), isNot(contains('sexualOrientation')));
  });

  test('defaults a profile created without an explicit mode to western', () {
    const input = CreateSynastryProfile(
      name: 'Anjali',
      birthDate: '1992-04-18',
      birthTime: '07:30:00',
      birthCity: 'Hanoi',
      timezone: 'Asia/Ho_Chi_Minh',
      latitude: 21.0285,
      longitude: 105.8542,
      gender: SynastryProfileGender.female,
    );
    expect(input.astrologyMode, AstrologyMode.western);
    expect(input.toRequest().toJson()['astrologyMode'], 'western');
  });

  test('a profile response omitting astrologyMode still deserializes and '
      'defaults the entity to western', () {
    final response = SynastryProfileResponse.fromJson({
      'id': 'p1',
      'name': 'Anjali',
      'birthDate': '1992-04-18',
      'birthTime': '07:30:00',
      'birthCity': 'Hanoi',
      'timezone': 'Asia/Ho_Chi_Minh',
      'latitude': 21.0285,
      'longitude': 105.8542,
      'gender': 'female',
      'status': 'active',
      'createdAt': '2026-09-23T00:00:00Z',
    });
    expect(response.astrologyMode, isNull);
    expect(response.toEntity().astrologyMode, AstrologyMode.western);
  });

  test('a profile response carrying astrologyMode maps to that enum value', () {
    final response = SynastryProfileResponse.fromJson({
      'id': 'p1',
      'name': 'Anjali',
      'birthDate': '1992-04-18',
      'birthTime': '07:30:00',
      'birthCity': 'Hanoi',
      'timezone': 'Asia/Ho_Chi_Minh',
      'latitude': 21.0285,
      'longitude': 105.8542,
      'gender': 'female',
      'status': 'active',
      'createdAt': '2026-09-23T00:00:00Z',
      'astrologyMode': 'vedic',
    });
    expect(response.toEntity().astrologyMode, AstrologyMode.vedic);
  });

  test('accepts backend preview without exposing premium narrative', () {
    final preview = SynastryTurnResponse.fromJson({
      'id': 't1',
      'profileId': 'p1',
      'relationshipIntent': 'friendship',
      'astrologyMode': 'western',
      'dashaWindowPreset': '3y',
      'status': 'answered_opened',
      'contentAccess': 'preview',
      'createdAt': '2026-09-23T00:00:00Z',
      'resultText': 'must stay hidden',
    }).toEntity();
    expect(preview.contentAccess?.name, 'preview');
    expect(preview.resultText, isNull);
    expect(preview.dashaTimeline, isNull);
  });

  test('parses sealed and full projections without inventing content', () {
    final base = <String, dynamic>{
      'id': 't1',
      'profileId': 'p1',
      'relationshipIntent': 'friendship',
      'astrologyMode': 'western',
      'dashaWindowPreset': '3y',
      'status': 'answered_sealed',
      'contentAccess': 'sealed',
      'createdAt': '2026-09-23T00:00:00Z',
    };
    final sealed = SynastryTurnResponse.fromJson(base).toEntity();
    expect(sealed.contentAccess, SynastryContentAccess.sealed);
    expect(sealed.resultText, isNull);
    expect(sealed.result, isNull);
    expect(sealed.dashaTimeline, isNull);

    final unexpected = SynastryTurnResponse.fromJson({
      ...base,
      'resultText': 'must stay hidden',
    }).toEntity();
    expect(unexpected.resultText, isNull);

    final full = SynastryTurnResponse.fromJson({
      ...base,
      'status': 'answered_opened',
      'contentAccess': 'full',
      'resultText': 'Complete reading',
      'result': {
        'mode': 'western',
        'partnerA': {
          'ascSign': 'Leo',
          'birthInfo': {
            'date': '1992-04-18',
            'time': '07:30:00',
            'place': 'Hanoi',
            'latitude': 21.0285,
            'longitude': 105.8542,
            'timezone': 'Asia/Ho_Chi_Minh',
          },
        },
        'partnerB': {
          'ascSign': 'Leo',
          'birthInfo': {
            'date': '1991-01-01',
            'time': '09:30:00',
            'place': 'Hanoi',
            'latitude': 21.0285,
            'longitude': 105.8542,
            'timezone': 'Asia/Ho_Chi_Minh',
          },
        },
        'ashtaKoota': {
          'scores': [
            {
              'vedicFactor': 'Varna',
              'score': 1,
              'maxScore': 1,
              'detail': 'Same',
            },
          ],
          'total': 28,
          'maxTotal': 36,
        },
        'synastry': {
          'lagnaComparison': {
            'signA': 'Leo',
            'signB': 'Leo',
            'sameSign': true,
            'lordRelationship': 'same',
          },
          'houseOverlay': [],
          'crossAspects': [],
          'tightConjunctions': [],
        },
      },
      'dashaTimeline': {
        'windowPreset': '3y',
        'granularity': 'month',
        'anchorDate': '2026-09-23',
        'from': '2023-09-23',
        'to': '2029-09-23',
        'points': [],
      },
    }).toEntity();
    expect(full.result?.ashtaKoota.total, 28);
    expect(full.dashaTimeline?.from, '2023-09-23');
  });

  test('parses numeric dasha signal values from the live API response', () {
    final timeline = SynastryDashaTimelineResponse.fromJson({
      'windowPreset': '3y',
      'granularity': 'year',
      'anchorDate': '2026-09-25',
      'from': '2023-09-25',
      'to': '2029-09-25',
      'points': [
        {
          'tag': 'neutral',
          'score': 0,
          'startDate': '2023-09-25T06:57:32.846Z',
          'endDate': '2023-11-22T00:00:00.000Z',
          'representativeDate': '2023-10-24T03:28:46.423Z',
          'mahaLordA': 'Saturn',
          'antarLordA': 'North Node',
          'pratyantarLordA': 'South Node',
          'mahaLordB': 'Saturn',
          'antarLordB': 'South Node',
          'pratyantarLordB': 'Mercury',
          'signals': {'varga': 0, 'strength': 0, 'relationship': 0},
        },
      ],
    });

    expect(timeline.points.single.signals.relationship, '0');
    expect(timeline.points.single.signals.strength, '0');
    expect(timeline.points.single.signals.varga, '0');
  });

  test('maps synastry planets and signs from their JsonValue wire names', () {
    final response = SynastryTightConjunctionResponse.fromJson({
      'planetA': 'Rahu',
      'planetB': 'Ketu',
      'sign': 'Capricorn',
      'orbDegrees': 1.3,
    });

    expect(response.planetA, AstrologyPlanet.rahu);
    expect(response.planetB, AstrologyPlanet.ketu);
    expect(response.sign, ZodiacSign.capricorn);
    expect(response.toEntity().planetA, AstrologyPlanet.rahu);
  });

  test(
    'rejects unknown business enum values instead of choosing a false tier',
    () {
      expect(
        () => SynastryWalletResponse.fromJson({
          'turnsRemaining': 1,
          'turnGrant': 1,
          'profilesUsed': 0,
          'profileCap': 1,
          'tier': 'lifetime',
          'canCreateProfile': true,
          'contentLocked': false,
        }),
        throwsA(isA<ArgumentError>()),
      );
      final wallet = SynastryWalletResponse.fromJson({
        'turnsRemaining': 7,
        'turnGrant': 4,
        'profilesUsed': 2,
        'profileCap': 4,
        'tier': 'pro',
        'canCreateProfile': true,
        'contentLocked': false,
      }).toEntity();
      expect(wallet.tier, SynastryTier.pro);
      expect(wallet.turnsRemaining, 7);
    },
  );

  test('fails closed for unknown turn access and lifecycle enums', () {
    final base = <String, dynamic>{
      'id': 't1',
      'profileId': 'p1',
      'relationshipIntent': 'friendship',
      'astrologyMode': 'western',
      'dashaWindowPreset': '3y',
      'status': 'answered_opened',
      'contentAccess': 'full',
      'createdAt': '2026-09-23T00:00:00Z',
    };

    for (final field in const [
      'relationshipIntent',
      'astrologyMode',
      'dashaWindowPreset',
      'status',
      'contentAccess',
    ]) {
      expect(
        () => SynastryTurnResponse.fromJson({...base, field: 'future-value'}),
        throwsA(isA<ArgumentError>()),
        reason: '$field cannot unlock or invent a Synastry state',
      );
    }
  });

  test(
    'uses localized score details while preserving canonical factor identity',
    () {
      final response = SynastryKootaScoreResponse.fromJson({
        'factor': 'Social Archetype',
        'vedicFactor': 'Varna',
        'factorLabel': 'Vai trò xã hội',
        'score': 0.5,
        'maxScore': 1,
        'detail': 'Laborers, servants, and service providers',
        'detailLabel': 'Người lao động và người cung cấp dịch vụ',
      });
      final score = response.toEntity();

      expect(score.vedicFactor.name, 'varna');
      expect(score.score, 0.5);
      expect(score.maxScore, 1);
      expect(score.detail, 'Người lao động và người cung cấp dịch vụ');
      expect(
        response.toJson()['detail'],
        'Laborers, servants, and service providers',
      );
      expect(
        response.toJson()['detailLabel'],
        'Người lao động và người cung cấp dịch vụ',
      );
    },
  );

  test(
    'decodes real Vedic factors and explicit Western canonical identities',
    () {
      for (final (identity, expectedFactor) in [
        ({'factor': 'Bhakoot'}, 'bhakoot'),
        ({'factor': 'Bhakoot', 'vedicFactor': null}, 'bhakoot'),
        ({'factor': 'Moon-Sign Harmony', 'vedicFactor': 'Bhakoot'}, 'bhakoot'),
        ({'factor': 'Bhakoot', 'vedicFactor': 'Varna'}, 'varna'),
      ]) {
        final score = SynastryKootaScoreResponse.fromJson({
          ...identity,
          'score': 0,
          'maxScore': 7,
          'detail': 'Gemini / Cancer',
          'detailLabel': 'Song Tử / Cự Giải',
        }).toEntity();
        expect(score.vedicFactor.name, expectedFactor);
        expect(score.detail, 'Song Tử / Cự Giải');
        expect(score.score, 0);
        expect(score.maxScore, 7);
      }
    },
  );

  test(
    'missing canonical factor identities still fail required-field decoding',
    () {
      expect(
        () => SynastryKootaScoreResponse.fromJson({
          'score': 0,
          'maxScore': 7,
          'detail': 'Invalid score without a factor',
        }),
        throwsArgumentError,
      );
    },
  );

  test('future factor names keep the safe unknown display fallback', () {
    for (final identity in [
      {'factor': 'Future Factor'},
      {'factor': 'Bhakoot', 'vedicFactor': 'Future Factor'},
    ]) {
      final score = SynastryKootaScoreResponse.fromJson({
        ...identity,
        'score': 0,
        'maxScore': 7,
        'detail': 'Future detail',
      }).toEntity();
      expect(score.vedicFactor.name, 'unknown');
    }
  });

  test('saved legacy score details still render without localized fields', () {
    for (final localizedFields in [
      <String, dynamic>{},
      {'detailLabel': null},
      {'detailLabel': 'Same varna'},
    ]) {
      final score = SynastryKootaScoreResponse.fromJson({
        'vedicFactor': 'Varna',
        'score': 1,
        'maxScore': 1,
        'detail': 'Same varna',
        ...localizedFields,
      }).toEntity();
      expect(score.detail, 'Same varna');
    }
  });

  test('uses safe unknown fallbacks only for partner display values', () {
    final response = SynastryTightConjunctionResponse.fromJson({
      'planetA': 'Future Planet',
      'planetB': 'Ketu',
      'sign': 'Future Sign',
      'orbDegrees': 1.3,
    });
    final score = SynastryKootaScoreResponse.fromJson({
      'vedicFactor': 'Future Factor',
      'score': 0,
      'maxScore': 1,
      'detail': 'Partner-owned additive factor',
    });

    expect(response.planetA, AstrologyPlanet.unknown);
    expect(response.sign, ZodiacSign.unknown);
    expect(score.vedicFactor.name, 'unknown');
  });
}
