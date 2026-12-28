# Theme Controller

**Category:** Theming  
**Description:** Runtime theme state, presets and appearance controls.  
**Source:** `lib/src/tokens/lx_theme_controller.dart`  

## Usage

```dart
LxThemeController()
```

## Public constructor declarations (source extracts)

### `LxThemeController`

```dart
LxThemeController({
    this.storageAdapter,
    LxPalette lightPalette = const LxPalette.standard(),
    LxPalette darkPalette = const LxPalette.dark(),
    bool isDark = false,
    bool enable3D = true,
    bool enableMotion = true,
    bool enableHaptics = true,
    bool enableHighlight = true,
    bool highContrast = false,
    double depth3D = 1.0,
    LxSurfaceStyle surfaceStyle = LxSurfaceStyle.elevated3D,
    TextDirection textDirection = TextDirection.rtl,
    LxDensity density = LxDensity.comfortable,
    String fontFamily = 'Cairo',
    bool useGoogleFonts = true,
    double radius = 16,
    LxDesignPreset designPreset = LxDesignPreset.corporate,
  })
```

### `LxThemeScope`

```dart
const LxThemeScope({
    required LxThemeController controller,
    required super.child,
    super.key,
  })
```

> Declarations are extracted from the current source file. Consult the source for inherited members, enum values, callbacks, typedefs, generic constraints, and implementation-specific behavior.

## Source file

[`lx_theme_controller.dart`](../../lib/src/tokens/lx_theme_controller.dart)
