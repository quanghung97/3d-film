#!/usr/bin/env python3
"""Inventory a Figma subtree and identify component definitions to fetch."""

from __future__ import annotations

import argparse
import json
import re
from collections import Counter
from pathlib import Path
from typing import Any, Iterator


GENERIC_NAME = re.compile(
    r"^(?:frame|group|component|instance|rectangle|vector|ellipse|line|image)"
    r"(?:[\s_-]*\d+)?$",
    re.IGNORECASE,
)
WORDS = re.compile(r"[A-Za-z0-9]+")
ALIASES = {
    "bg": "background",
    "btn": "button",
    "img": "image",
    "nav": "navigation",
    "txt": "text",
}
STRUCTURAL_TYPES = {"FRAME", "GROUP", "SECTION", "COMPONENT", "COMPONENT_SET", "INSTANCE"}


def parse_args() -> argparse.Namespace:
    parser = argparse.ArgumentParser()
    parser.add_argument("--input", action="append", type=Path, required=True)
    parser.add_argument("--root-node-id", required=True)
    parser.add_argument("--output", type=Path, required=True)
    parser.add_argument("--node-ids-output", type=Path, required=True)
    parser.add_argument("--max-tree-depth", type=int, default=5)
    return parser.parse_args()


def load_inputs(
    paths: list[Path],
) -> tuple[dict[str, dict[str, Any]], dict[str, dict[str, Any]], dict[str, dict[str, Any]]]:
    documents: dict[str, dict[str, Any]] = {}
    components: dict[str, dict[str, Any]] = {}
    component_sets: dict[str, dict[str, Any]] = {}
    for path in paths:
        try:
            data = json.loads(path.read_text(encoding="utf-8"))
        except FileNotFoundError as error:
            raise SystemExit(f"Input does not exist: {path}") from error
        except json.JSONDecodeError as error:
            raise SystemExit(f"Invalid Figma JSON {path}: {error}") from error
        wrappers = data.get("nodes")
        if not isinstance(wrappers, dict):
            raise SystemExit(f"Figma response has no nodes map: {path}")
        for requested_id, wrapper in wrappers.items():
            if not isinstance(wrapper, dict) or not isinstance(wrapper.get("document"), dict):
                continue
            documents[str(requested_id)] = wrapper["document"]
            if isinstance(wrapper.get("components"), dict):
                components.update(wrapper["components"])
            if isinstance(wrapper.get("componentSets"), dict):
                component_sets.update(wrapper["componentSets"])
    return documents, components, component_sets


def walk(node: dict[str, Any], depth: int = 0) -> Iterator[tuple[dict[str, Any], int]]:
    yield node, depth
    for child in node.get("children", []):
        if isinstance(child, dict):
            yield from walk(child, depth + 1)


def node_index(documents: dict[str, dict[str, Any]]) -> dict[str, dict[str, Any]]:
    return {
        str(node.get("id")): node
        for document in documents.values()
        for node, _ in walk(document)
        if node.get("id") is not None
    }


def text_evidence(node: dict[str, Any], limit: int = 3) -> list[str]:
    values: list[str] = []
    for child, _ in walk(node):
        if child.get("type") != "TEXT":
            continue
        text = str(child.get("characters", "")).strip()
        if text and text not in values:
            values.append(text[:60])
        if len(values) == limit:
            break
    return values


def dimensions(node: dict[str, Any]) -> str:
    box = node.get("absoluteBoundingBox")
    if not isinstance(box, dict):
        return "unknown"
    width = box.get("width")
    height = box.get("height")
    return f"{width}×{height}"


def words(value: str) -> list[str]:
    return [ALIASES.get(word.casefold(), word) for word in WORDS.findall(value)]


def pascal_case(value: str) -> str:
    parts = words(value)
    return "".join(part[:1].upper() + part[1:] for part in parts)


def code_name_candidate(node: dict[str, Any], root: bool = False) -> str:
    name = str(node.get("name", "")).strip()
    if not name or GENERIC_NAME.fullmatch(name):
        return "REQUIRES_SEMANTIC_NAME"
    candidate = pascal_case(name)
    node_type = str(node.get("type", ""))
    if root and not candidate.endswith(("Page", "Screen")):
        return f"{candidate}Page"
    if node_type in {"COMPONENT", "COMPONENT_SET", "INSTANCE"} and not candidate.startswith("App"):
        return f"App{candidate}"
    return candidate


def metadata_for_instance(
    node: dict[str, Any], components: dict[str, dict[str, Any]]
) -> dict[str, Any]:
    value = components.get(str(node.get("componentId")), {})
    return value if isinstance(value, dict) else {}


