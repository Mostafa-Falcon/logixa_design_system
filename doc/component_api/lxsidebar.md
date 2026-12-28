# LxSidebar

**Category:** Navigation  
**Description:** Navigation rail and sidebar patterns.  
**Source:** `lib/src/widgets/lx_sidebar.dart`  

## Usage

```dart
LxSidebar(...)
```

## Public constructor declarations (source extracts)

### `LxSidebar`

```dart
const LxSidebar({
    super.key,
    required this.activeRoute,
    required this.entries,
    required this.groups,
    required this.onNavigate,
    this.brandTitle = '',
    this.brandSubtitle = '',
    this.logoAsset = '',
    this.brandWidget,
    this.headerSlot,
    this.footerSlot,
    this.collapsed = false,
    this.collapsible = true,
    this.pinned = true,
    this.expandOnHover = false,
    this.onToggleCollapse,
    this.onTogglePin,
    this.searchable = false,
    this.searchHint = 'بحث سريع في القوائم...',
    this.style = LxSidebarStyle.brandDark,
    this.groupIcons = const <String, IconData>{},
    this.expandedWidth = 264,
    this.collapsedWidth = 82,
    this.userName = '',
    this.userRole,
    this.onUserTap,
    this.onLogout,
    this.logoutLabel = 'تسجيل الخروج',
  })
```

> Declarations are extracted from the current source file. Consult the source for inherited members, enum values, callbacks, typedefs, generic constraints, and implementation-specific behavior.

## Source file

[`lx_sidebar.dart`](../../lib/src/widgets/lx_sidebar.dart)
