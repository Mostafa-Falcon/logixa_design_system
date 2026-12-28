# LxLocationPicker

**Category:** Maps & Logistics  
**Description:** Location picker with search suggestions, map preview and geofence hints.  
**Source:** `lib/src/widgets/lx_location_picker.dart`  

## Usage

```dart
LxLocationPicker(suggestions: places, geofences: zones, onSelected: onSelected)
```

## Public constructor declarations (source extracts)

### `LxLocationPicker`

```dart
const LxLocationPicker({
    super.key,
    required this.onSelected,
    this.initialPoint,
    this.suggestions = const <LxGeoPoint>[],
    this.geofences = const <LxGeofence>[],
    this.mapPreviewBuilder,
    this.title = 'Choose location',
    this.searchHint = 'Search for an address...',
    this.confirmLabel = 'Confirm location',
    this.showCoordinates = true,
  })
```

> Declarations are extracted from the current source file. Consult the source for inherited members, enum values, callbacks, typedefs, generic constraints, and implementation-specific behavior.

## Source file

[`lx_location_picker.dart`](../../lib/src/widgets/lx_location_picker.dart)
