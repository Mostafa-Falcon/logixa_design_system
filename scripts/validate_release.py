#!/usr/bin/env python3
"""Static release-integrity checks that do not require Flutter or Dart SDKs."""
from __future__ import annotations

import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
errors: list[str] = []
checks = 0


def check(condition: bool, message: str) -> None:
    global checks
    checks += 1
    if not condition:
        errors.append(message)


def read(path: str) -> str:
    target = ROOT / path
    if not target.is_file():
        errors.append(f"Missing required file: {path}")
        return ""
    return target.read_text(encoding="utf-8")


# Package metadata and visible release identity.
pubspec = read("pubspec.yaml")
readme = read("README.md")
changelog = read("CHANGELOG.md")
version_match = re.search(r"(?m)^version:\s*([0-9A-Za-z.+-]+)\s*$", pubspec)
version = version_match.group(1) if version_match else ""
release_status = read(f"doc/RELEASE_STATUS_{version or '0.0.0'}.md") if version else ""
check(bool(version), "pubspec.yaml must declare a package version")
if version:
    check(version in readme, f"README.md does not identify current version {version}")
    first_heading = re.search(r"(?m)^##\s+([^\s—]+)", changelog)
    check(bool(first_heading) and first_heading.group(1) == version,
          "CHANGELOG.md first release heading must match pubspec version")
    check(f"`{version}`" in readme, "README current snapshot version must be code-formatted")

# All relative Dart import/export/part references must resolve.
uri_pattern = re.compile(r"\b(?:import|export|part)\s+['\"]([^'\"]+)['\"]")
dart_files = [*ROOT.glob("lib/**/*.dart"), *ROOT.glob("test/**/*.dart"),
              *ROOT.glob("example/lib/**/*.dart"), *ROOT.glob("example/test/**/*.dart")]
missing_uris: list[str] = []
for source in dart_files:
    content = source.read_text(encoding="utf-8")
    for uri in uri_pattern.findall(content):
        if uri.startswith(("dart:", "package:", "http:", "https:")):
            continue
        target = (source.parent / uri).resolve()
        if not target.is_file():
            missing_uris.append(f"{source.relative_to(ROOT)} -> {uri}")
check(not missing_uris, "Unresolved relative Dart URIs: " + "; ".join(missing_uris[:20]))

# Main public entrypoint exports must resolve and must not be duplicated.
entrypoint = read("lib/logixa_design_system.dart")
exports = re.findall(r"(?m)^export\s+'([^']+)'\s*;", entrypoint)
check(bool(exports), "Main package entrypoint has no exports")
check(len(exports) == len(set(exports)), "Main package entrypoint contains duplicate exports")
missing_exports = [uri for uri in exports if not (ROOT / "lib" / uri).resolve().is_file()]
check(not missing_exports, "Missing main entrypoint exports: " + ", ".join(missing_exports))

# Component catalog source paths must exist.
catalog = read("example/lib/component_catalog.dart")
catalog_files = re.findall(
    r"LxComponentInfo\([^,]+,\s*'[^']*',\s*'[^']*',\s*'([^']+)'",
    catalog,
)
source_paths = {path for path in catalog_files}
known_sources = {path.name for path in (ROOT / "lib/src").rglob("*.dart")}
missing_catalog = sorted(path for path in source_paths if path not in known_sources)
check(bool(source_paths), "Component catalog contains no source references")
check(not missing_catalog, "Missing component catalog sources: " + ", ".join(missing_catalog))

# Cross-framework package versions and dependency pin must agree.
core = read("packages/logixa-design-tokens/package.json")
react = read("packages/logixa-design-tokens-react/package.json")
core_version = re.search(r'"version"\s*:\s*"([^"]+)"', core)
react_version = re.search(r'"version"\s*:\s*"([^"]+)"', react)
react_core_dependency = re.search(r'"@logixa/design-tokens"\s*:\s*"([^"]+)"', react)
check(bool(core_version) and bool(react_version), "Core and React packages must declare versions")
if core_version and react_version:
    check(core_version.group(1) == react_version.group(1),
          "Core and React package versions must match")
    if react_core_dependency:
        check(react_core_dependency.group(1) == core_version.group(1),
              "React dependency must pin the matching local core version")
    else:
        errors.append("React package is missing @logixa/design-tokens dependency")

