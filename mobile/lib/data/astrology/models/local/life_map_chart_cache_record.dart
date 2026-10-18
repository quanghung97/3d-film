import 'package:isar_community/isar.dart';

part 'life_map_chart_cache_record.isar.dart';

// Generated with isar_community_generator 3.3.2 in an isolated Dart 3.12 fixture.
// Keep its output as .isar.dart, like Conversation, outside app .g.dart builds.
@collection
class LifeMapChartCacheRecord {
  Id id = Isar.autoIncrement;

  @Index(unique: true, composite: [CompositeIndex('cacheKey')])
  late String ownerUserId;

  late String cacheKey;
  late String encryptedPayload;
}
