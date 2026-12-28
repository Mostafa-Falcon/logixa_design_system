'use client';
import { createReactTokenBindings } from '@logixa/design-tokens-react';
import React from 'react';

const fixture = {
  $schema: 'urn:logixa:design-tokens:1.0.0', schemaVersion: '1.0.0', name: 'Logixa Starter',
  tokens: {
    color: { brand: { primary: '#5B5CE2' }, text: { primary: '#17172A', onPrimary: '#FFFFFF' }, surface: '#FFFFFF', canvas: '#F5F6FA', border: '#E3E5EF' },
    spacing: { sm: 8, md: 16, lg: 24, xl: 32 }, radius: { md: 12, lg: 20 },
    typography: { body: 'Inter, system-ui, sans-serif' }, motion: { fast: 120, normal: 220 }
  }
};
const { TokenProvider, TokenText, TokenSurface, TokenButton, TokenStack, useTokens } = createReactTokenBindings(React);
function Showcase() {
  const { variables } = useTokens();
  return <main className="page">
    <header><div className="eyebrow">LOGIXA DIGITAL SYSTEMS</div><h1>Universal Design Tokens</h1><p>One token contract. Consistent foundations across Flutter, JavaScript and React.</p></header>
    <TokenSurface className="panel" background="color.surface" foreground="color.text.primary">
      <TokenStack gap="spacing.lg">
        <div><div className="eyebrow">LIVE TOKEN PREVIEW</div><h2>Brand foundation</h2><p>Values below are resolved from the shared JSON token document.</p></div>
        <div className="swatches"><div><i style={{background:'var(--lx-color-brand-primary)'}}/><b>Brand primary</b><code>{fixture.tokens.color.brand.primary}</code></div><div><i style={{background:'var(--lx-color-surface)'}}/><b>Surface</b><code>{fixture.tokens.color.surface}</code></div><div><i style={{background:'var(--lx-color-canvas)'}}/><b>Canvas</b><code>{fixture.tokens.color.canvas}</code></div></div>
        <div className="actions"><TokenButton onClick={() => navigator.clipboard?.writeText(JSON.stringify(fixture,null,2))}>Copy token JSON</TokenButton><TokenText token="color.text.primary">Token values are ready to consume.</TokenText></div>
        <details><summary>Generated CSS custom properties</summary><pre>{Object.entries(variables).map(([k,v])=>`${k}: ${v};`).join('\n')}</pre></details>
      </TokenStack>
    </TokenSurface>
    <footer>Schema 1.0.0 · Starter showcase · Development preview</footer>
  </main>;
}
export default function Page() { return <TokenProvider document={fixture} as="div"><Showcase /></TokenProvider>; }
