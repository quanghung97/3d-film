import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/core/storage/installation_id.dart';
import 'package:lifelight/core/storage/secure_store.dart';
import 'package:lifelight/data/auth/datasources/local_auth_session_store.dart';

void main() {
  test(
    'reuses one securely persisted UUID across instances and logout',
    () async {
      final store = _MemoryStore();
      final installationId = InstallationId(store);
      final ids = await Future.wait([
        installationId.get(),
        installationId.get(),
      ]);
      final first = ids.first;
      expect(ids, [first, first]);

      expect(
        first,
        matches(
          RegExp(
            r'^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$',
          ),
        ),
      );
      expect(await InstallationId(store).get(), first);

      await LocalAuthSessionStore(store).clear();

      expect(await InstallationId(store).get(), first);
    },
  );
}

final class _MemoryStore implements SecureStore {
  final values = <String, String>{};

  @override
  Future<void> delete(String key) async => values.remove(key);

  @override
  Future<String?> read(String key) async => values[key];

  @override
  Future<void> write(String key, String value) async => values[key] = value;
}
