# Feedback Surfaces

**Category:** Feedback  
**Description:** Reusable alert, banner and feedback presentation patterns.  
**Source:** `lib/src/widgets/lx_feedback_surfaces.dart`  

## Usage

```dart
Feedback surface widgets
```

## Public constructor declarations (source extracts)

### `LxAlertBanner`

```dart
const LxAlertBanner({
    super.key,
    required this.message,
    this.title,
    this.tone = LxAlertTone.info,
    this.icon,
    this.actionLabel,
    this.onAction,
    this.onDismiss,
  })
```

### `LxLoadingOverlay`

```dart
const LxLoadingOverlay({
    super.key,
    required this.loading,
    required this.child,
    this.label,
  })
```

### `LxCopyBadge`

```dart
const LxCopyBadge({
    super.key,
    required this.value,
    this.label,
    this.onCopied,
  })
```

> Declarations are extracted from the current source file. Consult the source for inherited members, enum values, callbacks, typedefs, generic constraints, and implementation-specific behavior.

## Source file

[`lx_feedback_surfaces.dart`](../../lib/src/widgets/lx_feedback_surfaces.dart)
