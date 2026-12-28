# LxWindowBar

**Category:** Navigation  
**Description:** Desktop window title bar and window actions.  
**Source:** `lib/src/widgets/lx_window_bar.dart`  

## Usage

```dart
LxWindowBar(title: 'Workspace')
```

## Public constructor declarations (source extracts)

### `LxWindowBar`

```dart
const LxWindowBar({
    super.key,
    required this.title,
    this.subtitle,
    this.leading,
    this.center,
    this.actions = const <Widget>[],
    this.height = 44,
    this.isMaximized = false,
    this.controlsStyle = LxWindowControlsStyle.auto,
    this.tone = LxWindowBarTone.surface,
    this.onDragStart,
    this.onDoubleTapTitleBar,
    this.onMinimize,
    this.onMaximizeOrRestore,
    this.onClose,
  })
```

> Declarations are extracted from the current source file. Consult the source for inherited members, enum values, callbacks, typedefs, generic constraints, and implementation-specific behavior.

## Source file

[`lx_window_bar.dart`](../../lib/src/widgets/lx_window_bar.dart)
