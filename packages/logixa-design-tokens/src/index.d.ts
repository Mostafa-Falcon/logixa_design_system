export type TokenPrimitive = string | number | boolean;
export type TokenValue = TokenPrimitive | { readonly [key: string]: TokenValue };

export interface LxTokenDocument {
  readonly $schema: 'urn:logixa:design-tokens:1.0.0';
  readonly schemaVersion: '1.0.0';
  readonly name: string;
  readonly tokens: { readonly [key: string]: TokenValue };
}

export declare const TOKEN_SCHEMA_ID: LxTokenDocument['$schema'];
export declare const TOKEN_SCHEMA_VERSION: LxTokenDocument['schemaVersion'];
export declare function validateTokenDocument(input: unknown): LxTokenDocument;
export declare function parseTokenDocument(source: string): LxTokenDocument;
export declare function migrateTokenDocument(
  input: unknown,
  options?: {
    targetVersion?: LxTokenDocument['schemaVersion'];
    migrations?: Record<string, (document: Record<string, unknown>) => Record<string, unknown>>;
    maxSteps?: number;
  },
): LxTokenDocument;
export declare function serializeTokenDocument(
  document: LxTokenDocument,
  options?: { pretty?: boolean },
): string;
export declare function resolveTokenReferences(
  document: LxTokenDocument,
): LxTokenDocument;
export declare function toCssVariables(
  document: LxTokenDocument,
  options?: {
    prefix?: string;
    units?: Record<string, string>;
  },
): Record<string, string>;
export declare function toCssRoot(
  document: LxTokenDocument,
  options?: { prefix?: string; units?: Record<string, string> },
): string;
