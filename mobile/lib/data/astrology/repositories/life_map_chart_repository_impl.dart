import 'package:injectable/injectable.dart';
import 'package:lifelight/data/astrology/models/requests/pratyantardasha_request.dart';
import 'package:lifelight/data/astrology/models/responses/pratyantardasha_response.dart';
import 'package:lifelight/domain/astrology/entities/astrology_mode.dart';
import 'package:lifelight/domain/astrology/entities/chart_life_period.dart';
import 'package:lifelight/shared/extensions/datetime_extensions.dart';
import 'package:lifelight/data/astrology/apis/life_map_chart_api.dart';
import 'package:lifelight/data/astrology/models/responses/life_map_chart_response.dart';
import 'package:lifelight/data/core/api_response_extensions.dart';
import 'package:lifelight/data/core/failures/repository_failure_guard.dart';
import 'package:lifelight/domain/astrology/entities/partner_chart_result.dart';
import 'package:lifelight/domain/astrology/i_life_map_chart_repository.dart';

/// Backend-backed implementation of the Life Map chart detail read.
@LazySingleton(as: ILifeMapChartRepository)
class LifeMapChartRepositoryImpl implements ILifeMapChartRepository {
  LifeMapChartRepositoryImpl(this._api);

  final LifeMapChartApi _api;

  @override
  Future<List<ChartLifePeriod>> loadMinorPeriods({
    required ChartLifePeriod parent,
    required AstrologyMode mode,
  }) async => guardFailure(() async {
    final response = await _api.getMinorPeriods(
      PratyantardashaRequest(
        antarPlanet: parent.planet,
        antarStartDate: parent.start.toYYYYMMDD(),
        antarEndDate: parent.end.toYYYYMMDD(),
        mode: mode,
      ),
    );
    return response.requireData().toEntity();
  });

  @override
  Future<PartnerChartResult?> loadChart() async => guardFailure(() async {
    return (await _api.getChart()).requireData().toEntity();
  });
}
