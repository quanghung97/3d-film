import 'package:lifelight/data/core/api_response.dart';
import 'package:lifelight/data/transit/apis/transit_api.dart';
import 'package:lifelight/data/transit/models/responses/transit_news_response.dart';
import 'package:lifelight/data/transit/models/responses/upcoming_transits_response.dart';

/// Scripted stand-in for [TransitApi], faking the wire **as JSON** rather than
/// as already-built entities.
///
/// That is the point: a repository-level fake skips `fromJson`, which is
/// exactly the layer that once threw on a payload missing
/// `westernEquivalentAspectType` and blanked the whole section. Feeding real
/// maps through the production mapping keeps that path covered.
class FakeTransitApi implements TransitApi {
  FakeTransitApi({
    Map<String, dynamic>? payload,
    Map<String, dynamic>? upcomingPayload,
    this.error,
  }) : payload = payload ?? latestPayload(),
       upcomingPayload = upcomingPayload ?? upcomingTransitsPayload();

  /// The `data` object the latest read's envelope carries.
  Map<String, dynamic> payload;

  /// The `data` object the upcoming-transits read's envelope carries.
  Map<String, dynamic> upcomingPayload;

  /// Thrown instead of answering either read when set, for the failure path.
  Object? error;

  int callCount = 0;
  String? lastRequestedMode;
  final upcomingLanguages = <String>[];

  @override
  Future<ApiResponse<TransitNewsResponse>> getLatest(String mode) async {
    callCount++;
    lastRequestedMode = mode;
    final error = this.error;
    if (error != null) throw error;
    return ApiResponse<TransitNewsResponse>(
      success: true,
      message: 'OK',
      data: TransitNewsResponse.fromJson(payload),
    );
  }

  @override
  Future<ApiResponse<UpcomingTransitsResponse>> getUpcomingTransits(
    String languageCode,
  ) async {
    upcomingLanguages.add(languageCode);
    final error = this.error;
    if (error != null) throw error;
    return ApiResponse<UpcomingTransitsResponse>(
      success: true,
      message: 'OK',
      data: UpcomingTransitsResponse.fromJson(upcomingPayload),
    );
  }

  /// `GET /home/upcoming-transits` data, shaped as the backend serialises it.
  static Map<String, dynamic> upcomingTransitsPayload({
    List<Map<String, dynamic>>? cards,
  }) {
    final resolved = cards ?? <Map<String, dynamic>>[upcomingCardJson()];
    return <String, dynamic>{
      'cards': resolved,
      'asOf': '2026-10-04T02:00:00.000Z',
      'empty': resolved.isEmpty,
    };
  }

  /// One `UpcomingTransitCardDto`, every field present as the contract lists
  /// it.
  static Map<String, dynamic> upcomingCardJson({
    String id = 'card-saturn',
    String kind = 'event',
    String eventType = 'Sign_Change',
    String planet = 'Saturn',
    String sign = 'Pisces',
    String title = 'Steady work, lasting results',
    String narrative = 'Saturn settles into your 12th house.',
    String astroNote =
        'Saturn transits your 12th house in Pisces during your Moon–Saturn '
        'period.',
    List<String> chatQuestions = const ['What should I let go of this season?'],
    String sortAtUtc = '2026-11-27T07:00:00.000Z',
    String? entryAtUtc = '2026-11-20T00:00:00.000Z',
    String? exactAtUtc = '2026-11-27T07:00:00.000Z',
    String? exitAtUtc = '2027-01-10T12:30:00.000Z',
  }) => <String, dynamic>{
    'id': id,
    'kind': kind,
    'eventType': eventType,
    'planet': planet,
    'sign': sign,
    'house': 12,
    'title': title,
    'narrative': narrative,
    'astroNote': astroNote,
    'chatQuestions': chatQuestions,
    'highlighted': false,
    'resonance': 'indirect',
    'sortAtUtc': sortAtUtc,
    'milestones': <String, dynamic>{
      'entryAtUtc': entryAtUtc,
      'exactAtUtc': exactAtUtc,
      'exitAtUtc': exitAtUtc,
      'earlierMilestoneMissing': false,
    },
  };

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
