import 'package:lifelight/domain/astrology/entities/astrology_mode.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/data/synastry/models/requests/create_synastry_turn_request.dart';
import 'package:lifelight/data/synastry/models/requests/create_synastry_profile_request.dart';
import 'package:lifelight/data/synastry/models/responses/synastry_profile_response.dart';
import 'package:lifelight/data/synastry/models/responses/synastry_turn_response.dart';
import 'package:lifelight/data/synastry/models/responses/synastry_wallet_response.dart';
import 'package:lifelight/domain/synastry/entities/synastry_profile.dart';
import 'package:lifelight/domain/synastry/entities/synastry_turn.dart';
import 'package:lifelight/domain/synastry/entities/synastry_wallet.dart';

void main() {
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
            );
            final wire = request.toJson();
            expect(wire['relationshipIntent'], intent.name);
            expect(wire['astrologyMode'], mode.name);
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
      sexualOrientation: SynastryProfileOrientation.other,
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
      'sexualOrientation': 'other',
      'astrologyMode': 'vedic',
    });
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

  test(
    'parses sealed, teaser and full projections without inventing content',
    () {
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

      final teaser = SynastryTurnResponse.fromJson({
        ...base,
        'status': 'answered_opened',
        'contentAccess': 'teaser',
        'resultText': 'Visible teaser',
      }).toEntity();
      expect(teaser.resultText, 'Visible teaser');
      expect(teaser.result, isNull);
      final misplacedTeaser = SynastryTurnResponse.fromJson({
        ...base,
        'status': 'answered_opened',
        'contentAccess': 'teaser',
        'resultText': 'Visible teaser',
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
          'ashtaKoota': {'scores': [], 'total': 28, 'maxTotal': 36},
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
      }).toEntity();
      expect(misplacedTeaser.result, isNull);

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
              {'factor': 'Varna', 'score': 1, 'maxScore': 1, 'detail': 'Same'},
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
    },
  );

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
}
