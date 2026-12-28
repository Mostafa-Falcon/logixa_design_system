# LxNotificationsPopover

**Category:** Feedback  
**Description:** Notification list in an anchored popover.  
**Source:** `lib/src/widgets/lx_notifications_popover.dart`  

## Usage

```dart
LxNotificationMenu(...)
```

## Public constructor declarations (source extracts)

### `LxNotificationItem`

```dart
const LxNotificationItem({
    required this.id,
    required this.title,
    required this.body,
    required this.time,
    this.unread = true,
    this.icon = Icons.notifications_rounded,
    this.color,
  })
```

### `LxNotificationMenu`

```dart
const LxNotificationMenu({
    super.key,
    required this.items,
    this.onItemTap,
    this.onMarkAllRead,
    this.headerTitle = 'الإشعارات',
    this.markAllLabel = 'تحديد الكل كمقروء',
    this.emptyTitle = 'لا توجد إشعارات جديدة',
  })
```

> Declarations are extracted from the current source file. Consult the source for inherited members, enum values, callbacks, typedefs, generic constraints, and implementation-specific behavior.

## Source file

[`lx_notifications_popover.dart`](../../lib/src/widgets/lx_notifications_popover.dart)
