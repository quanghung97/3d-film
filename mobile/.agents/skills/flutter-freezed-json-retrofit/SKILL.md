---
name: flutter-freezed-json-retrofit
description: Add or update Freezed and json_serializable DTOs plus Retrofit/Dio API declarations in a Flutter repository that already uses those packages. Use for codegen-backed HTTP request/response models, endpoint annotations, generated-part wiring, and adjacent DTO-to-entity mapping extensions; do not use for manual dependency-free JSON models or repositories without this stack.
---

# Use Freezed, JSON Serialization, and Retrofit

**Required repository context:** Read [current paths and APIs](../../rules/repository-context.md) before applying examples.
**Required test-first workflow:** Follow [mobile testing policy](../../rules/testing.md). Write failing tests before behavior implementation; UI work requires widget and integration coverage with centralized feature or
component keys, following the owning production structure. and `find.byKey`. Pure data/state changes use focused unit tests; skill-only changes use [skill verification](../../rules/skill-verification.md).

## Inspect package versions

Read `pubspec.yaml`, the lockfile, build configuration, and neighboring generated models before choosing syntax. Freezed, json_serializable, Retrofit, and Dio APIs vary by version. Match installed versions and existing conventions; do not upgrade packages unless requested.

## Define strict models

- Model the real wire contract, including required, nullable, absent, and default semantics.
- Keep request and response DTOs in the owning feature's `data/models/` area.
- Use `@JsonKey` only where wire and Dart names or conversion behavior differ.
- Add custom converters only for demonstrated irregularities and test them.
- Do not add domain behavior to DTOs.

### Document request and response fields

Every field in a handwritten request or response DTO must have an adjacent
Dart doc comment (`///`) in the source declaration. Describe the field's
semantic role in the API contract rather than restating its identifier. When
relevant, include the wire key, nullability or default behavior, units/format,
and the allowed enum values. Keep comments above annotations so the meaning is
visible next to the field and is carried into generated documentation where
the generator supports it. Do not add these comments to generated files.

Follow the neighboring model's Freezed form. For the installed Freezed 3 factory form, use `abstract class` (or `sealed class` for a union). See the [versioned Freezed guide](https://pub.dev/packages/freezed/versions/3.2.5). A declaration shape is:

```dart
import 'package:freezed_annotation/freezed_annotation.dart';

part 'user_dto.freezed.dart';
part 'user_dto.g.dart';

@freezed
abstract class UserDto with _$UserDto {
  const factory UserDto({
    /// Stable user identifier assigned by the backend.
    required String id,

    /// Display name returned for the user-facing profile.
    required String displayName,
  }) = _UserDto;

  factory UserDto.fromJson(Map<String, dynamic> json) =>
      _$UserDtoFromJson(json);
}

extension UserDtoMapping on UserDto {
  User toEntity() => User(
        id: UserId(id),
        name: displayName,
      );
}
```

Keep a short mapping extension in the DTO file or move it to an adjacent model-specific file when long. Do not put mapping methods inside the generated model class and do not create a general `mappers/` folder by default.

## Declare Retrofit APIs

- Match the existing `@RestApi` construction and DI pattern.
- Use typed request bodies, query/path parameters, responses, and error envelopes.
- Keep transport concerns in data; never return DTOs to presentation.
- Use the repository's existing client/error adapter. Do not assume an `ApiException.fromDioException` or any other factory exists.
- Configure base URLs, timeouts, authentication, logging, and interceptors in shared networking composition rather than each endpoint.

## Generate safely

1. Change handwritten declarations only.
2. Run the repository's pinned `build_runner` command, typically `dart run build_runner build --delete-conflicting-outputs` or its FVM equivalent.
3. Inspect the diff for unexpected deletions or version-driven output changes.
4. Never patch `.freezed.dart`, `.g.dart`, Retrofit-generated clients, or DI output manually.

## Test

Test representative JSON, optional/null fields, unknown enum values, custom converters, nested lists/maps, numeric and timestamp irregularities, mapping invariants, endpoint parameter encoding, and repository failure translation. Keep tests under the matching `test/data/<feature>/` path.

## Finish

Format handwritten Dart, analyze, run focused tests, and verify generated output is current. Ensure no package-specific type leaks into domain or presentation.
