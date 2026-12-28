# LxTypography

**Category:** Foundations  
**Description:** Shared typography scales and text styles.  
**Source:** `lib/src/tokens/lx_typography.dart`  

## Usage

```dart
LxText.heading(...)
```

## Public API declarations (source extracts)

### `configure`

```dart
static void configure({bool? allowRuntimeFetching})
```

### `clearCache`

```dart
static void clearCache()
```

### `resolve`

```dart
static TextStyle resolve(
    TextStyle base, {
    String? fontFamily,
    bool useGoogleFonts = true,
  })
```

### `buildTextTheme`

```dart
static TextTheme buildTextTheme(
    TextTheme base, {
    required String fontFamily,
    bool useGoogleFonts = true,
  })
```

> Function/static API declarations are extracted from the source module. Consult the source for related types and behavior.

## Source file

[`lx_typography.dart`](../../lib/src/tokens/lx_typography.dart)
