import 'dart:convert';

import 'package:isar_community/isar.dart';
import 'package:lifelight/core/storage/conversation_cache_cipher.dart';
import 'package:lifelight/core/storage/owner_write_fence.dart';
import 'package:lifelight/data/astrology/models/local/life_map_chart_cache_record.dart';
import 'package:lifelight/data/astrology/models/responses/life_map_chart_response.dart';
import 'package:lifelight/data/astrology/models/responses/pratyantardasha_response.dart';
import 'package:lifelight/domain/astrology/i_life_map_chart_cache.dart';

/// Encrypted DTO cache sharing the app's existing Isar database.
class LifeMapChartIsarDataSource implements ILifeMapChartCache {
  LifeMapChartIsarDataSource(
    this._isar, {
    required ConversationCacheCipher cipher,
    // ignore: prefer_initializing_formals
  }) : _cipher = cipher;

  static const keyPrefix = 'app.life_map_chart_cache_key.v1.';
  final Isar _isar;
  final ConversationCacheCipher _cipher;
  final _writes = OwnerWriteFence();
  final _generations = <String, int>{};
  int _revision = 0;

  /// Also fences cleanup while the repository is still resolving its owner.
  int get revision => _revision;
  int ownerGeneration(String ownerUserId) => _generations[ownerUserId] ?? 0;

  Future<LifeMapChartResponse?> readChart({
    required String ownerUserId,
    required String cacheKey,
  }) => _read(ownerUserId, cacheKey, (json) {
    if (!json.containsKey('chartResult')) {
      throw const FormatException('Missing chart cache content');
    }
    return LifeMapChartResponse.fromJson(json);
  });

  Future<PratyantardashaResponse?> readMinorPeriods({
    required String ownerUserId,
    required String cacheKey,
  }) => _read(ownerUserId, cacheKey, PratyantardashaResponse.fromJson);

  Future<void> writeChart({
    required String ownerUserId,
    required String cacheKey,
    required LifeMapChartResponse response,
    required int ownerGeneration,
    Future<bool> Function()? isCurrent,
  }) => _write(ownerUserId, cacheKey, response, ownerGeneration, isCurrent);

  Future<void> writeMinorPeriods({
    required String ownerUserId,
    required String cacheKey,
    required PratyantardashaResponse response,
    required int ownerGeneration,
    Future<bool> Function()? isCurrent,
  }) => _write(ownerUserId, cacheKey, response, ownerGeneration, isCurrent);

  Future<T?> _read<T>(
    String ownerUserId,
    String cacheKey,
    T Function(Map<String, dynamic>) decode,
  ) async {
    final generation = ownerGeneration(ownerUserId);
    try {
      final record = await _isar.lifeMapChartCacheRecords
          .getByOwnerUserIdCacheKey(ownerUserId, cacheKey);
      if (record == null) return null;
      final plaintext = await _cipher.decrypt(
        ownerUserId: ownerUserId,
        envelope: record.encryptedPayload,
      );
      final result = decode(jsonDecode(plaintext) as Map<String, dynamic>);
      return ownerGeneration(ownerUserId) == generation ? result : null;
    } on Object {
      // Local corruption or unavailable storage must not block revalidation.
      return null;
    }
  }

  Future<void> _write(
    String ownerUserId,
    String cacheKey,
    Object response,
    int generation,
    Future<bool> Function()? isCurrent,
  ) => _writes.write(ownerUserId, () async {
    bool generationMatches() => ownerGeneration(ownerUserId) == generation;
    try {
      if (!generationMatches() || (isCurrent != null && !await isCurrent())) {
        return;
      }
      if (!generationMatches()) return;
      final payload = await _cipher.encrypt(
        ownerUserId: ownerUserId,
        plaintext: jsonEncode(response),
      );
      if (!generationMatches() || (isCurrent != null && !await isCurrent())) {
        return;
      }
      if (!generationMatches()) return;
      await _isar.writeTxn(() async {
        await _isar.lifeMapChartCacheRecords.putByOwnerUserIdCacheKey(
          LifeMapChartCacheRecord()
            ..ownerUserId = ownerUserId
            ..cacheKey = cacheKey
            ..encryptedPayload = payload,
        );
      });
    } on Object {
      // A cache write is best-effort; the remote result remains usable.
    }
  });

  @override
  Future<void> clearOwner({required String ownerUserId}) {
    ++_revision;
    _generations[ownerUserId] = ownerGeneration(ownerUserId) + 1;
    return _writes.clear(ownerUserId, () async {
      try {
        await _isar.writeTxn(() async {
          await _isar.lifeMapChartCacheRecords
              .where()
              .ownerUserIdEqualToAnyCacheKey(ownerUserId)
              .deleteAll();
        });
      } finally {
        await _cipher.deleteKey(ownerUserId: ownerUserId);
      }
    });
  }
}
