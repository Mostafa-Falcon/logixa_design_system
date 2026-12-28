# LxPageRoute / LxScrollReveal

**Category:** Motion & Interaction  
**Description:** Reusable page transitions, scroll-aware entrances and reduced-motion-aware choreography.  
**Source:** `lib/src/widgets/lx_motion_choreography.dart`  

## Usage

```dart
LxPageRoute(builder: (_) => const Page())
```

## Public constructor declarations (source extracts)

### `LxPageRoute`

```dart
LxPageRoute({
    required WidgetBuilder builder,
    super.settings,
    LxPageTransition transition = LxPageTransition.fadeThrough,
    Duration duration = const Duration(milliseconds: 320),
    Duration reverseDuration = const Duration(milliseconds: 240),
    Curve curve = Curves.easeOutCubic,
    super.maintainState = true,
    super.fullscreenDialog = false,
  })
```

> Declarations are extracted from the current source file. Consult the source for inherited members, enum values, callbacks, typedefs, generic constraints, and implementation-specific behavior.

## Source file

[`lx_motion_choreography.dart`](../../lib/src/widgets/lx_motion_choreography.dart)
