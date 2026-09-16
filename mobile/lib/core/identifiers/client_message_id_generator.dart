import 'package:injectable/injectable.dart';
import 'package:uuid/uuid.dart';

/// Generates client ids used to identify one logical message submission.
abstract interface class IClientMessageIdGenerator {
  /// Returns a new RFC 4122 version-four UUID.
  String generate();
}

/// Default UUID-backed client message id generator.
@LazySingleton(as: IClientMessageIdGenerator)
final class UuidClientMessageIdGenerator implements IClientMessageIdGenerator {
  /// Creates a generator backed by the package UUID implementation.
  const UuidClientMessageIdGenerator();

  @override
  String generate() => const Uuid().v4();
}
