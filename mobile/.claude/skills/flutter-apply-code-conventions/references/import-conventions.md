# Import and Boundary Reference

## Follow repository style

Inspect analyzer rules and neighboring files before choosing package or relative imports. Either may be valid within a package; consistency and dependency clarity matter more than imposing one universal style.

- Keep `part` and `part of` directives compatible with generators.
- Avoid wildcard-style export surfaces that hide architecture or create cycles.
- Preserve established public package barrels when they are intentional; do not create new broad barrels without a real API boundary.
- Remove unused and duplicate imports using the analyzer/formatter.

## Enforce feature-first boundaries

```text
presentation -> domain <- data
```

- Domain may use Dart and pure domain dependencies, not Flutter, clients, persistence, data, or presentation.
- Data may import domain contracts and technical clients, not presentation.
- Presentation may import domain-facing APIs and Flutter packages, not concrete data sources/repositories.
- App composition may connect concrete implementations.
- Technical `core` must not import feature-heavy app router or presentation code.

## Review checklist

- [ ] Imports match repository analyzer/style rules.
- [ ] Generated part directives remain valid.
- [ ] No hidden dependency cycle through barrels.
- [ ] Domain is framework/transport independent.
- [ ] Presentation does not reach into concrete data implementation.
- [ ] Core does not depend on app router or features.
