# Feature UI Structure Reference

Use the existing feature-first structure as the default:

```text
lib/features/<feature>/presentation/
├── bloc/ or cubit/
├── pages/
└── widgets/
```

- Let a page own route arguments, composition, and route-level providers/listeners.
- Put cohesive feature-only UI in `widgets/`; add subfolders only when they improve navigation.
- Promote UI to shared presentation only after multiple features use it with the same semantics.
- Put generic primitives and branded components in `core/design_system`.
- Do not create empty folder trees or a `sections_widgets` folder by rule.
- Keep multiple small private widgets in one file when they belong together; split files when ownership, reuse, testability, or size justifies it.

Reusable widgets should accept the data and callbacks they need rather than reaching into a feature BLoC. Route/page composition may connect BLoC state to those widgets.
