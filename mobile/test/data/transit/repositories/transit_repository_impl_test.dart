import 'package:lifelight/core/network/api_exception.dart';
import 'package:lifelight/domain/astrology/entities/astrology_mode.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/data/transit/repositories/transit_repository_impl.dart';
import 'package:lifelight/domain/astrology/entities/astrology_planet.dart';
import 'package:lifelight/domain/core/failures/app_failure.dart';

import '../../../support/fake_transit_api.dart';

void main() {
  test('passes the typed astrology mode to the latest read', () async {
    final api = FakeTransitApi();
    final repository = TransitRepositoryImpl(api);

    await repository.loadLatest(AstrologyMode.vedic);
    expect(api.lastRequestedMode, 'vedic');
    await repository.loadLatest(AstrologyMode.western);
    expect(api.lastRequestedMode, 'western');
  });

  test('loads the upcoming transits the orbit can draw', () async {
    final api = FakeTransitApi(
      upcomingPayload: FakeTransitApi.upcomingTransitsPayload(
        cards: [
          FakeTransitApi.upcomingCardJson(id: 'card-1'),
          FakeTransitApi.upcomingCardJson(id: 'card-2', planet: 'Chiron'),
          FakeTransitApi.upcomingCardJson(id: 'card-3', planet: 'Venus'),
        ],
      ),
    );

    final transits = await TransitRepositoryImpl(api).loadUpcoming();

    expect(transits.map((transit) => transit.id), ['card-1', 'card-3']);
    expect(transits.last.planet, AstrologyPlanet.venus);
  });

  test('answers a quiet window with no transits, not a failure', () async {
    final api = FakeTransitApi(
      upcomingPayload: FakeTransitApi.upcomingTransitsPayload(cards: []),
    );

    expect(await TransitRepositoryImpl(api).loadUpcoming(), isEmpty);
  });

  test('turns a failed upcoming read into an app failure', () async {
    final api = FakeTransitApi(
      error: ApiException.customError(errorMessage: 'partner down'),
    );

    await expectLater(
      TransitRepositoryImpl(api).loadUpcoming(),
      throwsA(isA<AppFailure>()),
    );
  });
}
