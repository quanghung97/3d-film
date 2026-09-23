import 'package:lifelight/domain/astrology/entities/astrology_mode.dart';
import 'package:lifelight/data/core/api_response.dart';
import 'package:lifelight/data/transit/apis/transit_api.dart';
import 'package:lifelight/data/transit/models/responses/transit_news_response.dart';

/// Scripted stand-in for [TransitApi], faking the wire **as JSON** rather than
/// as already-built entities.
///
/// That is the point: a repository-level fake skips `fromJson`, which is
/// exactly the layer that once threw on a payload missing
/// `westernEquivalentAspectType` and blanked the whole section. Feeding real
/// maps through the production mapping keeps that path covered.
class FakeTransitApi implements TransitApi {
  FakeTransitApi({Map<String, dynamic>? payload, this.error})
    : payload = payload ?? latestPayload();

  /// The `data` object the envelope carries.
  Map<String, dynamic> payload;

  /// Thrown instead of returning [payload] when set, for the failure path.
  Object? error;

  int callCount = 0;
  AstrologyMode? lastRequestedMode;

  @override
  Future<ApiResponse<TransitNewsResponse>> getLatest(String mode) async {
    callCount++;
    lastRequestedMode = AstrologyMode.values.byName(mode);
    final error = this.error;
    if (error != null) throw error;
    return ApiResponse<TransitNewsResponse>(
      success: true,
      message: 'OK',
      data: TransitNewsResponse.fromJson(payload),
    );
  }

  /// One event and one aspect, shaped exactly as the backend serialises them.
  static Map<String, dynamic> latestPayload({
    List<Map<String, dynamic>>? events,
    List<Map<String, dynamic>>? aspects,
  }) => <String, dynamic>{
    'asOf': '2026-09-21T02:00:00.000Z',
    'empty': (events ?? const []).isEmpty && (aspects ?? const []).isEmpty,
    'events': events ?? <Map<String, dynamic>>[eventJson()],
    'aspects': aspects ?? <Map<String, dynamic>>[aspectJson()],
  };

  static Map<String, dynamic> eventJson({
    String id = 'evt-moon',
    String planet = 'Moon',
    String sign = 'Taurus',
    String eventType = 'Nakshatra_Change',
  }) => <String, dynamic>{
    'id': id,
    'planet': planet,
    'eventType': eventType,
    'occursAtUtc': '2026-09-21T02:00:00.000Z',
    'occursAtLocal': '2026-09-21T09:00:00+07:00',
    'timezone': 'Asia/Ho_Chi_Minh',
    'from': 'Krittika',
    'to': 'Rohini',
    'longitude': 45.5,
    'sign': sign,
    'nakshatra': 'Rohini',
    'nakshatraLord': 'Moon',
    'pada': 2,
  };

  static Map<String, dynamic> aspectJson({
    String aspectingPlanet = 'Moon',
    String aspectedPlanet = 'Mercury',
    String aspectingSign = 'Aries',
    String aspectedSign = 'Libra',
    int aspectHouse = 7,
    String? westernEquivalentAspectType = 'OPPOSITION',
    bool aspectedRetrograde = false,
  }) => <String, dynamic>{
    'pairKey': '$aspectingPlanet:$aspectedPlanet:${aspectHouse}th House',
    'aspectingPlanet': aspectingPlanet,
    'aspectedPlanet': aspectedPlanet,
    'aspectType': '${aspectHouse}th House',
    'aspectHouse': aspectHouse,
    // Both keys are omitted entirely when null, mimicking a backend older
    // than the derivation.
    'westernEquivalentAspectType': ?westernEquivalentAspectType,
    if (westernEquivalentAspectType != null)
      'aspectSource': 'PARASHARA_DRISHTI',
    'entryAtUtc': '2026-09-21T00:56:00.000Z',
    'entryAtLocal': '2026-09-21T07:56:00+07:00',
    'exactAtUtc': '2026-09-21T02:50:00.000Z',
    'exactAtLocal': '2026-09-21T09:50:00+07:00',
    'exitAtUtc': '2026-09-21T04:45:00.000Z',
    'exitAtLocal': '2026-09-21T11:45:00+07:00',
    'timezone': 'Asia/Ho_Chi_Minh',
    'orb': 0.0000567,
    'aspectingRetrograde': false,
    'aspectedRetrograde': aspectedRetrograde,
    'aspectingSign': aspectingSign,
    'aspectedSign': aspectedSign,
  };
}
