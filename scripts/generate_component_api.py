#!/usr/bin/env python3
"""Regenerate the component catalog index and per-entry API reference pages.

Reads every ``LxComponentInfo(name, category, description, file, example)``
record from ``example/lib/component_catalog.dart`` regardless of line layout,
then writes:

- ``doc/COMPONENT_CATALOG.md`` (table index)
- ``doc/COMPONENT_API_REFERENCE.md`` (link index)
- ``doc/component_api/<slug>.md`` (one page per catalog record)
- ``doc/COMPONENT_API_AUDIT.md`` (coverage summary)

Constructor signatures are extracted verbatim from the referenced source file
when a matching public class declaration exists. Nothing is fabricated.
"""
from __future__ import annotations

import re
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
CATALOG = ROOT / "example" / "lib" / "component_catalog.dart"
API_DIR = ROOT / "doc" / "component_api"

SOURCE_FOLDERS = (
    "lib/src/widgets",
    "lib/src/views",
    "lib/src/tokens",
    "lib/src/responsive",
)


def _scan_args(text: str, start: int) -> tuple[list[str], int]:
    """Split widget constructor-like arguments starting right after '('.

    Handles nested parentheses, brackets and both Dart quote styles so commas
    inside examples such as ``LxButton(label: 'Save', onPressed: () {})`` are
    not treated as argument separators.
    """
    args: list[str] = []
    cur: list[str] = []
    depth = 1
    quote: str | None = None
    i = start
    while i < len(text):
        c = text[i]
        if quote:
            cur.append(c)
            if c == "\\" and i + 1 < len(text):
                cur.append(text[i + 1])
                i += 2
                continue
            if c == quote:
                quote = None
            i += 1
            continue
        if c in "'\"":
            quote = c
            cur.append(c)
            i += 1
            continue
        if c in "([{":
            depth += 1
            cur.append(c)
            i += 1
            continue
        if c in ")]}":
            depth -= 1
            if depth == 0:
                args.append("".join(cur).strip())
                return args, i + 1
            cur.append(c)
            i += 1
            continue
        if c == "," and depth == 1:
            args.append("".join(cur).strip())
            cur = []
            i += 1
            continue
        cur.append(c)
        i += 1
    return args, i


def _unquote(raw: str) -> str:
    """Decode a simple Dart string literal, preserving plain identifiers."""
    raw = raw.strip()
    if len(raw) >= 2 and raw[0] in "'\"" and raw[-1] == raw[0]:
        inner = raw[1:-1]
        return (
            inner.replace("\\'", "'")
            .replace('\\"', '"')
            .replace("\\n", "\n")
            .replace("\\t", "\t")
            .replace("\\\\", "\\")
        )
    return raw


def parse_catalog(text: str) -> list[tuple[str, str, str, str, str]]:
    """Return every LxComponentInfo record as a 5-tuple of plain strings."""
    start = text.find("static const List<LxComponentInfo> items")
    body = text[start:] if start != -1 else text
    entries: list[tuple[str, str, str, str, str]] = []
    pos = 0
    marker = "LxComponentInfo("
    while True:
        m = body.find(marker, pos)
        if m == -1:
            break
        args, pos = _scan_args(body, m + len(marker))
        if args and args[-1] == "":
            args = args[:-1]
        if len(args) != 5 or "this." in args[0]:
            continue
        entries.append(tuple(_unquote(a) for a in args))  # type: ignore[arg-type]
    return entries


def resolve_source(file_name: str) -> tuple[Path, str]:
    for folder in SOURCE_FOLDERS:
        candidate = ROOT / folder / file_name
        if candidate.exists():
            return candidate, f"{folder}/{file_name}"
    fallback = ROOT / SOURCE_FOLDERS[0] / file_name
    return fallback, f"{SOURCE_FOLDERS[0]}/{file_name}"


