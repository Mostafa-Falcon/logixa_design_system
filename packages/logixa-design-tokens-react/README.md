# @logixa/design-tokens-react

React bindings for Logixa's framework-neutral token documents. React is a peer
runtime; the package does not bundle a React copy.

```bash
npm install @logixa/design-tokens-react @logixa/design-tokens react
```

```jsx
import React from 'react';
import { createReactTokenBindings } from '@logixa/design-tokens-react';
import tokens from './logixa.tokens.json';

const { TokenProvider, useToken } = createReactTokenBindings(React);

function PrimaryAction() {
  const color = useToken('color.brand.primary');
  return <button style={{ backgroundColor: color }}>Continue</button>;
}

export function App() {
  return <TokenProvider document={tokens} as="main">
    <PrimaryAction />
  </TokenProvider>;
}
```

`TokenProvider` exposes resolved CSS custom properties on its host element.
`useTokens()` returns the resolved document and generated variable map;
`useToken('color.brand.primary')` reads a resolved primitive token. Whole-value
references are supported; partial string interpolation is intentionally not.

For non-React consumers, use `@logixa/design-tokens` directly.

## Semantic primitives

The React binding factory also exposes `TokenText`, `TokenSurface`, `TokenButton`, and `TokenStack`. These primitives resolve token paths and use the corresponding CSS custom property with a resolved-value fallback.
