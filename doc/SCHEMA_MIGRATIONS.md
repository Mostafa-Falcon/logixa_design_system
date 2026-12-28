# Token Schema Migration Policy

The current supported schema is 1.0.0. The JavaScript core exposes `migrateTokenDocument` for explicit, caller-supplied migration chains. A migration is keyed by its source `schemaVersion`, must return a different version, and the terminal document is validated against the current schema.

No legacy migration is bundled without a confirmed historical schema contract. This prevents silently guessing how old token names or values should map. Migration functions should be pure, preserve source objects, and be covered by fixtures for every historical schema version supported by a consuming product.