def dependency_ids(
    documents: dict[str, dict[str, Any]],
    components: dict[str, dict[str, Any]],
    component_sets: dict[str, dict[str, Any]],
) -> tuple[list[str], list[tuple[str, str, str, str, str]]]:
    index = node_index(documents)
    local_missing: set[str] = set()
    rows: dict[tuple[str, str], tuple[str, str, str, str, str]] = {}

    def record_dependency(node: dict[str, Any], dependency_id: str, metadata: dict[str, Any]) -> None:
        known_remote = metadata.get("remote") is True
        known_local = metadata.get("remote") is False or dependency_id in index
        source = "remote" if known_remote else "local" if known_local else "unknown"
        rows[(dependency_id, str(node.get("id", "")))] = (
            str(node.get("id", "")), str(node.get("name", "")), dependency_id,
            str(metadata.get("name", "")), source,
        )
        if known_local and not known_remote and dependency_id not in index:
            local_missing.add(dependency_id)
        set_id = str(metadata.get("componentSetId") or "")
        if set_id and known_local and not known_remote and set_id not in index:
            local_missing.add(set_id)

    for document in documents.values():
        for node, _ in walk(document):
            if node.get("type") != "INSTANCE":
                continue
            component_id = str(node.get("componentId") or "")
            record_dependency(node, component_id, metadata_for_instance(node, components))
            properties = node.get("componentProperties", {})
            if isinstance(properties, dict):
                for value in properties.values():
                    if not isinstance(value, dict) or value.get("type") != "INSTANCE_SWAP":
                        continue
                    swapped_id = str(value.get("value") or "")
                    metadata = components.get(swapped_id, {})
                    record_dependency(node, swapped_id, metadata if isinstance(metadata, dict) else {})

    return sorted(local_missing), sorted(rows.values())



def description_for(
    node: dict[str, Any], components: dict[str, dict[str, Any]]
) -> str:
    if node.get("type") == "INSTANCE":
        metadata = metadata_for_instance(node, components)
        description = str(metadata.get("description", "")).strip()
        if description:
            return description.replace("\n", " ")[:140]
    annotations = node.get("annotations")
    if isinstance(annotations, list):
        labels = [
            str(item.get("label", "")).strip()
            for item in annotations
            if isinstance(item, dict) and item.get("label")
        ]
        if labels:
            return "; ".join(labels)[:140]
    evidence = text_evidence(node)
    return "; ".join(evidence) if evidence else "—"


def build_report(
    root: dict[str, Any],
    documents: dict[str, dict[str, Any]],
    components: dict[str, dict[str, Any]],
    component_sets: dict[str, dict[str, Any]],
    max_depth: int,
) -> tuple[str, list[str]]:
    missing, dependency_rows = dependency_ids(documents, components, component_sets)
    visible_nodes = [
        (node, depth)
        for node, depth in walk(root)
        if depth <= max_depth
        and (depth <= 1 or str(node.get("type")) in STRUCTURAL_TYPES)
    ]
    name_counts = Counter(str(node.get("name", "")).casefold() for node, _ in visible_nodes)

    lines = [
        "# Figma Component Inventory",
        "",
        f"- Root: `{root.get('name', '')}` (`{root.get('id', '')}`)",
        f"- Cached node responses: `{len(documents)}`",
        f"- Unfetched local definitions: `{len(missing)}`",
        "",
        "## Screen tree",
        "",
        "Candidate names are review prompts, not permission to guess. Resolve generic or",
        "duplicate names from description, visible text, component metadata, screenshot",
        "role, parent context, and state/variant properties before writing Dart.",
        "",
    ]
    for node, depth in visible_nodes:
        name = str(node.get("name", ""))
        flags: list[str] = []
        if not name or GENERIC_NAME.fullmatch(name):
            flags.append("generic-name")
        if name and name_counts[name.casefold()] > 1:
            flags.append("duplicate-name")
        if node.get("type") == "INSTANCE":
            flags.append("component-instance")
        flag_text = f" [{', '.join(flags)}]" if flags else ""
        indent = "  " * depth
        candidate = code_name_candidate(node, root=depth == 0)
        description = description_for(node, components)
        lines.append(
            f"{indent}- `{node.get('type', 'UNKNOWN')}` **{name or '<unnamed>'}** "
            f"(`{node.get('id', '')}`, {dimensions(node)}) → `{candidate}`{flag_text}"
        )
        if description != "—":
            lines.append(f"{indent}  - Evidence: {description}")

    lines.extend(["", "## Component instances", ""])
    if dependency_rows:
        lines.extend(
            [
                "| Instance | Figma layer | Definition ID | Definition name | Source |",
                "|---|---|---|---|---|",
            ]
        )
        for instance_id, layer_name, component_id, definition_name, source in dependency_rows:
            lines.append(
                f"| `{instance_id}` | {layer_name or '—'} | `{component_id}` | "
                f"{definition_name or '—'} | {source} |"
            )
    else:
        lines.append("No component instances found in the cached subtrees.")

    lines.extend(["", "## Next local component fetch", ""])
    if missing:
        lines.extend(f"- `{node_id}`" for node_id in missing)
    elif any(row[-1] == "unknown" for row in dependency_rows):
        lines.append("Dependency closure is UNRESOLVED: inspect unknown-source metadata before implementation.")
    else:
        lines.append("Dependency closure is complete for local components; remote definitions remain separately scoped.")
    lines.append("")
    return "\n".join(lines), missing


def main() -> int:
    args = parse_args()
    if args.max_tree_depth < 1:
        raise SystemExit("--max-tree-depth must be at least 1")
    documents, components, component_sets = load_inputs(args.input)
    root = documents.get(args.root_node_id)
    if root is None:
        raise SystemExit(
            f"Root node {args.root_node_id!r} is not a requested document in the inputs"
        )
    report, missing = build_report(
        root, documents, components, component_sets, args.max_tree_depth
    )
    args.output.parent.mkdir(parents=True, exist_ok=True)
    args.node_ids_output.parent.mkdir(parents=True, exist_ok=True)
    args.output.write_text(report, encoding="utf-8")
    args.node_ids_output.write_text("\n".join(missing) + ("\n" if missing else ""), encoding="utf-8")
    print(args.output)
    print(args.node_ids_output)
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
