const path = require('node:path');

/**
 * Local workspace packages are linked with `file:` dependencies, which makes
 * npm create symlinks. When the repository is checked out under a different
 * absolute path (CI runners, other machines) webpack resolves those symlinks
 * against the real path and can no longer find sibling packages. Aliasing both
 * packages to their source directories keeps the showcase portable everywhere.
 */
const tokensSrc = path.resolve(__dirname, '../logixa-design-tokens/src/index.js');
const tokensReactSrc = path.resolve(__dirname, '../logixa-design-tokens-react/src/index.js');

/** @type {import('next').NextConfig} */
const nextConfig = {
  transpilePackages: ['@logixa/design-tokens', '@logixa/design-tokens-react'],
  webpack: (config) => {
    // `resolve.alias` must be an object so both entries are exact matches;
    // react first because its specifier contains the tokens specifier as prefix.
    config.resolve.alias['@logixa/design-tokens-react'] = tokensReactSrc;
    config.resolve.alias['@logixa/design-tokens'] = tokensSrc;
    config.resolve.symlinks = false;
    return config;
  },
};

module.exports = nextConfig;
