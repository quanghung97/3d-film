import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:injectable/injectable.dart';
import 'package:lifelight/data/astrology/apis/life_map_chart_api.dart';
import 'package:lifelight/data/astrology/datasources/life_map_chart_isar_data_source.dart';
import 'package:lifelight/data/astrology/models/requests/pratyantardasha_request.dart';
import 'package:lifelight/data/astrology/models/responses/life_map_chart_response.dart';
import 'package:lifelight/data/astrology/models/responses/pratyantardasha_response.dart';
import 'package:lifelight/data/auth/datasources/local_auth_session_store.dart';
import 'package:lifelight/data/core/api_response_extensions.dart';
import 'package:lifelight/data/core/failures/repository_failure_guard.dart';
import 'package:lifelight/domain/astrology/entities/astrology_mode.dart';
import 'package:lifelight/domain/astrology/entities/chart_life_period.dart';
import 'package:lifelight/domain/astrology/entities/partner_chart_result.dart';
import 'package:lifelight/domain/astrology/i_life_map_chart_repository.dart';
import 'package:lifelight/domain/auth/entities/user_entity.dart';
import 'package:lifelight/domain/core/failures/app_failure.dart';
import 'package:lifelight/domain/core/failures/app_failure_reason.dart';
import 'package:lifelight/shared/extensions/datetime_extensions.dart';

/// Owns the remote reads and the authenticated scope of their local cache.
@LazySingleton(as: ILifeMapChartRepository)
class LifeMapChartRepositoryImpl implements ILifeMapChartRepository {
  LifeMapChartRepositoryImpl(
    this._api, {
    required LifeMapChartIsarDataSource cache,
    required LocalAuthSessionStore sessionStore,
    // ignore: prefer_initializing_formals
  }) : _cache = cache,
       // ignore: prefer_initializing_formals
       _sessionStore = sessionStore;

  final LifeMapChartApi _api;
  final LifeMapChartIsarDataSource _cache;
  final LocalAuthSessionStore _sessionStore;
  static const _cancelled = AppFailure(AppFailureReason.cancelled);

  @override
  Future<({PartnerChartResult? chart})?> readCachedChart() =>
      guardFailure(() async {
        final scope = await _captureScope();
        final response = await _cache.readChart(
          ownerUserId: scope.ownerUserId,
          cacheKey: _chartKey(scope),
        );
        await _ensureCurrent(scope);
        return response == null ? null : (chart: response.toEntity());
      });

  @override
  Future<List<ChartLifePeriod>?> readCachedMinorPeriods({
    required ChartLifePeriod parent,
    required AstrologyMode mode,
  }) => guardFailure(() async {
    final scope = await _captureScope(mode: mode);
    final response = await _cache.readMinorPeriods(
      ownerUserId: scope.ownerUserId,
      cacheKey: _minorKey(scope, parent),
    );
    await _ensureCurrent(scope);
    return response?.toEntity();
  });

  @override
  Future<List<ChartLifePeriod>> loadMinorPeriods({
    required ChartLifePeriod parent,
    required AstrologyMode mode,
  }) => guardFailure(() async {
    final scope = await _captureScope(mode: mode);
    final response = (await _api.getMinorPeriods(
      PratyantardashaRequest(
        antarPlanet: parent.planet,
        antarStartDate: parent.start.toYYYYMMDD(),
        antarEndDate: parent.end.toYYYYMMDD(),
        mode: mode,
      ),
    )).requireData();
    await _ensureCurrent(scope);
    await _cache.writeMinorPeriods(
      ownerUserId: scope.ownerUserId,
      cacheKey: _minorKey(scope, parent),
      response: response,
      ownerGeneration: scope.ownerGeneration,
      isCurrent: () => _isCurrent(scope),
    );
    await _ensureCurrent(scope);
    return response.toEntity();
  });

  @override
  Future<PartnerChartResult?> loadChart() => guardFailure(() async {
    final scope = await _captureScope();
    final response = (await _api.getChart()).requireData();
    await _ensureCurrent(scope);
    final chart = response.toEntity();
    if (chart != null && chart.mode != scope.mode) throw _cancelled;
    await _cache.writeChart(
      ownerUserId: scope.ownerUserId,
      cacheKey: _chartKey(scope),
      response: response,
      ownerGeneration: scope.ownerGeneration,
      isCurrent: () => _isCurrent(scope),
    );
    await _ensureCurrent(scope);
    return chart;
  });

  Future<_ChartCacheScope> _captureScope({AstrologyMode? mode}) async {
    final sessionRevision = _sessionStore.sessionRevision;
    final cacheRevision = _cache.revision;
    final session = await _sessionStore.read();
    if (session == null ||
        session.cachedUser.id.isEmpty ||
        sessionRevision != _sessionStore.sessionRevision ||
        cacheRevision != _cache.revision) {
      throw _cancelled;
    }
    final user = session.cachedUser;
    if (mode != null && user.astrologyMode != mode) throw _cancelled;
    return _ChartCacheScope(
      ownerUserId: user.id,
      sessionRevision: sessionRevision,
      ownerGeneration: _cache.ownerGeneration(user.id),
      fingerprint: _fingerprint(user),
      mode: user.astrologyMode,
    );
  }

  Future<bool> _isCurrent(_ChartCacheScope scope) async {
    bool revisionMatches() =>
        _sessionStore.sessionRevision == scope.sessionRevision &&
        _cache.ownerGeneration(scope.ownerUserId) == scope.ownerGeneration;
    if (!revisionMatches()) return false;
    final session = await _sessionStore.read();
    return revisionMatches() &&
        session != null &&
        _fingerprint(session.cachedUser) == scope.fingerprint;
  }

  Future<void> _ensureCurrent(_ChartCacheScope scope) async {
    if (!await _isCurrent(scope)) throw _cancelled;
  }

  String _fingerprint(UserEntity user) => sha256
      .convert(
        utf8.encode(
          jsonEncode([
            user.id, user.astrologyMode.name, user.birthDate?.toIso8601String(),
            user.birthCity,
            user.birthTimezone,
            user.birthLatitude,
            user.birthLongitude,
            user.birthHour, user.birthMinute,
            // These APIs project meaning maps to the saved account content language.
            user.language == 'vi' ? 'vi' : 'en',
          ]),
        ),
      )
      .toString();

  String _chartKey(_ChartCacheScope scope) => 'v1:${scope.fingerprint}:chart';
  String _minorKey(_ChartCacheScope scope, ChartLifePeriod parent) =>
      'v1:${scope.fingerprint}:minor:${parent.id}';
}

final class _ChartCacheScope {
  const _ChartCacheScope({
    required this.ownerUserId,
    required this.sessionRevision,
    required this.ownerGeneration,
    required this.fingerprint,
    required this.mode,
  });

  final String ownerUserId;
  final int sessionRevision;
  final int ownerGeneration;
  final String fingerprint;
  final AstrologyMode mode;
}