# CI workflow must execute the declared release gates rather than merely document them.
workflow = read(".github/workflows/ci.yml")
for required in ("repository-audit:", "flutter:", "nextjs-showcase:", "flutter-version: ${{ matrix.flutter }}", "flutter test --coverage", "flutter build web --release", "dart pub publish --dry-run", "npm run build"):
    check(required in workflow, f"Quality workflow is missing required gate: {required}")

# Publish workflow must stay manual, approval-gated and OIDC-based.
publish = read(".github/workflows/publish.yml")
check("workflow_dispatch:" in publish, "Publish workflow must be manual (workflow_dispatch)")
check("id-token: write" in publish, "Publish workflow must use pub.dev OIDC trusted publishing")
check("environment:" in publish, "Publish workflow must require an approval environment")
check("PUB_TOKEN" not in publish, "Publish workflow must not rely on a long-lived PUB_TOKEN secret")

# The mock API server is part of the local developer experience; keep its
# endpoints and test coverage from silently disappearing.
mock_server = read("example/mock/mock_server.dart")
for route in ("/health", "/api/dashboard/kpis", "/api/customers", "/api/auth/login"):
    check(route in mock_server, f"Mock server is missing route: {route}")
mock_tests = read("example/test/mock_server_test.dart")
check(
    mock_tests.count("test(") >= 6,
    "Mock server test suite must keep at least 6 behavioural tests",
)

# Generated component API pages must stay in sync with the example catalog.
catalog_count = len(re.findall(r"LxComponentInfo\(", catalog)) - 1  # drop class signature
api_index = read("doc/COMPONENT_API_REFERENCE.md")
api_index_count = len(re.findall(r"\]\(component_api/[^)]+\.md\)", api_index))
check(
    api_index_count == catalog_count,
    f"Component API reference is stale: catalog has {catalog_count} entries, "
    f"index links {api_index_count}; run scripts/generate_component_api.py",
)

# Package archive exclusions are part of the release contract.
pubignore = read(".pubignore")
for required in (".dart_tool/", "build/", "/packages/", "example/windows/flutter/ephemeral/"):
    check(required in pubignore, f".pubignore must exclude {required}")

# Golden-test font fixtures are test-only tooling and must not ship to
# consumers; they would inflate the published archive by roughly 1 MB.
check("/test/fonts/" in pubignore, ".pubignore must exclude /test/fonts/")

# No unresolved TODO markers are accepted in production source (test/docs may explain TODOs).
production_files = [*ROOT.glob("lib/**/*.dart"), *ROOT.glob("packages/*/src/**/*.js")]
markers: list[str] = []
for source in production_files:
    for line_number, line in enumerate(source.read_text(encoding="utf-8").splitlines(), 1):
        if re.search(r"\b(?:TODO|FIXME|XXX|UnimplementedError)\b", line):
            markers.append(f"{source.relative_to(ROOT)}:{line_number}")
check(not markers, "Unresolved production markers: " + ", ".join(markers[:30]))

# Package root must stay clean: stray percent-encoded shell artifacts from failed
# redirections would otherwise be published inside the archive.
stray_files = sorted(
    path.relative_to(ROOT).as_posix()
    for path in ROOT.iterdir()
    if path.is_file() and (path.name.startswith("%") or path.name.endswith("%"))
)
check(not stray_files, "Stray percent-encoded files in package root: " + ", ".join(stray_files))

# No path in the package may exceed a reasonable depth or contain shell metacharacters.
bad_names: list[str] = []
for path in ROOT.rglob("*"):
    relative = path.relative_to(ROOT)
    if any(part in {".dart_tool", "build", "coverage", "node_modules", ".git", ".idea", ".workbuddy-ai"} for part in relative.parts):
        continue
    if path.is_file() and any(char in path.name for char in '<>:"|?*%'):
        bad_names.append(relative.as_posix())
check(not bad_names, "Package files contain shell metacharacters: " + ", ".join(bad_names[:20]))

print(f"Release static audit: {checks - len(errors)}/{checks} checks passed")
if errors:
    for error in errors:
        print(f"FAIL: {error}", file=sys.stderr)
    raise SystemExit(1)
print(f"Flutter package version: {version}")
print(f"Dart files audited: {len(dart_files)}")
print(f"Main entrypoint exports: {len(exports)}")
print(f"Component catalog source paths: {len(source_paths)}")
print("Cross-framework package versions: aligned")
