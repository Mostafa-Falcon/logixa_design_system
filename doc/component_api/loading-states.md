# Loading States

**Category:** Feedback  
**Description:** Loading indicators and content placeholders.  
**Source:** `lib/src/widgets/lx_loading_states.dart`  

## Usage

```dart
Loading state widgets
```

## Public constructor declarations (source extracts)

### `LxLoader`

```dart
const LxLoader({
    super.key,
    this.variant = LxLoaderVariant.spinner,
    this.size = 32,
    this.color,
    this.label,
  })
```

### `LxPageLoader`

```dart
const LxPageLoader({
    super.key,
    this.title = 'جاري التحميل...',
    this.subtitle,
    this.variant = LxLoaderVariant.ring3D,
    this.cancelLabel,
    this.onCancel,
  })
```

### `LxSkeletonList`

```dart
const LxSkeletonList({super.key, this.itemCount = 5, this.showAvatar = true})
```

### `LxSkeletonTable`

```dart
const LxSkeletonTable({super.key, this.rows = 5, this.columns = 4})
```

### `LxSkeletonGrid`

```dart
const LxSkeletonGrid({
    super.key,
    this.itemCount = 6,
    this.minItemWidth = 260,
    this.linesPerCard = 2,
  })
```

### `LxAsyncStateBuilder`

```dart
const LxAsyncStateBuilder({
    super.key,
    required this.loading,
    required this.builder,
    this.data,
    this.error,
    this.isEmpty = false,
    this.loadingBuilder,
    this.emptyTitle = 'لا توجد بيانات',
    this.emptySubtitle,
    this.errorTitle = 'تعذّر تحميل البيانات',
    this.onRetry,
  })
```

> Declarations are extracted from the current source file. Consult the source for inherited members, enum values, callbacks, typedefs, generic constraints, and implementation-specific behavior.

## Source file

[`lx_loading_states.dart`](../../lib/src/widgets/lx_loading_states.dart)
