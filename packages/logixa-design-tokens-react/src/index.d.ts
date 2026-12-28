import type { LxTokenDocument } from '@logixa/design-tokens';

export type ReactStyle = Record<string, string | number | undefined>;
export interface TokenProviderProps {
  document: LxTokenDocument;
  prefix?: string;
  units?: Record<string, string>;
  as?: string | ((props: Record<string, unknown>) => unknown);
  style?: ReactStyle;
  children?: unknown;
  [elementProp: string]: unknown;
}
export interface ReactLike {
  createContext<T>(defaultValue: T): any;
  createElement(type: any, props: any, ...children: any[]): any;
  useContext<T>(context: any): T;
}
export interface ReactTokenBindings {
  TokenContext: unknown;
  TokenProvider(props: TokenProviderProps): any;
  useTokens(): { document: LxTokenDocument; variables: Record<string, string>; prefix: string; units?: Record<string, string> };
  useToken(path: string): string | number | boolean;
  TokenText(props: TokenTextProps): any;
  TokenSurface(props: TokenSurfaceProps): any;
  TokenButton(props: TokenPrimitiveProps): any;
  TokenStack(props: TokenStackProps): any;
}
export interface TokenTextProps { token: string; as?: string | ((props: Record<string, unknown>) => unknown); style?: ReactStyle; children?: unknown; [prop: string]: unknown; }
export interface TokenPrimitiveProps { as?: string | ((props: Record<string, unknown>) => unknown); style?: ReactStyle; children?: unknown; [prop: string]: unknown; }
export interface TokenSurfaceProps { background?: string; foreground?: string; as?: string | ((props: Record<string, unknown>) => unknown); style?: ReactStyle; children?: unknown; [prop: string]: unknown; }
export interface TokenStackProps { gap?: string; as?: string | ((props: Record<string, unknown>) => unknown); style?: ReactStyle; children?: unknown; [prop: string]: unknown; }

export declare function getTokenValue(document: LxTokenDocument, path: string): string | number | boolean;
export declare function createTokenStyle(
  document: LxTokenDocument,
  options?: { prefix?: string; units?: Record<string, string> },
): Record<string, string>;
export declare function createReactTokenBindings(React: ReactLike): ReactTokenBindings;
