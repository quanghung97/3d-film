import 'dart:convert';
import 'dart:math';

import 'package:injectable/injectable.dart';
import 'package:lifelight/core/network/token_interceptor.dart';
import 'package:lifelight/data/core/failures/repository_failure_guard.dart';
import 'package:lifelight/core/storage/secure_store.dart';
import 'package:lifelight/data/core/api_response_extensions.dart';
import 'package:lifelight/data/auth/models/responses/auth_user_response.dart';
import 'package:lifelight/data/user/apis/user_api.dart';
import 'package:lifelight/data/user/models/update_user_timezone_request.dart';
import 'package:lifelight/domain/auth/entities/user_entity.dart';
import 'package:lifelight/domain/user/i_user_repository.dart';

@LazySingleton(as: IUserRepository)
class UserRepositoryImpl implements IUserRepository {
  UserRepositoryImpl(this._api, this._secureStore);

  final UserApi _api;
  final SecureStore _secureStore;

  /// Where the pending deletion's idempotency key lives.
  ///
  /// It MUST outlive the process: after the first request every session is
  /// revoked, so this key becomes the only handle the client has on its own
  /// deletion. Regenerating it on relaunch would start a second deletion
  /// instead of resolving the first.
  static const _deletionKeyStorageKey = 'app.deleteAccount.idempotencyKey';

  @override
  Future<UserEntity> fetchMe() async => guardFailure(() async {
    return (await _api.fetchMe()).requireData().toEntity();
  });

  @override
  Future<UserEntity> updateTimezone(
    String timezone, {
    bool Function()? isSessionCurrent,
  }) async => guardFailure(() async {
    return (await _api.updateTimezone(
      UpdateUserTimezoneRequest(timezone: timezone),
      extras: isSessionCurrent == null
          ? null
          : {TokenInterceptor.requestCurrentKey: isSessionCurrent},
    )).requireData().toEntity();
  });

  @override
  Future<void> deleteAccount() async {
    final key = await _resolveIdempotencyKey();
    await guardFailure(() async {
      await _api.deleteAccount(key);
      // Only on success: a failed attempt must keep the key so the retry
      // resolves the SAME deletion rather than opening a new one.
      await _secureStore.delete(_deletionKeyStorageKey);
    });
  }

  /// Reuse a stored key when a previous attempt is still unresolved, otherwise
  /// mint one. 32 bytes of `Random.secure()` — well past the 128 bits the
  /// server requires, since a guessable key would let someone else resolve
  /// another user's deletion once sessions are gone.
  Future<String> _resolveIdempotencyKey() async {
    final existing = await _secureStore.read(_deletionKeyStorageKey);
    if (existing != null && existing.isNotEmpty) return existing;

    final random = Random.secure();
    final bytes = List<int>.generate(32, (_) => random.nextInt(256));
    final key = base64UrlEncode(bytes).replaceAll('=', '');
    await _secureStore.write(_deletionKeyStorageKey, key);
    return key;
  }
}
