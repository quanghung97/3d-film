import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:injectable/injectable.dart';

/// Minimal key/value secure storage seam owned by the app.
///
/// Wrapping `FlutterSecureStorage` behind this interface keeps the third-party
/// API out of the rest of the codebase and lets tests supply a trivial
/// in-memory fake.
abstract interface class SecureStore {
  Future<String?> read(String key);
  Future<void> write(String key, String value);
  Future<void> delete(String key);
}

@LazySingleton(as: SecureStore)
class FlutterSecureStore implements SecureStore {
  FlutterSecureStore(this._storage);

  final FlutterSecureStorage _storage;

  @override
  Future<String?> read(String key) => _storage.read(key: key);

  @override
  Future<void> write(String key, String value) =>
      _storage.write(key: key, value: value);

  @override
  Future<void> delete(String key) => _storage.delete(key: key);
}
