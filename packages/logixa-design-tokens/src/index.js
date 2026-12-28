export const TOKEN_SCHEMA_ID = 'urn:logixa:design-tokens:1.0.0';
export const TOKEN_SCHEMA_VERSION = '1.0.0';

const CSS_UNITS = new Set([
  '%', 'px', 'cm', 'mm', 'q', 'in', 'pc', 'pt', 'em', 'rem', 'ex', 'rex',
  'cap', 'rcap', 'ch', 'rch', 'ic', 'ric', 'lh', 'rlh', 'vw', 'vh', 'vi',
  'vb', 'vmin', 'vmax', 'svw', 'svh', 'svi', 'svb', 'svmin', 'svmax',
  'lvw', 'lvh', 'lvi', 'lvb', 'lvmin', 'lvmax', 'dvw', 'dvh', 'dvi',
  'dvb', 'dvmin', 'dvmax', 'cqw', 'cqh', 'cqi', 'cqb', 'cqmin', 'cqmax',
  'deg', 'grad', 'rad', 'turn', 's', 'ms', 'hz', 'khz', 'dpi', 'dpcm',
  'dppx', 'fr',
]);

const isPlainObject = (value) =>
  value !== null && typeof value === 'object' &&
  (Object.getPrototypeOf(value) === Object.prototype ||
    Object.getPrototypeOf(value) === null);

function cloneAndValidateTree(value, path) {
  if (!isPlainObject(value)) {
    throw new TypeError(`${path} must be a JSON object.`);
  }
  const output = {};
  for (const [key, child] of Object.entries(value)) {
    if (!key.trim()) throw new TypeError(`${path} contains an empty token key.`);
    if (key === '__proto__' || key === 'prototype' || key === 'constructor') {
      throw new TypeError(`${path} contains a forbidden token key: ${key}.`);
    }
    const childPath = `${path}.${key}`;
    if (isPlainObject(child)) {
      output[key] = cloneAndValidateTree(child, childPath);
    } else if (typeof child === 'string') {
      if (!child.trim()) throw new TypeError(`${childPath} must not be empty.`);
      output[key] = child;
    } else if (typeof child === 'number') {
      if (!Number.isFinite(child)) {
        throw new TypeError(`${childPath} must be a finite number.`);
      }
      output[key] = child;
    } else if (typeof child === 'boolean') {
      output[key] = child;
    } else {
      throw new TypeError(
        `${childPath} must be an object, string, number, or boolean.`,
      );
    }
  }
  if (Object.keys(output).length === 0) {
    throw new TypeError(`${path} must contain at least one token.`);
  }
  return output;
}

function deepFreeze(value) {
  if (isPlainObject(value)) {
    for (const child of Object.values(value)) deepFreeze(child);
    return Object.freeze(value);
  }
  return value;
}

/** Validate and freeze a decoded Logixa token document. */
export function validateTokenDocument(input) {
  if (!isPlainObject(input)) {
    throw new TypeError('A token document must be a JSON object.');
  }
  const allowedKeys = new Set(['$schema', 'schemaVersion', 'name', 'tokens']);
  const unknownKeys = Object.keys(input).filter((key) => !allowedKeys.has(key));
  if (unknownKeys.length) {
    throw new TypeError(`Unknown token document fields: ${unknownKeys.join(', ')}`);
  }
  if (input.$schema !== TOKEN_SCHEMA_ID) {
    throw new TypeError(`Unsupported token schema identifier: ${input.$schema}`);
  }
  if (input.schemaVersion !== TOKEN_SCHEMA_VERSION) {
    throw new TypeError(`Unsupported token schema version: ${input.schemaVersion}`);
  }
  if (typeof input.name !== 'string' || !input.name.trim()) {
    throw new TypeError('name must be a non-empty string.');
  }
  const tokens = cloneAndValidateTree(input.tokens, 'tokens');
  return deepFreeze({
    $schema: TOKEN_SCHEMA_ID,
    schemaVersion: TOKEN_SCHEMA_VERSION,
    name: input.name.trim(),
    tokens,
  });
}

/** Parse JSON text and validate it against the Logixa token contract. */
export function parseTokenDocument(source) {
  if (typeof source !== 'string') throw new TypeError('source must be a string.');
  return validateTokenDocument(JSON.parse(source));
}

/** Serialize a validated token document as JSON. */

/**
 * Apply an explicit, caller-supplied schema migration chain before validation.
 * Each migration is keyed by its source schemaVersion and must return a new
 * document whose schemaVersion is different from the input version.
 */
export function migrateTokenDocument(input, {
  targetVersion = TOKEN_SCHEMA_VERSION,
  migrations = {},
  maxSteps = 20,
} = {}) {
  if (!isPlainObject(input) || typeof input.schemaVersion !== 'string') {
    throw new TypeError('Migration input must be a token document with schemaVersion.');
  }
  if (targetVersion !== TOKEN_SCHEMA_VERSION) {
    throw new TypeError(`Unsupported target schema version: ${targetVersion}.`);
  }
  if (!Number.isSafeInteger(maxSteps) || maxSteps < 1) {
    throw new TypeError('maxSteps must be a positive safe integer.');
  }
  if (!isPlainObject(migrations)) {
    throw new TypeError('migrations must be a plain object keyed by source schemaVersion.');
  }
  if (typeof input.schemaVersion !== 'string' || !input.schemaVersion.trim()) {
    throw new TypeError('Migration input needs a non-empty schemaVersion.');
  }
  let current = structuredClone(input);
  const visited = new Set();
  for (let step = 0; step < maxSteps; step += 1) {
    if (current.schemaVersion === targetVersion) return validateTokenDocument(current);
    const version = current.schemaVersion;
    if (visited.has(version)) throw new TypeError(`Schema migration cycle detected at ${version}.`);
    visited.add(version);
    const migrate = Object.hasOwn(migrations, version)
      ? migrations[version]
      : undefined;
    if (typeof migrate !== 'function') {
      throw new TypeError(`No migration registered from schema version ${version}.`);
    }
    const next = migrate(structuredClone(current));
    if (!isPlainObject(next) || typeof next.schemaVersion !== 'string' || next.schemaVersion === version) {
      throw new TypeError(`Migration from ${version} must return a document with a new schemaVersion.`);
    }
    current = structuredClone(next);
  }
  throw new TypeError(`Schema migration exceeded the ${maxSteps}-step safety limit.`);
}