def extract_constructor(source: str, class_name: str) -> str | None:
    cls = re.search(r"\bclass\s+" + re.escape(class_name) + r"\b[^\{]*\{", source)
    if not cls:
        return None
    start = cls.end()
    ctor = re.search(
        r"\b" + re.escape(class_name) + r"\s*(?:\.\w+)?\s*\(", source[start:]
    )
    if not ctor:
        return None
    pos = start + ctor.start()
    op = source.find("(", pos)
    depth = 0
    quote: str | None = None
    escaped = False
    finish = None
    for i in range(op, len(source)):
        c = source[i]
        if quote:
            if escaped:
                escaped = False
            elif c == "\\":
                escaped = True
            elif c == quote:
                quote = None
            continue
        if c in "'\"":
            quote = c
            continue
        if c == "(":
            depth += 1
        elif c == ")":
            depth -= 1
            if depth == 0:
                finish = i + 1
                break
    if finish is None:
        return None
    sig_start = max(source.rfind("\n", 0, pos), source.rfind(";", 0, pos)) + 1
    return source[sig_start:finish].strip()


def extract_named_declaration(source: str, identifier: str) -> str | None:
    pattern = (
        r"(?m)^\s*(?:static\s+)?(?:[A-Za-z_][\w<>?, ]*\s+)?"
        + re.escape(identifier)
        + r"(?:<[^>]+>)?\s*\("
    )
    match = re.search(pattern, source)
    if not match:
        return None
    start = match.start()
    opening = source.find("(", match.start())
    depth = 0
    quote: str | None = None
    escaped = False
    finish = None
    for position in range(opening, len(source)):
        char = source[position]
        if quote:
            if escaped:
                escaped = False
            elif char == "\\":
                escaped = True
            elif char == quote:
                quote = None
            continue
        if char in "'\"":
            quote = char
            continue
        if char == "(":
            depth += 1
        elif char == ")":
            depth -= 1
            if depth == 0:
                finish = position + 1
                break
    return source[start:finish].strip() if finish else None


MANUAL_API_NAMES = {
    "lx_theme.dart": ["build"],
    "lx_typography.dart": ["configure", "clearCache", "resolve", "buildTextTheme"],
    "lx_confirm_dialog.dart": ["showLxConfirmDialog", "showLxPromptDialog"],
    "lx_picker_sheet.dart": ["showLxPickerSheet"],
    "lx_sheet.dart": ["showLxAdaptiveSheet"],
}


def slugify(name: str) -> str:
    return re.sub(r"[^a-z0-9]+", "-", name.lower()).strip("-")


