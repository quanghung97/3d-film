# Section-to-design handoff

Use this report whenever implementing a feature or described section from Figma.
Start it after fetching the source and update it during implementation and visual
verification. Save it at `$WORKSPACE/reports/implementation_report.md` and link
it in the final response. If the repository has a tracked feature-report location,
publish the reviewed Markdown there for durable handoff; keep cached API data and
screenshots in the tooling workspace unless the project requires otherwise.

## Source and scope

Record the feature, requested sections/states, source file key, entry node link,
fetch time, and response version/lastModified when present. Link cached JSON and
reference renders. Use one coherent design snapshot; document any refresh and
revalidate affected sections and components.

Build direct links from verified file keys and node IDs:
`https://www.figma.com/design/<file-key>?node-id=<URL-encoded-node-id>`.
Do not invent IDs from layer names. Resolve them in fetched JSON. A user may
describe a section without supplying its child link: inspect the supplied frame
and map the description to its descendants. Ask for a source only when the
available evidence cannot resolve it.

## Skill coverage

Use [UI skill coverage](../../../rules/ui-verification.md) once for this task.
Record concern, applicable skill(s), inspected implementation/token/state source,
or a concrete inapplicability reason. Recheck these decisions against the final
diff. Keep this in the same report instead of creating a second checklist artifact.

## Section coverage

Use one row per requested section/state, including sections not yet implemented:

| Requested section / state | Figma node link(s), ID, name, type | Flutter file / symbol | Components | Verification evidence | Status / remaining differences |
|---|---|---|---|---|---|

Separate a Figma `SECTION` container from the product section the user describes.
A product section can span multiple frames/nodes. Record their parent context
and include all requested variants, themes, or states for which designs exist.
Do not expand the task to unrelated siblings. Flag missing or ambiguous designs
as unresolved instead of inventing them or omitting the row.

## Section comments in Flutter

At the composition site, annotate each section widget with this exact format:
`//* <Section Name> Section: <short description>`. Keep the comment immediately
above the widget entry, with spacing widgets between section entries:

```dart
children: [
  //* Arrange Class Section: Configure the class schedule.
  const ArrangeClassSection(),
  10.verticalSpace,
  //* Session Section: Display the sessions in this class.
  const SessionSection(),
],
```

Match section names to the report and keep descriptions short and meaningful.
Use real widget constructor calls and `const` where valid. The spacing value
comes from the design; `10.verticalSpace` illustrates the existing sizing
convention, not a required gap for every section. Keep source node/component
links in the report and component documentation as specified below.

## Component mapping

| Used by section | Instance node link | Main component / set link | Variant, properties, overrides | Existing / extend / new / asset | Dart file / symbol | Decision evidence |
|---|---|---|---|---|---|---|

- Read instance `componentId`, component-set metadata, nested instances, swaps,
  and overrides. Distinguish the placed instance from its main definition.
- Check the repository for an implementation of that design component. Reuse it
  when geometry, typography, tokens, assets, supported variants, and behavior
  match the target instance. A similar name or appearance is insufficient.
- Extend a compatible widget if the missing variant belongs to its existing
  responsibility; verify existing usages after changing shared behavior.
- Create a component when no compatible implementation exists. Link its actual
  Figma definition/set in the report and a brief Dart doc comment on the new
  handwritten component. Use typed properties for variants and overrides.
- A new section widget without a Figma component definition links to its source
  frame/node instead; do not label the frame as a main component. Follow existing
  shared versus feature-local boundaries.
- For reuse, include the existing Dart path and the actual target instance and
  definition links in the report, even if no source file needs modification.
- For inaccessible remote definitions, record the component key and access gap.
  Do not fabricate a remote file key or fetch its node ID against the screen's
  file. Any implementation based only on the resolved instance must disclose
  that limitation; do not report the main definition as verified.

## Verification and handoff

For every section/state, link the reference, app capture, normalized crops, diff,
overlay, threshold mask, and metrics. Record which artifacts were opened, the
observed discrepancies, correction and recapture status. Record viewport, pixel ratio, locale, font availability, theme,
content, state, safe area, scroll position, and crop coordinates. Inspect both
the section and its placement in the parent screen.

Report raw (`--channel-tolerance 0`) and diagnostic tolerance metrics separately.
Zero raw changed pixels proves identity only for those captured pixels under
the recorded conditions. Do not convert a tolerant changed-pixel percentage to
a claim of design fidelity, or mask design content to obtain zero differences.
Unverified states, rendering limitations, or remaining visual differences stay
explicitly open when the request requires 100% fidelity.

Finish with actual analysis/test commands and outcomes, section coverage, and
remaining blockers. Missing credentials or a simulator means the affected step
is unverified, not passed. Keep credentials out of every report and artifact.

## Behavioral test evidence

Record the feature key utility path, widget test paths, integration journey path,
and RED/GREEN commands/outcomes before and after UI implementation. Use
`find.byKey` with the production utility. Screenshot differences measure visual
output; they do not verify interactions, navigation, validation, or persistence.
Keep device-blocked integration runs explicitly unverified.
