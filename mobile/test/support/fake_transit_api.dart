import 'package:astara/data/core/api_response.dart';
import 'package:astara/data/transit/apis/transit_api.dart';
import 'package:astara/data/transit/models/responses/upcoming_transits_response.dart';

/// Scripted Upcoming Events API that exercises production JSON mapping.
class FakeTransitApi implements TransitApi {
  FakeTransitApi({Map<String, dynamic>? upcomingPayload, this.error})
    : upcomingPayload = upcomingPayload ?? upcomingTransitsPayload();

  Map<String, dynamic> upcomingPayload;
  Object? error;
  final upcomingLanguages = <String>[];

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
}
