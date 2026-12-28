# LxSliverList

**Category:** Data & Analytics  
**Description:** Virtualized sliver list with built-in skeleton loading, empty/error states, and infinite scroll.  
**Source:** `lib/src/widgets/lx_sliver_list.dart`  

## Usage

```dart
LxSliverList<T>(items: items, itemBuilder: (context, item, i) => tile)
```

## Public constructor declarations (source extracts)

### `LxSliverList`

```dart
const LxSliverList({
    super.key,
    required this.items,
    required this.itemBuilder,
    this.loading = false,
    this.loadingMore = false,
    this.hasMore = false,
    this.onLoadMore,
    this.error,
    this.onRetry,
    this.emptyTitle = 'لا توجد عناصر',
    this.emptySubtitle,
    this.emptyIcon = Icons.inbox_outlined,
    this.separatorBuilder,
    this.skeletonCount = 5,
  })
```

> Declarations are extracted from the current source file. Consult the source for inherited members, enum values, callbacks, typedefs, generic constraints, and implementation-specific behavior.

## Source file

[`lx_sliver_list.dart`](../../lib/src/widgets/lx_sliver_list.dart)
