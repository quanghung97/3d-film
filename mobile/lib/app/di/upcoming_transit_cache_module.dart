import 'package:injectable/injectable.dart';
import 'package:path_provider/path_provider.dart';
import 'package:astara/core/storage/conversation_cache_cipher.dart';
import 'package:astara/core/storage/secure_store.dart';
import 'package:astara/data/transit/datasources/upcoming_transit_file_cache.dart';
import 'package:astara/domain/transit/i_upcoming_transit_cache.dart';

/// Provides the cache Home's orbit opens on while it refreshes.
@module
abstract class UpcomingTransitCacheModule {
  /// Encrypted under its own per-owner key, so clearing it never touches
  /// the Conversation cache's key.
  @lazySingleton
  IUpcomingTransitCache upcomingTransitCache(SecureStore secureStore) =>
      UpcomingTransitFileCache(
        getApplicationSupportDirectory,
        ConversationCacheCipher(
          secureStore,
          keyPrefix: UpcomingTransitFileCache.keyPrefix,
        ),
      );
}
