import {
  resolveTokenReferences,
  toCssVariables,
  validateTokenDocument,
} from '@logixa/design-tokens';

/** Resolve a dotted token path without interpreting partial string values. */
export function getTokenValue(document, path) {
  if (typeof path !== 'string' || !path.trim()) {
    throw new TypeError('path must be a non-empty dotted token path.');
  }
  const resolved = resolveTokenReferences(validateTokenDocument(document));
  let value = resolved.tokens;
  for (const part of path.split('.')) {
    if (!part || value === null || typeof value !== 'object' ||
        !Object.hasOwn(value, part)) {
      throw new TypeError(`Unknown token path: ${path}.`);
    }
    value = value[part];
  }
  if (value !== null && typeof value === 'object') {
    throw new TypeError(`Token path ${path} points to a group, not a value.`);
  }
  return value;
}

/** Return a React-compatible inline style object containing CSS variables. */
export function createTokenStyle(document, options) {
  return toCssVariables(document, options);
}

function cssVariablePath(path) {
  return path.split('.').map((part) => part
    .replace(/[A-Z]/g, (letter) => `-${letter.toLowerCase()}`)
    .replace(/[^a-zA-Z0-9_-]+/g, '-')).join('-');
}

/**
 * Create React bindings without bundling React. Pass the React namespace from
 * the consuming application, keeping React as a peer dependency.
 */
export function createReactTokenBindings(React) {
  if (!React || typeof React.createContext !== 'function' ||
      typeof React.createElement !== 'function' || typeof React.useContext !== 'function') {
    throw new TypeError('A compatible React namespace is required.');
  }
  const TokenContext = React.createContext(null);

  function TokenProvider({
    document,
    prefix = 'lx',
    units,
    as: Element = 'div',
    style,
    children,
    ...elementProps
  }) {
    const resolvedDocument = resolveTokenReferences(validateTokenDocument(document));
    const variables = createTokenStyle(resolvedDocument, { prefix, units });
    const contextValue = { document: resolvedDocument, variables, prefix, units };
    return React.createElement(
      TokenContext.Provider,
      { value: contextValue },
      React.createElement(Element, {
        ...elementProps,
        style: { ...variables, ...style },
        'data-lx-token-provider': '',
      }, children),
    );
  }

  function useTokens() {
    const value = React.useContext(TokenContext);
    if (!value) {
      throw new Error('useTokens must be used within a TokenProvider.');
    }
    return value;
  }

  function useToken(path) {
    const { document } = useTokens();
    return getTokenValue(document, path);
  }

  function TokenText({ token, as: Element = 'span', style, children, ...props }) {
    const { document, prefix } = useTokens();
    const value = getTokenValue(document, token);
    return React.createElement(Element, {
      ...props,
      style: { color: `var(--${prefix}-${cssVariablePath(token)}, ${String(value)})`, ...style },
      'data-lx-token': token,
    }, children ?? String(value));
  }

  function TokenSurface({ background = 'color.surface', foreground = 'color.text.primary', as: Element = 'div', style, children, ...props }) {
    const { document, prefix } = useTokens();
    const backgroundValue = getTokenValue(document, background);
    const foregroundValue = getTokenValue(document, foreground);
    return React.createElement(Element, {
      ...props,
      style: {
        background: `var(--${prefix}-${cssVariablePath(background)}, ${String(backgroundValue)})`,
        color: `var(--${prefix}-${cssVariablePath(foreground)}, ${String(foregroundValue)})`,
        ...style,
      },
      'data-lx-surface': '',
    }, children);
  }

  function TokenButton({ background = 'color.brand.primary', foreground = 'color.text.onPrimary', as: Element = 'button', style, children, ...props }) {
    const { document, prefix } = useTokens();
    const backgroundValue = getTokenValue(document, background);
    const foregroundValue = getTokenValue(document, foreground);
    return React.createElement(Element, {
      ...props,
      type: Element === 'button' ? (props.type ?? 'button') : props.type,
      style: {
        background: `var(--${prefix}-${cssVariablePath(background)}, ${String(backgroundValue)})`,
        color: `var(--${prefix}-${cssVariablePath(foreground)}, ${String(foregroundValue)})`,
        border: 0,
        borderRadius: `var(--${prefix}-radius-md, 8px)`,
        padding: `var(--${prefix}-spacing-sm, 8px) var(--${prefix}-spacing-md, 16px)`,
        cursor: props.disabled ? 'not-allowed' : 'pointer',
        ...style,
      },
      'data-lx-button': '',
    }, children);
  }

  function TokenStack({ as: Element = 'div', gap = 'spacing.md', style, children, ...props }) {
    const { document, prefix, units = {} } = useTokens();
    const gapValue = getTokenValue(document, gap);
    const gapUnit = units[gap.split('.')[0]] ?? 'px';
    const gapCss = typeof gapValue === 'number' && gapUnit ? `${gapValue}${gapUnit}` : String(gapValue);
    return React.createElement(Element, {
      ...props,
      style: { display: 'flex', flexDirection: 'column', gap: `var(--${prefix}-${cssVariablePath(gap)}, ${gapCss})`, ...style },
      'data-lx-stack': '',
    }, children);
  }

  return { TokenContext, TokenProvider, useTokens, useToken, TokenText, TokenSurface, TokenButton, TokenStack };
}
