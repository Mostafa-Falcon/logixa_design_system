# Universal Design Tokens — 1.0.0

Logixa token documents are framework-neutral JSON. Flutter, React, Next.js,
preview tooling and build scripts consume the same semantic names and values.
The schema version is independent from the package version so token documents
can be migrated without coupling them to a particular SDK release.

## Version 1.0.0 document shape

Every document contains:

- `$schema`: the schema identifier for validation tooling.
- `schemaVersion`: currently `1.0.0`.
- `name`: a non-empty human-readable theme name.
- `tokens`: a non-empty nested object. Leaves may be non-empty strings,
  finite numbers or booleans. Arrays and null values are intentionally rejected
  in this first schema revision to keep token values deterministic across
  platforms.

Reference files:

- `doc/tokens/design-tokens.schema.json` — JSON Schema 2020-12.
- `doc/tokens/logixa-default.tokens.json` — canonical starter fixture.
- `doc/tokens/logixa-full.tokens.json` — full parity fixture shared by Dart,
  JavaScript and React tests.
- `LxTokenDocument` — Dart decoder, validator and JSON encoder, exported from
  both the main package and the tokens entrypoint.
- `LxPaletteTokenExport` / `LxPaletteTokenImport` — lossless ARGB palette
  adapters that preserve all required and optional `LxPalette` color roles.
- `LxTokensTokenExport` / `LxTokensTokenImport` — full runtime theme adapters
  covering palette, typography, density, surface style, motion flags and every
  foundation scale.

## Naming conventions

Use semantic roles (`color.text.primary`, `color.surface.default`) rather than
component-specific implementation names. Use numeric values for dimensions
and durations; encode color values as CSS-compatible hex strings. Platform
adapters are responsible for converting validated values into native types.

Whole-value aliases are written as `{path.to.token}` and are resolved by the
consumer before the value is used.

## Compatibility rules

- A document with an unknown `schemaVersion` must be rejected, not guessed.
- Additive token keys are compatible within a schema version.
- Renaming or changing the meaning/type of an existing key requires a schema
  migration and a new schema version.
- Consumers should preserve unknown additive keys when importing and exporting
  documents where possible.

## Current scope

The 1.0.0 release provides:

- Generic token document contract and JSON validation.
- Dart `LxTokenDocument` with schema-keyed migration and whole-value alias
  resolution (including cycle detection).
- Lossless `LxPalette` and full `LxTokens` import/export adapters.
- JavaScript core `@logixa/design-tokens` with validation, alias resolution,
  CSS custom-property flattening and `:root` generation.
- React adapter `@logixa/design-tokens-react` with `TokenProvider`,
  `useTokens`, `useToken` and semantic primitives (`TokenText`, `TokenSurface`,
  `TokenButton`, `TokenStack`).
- Cross-framework parity tests against `doc/tokens/logixa-full.tokens.json`
  (Dart 20/20, JavaScript 19/19, React 7/7).

## JavaScript consumer package

The repository includes `packages/logixa-design-tokens`, a dependency-free
Node.js 18+ consumer for the same schema. It validates and freezes documents,
serializes them, resolves whole-value token aliases (including cycle detection),
flattens semantic paths into CSS custom properties, and emits a `:root` CSS
block. It also tests the canonical JSON fixture shared with Dart.
Run `npm test` and `npm run check` from that package directory.

## React adapter

`packages/logixa-design-tokens-react` exposes a `TokenProvider` that injects
token values through a React context, plus hooks and styled primitives that
read semantic values by path. See the package `README.md` for installation and
usage.

## Full Flutter runtime theme interchange

The Flutter package exposes a complete `LxTokens` adapter. It transports
palette colors, typography configuration, density, surface behavior, motion
flags, and every foundation scale (radius, border, elevation, focus, motion,
layers, and control sizes):

```dart
final document = LxTokens.fallback.toUniversalTokenDocument(
  name: 'My Product Theme',
);
final json = document.encode();
final restored = LxTokenDocument.decode(json).toLxTokens();
```

Animation curves are represented by stable names. The adapter currently
supports `linear`, `easeIn`, `easeOut`, `easeInOut`, `easeOutCubic`, and
`easeInOutCubic`. A custom curve is rejected during export rather than being
silently replaced. This restriction keeps interchange loss-aware and
predictable across platforms.