export function serializeTokenDocument(document, { pretty = true } = {}) {
  const validated = validateTokenDocument(document);
  return JSON.stringify(validated, null, pretty ? 2 : 0);
}

function flatten(value, path, output) {
  for (const [key, child] of Object.entries(value)) {
    const nextPath = [...path, key];
    if (isPlainObject(child)) flatten(child, nextPath, output);
    else output.push([nextPath, child]);
  }
}


/**
 * Resolve whole-value token aliases such as "{color.brand.primary}".
 * Partial string interpolation is intentionally unsupported to avoid
 * ambiguous coercion rules across platform consumers.
 */
export function resolveTokenReferences(document) {
  const validated = validateTokenDocument(document);
  const root = validated.tokens;
  const resolved = new Map();
  const active = new Set();

  function lookup(path) {
    let value = root;
    for (const part of path.split('.')) {
      if (!isPlainObject(value) || !Object.hasOwn(value, part)) {
        throw new TypeError(`Unknown token reference: {${path}}.`);
      }
      value = value[part];
    }
    if (isPlainObject(value)) {
      throw new TypeError(`Token reference {${path}} must target a primitive value.`);
    }
    return value;
  }

  function resolveValue(value) {
    if (typeof value !== 'string') return value;
    const match = /^\{([A-Za-z0-9_.-]+)\}$/.exec(value);
    if (!match) return value;
    const reference = match[1];
    if (active.has(reference)) {
      throw new TypeError(`Circular token reference detected at {${reference}}.`);
    }
    if (resolved.has(reference)) return resolved.get(reference);
    active.add(reference);
    const result = resolveValue(lookup(reference));
    active.delete(reference);
    resolved.set(reference, result);
    return result;
  }

  function walk(tree) {
    return Object.fromEntries(Object.entries(tree).map(([key, value]) => [
      key,
      isPlainObject(value) ? walk(value) : resolveValue(value),
    ]));
  }

  return validateTokenDocument({
    $schema: validated.$schema,
    schemaVersion: validated.schemaVersion,
    name: validated.name,
    tokens: walk(root),
  });
}

/**
 * Convert nested token paths into CSS custom properties.
 * Numeric values in spacing/radius/typography sections default to px;
 * numeric values in motion default to ms. Override with `units` as needed.
 */
export function toCssVariables(document, {
  prefix = 'lx',
  units = { spacing: 'px', radius: 'px', typography: 'px', motion: 'ms' },
} = {}) {
  const validated = resolveTokenReferences(document);
  if (!/^[a-zA-Z][a-zA-Z0-9_-]*$/.test(prefix)) {
    throw new TypeError('prefix must be a valid CSS identifier prefix.');
  }
  if (!isPlainObject(units)) {
    throw new TypeError('units must be a plain object mapping token sections to CSS units.');
  }
  for (const [section, unit] of Object.entries(units)) {
    if (!/^[a-zA-Z][a-zA-Z0-9_-]*$/.test(section)) {
      throw new TypeError(`Invalid CSS unit section: ${section}.`);
    }
    if (typeof unit !== 'string' || (unit !== '' && !CSS_UNITS.has(unit.toLowerCase()))) {
      throw new TypeError(`Invalid CSS unit for section ${section}.`);
    }
  }
  const entries = [];
  flatten(validated.tokens, [], entries);
  const variables = entries.map(([path, rawValue]) => {
    const cssPath = path
      .map((part) => part.replace(/[A-Z]/g, (m) => `-${m.toLowerCase()}`)
        .replace(/[^a-zA-Z0-9_-]+/g, '-'))
      .join('-');
    const variable = `--${prefix}-${cssPath}`;
    const unit = Object.hasOwn(units, path[0]) ? units[path[0]] : '';
    if (typeof rawValue === 'string' && /[;{}\r\n]/.test(rawValue)) {
      throw new TypeError(`Unsafe CSS token value at ${path.join('.')}.`);
    }
    const value = typeof rawValue === 'number' && unit ? `${rawValue}${unit}` : String(rawValue);
    return [variable, value];
  });
  const result = {};
  for (const [key, value] of variables) {
    if (Object.hasOwn(result, key)) {
      throw new TypeError(`Multiple token paths resolve to the CSS variable ${key}.`);
    }
    result[key] = value;
  }
  return result;
}

/** Return a complete :root CSS block for a validated token document. */
export function toCssRoot(document, options) {
  const variables = toCssVariables(document, options);
  const declarations = Object.entries(variables)
    .map(([key, value]) => `  ${key}: ${value};`)
    .join('\n');
  return `:root {\n${declarations}\n}`;
}
