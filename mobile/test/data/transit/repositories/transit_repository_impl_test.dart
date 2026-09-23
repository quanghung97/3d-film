import 'package:lifelight/domain/astrology/entities/astrology_mode.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/data/transit/repositories/transit_repository_impl.dart';

import '../../../support/fake_transit_api.dart';

void main() {
  test(
    'serializes the selected conversation mode on the latest read',
    () async {
      final api = FakeTransitApi();
      final repository = TransitRepositoryImpl(api);

      await repository.loadLatest(AstrologyMode.vedic);
      expect(api.lastRequestedMode, AstrologyMode.vedic);
      await repository.loadLatest(AstrologyMode.western);
      expect(api.lastRequestedMode, AstrologyMode.western);
    },
  );
}
