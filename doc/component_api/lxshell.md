# LxShell

**Category:** Navigation  
**Description:** Adaptive application shell for mobile, desktop and web layouts.  
**Source:** `lib/src/widgets/lx_shell.dart`  

## Usage

```dart
LxShell(...)
```

## Public constructor declarations (source extracts)

### `LxShell`

```dart
const LxShell({
    super.key,
    required this.child,
    required this.location,
    required this.entries,
    required this.groups,
    required this.brandTitle,
    required this.brandSubtitle,
    required this.onNavigate,
    this.logoAsset = '',
    this.brandWidget,
    this.windowBar,
    this.showWindowBarOnMobile = false,
    this.onLogout,
    this.logoutLabel = 'تسجيل الخروج',
    this.userLabel = '',
    this.userRole,
    this.userImageProvider,
    this.onUserTap,
    this.showNavbarAvatar = true,
    this.userMenuItems = const <LxActionMenuItem<String>>[],
    this.onUserMenuSelected,
    this.userMenuHeader,
    this.contentPadding,
    this.scrollable = true,
    this.collapsibleSidebar = true,
    this.initialSidebarCollapsed = false,
    this.initialSidebarPinned = true,
    this.expandSidebarOnHover = true,
    this.searchableSidebar = false,
    this.sidebarStyle = LxSidebarStyle.brandDark,
    this.groupIcons = const <String, IconData>{},
    this.sidebarHeaderSlot,
    this.sidebarFooterSlot,
    this.navbarActions = const <Widget>[],
    this.searchHint,
    this.onSearchChanged,
    this.notificationCount = 0,
    this.onNotificationsTap,
    this.isDark,
    this.onThemeToggle,
    this.useBottomNavOnMobile = false,
    this.bottomNavStyle = LxBottomNavStyle.floating3D,
    this.floatingActionButton,
  })
```

> Declarations are extracted from the current source file. Consult the source for inherited members, enum values, callbacks, typedefs, generic constraints, and implementation-specific behavior.

## Source file

[`lx_shell.dart`](../../lib/src/widgets/lx_shell.dart)
