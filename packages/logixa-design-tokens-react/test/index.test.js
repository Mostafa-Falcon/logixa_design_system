import test from 'node:test';
import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
import { createReactTokenBindings, createTokenStyle, getTokenValue } from '../src/index.js';

const document = {
  $schema: 'urn:logixa:design-tokens:1.0.0',
  schemaVersion: '1.0.0',
  name: 'React Fixture',
  tokens: {
    color: { brand: { primary: '#123456' }, action: '{color.brand.primary}' },
    spacing: { md: 16 },
  },
};

test('creates React inline styles from resolved token values', () => {
  assert.deepEqual(createTokenStyle(document), {
    '--lx-color-brand-primary': '#123456',
    '--lx-color-action': '#123456',
    '--lx-spacing-md': '16px',
  });
});

test('reads resolved primitive values and rejects groups or missing paths', () => {
  assert.equal(getTokenValue(document, 'color.action'), '#123456');
  assert.equal(getTokenValue(document, 'spacing.md'), 16);
  assert.throws(() => getTokenValue(document, 'color'), /points to a group/);
  assert.throws(() => getTokenValue(document, 'color.missing'), /Unknown token path/);
});

test('creates provider bindings with the supplied React runtime', () => {
  const React = {
    createContext: (value) => ({ Provider: { contextDefault: value } }),
    createElement: (type, props, ...children) => ({ type, props, children }),
    useContext: (context) => context.current,
  };
  const bindings = createReactTokenBindings(React);
  const tree = bindings.TokenProvider({
    document,
    as: 'main',
    id: 'app',
    style: { color: 'rebeccapurple' },
    children: 'Hello',
  });
  assert.equal(tree.type, bindings.TokenContext.Provider);
  const element = tree.children[0];
  assert.equal(element.type, 'main');
  assert.equal(element.props.id, 'app');
  assert.equal(element.props.style['--lx-color-action'], '#123456');
  assert.equal(element.props.style.color, 'rebeccapurple');
});

test('rejects invalid React runtime adapters', () => {
  assert.throws(() => createReactTokenBindings({}), /compatible React namespace/);
});


test('exposes semantic React primitives backed by token references', () => {
  const React = {
    createContext: (value) => ({ Provider: { contextDefault: value } }),
    createElement: (type, props, ...children) => ({ type, props, children }),
    useContext: (context) => context.current,
  };
  const bindings = createReactTokenBindings(React);
  bindings.TokenContext.current = { document: { ...document, tokens: {
    ...document.tokens,
    color: { brand: { primary: '#123456' }, text: { primary: '#111111', onPrimary: '#ffffff' }, surface: '#fafafa' },
    spacing: { md: 16, sm: 8 },
  } }, variables: {}, prefix: 'brand', units: { spacing: 'px' } };
  const text = bindings.TokenText({ token: 'color.text.primary', children: 'Heading' });
  assert.equal(text.props['data-lx-token'], 'color.text.primary');
  assert.match(text.props.style.color, /--brand-color-text-primary/);
  assert.match(text.props.style.color, /#111111/);
  const surface = bindings.TokenSurface({ children: 'Panel' });
  assert.equal(surface.props['data-lx-surface'], '');
  const button = bindings.TokenButton({ children: 'Save', disabled: true });
  assert.equal(button.props['data-lx-button'], '');
  assert.equal(button.props.style.cursor, 'not-allowed');
  const stack = bindings.TokenStack({ children: 'Items' });
  assert.equal(stack.props['data-lx-stack'], '');
  assert.match(stack.props.style.gap, /--brand-spacing-md/);
  assert.match(stack.props.style.gap, /16px/);
});


test('React consumer resolves every semantic role of the full theme fixture', () => {
  const shared = JSON.parse(readFileSync(new URL('../../../doc/tokens/logixa-full.tokens.json', import.meta.url), 'utf8'));
  // Nested aliases and cross-section aliases resolve to primitive values.
  assert.equal(getTokenValue(shared, 'color.action.primary'), '#2563EB');
  assert.equal(getTokenValue(shared, 'color.alert.danger'), '#EF4444');
  assert.equal(getTokenValue(shared, 'color.alert.onDanger'), '#FFFFFF');
  assert.equal(getTokenValue(shared, 'color.extended.sidebarStart'), '#0F172A');
  assert.equal(getTokenValue(shared, 'color.extended.textPrimary'), '#0F172A');
  assert.equal(getTokenValue(shared, 'spacing.compact'), 8);
  assert.equal(getTokenValue(shared, 'radius.card'), 16);
  assert.equal(getTokenValue(shared, 'motion.fastMs'), 120);
  assert.equal(getTokenValue(shared, 'typography.arabicFontFamily'), 'Cairo');

  const style = createTokenStyle(shared);
  assert.equal(style['--lx-color-action-primary'], '#2563EB');
  assert.equal(style['--lx-spacing-compact'], '8px');
  assert.equal(style['--lx-radius-card'], '16px');
  assert.equal(style['--lx-color-brand-primary'], '#2563EB');
  assert.equal(style['--lx-color-extended-brightness'], 'light');
  // Group paths cannot be read as leaf values.
  assert.throws(() => getTokenValue(shared, 'color.action'), /points to a group/);
});

test('React consumer resolves the same repository fixture aliases as Flutter and core JS', () => {
  const shared = JSON.parse(readFileSync(new URL('../../../doc/tokens/logixa-default.tokens.json', import.meta.url), 'utf8'));
  assert.equal(getTokenValue(shared, 'color.action.primary'), shared.tokens.color.brand.primary);
  assert.equal(getTokenValue(shared, 'spacing.compact'), shared.tokens.spacing.sm);
});
