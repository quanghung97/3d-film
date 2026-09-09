# BLoC Responsibility and Concurrency Reference

## Define ownership

- Name the BLoC after the responsibility or workflow it owns, not automatically after a page.
- Let one BLoC span related routes when leaving one step must not discard flow state.
- Split unrelated read, write, streaming, or high-frequency responsibilities when their behavior and lifetime differ.
- Keep text-field focus, expansion, hover, and other ephemeral visual state local unless business behavior needs it.

## Model events and state

- Name events after user/system intent or observed facts.
- Keep handlers focused; move business invariants and orchestration to domain objects/use cases when substantial.
- Choose sealed variants when states have distinct valid data, or one immutable record when many independent fields update incrementally.
- Avoid boolean combinations that permit contradictory states.
- Keep transient effects separate from durable render state using the repository's established approach.

## Handle concurrency explicitly

Bloc event handlers can overlap depending on event type and transformer. Never assume two `add()` calls, including internally enqueued events, form one serialized transaction.

- Combine dependent steps in one event handler and `await` them in order.
- Use `restartable` for latest-request-wins searches or reloads when cancellation semantics are safe.
- Use `droppable` for repeated triggers that should be ignored while work is active.
- Use `sequential` when every event must complete in order.
- Use `concurrent` only when operations are independent or results are reconciled safely.
- Guard against stale responses with request identity/versioning when cancellation cannot stop the underlying operation.

Transformers apply to each `on<EventType>` registration, not to a global event-type queue. Two different registrations can still overlap even when both use `sequential()`. Combine operations needing shared ordering into one handler/queue or explicitly coordinate them.

`restartable()` cancels the handler subscription; it does not automatically cancel an HTTP request or undo a server-side write. Await handler work, respect `emit.isDone` after cancellable awaits, and use an actual cancellation mechanism when needed.

The named transformers come from [bloc_concurrency](https://pub.dev/packages/bloc_concurrency), which is not currently a direct dependency. Do not assume `flutter_bloc` exports them; inspect dependency policy before adding the package. Test rapid input, cross-event-type overlap, and reordered completion.

## Build and listen

- Use `BlocBuilder` for state-driven UI and keep the rebuilt subtree small.
- Use `BlocSelector` when a subtree needs one immutable/equality-safe slice.
- Use `BlocListener` for navigation, dialogs, snackbars/toasts, and other one-shot effects.
- Add `buildWhen`/`listenWhen` only when needed; compare all fields relevant to that subtree/effect.
- Use `context.read<T>()` in callbacks to dispatch intent.
- Avoid reading `.state` with `context.read` to construct UI because it does not subscribe.
- Use `context.watch/select` only when the repository accepts them and the rebuild scope is intentionally small.

## Provide and dispose

- Create route-owned BLoCs in the route builder's provider.
- Create flow-owned BLoCs above all participating routes or at a shell/flow wrapper.
- Create app-owned BLoCs once at app composition.
- Let `BlocProvider(create:)` close what it creates.
- Use `BlocProvider.value` only for an existing instance owned elsewhere.
- Resolve from DI only at the composition boundary; read through local context inside the subtree.

## Review checklist

- [ ] Responsibility and lifetime are explicit.
- [ ] State cannot represent obvious contradictions.
- [ ] Dependent async steps are awaited in one handler.
- [ ] Event transformer matches desired rapid-event behavior.
- [ ] Stale results cannot overwrite newer intent.
- [ ] Builder/listener scope is narrow without mandatory filters.
- [ ] Widget access uses local provider context.
- [ ] Provider creation and disposal ownership match.
