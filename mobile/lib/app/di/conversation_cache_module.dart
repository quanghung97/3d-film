import 'package:injectable/injectable.dart';
import 'package:isar_community/isar.dart';
import 'package:path_provider/path_provider.dart';
import 'package:lifelight/core/storage/secure_store.dart';
import 'package:lifelight/core/storage/conversation_cache_cipher.dart';
import 'package:lifelight/data/conversation/datasources/conversation_isar_data_source.dart';
import 'package:lifelight/data/conversation/datasources/conversation_list_local_data_source.dart';
import 'package:lifelight/data/conversation/models/local/conversation_cache_record.dart';
import 'package:lifelight/domain/conversation/i_conversation_cache.dart';
import 'package:lifelight/data/astrology/datasources/life_map_chart_isar_data_source.dart';
import 'package:lifelight/data/astrology/models/local/life_map_chart_cache_record.dart';
import 'package:lifelight/domain/astrology/i_life_map_chart_cache.dart';

/// Provides the one durable Conversation cache used by list and detail.
@module
abstract class ConversationCacheModule {
  /// Opens the app-sandboxed Isar store before dependent services resolve.
  @preResolve
  @lazySingleton
  Future<Isar> conversationIsar() async {
    final directory = await getApplicationDocumentsDirectory();
    return Isar.open(
      [ConversationCacheRecordSchema, LifeMapChartCacheRecordSchema],
      directory: directory.path,
      name: 'lifelight-conversation-cache',
      inspector: false,
    );
  }

  @lazySingleton
  LifeMapChartIsarDataSource lifeMapChartDataSource(
    Isar isar,
    SecureStore secureStore,
  ) => LifeMapChartIsarDataSource(
    isar,
    cipher: ConversationCacheCipher(
      secureStore,
      keyPrefix: LifeMapChartIsarDataSource.keyPrefix,
    ),
  );

  @lazySingleton
  ILifeMapChartCache lifeMapChartCache(LifeMapChartIsarDataSource cache) =>
      cache;

  /// Exposes only the domain cache contract to presentation and BLoCs.
  @lazySingleton
  IConversationCache conversationCache(Isar isar, SecureStore secureStore) =>
      ConversationIsarDataSource(
        isar,
        cipher: ConversationCacheCipher(secureStore),
        legacyReader: ConversationListLocalDataSource(secureStore),
      );
}
