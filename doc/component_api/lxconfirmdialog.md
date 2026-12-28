# LxConfirmDialog

**Category:** Feedback  
**Description:** Confirmation dialog for important actions.  
**Source:** `lib/src/widgets/lx_confirm_dialog.dart`  

## Usage

```dart
LxConfirmDialog(...)
```

## Public API declarations (source extracts)

### `showLxConfirmDialog`

```dart
Future<bool?> showLxConfirmDialog({
  required BuildContext context,
  required String title,
  required String message,
  required String confirmLabel,
  required String cancelLabel,
  bool danger = false,
  IconData? icon,
  Widget? body,
})
```

### `showLxPromptDialog`

```dart
Future<String?> showLxPromptDialog({
  required BuildContext context,
  required String title,
  required String inputLabel,
  String? message,
  String? hint,
  String initialValue = '',
  String confirmLabel = 'تأكيد',
  String cancelLabel = 'إلغاء',
  String? Function(String?)? validator,
  int maxLines = 1,
  TextInputType? keyboardType,
  IconData icon = Icons.edit_note_rounded,
})
```

> Function/static API declarations are extracted from the source module. Consult the source for related types and behavior.

## Source file

[`lx_confirm_dialog.dart`](../../lib/src/widgets/lx_confirm_dialog.dart)
