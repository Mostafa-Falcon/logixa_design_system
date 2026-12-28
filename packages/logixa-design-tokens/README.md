# @logixa/design-tokens

Framework-neutral JSON token validation and CSS variable utilities for the
Logixa Design System 0.18.0 development line (current snapshot: 0.18.0-dev.6). This package has no runtime
third-party dependencies and runs on Node.js 18+.

## Development

The repository includes a canonical fixture at `doc/tokens/logixa-default.tokens.json`.
Both the Dart and JavaScript consumers validate this same document so schema
changes can be checked against a shared contract. The Flutter-side fixture test
requires the test process to run from the package repository root.


```bash
npm test
npm run check
```

## API

```js
import {
  parseTokenDocument,
  resolveTokenReferences,
  toCssRoot,
  toCssVariables,
} from '@logixa/design-tokens';

const document = parseTokenDocument(tokenJson);
const resolved = resolveTokenReferences(document);
const variables = toCssVariables(resolved);
const css = toCssRoot(document);
```

The parser enforces the same schema identifier and version as the Dart
`LxTokenDocument`. CSS variable names are derived from semantic token paths.
Numeric values in `spacing`, `radius`, and `typography` default to `px`, while
`motion` defaults to `ms`; callers can override section units or the prefix.


## Token aliases

A leaf string may reference another leaf using a whole-value path, for example
`"{color.brand.primary}"`. `resolveTokenReferences` resolves nested aliases
without mutating the source document. Missing references, references to object
branches, and circular references are rejected. Partial string interpolation is
not supported. CSS generation resolves aliases automatically before emitting
custom properties.

## Schema migrations

Use `migrateTokenDocument(document, { migrations })` to provide explicit, version-keyed migration functions. Every step must advance `schemaVersion`; the final result is validated against the current 1.0.0 schema. No implicit or guessed migration is performed.
