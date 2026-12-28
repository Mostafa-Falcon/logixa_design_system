# React and Next.js Token Showcase

## React primitives

`createReactTokenBindings(React)` exposes `TokenProvider`, `useTokens`, `useToken`, `TokenText`, `TokenSurface`, `TokenButton`, and `TokenStack`. Components use CSS custom properties with resolved token fallbacks. React remains a peer dependency.

## Next.js showcase

A starter app lives in `packages/logixa-token-showcase`. It demonstrates a schema 1.0.0 fixture, provider setup, semantic surfaces, text, button, stack, and generated CSS variables.

## Remaining verification

- Install dependencies and run a real Next.js production build.
- Add browser-level visual tests and accessibility checks.
- Verify package publication / workspace resolution using a real npm workspace or registry.
- Confirm hydration and server/client boundaries against the supported Next.js matrix.
