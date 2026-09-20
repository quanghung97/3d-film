import 'package:flutter_test/flutter_test.dart';
import 'package:lifelight/core/identifiers/client_message_id_generator.dart';

void main() {
  test('generates a version-four UUID', () {
    const generator = UuidClientMessageIdGenerator();

    final id = generator.generate();

    expect(
      RegExp(
        r'^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$',
      ).hasMatch(id),
      isTrue,
    );
  });

  test('keeps the generator replaceable at the boundary', () {
    const id = '550e8400-e29b-41d4-a716-446655440000';
    const generator = _FakeClientMessageIdGenerator(id);

    expect(generator.generate(), id);
  });
}

final class _FakeClientMessageIdGenerator implements IClientMessageIdGenerator {
  const _FakeClientMessageIdGenerator(this.id);

  final String id;

  @override
  String generate() => id;
}
