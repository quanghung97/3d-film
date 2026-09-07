# Widget Performance Reference

- Keep `build()` pure and avoid I/O, parsing, sorting large collections, or object graph construction on every frame.
- Use `const` where it improves canonicalization and clarity; do not contort APIs solely to add `const`.
- Use lazy list/grid/sliver builders for large or unbounded collections.
- Preserve stable keys for reorderable/stateful items.
- Dispose controllers, focus nodes, animation controllers, streams, and subscriptions owned by the widget.
- Scope BLoC builders/selectors and inherited dependencies to the smallest meaningful subtree.
- Add repaint boundaries, caching, memoization, or rebuild filters only after evidence or a clear hot path.
- Avoid synchronous image decoding or expensive clipping/effects in scrolling paths.

Use Flutter performance tooling for suspected jank. Do not guess from widget count alone.
