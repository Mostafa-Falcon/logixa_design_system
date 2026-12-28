# LxErrorState

**Category:** Feedback  
**Description:** Error presentation with recovery actions.  
**Source:** `lib/src/widgets/lx_error_state.dart`  

## Usage

```dart
LxErrorState(...)
```

## Public constructor declarations (source extracts)

### `LxErrorState`

```dart
const LxErrorState({
    super.key,
    required this.title,
    this.subtitle,
    this.icon = Icons.error_outline_rounded,
    this.retryLabel = 'إعادة المحاولة',
    this.onRetry,
    this.secondaryAction,
    this.wrappedInCard = true,
  })
```

> Declarations are extracted from the current source file. Consult the source for inherited members, enum values, callbacks, typedefs, generic constraints, and implementation-specific behavior.

## Source file

[`lx_error_state.dart`](../../lib/src/widgets/lx_error_state.dart)
