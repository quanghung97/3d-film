import 'package:injectable/injectable.dart';
import 'package:isar_community/isar.dart';
import 'package:path_provider/path_provider.dart';
import 'package:lifelight/core/storage/secure_store.dart';
import 'package:lifelight/core/storage/conversation_cache_cipher.dart';
import 'package:lifelight/data/conversation/datasources/conversation_isar_data_source.dart';
import 'package:lifelight/data/conversation/datasources/conversation_list_local_data_source.dart';
import 'package:lifelight/data/conversation/models/local/conversation_cache_record.dart';
import 'package:lifelight/domain/conversation/i_conversation_cache.dart';

/// Provides the one durable Conversation cache used by list and detail.
@module
abstract class ConversationCacheModule {
  /// Opens the app-sandboxed Isar store before dependent services resolve.
  @preResolve
  @lazySingleton
  Future<Isar> conversationIsar() async {
    final directory = await getApplicationDocumentsDirectory();
    return Isar.open(
      [ConversationCacheRecordSchema],
      directory: directory.path,
      name: 'lifelight-conversation-cache',
      inspector: false,
    );
  }

  /// Exposes only the domain cache contract to presentation and BLoCs.
  @lazySingleton
  IConversationCache conversationCache(Isar isar, SecureStore secureStore) =>
      ConversationIsarDataSource(
        isar,
        cipher: ConversationCacheCipher(secureStore),
        legacyReader: ConversationListLocalDataSource(secureStore),
      );
}