def main() -> None:
    entries = parse_catalog(CATALOG.read_text(encoding="utf-8-sig"))
    API_DIR.mkdir(parents=True, exist_ok=True)
    # Remove stale pages so deleted catalog entries never linger.
    expected_slugs = {slugify(entry[0]) for entry in entries}
    for page in API_DIR.glob("*.md"):
        if page.stem not in expected_slugs:
            page.unlink()

    index = [
        "# Component API Reference",
        "",
        f"Generated reference for {len(entries)} catalog records. Constructor "
        "declarations are copied from source when a matching public class "
        "constructor can be identified. Group/family records link to their "
        "source module and are not falsely represented as one widget API.",
        "",
    ]
    table = [
        "# Component Catalog & API Index",
        "",
        "This index is generated from `example/lib/component_catalog.dart`. It "
        "is a navigation aid and usage starting point, not a substitute for the "
        "full constructor/API reference.",
        "",
        f"**Catalog entries:** {len(entries)}",
        "",
        "Full per-entry API reference: [Component API Reference](COMPONENT_API_REFERENCE.md). "
        "Audit and source-extraction notes: [Component API Audit](COMPONENT_API_AUDIT.md).",
        "",
        "| Component / family | Category | Source | Usage starting point |",
        "|---|---|---|---|",
    ]

    with_ctors = 0
    with_functions = 0

    for name, category, description, file_name, example in entries:
        src, relative = resolve_source(file_name)
        content = _read_with_parts(src)
        clean_name = name.split(" / ")[0]
        signatures: list[tuple[str, str]] = []
        first = extract_constructor(content, clean_name)
        if first:
            signatures.append((clean_name, first))
        else:
            class_names = re.findall(
                r"\bclass\s+([A-Z][A-Za-z0-9_]*)\b[^\{]*\{", content
            )
            for class_name in dict.fromkeys(class_names):
                extracted = extract_constructor(content, class_name)
                if extracted:
                    signatures.append((class_name, extracted))
        declarations: list[tuple[str, str]] = []
        if not signatures:
            for identifier in MANUAL_API_NAMES.get(file_name, []):
                declaration = extract_named_declaration(content, identifier)
                if declaration:
                    declarations.append((identifier, declaration))

        slug = slugify(name)
        out = [
            f"# {name}",
            "",
            f"**Category:** {category}  ",
            f"**Description:** {description}  ",
            f"**Source:** `{relative}`  ",
            "",
            "## Usage",
            "",
            "```dart",
            example,
            "```",
            "",
        ]
        if signatures:
            out += ["## Public constructor declarations (source extracts)", ""]
            for class_name, signature in signatures:
                out += [f"### `{class_name}`", "", "```dart", signature, "```", ""]
            out += [
                "> Declarations are extracted from the current source file. Consult "
                "the source for inherited members, enum values, callbacks, typedefs, "
                "generic constraints, and implementation-specific behavior.",
                "",
            ]
        elif declarations:
            out += ["## Public API declarations (source extracts)", ""]
            for identifier, declaration in declarations:
                out += [f"### `{identifier}`", "", "```dart", declaration, "```", ""]
            out += [
                "> Function/static API declarations are extracted from the source "
                "module. Consult the source for related types and behavior.",
                "",
            ]
        else:
            out += [
                "## API scope",
                "",
                "This catalog record represents a helper, type, or grouped module. No "
                f"public constructor or function signature was safely identified in "
                f"`{file_name}`; consult the linked source for its declarations. No "
                "API signature is fabricated.",
                "",
            ]
        out += [
            "## Source file",
            "",
            f"[`{file_name}`](../../{relative})",
            "",
        ]
        (API_DIR / f"{slug}.md").write_text("\n".join(out), encoding="utf-8")

        index.append(f"- [{name}](component_api/{slug}.md) — {category}")
        safe_desc = description.replace("|", "\\|")
        safe_example = example.replace("|", "\\|")
        table.append(
            f"| **{name}** — {safe_desc} | {category} | "
            f"`{relative}` | `{safe_example}` |"
        )
        if signatures:
            with_ctors += 1
        elif declarations:
            with_functions += 1

    (ROOT / "doc" / "COMPONENT_API_REFERENCE.md").write_text(
        "\n".join(index) + "\n", encoding="utf-8"
    )
    (ROOT / "doc" / "COMPONENT_CATALOG.md").write_text(
        "\n".join(table) + "\n", encoding="utf-8"
    )
    (ROOT / "doc" / "COMPONENT_API_AUDIT.md").write_text(
        f"""# Component API Documentation Audit

- Catalog records: {len(entries)}
- Individual reference pages: {len(entries)}
- Pages containing extracted public constructors: {with_ctors}
- Pages containing extracted top-level/static API declarations: {with_functions}
- Pages with no safely identified constructor or function declaration: {len(entries) - with_ctors - with_functions}

Declarations are extracted from the source module associated with each catalog
record. Group/helper modules can contain several declarations. This is a
source-indexed API reference, not generated DartDoc. A final API audit still
requires `dart doc`, analyzer validation, and manual confirmation of
inherited/overridden members and generic constraints on the supported Dart SDK.
""",
        encoding="utf-8",
    )
    print(
        f"entries {len(entries)} pages {len(entries)} "
        f"constructors {with_ctors} functions {with_functions}"
    )


