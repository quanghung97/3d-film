# Domain Entity and Contract Reference

## Entities and value objects

- Model business identity and behavior, not the transport payload.
- Keep entities immutable and independent of Flutter, JSON, HTTP, databases, and vendor SDKs.
- Use value objects for primitives with meaning or validation.
- Enforce invariants at construction or through a typed creation result.
- Use generated equality only when the repository already uses that generator; plain Dart immutable types are also valid.

## Repository contracts

- Place the contract in the existing `lib/domain/<feature>/` contract location.
- Name methods after business capabilities, not HTTP verbs.
- Accept and return domain types.
- Use the repository's established typed result/failure convention.
- Keep contracts narrow enough that consumers do not depend on unrelated capabilities.

## Use cases

Add a use case for business rules, cross-repository composition, transactions, multi-step workflows, or reused orchestration. Skip pass-through wrappers.

## Review checklist

- [ ] Domain imports no Flutter, client, JSON, persistence, or data-layer code.
- [ ] Invalid domain values cannot be constructed accidentally.
- [ ] Repository methods express business operations.
- [ ] Boundary failures are typed.
- [ ] Every use case contains behavior worth isolating.
