#!/usr/bin/env python3
from __future__ import annotations

import argparse
import json
from pathlib import Path
from typing import Any, Iterator


def byte(value: Any) -> int:
    try:
        value = float(value)
    except (TypeError, ValueError):
        value = 0.0
    return round(max(0.0, min(1.0, value)) * 255)


def hex_color(color: dict[str, Any] | None) -> str:
    if not color:
        return "unknown"
    red, green, blue = (
        byte(color.get("r")),
        byte(color.get("g")),
        byte(color.get("b")),
    )
    alpha = color.get("a")
    if alpha is None or byte(alpha) == 255:
        return f"#{red:02X}{green:02X}{blue:02X}"
    return f"#{red:02X}{green:02X}{blue:02X}{byte(alpha):02X}"


def variable_aliases(value: Any, path: str = "") -> Iterator[tuple[str, str]]:
    if isinstance(value, dict):
        variable_id = value.get("id")
        alias_type = str(value.get("type", "")).upper()
        if isinstance(variable_id, str) and (
            alias_type == "VARIABLE_ALIAS" or variable_id.startswith("VariableID:")
        ):
            yield path or "value", variable_id
            return
        for key, child in value.items():
            child_path = f"{path}.{key}" if path else str(key)
            yield from variable_aliases(child, child_path)
    elif isinstance(value, list):
        for index, child in enumerate(value):
            yield from variable_aliases(child, f"{path}[{index}]")


def load_bindings(path: Path | None) -> dict[str, dict[str, Any]]:
    if path is None:
        return {}
    try:
        data = json.loads(path.read_text(encoding="utf-8"))
    except FileNotFoundError as error:
        raise SystemExit(f"Token manifest does not exist: {path}") from error
    except json.JSONDecodeError as error:
        raise SystemExit(f"Invalid token manifest: {path}: {error}") from error
    if not isinstance(data, dict) or data.get("schemaVersion") != 1:
        raise SystemExit(f"Unsupported token manifest schema: {path}")
    bindings = data.get("bindings")
    if not isinstance(bindings, dict):
        raise SystemExit(f"Token manifest has no bindings object: {path}")
    return {
        str(variable_id): binding
        for variable_id, binding in bindings.items()
        if isinstance(binding, dict)
    }


def binding_label(variable_id: str, bindings: dict[str, dict[str, Any]]) -> str:
    binding = bindings.get(variable_id)
    if binding is None:
        return f"unresolved variable `{variable_id}`"
    accessor = binding.get("dartAccessor")
    token_path = binding.get("tokenPath")
    return f"`{accessor}` ← `{token_path}` (`{variable_id}`)"


def direct_token_labels(
    value: Any, bindings: dict[str, dict[str, Any]]
) -> list[str]:
    return [
        binding_label(variable_id, bindings)
        for _, variable_id in variable_aliases(value)
    ]


def paint_text(
    paint: dict[str, Any], bindings: dict[str, dict[str, Any]]
) -> str | None:
    if not paint.get("visible", True):
        return None
    kind = paint.get("type", "UNKNOWN")
    opacity = paint.get("opacity", 1)
    if kind == "SOLID":
        result = f"{kind} {hex_color(paint.get('color'))}, opacity={opacity}"
    elif str(kind).startswith("GRADIENT_"):
        stops = [
            f"{stop.get('position')}:{hex_color(stop.get('color'))}"
            for stop in paint.get("gradientStops", [])
        ]
        result = f"{kind}, opacity={opacity}, stops=[{', '.join(stops)}]"
    elif kind == "IMAGE":
        result = (
            f"IMAGE, opacity={opacity}, scaleMode={paint.get('scaleMode')}, "
            f"imageRef={paint.get('imageRef')}"
        )
    else:
        result = f"{kind}, opacity={opacity}"
    labels = direct_token_labels(paint.get("boundVariables", {}), bindings)
    return f"{result}, token={'; '.join(labels)}" if labels else result


def effect_text(
    effect: dict[str, Any], bindings: dict[str, dict[str, Any]]
) -> str | None:
    if not effect.get("visible", True):
        return None
    parts = [str(effect.get("type", "UNKNOWN"))]
    for key in ("radius", "spread", "offset"):
        if effect.get(key) is not None:
            parts.append(f"{key}={effect[key]}")
    if effect.get("color") is not None:
        parts.append(f"color={hex_color(effect['color'])}")
    labels = direct_token_labels(effect.get("boundVariables", {}), bindings)
    if labels:
        parts.append(f"token={'; '.join(labels)}")
    return ", ".join(parts)


def node_token_bindings(
    node: dict[str, Any], bindings: dict[str, dict[str, Any]]
) -> list[tuple[str, str]]:
    result: list[tuple[str, str]] = []
    for key in ("boundVariables", "fills", "strokes", "background", "effects"):
        for path, variable_id in variable_aliases(node.get(key)):
            property_path = f"{key}{path}" if path.startswith("[") else f"{key}.{path}"
            result.append((property_path, binding_label(variable_id, bindings)))
    style = node.get("style")
    if isinstance(style, dict):
        for path, variable_id in variable_aliases(style.get("boundVariables")):
            result.append((f"style.boundVariables.{path}", binding_label(variable_id, bindings)))
    return result


