# Strict Data Model and Mapping Reference

## Model external contracts exactly

- Use typed fields rather than carrying unstructured maps beyond the parsing boundary.
- Preserve the distinction between missing, explicit `null`, empty, and default values when the API or storage contract distinguishes them.
- Give unknown enum values a deliberate fallback or parsing failure; do not silently map them to an unrelated business case.
- Parse inconsistent numeric values only when the external contract demonstrably requires it, and test every accepted representation.
- Keep timestamps explicit about UTC, offset, and local interpretation.
- Avoid business validation inside DTO constructors; map into domain value objects that own invariants.

## Document request and response fields

Add an adjacent Dart doc comment (`///`) to every field in a handwritten
request or response model. Explain the field's meaning in the external
contract, not only its identifier. Include the wire key, nullable/default
semantics, units/format, and allowed values when relevant. Keep the comment in
the handwritten declaration; never edit generated output to add documentation.

## Map with extensions

Prefer:

```dart
extension AccountDtoMapping on AccountDto {
  Account toEntity() => Account(
        id: AccountId(id),
        name: name,
      );
}
```

Keep a short extension in the model file or a longer extension in an adjacent model-specific file. Do not create a generic mapper folder or modify generated files. Use a mapper class only when dependencies or meaningful policy require it.

For outbound data, map domain input into a request model in a request-specific extension. Keep date/time wire formatting deterministic and separate from locale-facing display formatting.

## Generated models

- Inspect installed generator versions before choosing annotation syntax.
- Keep handwritten declarations and generated parts in their expected arrangement.
- Never edit `.g.dart`, `.freezed.dart`, or equivalent output manually.
- Regenerate using the repository's pinned command.

## Tests

Cover representative payloads, missing/nullable fields, unknown enum values, nested collections, numeric edge cases, timestamp interpretation, round-tripping when promised, and model-to-entity invariants.
