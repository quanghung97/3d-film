import 'package:injectable/injectable.dart';
import 'package:uuid/uuid.dart';
import 'package:lifelight/core/storage/secure_store.dart';

/// Stable, app-installation-scoped identifier; independent of the auth session.
@LazySingleton()
class InstallationId {
  InstallationId(this._store);

  final SecureStore _store;
  static const _key = 'app.installation_id';
  Future<String>? _pending;

  Future<String> get() => _pending ??= _load();

  Future<String> _load() async {
    try {
      final stored = await _store.read(_key);
      if (stored != null && stored.isNotEmpty) return stored;
      final id = const Uuid().v4();
      await _store.write(_key, id);
      return id;
    } catch (_) {
      _pending = null;
      rethrow;
    }
  }
}
