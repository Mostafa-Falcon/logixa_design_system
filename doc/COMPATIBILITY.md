# Compatibility & Versioning Policy

`logixa_design_system` follows Semantic Versioning. The `0.17.0-dev.14` Flutter archive is a
development snapshot and must pass the release gates before publication.

## SDK compatibility

The package currently declares Dart `^3.13.0` and Flutter `>=3.47.0` in
`pubspec.yaml`. These constraints are currently bound by `google_fonts: ^9.0.0`,
which itself requires Dart `^3.13.0` and Flutter `>=3.47.0`; lowering the
package's minimum SDK floor requires decoupling `google_fonts` from the core
package first. These constraints must be checked together against actual
Flutter SDK distributions: a Flutter minimum is valid only if its bundled Dart
SDK satisfies the package Dart constraint. Do not infer compatibility from the
individual constraints in isolation. The `.github/workflows/ci.yml` workflow
handles automated static analysis and test gates; matrix jobs for specific
Flutter versions must pass before any older SDK floor is advertised as verified.
Workflow configuration is not evidence of a successful run.

## Dependency strategy

The package keeps its required runtime dependency surface intentionally small.
Optional integrations should use adapters or documented examples rather than
forcing state-management, routing, networking, persistence or platform-window
packages onto every consuming application.

## Release checklist

1. Run `flutter pub get`, `flutter analyze` and `flutter test` in the package.
2. Run the same checks in `example/`.
3. Verify all supported target platforms with a real SDK/toolchain.
4. Run `dart pub publish --dry-run`.
5. Update the compatibility matrix only with versions actually tested.


## Delivered in 0.15.0

- Reusable page route transitions: fade, slide, scale and fade-through.
- Scroll-aware reveal entrance with once-by-default behavior and reduced-motion fallback.
- Capped staggered sequence composition for groups of widgets.
- Runtime compatibility and release checks remain pending until run with the declared SDK.


## 0.16.0 profile format

Theme JSON uses `schemaVersion: 1`. Keep exported profiles with the application
that created them and validate imports. The profile schema is versioned
separately from the package API; future incompatible schema changes must use a
new schema version and an explicit migration path. Complete persistence is
opt-in through `LxThemeProfileStorageAdapter`.


## 0.18.0 token document

Universal token documents use schema identifier `urn:logixa:design-tokens:1.0.0`
and schema version `1.0.0`, independent of the package version. The Dart and
JavaScript consumers must accept/reject the same document shapes. The canonical
fixture is `doc/tokens/logixa-default.tokens.json`; the JSON Schema is
`doc/tokens/design-tokens.schema.json`.
