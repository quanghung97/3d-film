# Component Reconstruction and Naming

## Build a dependency closure first

Treat the linked frame as an entry point, not a complete specification.

1. Fetch the target node without a depth limit.
2. Inventory its full subtree.
3. For every `INSTANCE`, inspect `componentId`, `componentProperties`,
   `overrides`, and matching `components` metadata.
4. Fetch local component definitions and their `componentSetId` together.
5. Inspect component-set property definitions and variants.
6. Repeat for nested instances and instance-swap values until no new local IDs
   remain.
7. Keep target and dependency responses cached separately.

Figma's node response includes component and component-set metadata. An
instance's `componentId` identifies its definition; component metadata may also
identify its component set. Local definitions can be fetched in one batched
nodes request. Remote library components need separate library metadata and
additional scope; prefer an existing matching App* widget before requesting it.

## Distinguish visual layers from reusable components

- A `COMPONENT` or `COMPONENT_SET` is a definition.
- An `INSTANCE` consumes a definition and may override properties.
- A `FRAME` or `GROUP` named like a component may only be a screen-local wrapper.
- Two siblings with the same visible name can be wrapper + instance, variant +
  instance, or accidental duplication. Inspect node type, IDs, bounds, children,
  visibility, and component metadata before deciding.
- System/status bars, device chrome, and screenshot backgrounds are reference
  context unless the application intentionally owns them.

Never flatten a reusable instance into arbitrary screen-local containers before
reading its definition and overrides.

## Choose names from meaning, not layer labels

Use evidence in this order:

1. component/component-set description and documentation;
2. component property names, variants, and state;
3. visible text, icon meaning, and interaction;
4. role in the parent flow and screenshot;
5. established Flutter design-system vocabulary;
6. Figma layer name only when it is already semantic and unambiguous.

Names such as `Frame`, `Group`, `image 23`, `Component 4`, or duplicate
`bottom-nav` are insufficient. Do not encode node IDs, export sequence numbers,
pixel dimensions, or current colors into Dart names.

Use role-based names:

```text
item-list-empty root        -> ItemListEmptyPage
decorative star group       -> EmptyStateStars
empty-state artwork         -> EmptyStateIllustration
local navigation wrapper    -> BottomNavigationRegion
reusable nav instance       -> AppBottomNavigation
selected nav variant        -> AppBottomNavigationItem / selected state
```

These are examples of semantic distinctions, not mandatory names. Confirm each
against the actual description, properties, content, and repository conventions.

## Decide reuse boundaries

- Reuse an existing App* widget when its behavior and variants match.
- Create a design-system component only for a stable, cross-feature pattern.
- Keep a component feature-local when its meaning or data belongs to one feature.
- Keep decorative artwork as an asset or focused visual widget, not a business
  component.
- Model variants as parameters/state of one component when the component set
  represents one role; do not generate one widget class per variant.

## Require an implementation plan

Keep this mapping in the section-level `implementation_report.md` described in
`section-handoff.md`, including direct links to placed instances and their main
components/sets, plus the actual Dart paths. Reuse requires matching the target
instance's visual properties and overrides as well as behavior and variants.

Before editing Flutter, record for every significant layer:

```text
Figma node ID and type
definition/component-set ID when applicable
description and visible evidence
final Dart name
reuse location (existing App*, design system, feature-local, asset, ignored chrome)
variant/override mapping
token bindings
```

If a generic or duplicate Figma name still has no semantic evidence, inspect
the component definition/render before naming it. Do not proceed by guessing.
