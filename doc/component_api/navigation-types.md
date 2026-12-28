# Navigation Types

**Category:** Foundations  
**Description:** Shared navigation item and destination models.  
**Source:** `lib/src/widgets/lx_navigation_types.dart`  

## Usage

```dart
LxNavEntry(...)
```

## Public constructor declarations (source extracts)

### `LxNavEntry`

```dart
const LxNavEntry({
    required this.route,
    required this.label,
    required this.icon,
    this.group = '',
    this.groupIcon,
    this.activeIcon,
    this.badge,
    this.children = const <LxNavEntry>[],
    this.showInBottomNav = false,
    this.tooltip,
  })
```

### `LxBreadcrumbItem`

```dart
const LxBreadcrumbItem({
    required this.label,
    this.route,
    this.icon,
    this.onTap,
  })
```

> Declarations are extracted from the current source file. Consult the source for inherited members, enum values, callbacks, typedefs, generic constraints, and implementation-specific behavior.

## Source file

[`lx_navigation_types.dart`](../../lib/src/widgets/lx_navigation_types.dart)
