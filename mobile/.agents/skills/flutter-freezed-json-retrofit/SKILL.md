---
name: flutter-freezed-json-retrofit
description: Use when adding or updating Freezed and json_serializable DTOs plus Retrofit/Dio API declarations in a Flutter repository that already uses those packages, especially when backend closed value sets must become Dart enums; do not use for manual dependency-free JSON models or repositories without this stack.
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

### Classify closed values before choosing `String`

Before converting a backend payload, inspect the producer's DTO/entity/schema and the existing UI/domain options. For every `String` field, decide whether it is:

- **Free text or an opaque value** — keep `String` for names, IDs, tokens, URLs, dates/timestamps, language codes when the supported catalog is not owned here, and provider/engine values that are intentionally open-ended.
- **A closed business value set** — use the existing canonical enum for statuses, modes, categories, plans, preferences, and other values whose allowed members are defined by the backend contract.

This is non-negotiable for new or modified models: do not declare a closed field as `String` and plan to type it later. Reuse one canonical enum across presentation state, domain entities, repository contracts, and DTO/request fields. If the only enum currently lives under `presentation/`, move its declaration to an appropriate domain/shared file and let the UI import it; never make a data model import a presentation file or create a second copy.

Audit every layer before editing: the BLoC/event state, domain entity/submission, request/response DTO, generated serializer, and tests must all carry the same enum type. A value that is only open-ended or opaque may remain `String`; do not weaken a closed contract merely to avoid updating callers or generated output.

Treat the JSON key and the enum value as two separate mappings:

```dart
enum OnboardingReadingVoice {
  @JsonValue('digital_soulmate')
  digitalSoulmate,
}

@JsonKey(
  name: 'preferred_interpretation_style',
)
required OnboardingReadingVoice preferredInterpretationStyle,
```

`@JsonKey(name: ...)` maps the object key. Annotate every enum member with `@JsonValue` for the exact backend value, such as `digitalSoulmate` ↔ `digital_soulmate`; do not assume Dart `.name` is the wire value unless the contract proves it. A shared enum file may import `json_annotation` for this serialization metadata; keep localized display extensions in presentation and do not make data models import presentation files. Do not add a hand-written `fromWireValue`/`firstWhere` parser or inline casts in `toEntity()` for a normal closed enum; let `json_serializable` generate the enum map. Use a custom `fromJson` converter only for a genuinely irregular payload that annotations cannot express, and test that exception explicitly.

Choose the unknown-value policy deliberately for each response field. Fail fast for a required value when silently choosing a different business meaning would be unsafe, or add an explicit `unknown` enum member/fallback only when the product has a safe behavior. For optional fields, consider `nullForUndefinedEnumValue` only when null is semantically valid. Test the selected policy; do not let the generator's default behavior be an accidental decision.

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

Test representative JSON, exact enum wire values, optional/null fields, the chosen unknown-enum policy, custom converters, nested lists/maps, numeric and timestamp irregularities, mapping invariants, endpoint parameter encoding, and repository failure translation. Keep tests under the matching `test/data/<feature>/` path. When a UI enum is promoted for data/domain reuse, test both the onboarding choices and the API model with the same enum type.

## Finish

Format handwritten Dart, analyze, run focused tests, and verify generated output is current. Ensure no package-specific type leaks into domain or presentation.