def _read_with_parts(src: Path, seen: set[Path] | None = None) -> str:
    if not src.exists():
        return ""
    resolved = src.resolve()
    visited = seen if seen is not None else set()
    if resolved in visited:
        return ""
    visited.add(resolved)
    text = src.read_text(encoding="utf-8-sig", errors="replace")
    part_pattern = re.compile(r"^\s*part\s+['\"]([^'\"]+)['\"]\s*;", re.MULTILINE)
    chunks = [text]
    for match in part_pattern.finditer(text):
        part_path = src.parent / match.group(1)
        part_text = _read_with_parts(part_path, visited)
        if part_text:
            chunks.append(part_text)
    return "\n".join(chunks)


    for name, category, description, file_name, example in entries:
        src, relative = resolve_source(file_name)
        content = _read_with_parts(src)
        clean_name = name.split(" / ")[0]
        signatures: list[tuple[str, str]] = []
        first = extract_constructor(content, clean_name)
        if first:
            signatures.append((clean_name, first))
        else:
            class_names = re.findall(
                r"\bclass\s+([A-Z][A-Za-z0-9_]*)\b[^\{]*\{", content
            )
            for class_name in dict.fromkeys(class_names):
                extracted = extract_constructor(content, class_name)
                if extracted:
                    signatures.append((class_name, extracted))
        declarations: list[tuple[str, str]] = []
        if not signatures:
            for identifier in MANUAL_API_NAMES.get(file_name, []):
                declaration = extract_named_declaration(content, identifier)
                if declaration:
                    declarations.append((identifier, declaration))

        slug = slugify(name)
        out = [
            f"# {name}",
            "",
            f"**Category:** {category}  ",
            f"**Description:** {description}  ",
            f"**Source:** `{relative}`  ",
            "",
            "## Usage",
            "",
            "```dart",
            example,
            "```",
            "",
        ]
        if signatures:
            out += ["## Public constructor declarations (source extracts)", ""]
            for class_name, signature in signatures:
                out += [f"### `{class_name}`", "", "```dart", signature, "```", ""]
            out += [
                "> Declarations are extracted from the current source file. Consult "
                "the source for inherited members, enum values, callbacks, typedefs, "
                "generic constraints, and implementation-specific behavior.",
                "",
            ]
        elif declarations:
            out += ["## Public API declarations (source extracts)", ""]
            for identifier, declaration in declarations:
                out += [f"### `{identifier}`", "", "```dart", declaration, "```", ""]
            out += [
                "> Function/static API declarations are extracted from the source "
                "module. Consult the source for related types and behavior.",
                "",
            ]
        else:
            out += [
                "## API scope",
                "",
                "This catalog record represents a helper, type, or grouped module. No "
                f"public constructor or function signature was safely identified in "
                f"`{file_name}`; consult the linked source for its declarations. No "
                "API signature is fabricated.",
                "",
            ]
        out += [
            "## Source file",
            "",
            f"[`{file_name}`](../../{relative})",
            "",
        ]
        (API_DIR / f"{slug}.md").write_text("\n".join(out), encoding="utf-8")

        index.append(f"- [{name}](component_api/{slug}.md) — {category}")
        safe_desc = description.replace("|", "\\|")
        safe_example = example.replace("|", "\\|")
        table.append(
            f"| **{name}** — {safe_desc} | {category} | "
            f"`{relative}` | `{safe_example}` |"
        )
        if signatures:
            with_ctors += 1
        elif declarations:
            with_functions += 1

    pages = list(API_DIR.glob("*.md"))
    (ROOT / "doc" / "COMPONENT_API_REFERENCE.md").write_text(
        "\n".join(index) + "\n", encoding="utf-8"
    )
    (ROOT / "doc" / "COMPONENT_CATALOG.md").write_text(
        "\n".join(table) + "\n", encoding="utf-8"
    )
    (ROOT / "doc" / "COMPONENT_API_AUDIT.md").write_text(
        f"""# Component API Documentation Audit

- Catalog records: {len(entries)}
- Individual reference pages: {len(pages)}
- Pages containing extracted public constructors: {with_ctors}
- Pages containing extracted top-level/static API declarations: {with_functions}
- Pages with no safely identified constructor or function declaration: {len(pages) - with_ctors - with_functions}

Declarations are extracted from the source module associated with each catalog
record. Group/helper modules can contain several declarations. This is a
source-indexed API reference, not generated DartDoc. A final API audit still
requires `dart doc`, analyzer validation, and manual confirmation of
inherited/overridden members and generic constraints on the supported Dart SDK.
""",
        encoding="utf-8",
    )
    print(
        f"entries {len(entries)} pages {len(pages)} "
        f"constructors {with_ctors} functions {with_functions}"
    )


if __name__ == "__main__":
    main()
