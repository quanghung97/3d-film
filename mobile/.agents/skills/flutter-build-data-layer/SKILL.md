---
name: flutter-build-data-layer
description: Build or review a Flutter feature's data/domain boundary, including repository contracts and implementations, remote or local data sources, DTOs, persistence models, typed failure translation, caching, pagination, and model-to-entity mapping. Use when adding an endpoint or storage operation, implementing a repository, or preventing transport types from leaking into feature-first Clean Architecture.
---

# Build a Flutter Data Layer

**Required repository context:** Read [current paths and APIs](../../rules/repository-context.md) before applying examples.
**Required test-first workflow:** Follow [mobile testing policy](../../rules/testing.md). Write failing tests before behavior implementation; UI work requires widget and integration coverage with centralized feature or
component keys, following the owning production structure. and `find.byKey`. Pure data/state changes use focused unit tests; skill-only changes use [skill verification](../../rules/skill-verification.md).

Inspect the repository's existing networking, storage, serialization, result/failure, DI, and naming conventions before writing code. Read only the references relevant to the task:

- `references/rest-api-pattern.md` for HTTP clients and remote data sources.
- `references/api-response-schema.md` for envelopes and failure translation.
- `references/strict-model.md` for DTO/model rules and mapping.
- `references/domain-entity.md` for domain entities, value objects, and contracts.

## Place code by feature

Use the existing layer-first paths:

```text
lib/domain/<feature>/
├── entities/
├── value_objects/          # when needed
├── repositories/           # or existing i_*_repository.dart placement
└── use_cases/              # only when behavior warrants one
lib/data/<feature>/
├── apis/
├── datasources/
├── models/
└── repositories/
```

Put domain-agnostic clients, common failure primitives, and reusable storage infrastructure in `core/`. Put stable cross-feature business concepts in `shared/`. Do not create empty folders.

## Preserve boundaries

- Define repository contracts in the owning feature's domain layer using business operations and domain types.
- Keep domain free of Flutter, JSON, HTTP, database, SDK, and concrete data-source types.
- Let data sources return data-layer models or explicit low-level results.
- Let repository implementations coordinate sources, mapping, caching, and boundary error translation.
- Return the project's typed `Result`, `Either`, or failure type when that is the established convention. Otherwise follow the existing typed-exception boundary consistently.
- Never expose DTOs, JSON maps, generated API wrappers, database records, or client exceptions to presentation.

## Model and map deliberately

- Make DTOs match wire contracts, including nullable and optional distinctions.
- Make local models match persistence contracts.
- Make domain entities express business meaning and invariants.
- Add an adjacent Dart doc comment (`///`) to every field in a handwritten
  request or response DTO. Explain the field's semantic role and document
  wire-key mapping, nullability/default semantics, units/format, or allowed
  values whenever those details are part of the contract.
- Prefer mapping extensions colocated with the model they adapt.
- Keep a short extension in the DTO/model file; place a longer one in an adjacent `<model>_mapping.dart` under the same `models/` area.
- Do not create a general `mappers/` folder by default.
- Extract a mapper object only when mapping has injected dependencies, substantial policy, or independent behavior.
- Before adding date/time formatting, normalization, padding, or another deterministic conversion in a repository or BLoC, search `lib/shared/extensions/`. Proactively add or extend a type-specific shared extension when the operation is reusable or part of the wire contract, test it, and use it at the call site; do not duplicate private helpers.
- Keep closed business values typed from the domain contract through repository interfaces, BLoC state, and data models. Do not use `String` as an intermediate representation for a known set, create a second enum in another layer, or branch on raw literals; promote a presentation-only enum to `domain/` or `shared/` when data must serialize it.

```dart
extension UserDtoMapping on UserDto {
  User toEntity() => User(
        id: UserId(id),
        displayName: displayName.trim(),
      );
}
```

Keep entity-to-request conversion in a request-specific mapping extension when it is truly needed. Do not add `toEntity()` or `fromEntity()` as instance methods merely to place mapping inside a generated class.

## Add use cases selectively

Create a use case when it enforces rules, composes repositories, owns a transaction, coordinates a multi-step workflow, or is reused by multiple presentation controllers. Let a BLoC call a narrow repository contract directly for a simple read/write operation.

## Implement safely

1. Capture the external contract with representative fixtures or tests.
2. Define or update domain value objects, entity, and repository contract.
3. Define the smallest strict request/response or local models.
4. Add colocated mapping extensions.
5. Implement data sources using the repository's existing client libraries.
6. Implement the repository and translate boundary errors exactly once.
7. Register dependencies using the existing DI mechanism.
8. Run the package-compatible generator if annotations changed.
9. Test parsing, mapping, failure translation, source selection, cache behavior, and pagination edge cases.

## Verify

Confirm that domain imports no framework/client code, data models do not escape data, optional versus absent fields are preserved, unknown enum values are handled intentionally, mapping is colocated, failures keep useful causes/stack traces without exposing secrets, and tests mirror the feature's production structure.