def walk(
    node: dict[str, Any],
    lines: list[str],
    bindings: dict[str, dict[str, Any]],
    depth: int = 0,
) -> None:
    heading = "#" * min(depth + 2, 6)
    lines += [
        f"{heading} {node.get('type', 'UNKNOWN')}: {node.get('name', '')}",
        "",
        f"- ID: `{node.get('id', '')}`",
        f"- Visible: `{node.get('visible', True)}`",
        f"- Bounding box: `{node.get('absoluteBoundingBox')}`",
    ]

    for key in (
        "absoluteRenderBounds",
        "opacity",
        "blendMode",
        "rotation",
        "clipsContent",
        "overflowDirection",
        "preserveRatio",
        "layoutMode",
        "layoutWrap",
        "primaryAxisAlignItems",
        "counterAxisAlignItems",
        "primaryAxisSizingMode",
        "counterAxisSizingMode",
        "layoutSizingHorizontal",
        "layoutSizingVertical",
        "itemSpacing",
        "counterAxisSpacing",
        "paddingTop",
        "paddingRight",
        "paddingBottom",
        "paddingLeft",
        "cornerRadius",
        "rectangleCornerRadii",
        "strokeWeight",
        "individualStrokeWeights",
        "strokeAlign",
        "dashPattern",
        "constraints",
        "componentId",
    ):
        if node.get(key) is not None:
            lines.append(f"- {key}: `{node.get(key)}`")

    token_bindings = node_token_bindings(node, bindings)
    if token_bindings:
        lines.append("- token bindings:")
        lines.extend(f"  - `{path}` → {label}" for path, label in token_bindings)

    if node.get("type") == "TEXT":
        text = node.get("characters", "").replace("\n", "\\n")
        style = node.get("style", {})
        lines.append(f"- Text: `{text[:160]}{'…' if len(text) > 160 else ''}`")
        for key in (
            "fontFamily",
            "fontPostScriptName",
            "fontWeight",
            "fontSize",
            "lineHeightPx",
            "lineHeightPercent",
            "letterSpacing",
            "textAlignHorizontal",
            "textAlignVertical",
            "textAutoResize",
            "textTruncation",
            "maxLines",
        ):
            value = style.get(key, node.get(key))
            if value is not None:
                lines.append(f"  - {key}: `{value}`")
        if node.get("characterStyleOverrides"):
            lines.append(
                f"  - rich text overrides: `{len(set(node['characterStyleOverrides']))}`"
            )

    for key in ("fills", "strokes", "background"):
        values = [
            result
            for item in (node.get(key) or [])
            if (result := paint_text(item, bindings)) is not None
        ]
        if values:
            lines.append(f"- {key}:")
            lines.extend(f"  - {value}" for value in values)

    effects = [
        result
        for item in (node.get("effects") or [])
        if (result := effect_text(item, bindings)) is not None
    ]
    if effects:
        lines.append("- effects:")
        lines.extend(f"  - {value}" for value in effects)

    for key in ("componentProperties", "componentPropertyReferences", "styles"):
        if node.get(key):
            lines.append(f"- {key}: `{json.dumps(node[key], ensure_ascii=False)}`")

    lines.append("")
    for child in node.get("children", []):
        walk(child, lines, bindings, depth + 1)


def main() -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument("--input", required=True, type=Path)
    parser.add_argument("--node-id", required=True)
    parser.add_argument("--output", required=True, type=Path)
    parser.add_argument("--token-manifest", type=Path)
    parser.add_argument("--allow-unresolved-bindings", action="store_true")
    args = parser.parse_args()

    data = json.loads(args.input.read_text(encoding="utf-8"))
    wrapper = data.get("nodes", {}).get(args.node_id)
    if not wrapper or wrapper.get("document") is None:
        raise SystemExit(f"Node {args.node_id!r} not found or has no document")

    bindings = load_bindings(args.token_manifest)
    document = wrapper["document"]
    if args.token_manifest and not args.allow_unresolved_bindings:
        unresolved = sorted(
            {
                variable_id
                for _, variable_id in variable_aliases(document)
                if variable_id not in bindings
            }
        )
        if unresolved:
            raise SystemExit(
                "Unresolved Figma variable ids: "
                + ", ".join(unresolved)
                + ". Regenerate the token manifest or pass "
                "--allow-unresolved-bindings to inspect the report explicitly."
            )
    lines = [
        "# Figma Design Summary",
        "",
        f"- Node ID: `{args.node_id}`",
        f"- Node name: `{document.get('name', '')}`",
        f"- Node type: `{document.get('type', '')}`",
        f"- Token manifest: `{args.token_manifest or 'not provided'}`",
        "",
    ]
    walk(document, lines, bindings)
    args.output.parent.mkdir(parents=True, exist_ok=True)
    args.output.write_text("\n".join(lines).rstrip() + "\n", encoding="utf-8")
    print(args.output)
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
