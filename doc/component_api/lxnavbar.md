# LxNavbar

**Category:** Navigation  
**Description:** Top navigation and toolbar patterns.  
**Source:** `lib/src/widgets/lx_navbar.dart`  

## Usage

```dart
LxNavbar(...)
```

## Public constructor declarations (source extracts)

### `LxNavbar`

```dart
const LxNavbar({
    super.key,
    required this.title,
    this.breadcrumbs = const <LxBreadcrumbItem>[],
    this.leading,
    this.searchHint,
    this.searchController,
    this.onSearchChanged,
    this.actions = const <Widget>[],
    this.notificationCount = 0,
    this.onNotificationsTap,
    this.isDark,
    this.onThemeToggle,
    this.userLabel = '',
    this.userRole,
    this.userImageProvider,
    this.onUserTap,
    this.showAvatar = true,
    this.userMenuItems = const <LxActionMenuItem<String>>[],
    this.onUserMenuSelected,
    this.userMenuHeader,
    this.height = 68,
  })
```

> Declarations are extracted from the current source file. Consult the source for inherited members, enum values, callbacks, typedefs, generic constraints, and implementation-specific behavior.

## Source file

[`lx_navbar.dart`](../../lib/src/widgets/lx_navbar.dart)
