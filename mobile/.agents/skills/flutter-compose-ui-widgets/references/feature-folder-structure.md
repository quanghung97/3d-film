# Feature UI Structure Reference

Use this repository's existing layer-first structure:

```text
lib/presentation/<feature_name>/
├── bloc/ or cubit/
├── keys/
│   └── <feature_name>_key.dart   # one feature key utility class/file
├── <feature_name>_screen.dart
└── widgets/
```

- Let a page own route arguments, composition, and route-level providers/listeners.
- Put cohesive feature-only UI in `widgets/`; add subfolders only when they improve navigation.
- Promote UI to shared presentation only after multiple features use it with the same semantics.
- Use the existing `lib/common/widgets/` for shared components and `lib/core/theme/` for theme APIs. Do not move them merely to match an architecture example.
- Do not create empty folder trees or a `sections_widgets` folder by rule.
- Use the nearest established component pattern and any explicit target tree as
  the file-organization contract. For a component with a root widget plus
  distinct enums/models/extensions or cohesive visual subwidgets, keep the root
  file as the composition entry point and split those responsibilities into
  adjacent files or a component `widgets/` folder. Do not flatten a requested
  multi-file structure into one file. Keep genuinely trivial private helpers
  local when no pattern or ownership boundary supports a split.

Reusable widgets should accept the data and callbacks they need rather than reaching into a feature BLoC. Route/page composition may connect BLoC state to those widgets.

Before UI implementation, define the test contract using [mobile testing policy](../../../rules/testing.md). Import the same feature key utility in widgets and tests; forward widget keys to the intended observable or interactive target.
