# LxMapOverlays

**Category:** Maps & Logistics  
**Description:** Map controls, markers and overlay surfaces.  
**Source:** `lib/src/widgets/lx_map_overlays.dart`  

## Usage

```dart
Map overlay widgets
```

## Public constructor declarations (source extracts)

### `LxMapLegendItem`

```dart
const LxMapLegendItem({required this.label, required this.color})
```

### `LxMapLegendPill`

```dart
const LxMapLegendPill({super.key, required this.items})
```

### `LxMapControlsDock`

```dart
const LxMapControlsDock({
    super.key,
    this.onZoomIn,
    this.onZoomOut,
    this.onLayersTap,
    this.onLocateTap,
    this.onRefreshTap,
  })
```

### `LxMapStatusBanner`

```dart
const LxMapStatusBanner({
    super.key,
    required this.message,
    this.icon = Icons.info_outline_rounded,
    this.toneColor,
    this.onTap,
  })
```

### `LxMapOverlayScaffold`

```dart
const LxMapOverlayScaffold({
    super.key,
    required this.map,
    this.topStart,
    this.topEnd,
    this.bottomStart,
    this.bottomEnd,
    this.borderRadius,
    this.height,
  })
```

### `LxMapOverlayCard`

```dart
const LxMapOverlayCard({
    super.key,
    this.title,
    this.subtitle,
    this.leading,
    this.badge,
    this.actions = const <Widget>[],
    this.child,
    this.padding,
    this.width,
    this.onTap,
  })
```

> Declarations are extracted from the current source file. Consult the source for inherited members, enum values, callbacks, typedefs, generic constraints, and implementation-specific behavior.

## Source file

[`lx_map_overlays.dart`](../../lib/src/widgets/lx_map_overlays.dart)
