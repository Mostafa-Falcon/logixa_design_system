import test from 'node:test';
import assert from 'node:assert/strict';
import {
  parseTokenDocument,
  resolveTokenReferences,
  migrateTokenDocument,
  serializeTokenDocument,
  toCssRoot,
  toCssVariables,
  validateTokenDocument,
} from '../src/index.js';

const fixture = {
  $schema: 'urn:logixa:design-tokens:1.0.0',
  schemaVersion: '1.0.0',
  name: 'Logixa Default',
  tokens: {
    color: { brand: { primary: '#FF2563EB' } },
    spacing: { sm: 8, md: 16 },
    radius: { card: 12 },
    motion: { fast: 120, enabled: true },
  },
};

test('validates and freezes nested token documents', () => {
  const result = validateTokenDocument(fixture);
  assert.equal(result.name, 'Logixa Default');
  assert.equal(Object.isFrozen(result), true);
  assert.equal(Object.isFrozen(result.tokens.color.brand), true);
});

test('round-trips JSON without changing semantic token values', () => {
  const result = parseTokenDocument(serializeTokenDocument(fixture));
  assert.deepEqual(result.tokens, fixture.tokens);
});

test('rejects unsupported schema versions and non-finite numbers', () => {
  assert.throws(() => validateTokenDocument({ ...fixture, schemaVersion: '2.0.0' }));
  assert.throws(() => validateTokenDocument({
    ...fixture,
    tokens: { spacing: { invalid: Number.NaN } },
  }));
});

