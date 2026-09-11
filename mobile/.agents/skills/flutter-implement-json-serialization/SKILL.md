---
name: flutter-implement-json-serialization
description: Implement and test small dependency-free Dart model fromJson/toJson logic without code generation. Use for simple models in repositories that intentionally use manual JSON parsing; do not use when Freezed/json_serializable or another generator already owns the model, and do not mix HTTP, repository, or failure policy into serialization.
---

# Implement Manual JSON Serialization

**Required repository context:** Read [current paths and APIs](../../rules/repository-context.md) before applying examples.
**Required test-first workflow:** Follow [mobile testing policy](../../rules/testing.md). Write failing tests before behavior implementation; UI work requires widget and integration coverage with centralized feature or
component keys, following the owning production structure. and `find.byKey`. Pure data/state changes use focused unit tests; skill-only changes use [skill verification](../../rules/skill-verification.md).

## Confirm manual parsing is appropriate

Inspect neighboring models and dependencies. Use manual serialization only for a small, stable model or a repository that deliberately avoids code generation. If the project already uses json_serializable/Freezed for this model family, follow that convention instead.

## Define the contract

- Record required, optional, nullable, default, enum, nested, list/map, number, and timestamp semantics from real examples or documentation.
- Distinguish an absent key from an explicit `null` when behavior differs.
- Keep wire keys in serialization code and domain invariants in domain/value objects.
- Decide whether unknown keys are ignored and how unknown enum values behave.
- For a closed business value, use the canonical enum in the model and an explicit, tested wire mapping; never represent it as `String`, rely on `.name`, or create a second enum just for serialization. Keep free text and opaque values as `String`.
- Do not silently coerce malformed values unless the external contract requires it.
- For every handwritten request or response model field, add an adjacent Dart
  doc comment (`///`) explaining its contract meaning. Include wire-key,
  nullability/default, unit/format, and allowed-value details when relevant;
  do not merely repeat the field name.

## Implement narrowly

```dart
final class UserDto {
  const UserDto({required this.id, required this.name, this.age});

  factory UserDto.fromJson(Map<String, Object?> json) {
    return UserDto(
      id: json['id'] as String,
      name: json['name'] as String,
      age: json['age'] as int?,
    );
  }

  final String id;
  final String name;
  final int? age;

  Map<String, Object?> toJson() => <String, Object?>{
        'id': id,
        'name': name,
        if (age != null) 'age': age,
      };
}
```

Use small private parsing helpers or converters for repeated irregular fields. Keep HTTP status handling, response envelopes, retries, authentication, and repository exception translation outside the model.

Put DTO-to-entity logic in a colocated extension, not inside serialization and not in a generic mapper folder by default.

## Write tests before implementation

Cover a representative payload, required-field failure, missing versus null optional fields, nested values, empty collections, accepted numeric representations, unknown enums, timestamp semantics, and round-trip behavior when the contract promises it. Format, analyze, and run the matching production-mirrored test path.
