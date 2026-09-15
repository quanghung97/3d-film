# Reuse and Design-System Reference

## Prefer semantic application APIs

- Use established `AppColors`, `AppTypography`, spacing/radius primitives, component tokens, and `App*` widgets.
- Prefer nested semantic groups such as `appColors.text.primary` and `appTypography.body.regular`.
- Do not expose raw design-tool paths or generated primitive names directly to feature UI.
- Do not create feature-local token aliases merely to rename existing App* values.
- Add a semantic or component token when the concept is stable; use an intentional local value for a true one-off when repository rules allow it.

Use generated asset APIs when configured. Otherwise follow existing asset access. Do not universally ban Material icons or mandate a generator. For a new exported icon/image, follow the SVG -> WebP -> PNG format priority (see `figma-mcp` step 11 for Figma exports): SVG for compatible vectors, WebP for raster content, PNG only for a documented exception (exact alpha, screenshots/goldens, launcher icon/splash, or another concrete platform requirement).

## Extract on evidence

Extract a widget/helper when it is reused, complex enough to clarify ownership, independently testable, or isolates expensive behavior. Keep small one-use helpers local unless an explicit or established component pattern requires a separate file. Reuse scope should match ownership:

- one page: page-local widget/helper;
- one feature: feature presentation/shared area;
- multiple features with stable semantics: shared business/presentation area;
- domain-agnostic primitive: technical core/design system.

For a component with several named responsibilities, follow the surrounding
pattern: keep the root widget as the composition entry point, and split
distinct enums/models/extensions or cohesive subwidgets into adjacent files or
a component `widgets/` folder. A requested target tree is binding. Do not
flatten that structure into one file, and do not create one file per trivial
private helper when no pattern or ownership boundary supports it.

Public visibility alone does not determine a file boundary; use responsibility,
ownership, reuse, testability, and the requested/repository pattern together.

## Avoid stringly typed concepts

Use enums, sealed types, or value objects for closed domain sets and validate external strings at data/route boundaries. Keep wire-value mapping outside widgets and make switches exhaustive where practical.

## Review checklist

- [ ] UI consumes semantic App* APIs when available.
- [ ] New abstractions have real reuse/complexity value.
- [ ] Shared placement matches actual ownership.
- [ ] Asset/icon choices follow repository capabilities and the SVG -> WebP -> PNG priority, with any PNG use tied to a documented exception.
- [ ] Closed business sets are typed rather than magic strings.