test('flattens semantic paths to CSS variables with section units', () => {
  assert.deepEqual(toCssVariables(fixture), {
    '--lx-color-brand-primary': '#FF2563EB',
    '--lx-spacing-sm': '8px',
    '--lx-spacing-md': '16px',
    '--lx-radius-card': '12px',
    '--lx-motion-fast': '120ms',
    '--lx-motion-enabled': 'true',
  });
  assert.match(toCssRoot(fixture), /:root \{/);
});

test('canonical repository fixture is accepted by the JavaScript consumer', async () => {
  const { readFile } = await import('node:fs/promises');
  const { fileURLToPath } = await import('node:url');
  const { dirname, resolve } = await import('node:path');
  const here = dirname(fileURLToPath(import.meta.url));
  const fixtureText = await readFile(
    resolve(here, '../../../doc/tokens/logixa-default.tokens.json'),
    'utf8',
  );
  const document = parseTokenDocument(fixtureText);
  const variables = toCssVariables(document);
  assert.equal(variables['--lx-color-brand-primary'], '#2563EB');
  assert.equal(variables['--lx-spacing-md'], '16px');
  assert.equal(variables['--lx-color-action-primary'], '#2563EB');
  assert.equal(variables['--lx-spacing-compact'], '8px');
});


test('rejects unknown top-level fields to match the JSON Schema', () => {
  assert.throws(() => validateTokenDocument({ ...fixture, unexpected: true }));
});


test('rejects CSS declaration injection in string token values', () => {
  assert.throws(() => toCssVariables({
    ...fixture,
    tokens: { color: { injected: 'red; body { display: none }' } },
  }));
});


test('resolves nested token aliases without mutating the source document', async () => {
  const source = validateTokenDocument({
    ...fixture,
    tokens: {
      color: { brand: { primary: '#123456' }, action: '{color.brand.primary}' },
      spacing: { base: 8, doubled: '{spacing.base}' },
    },
  });
  const resolved = resolveTokenReferences(source);
  assert.equal(resolved.tokens.color.action, '#123456');
  assert.equal(resolved.tokens.spacing.doubled, 8);
  assert.equal(source.tokens.color.action, '{color.brand.primary}');
});

test('rejects missing, object-target, and circular token references', async () => {
  const withTokens = (tokens) => validateTokenDocument({ ...fixture, tokens });
  assert.throws(() => resolveTokenReferences(withTokens({ a: '{missing.path}' })), /Unknown token reference/);
  assert.throws(() => resolveTokenReferences(withTokens({ a: '{group}', group: { b: 1 } })), /must target a primitive/);
  assert.throws(() => resolveTokenReferences(withTokens({ a: '{b}', b: '{a}' })), /Circular token reference/);
});


test('CSS variables resolve token aliases before emitting declarations', () => {
  const aliased = validateTokenDocument({
    ...fixture,
    tokens: {
      color: { primary: '#123456', action: '{color.primary}' },
      spacing: { base: 8, control: '{spacing.base}' },
    },
  });
  assert.deepEqual(toCssVariables(aliased), {
    '--lx-color-primary': '#123456',
    '--lx-color-action': '#123456',
    '--lx-spacing-base': '8px',
    '--lx-spacing-control': '8px',
  });
});


test('full theme fixture resolves nested aliases across sections into CSS variables', async () => {
  const { readFile } = await import('node:fs/promises');
  const { fileURLToPath } = await import('node:url');
  const { dirname, resolve } = await import('node:path');
  const here = dirname(fileURLToPath(import.meta.url));
  const source = await readFile(
    resolve(here, '../../../doc/tokens/logixa-full.tokens.json'),
    'utf8',
  );
  const document = parseTokenDocument(source);
  // Raw aliases stay intact on the validated source document.
  assert.equal(document.tokens.color.action.primary, '{color.brand.primary}');
  assert.equal(document.tokens.spacing.compact, '{spacing.sm}');

  const variables = toCssVariables(document);
  assert.equal(variables['--lx-color-brand-primary'], '#2563EB');
  assert.equal(variables['--lx-color-action-primary'], '#2563EB');
  assert.equal(variables['--lx-color-alert-danger'], '#EF4444');
  assert.equal(variables['--lx-color-alert-on-danger'], '#FFFFFF');
  assert.equal(variables['--lx-color-extended-text-primary'], '#0F172A');
  assert.equal(variables['--lx-color-extended-sidebar-start'], '#0F172A');
  assert.equal(variables['--lx-spacing-compact'], '8px');
  assert.equal(variables['--lx-radius-card'], '16px');
  assert.equal(variables['--lx-motion-fast-ms'], '120ms');
  assert.equal(variables['--lx-color-extended-brightness'], 'light');
  // Same semantic names as the Flutter palette adapter expectations.
  // 40 color roles + 6 spacing + 7 radius + 5 typography + 4 motion tokens.
  assert.equal(Object.keys(variables).length, 64);
});

test('rejects CSS variable name collisions after path normalization', () => {
  const colliding = validateTokenDocument({
    ...fixture,
    tokens: {
      color: { 'brand.primary': '#123456', 'brand-primary': '#654321' },
    },
  });
  assert.throws(() => toCssVariables(colliding), /Multiple token paths/);
});


test('migrates legacy documents through explicit ordered schema steps', () => {
  const legacy = {
    $schema: 'urn:logixa:design-tokens:0.9.0', schemaVersion: '0.9.0',
    name: 'Legacy', tokens: { brand: '#123456' },
  };
  const migrated = migrateTokenDocument(legacy, { migrations: {
    '0.9.0': (doc) => ({
      $schema: 'urn:logixa:design-tokens:0.10.0', schemaVersion: '0.10.0',
      name: doc.name, tokens: { color: { brand: { primary: doc.tokens.brand } } },
    }),
    '0.10.0': (doc) => ({
      $schema: 'urn:logixa:design-tokens:1.0.0', schemaVersion: '1.0.0',
      name: doc.name, tokens: doc.tokens,
    }),
  } });
  assert.equal(migrated.schemaVersion, '1.0.0');
  assert.equal(migrated.tokens.color.brand.primary, '#123456');
  assert.equal(legacy.schemaVersion, '0.9.0');
});

test('rejects missing, looping and invalid schema migrations', () => {
  const legacy = { schemaVersion: '0.8.0', name: 'Old', tokens: { value: 1 } };
  assert.throws(() => migrateTokenDocument(legacy), /No migration registered/);
  assert.throws(() => migrateTokenDocument(legacy, { migrations: {
    '0.8.0': (doc) => ({ ...doc, schemaVersion: '0.8.0' }),
  } }), /new schemaVersion/);
  assert.throws(() => migrateTokenDocument(legacy, { migrations: {
    '0.8.0': (doc) => ({ ...doc, schemaVersion: '0.9.0' }),
    '0.9.0': (doc) => ({ ...doc, schemaVersion: '0.8.0' }),
  } }), /cycle detected/);
});


test('migration limits and registry lookup are validated safely', () => {
  const legacy = { schemaVersion: '0.7.0', name: 'Old', tokens: { value: 1 } };
  assert.throws(() => migrateTokenDocument(legacy, { maxSteps: 0 }), /positive safe integer/);
  assert.throws(() => migrateTokenDocument(legacy, { maxSteps: 1.5 }), /positive safe integer/);
  assert.throws(() => migrateTokenDocument(legacy, { migrations: [] }), /plain object/);
  assert.throws(() => migrateTokenDocument({ ...legacy, schemaVersion: 'constructor' }), /No migration registered/);
  assert.throws(() => migrateTokenDocument({ ...legacy, schemaVersion: ' ' }), /non-empty schemaVersion/);
});

test('migration output is detached from caller-owned objects', () => {
  const legacy = { schemaVersion: '0.9.0', name: 'Legacy', tokens: { value: 1 } };
  const result = migrateTokenDocument(legacy, { migrations: {
    '0.9.0': (doc) => ({
      $schema: 'urn:logixa:design-tokens:1.0.0', schemaVersion: '1.0.0',
      name: doc.name, tokens: doc.tokens,
    }),
  } });
  assert.equal(result.tokens.value, 1);
  assert.equal(Object.isFrozen(result), true);
  assert.equal(legacy.schemaVersion, '0.9.0');
});


test('rejects prototype-sensitive token keys at every nesting level', () => {
  for (const key of ['__proto__', 'prototype', 'constructor']) {
    const tokens = JSON.parse(`{"group":{"${key}":"unsafe"}}`);
    assert.throws(
      () => validateTokenDocument({ ...fixture, tokens }),
      new RegExp(`forbidden token key: ${key}`),
    );
  }
});

test('rejects malformed CSS unit configuration before generating variables', () => {
  assert.throws(
    () => toCssVariables(fixture, { units: { spacing: 'px; color: red' } }),
    /Invalid CSS unit/,
  );
  assert.throws(
    () => toCssVariables(fixture, { units: { spacing: 'banana' } }),
    /Invalid CSS unit/,
  );
  assert.throws(
    () => toCssVariables(fixture, { units: null }),
    /units must be a plain object/,
  );
  assert.throws(
    () => toCssVariables(fixture, { units: Object.create({ spacing: 'px' }) }),
    /units must be a plain object/,
  );
});

test('does not read inherited CSS units from object prototypes', () => {
  const variables = toCssVariables(fixture, { units: {} });
  assert.equal(variables['--lx-spacing-sm'], '8');
});
