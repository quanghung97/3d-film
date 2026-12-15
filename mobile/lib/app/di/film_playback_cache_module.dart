import 'package:astara/core/storage/conversation_cache_cipher.dart';
import 'package:astara/core/storage/secure_store.dart';
import 'package:astara/data/film/film_playback_file_cache.dart';
import 'package:astara/domain/film/i_film_playback_cache.dart';
import 'package:injectable/injectable.dart';
import 'package:path_provider/path_provider.dart';

@module
abstract class FilmPlaybackCacheModule {
  @lazySingleton
  IFilmPlaybackCache filmPlaybackCache(SecureStore secureStore) =>
      FilmPlaybackFileCache(
        getApplicationCacheDirectory,
        ConversationCacheCipher(
          secureStore,
          keyPrefix: FilmPlaybackFileCache.keyPrefix,
        ),
      );
}
