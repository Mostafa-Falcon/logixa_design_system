# LxEnterpriseTable

**Category:** Data & Analytics  
**Description:** Enterprise table interactions and data operations.  
**Source:** `lib/src/widgets/lx_enterprise_table.dart`  

## Usage

```dart
LxEnterpriseTable(...)
```

## Public constructor declarations (source extracts)

### `LxEnterpriseTable`

```dart
const LxEnterpriseTable({
    super.key,
    required this.items,
    required this.columns,
    this.emptyTitle = 'لا توجد بيانات مطابقة',
    this.emptySubtitle,
    this.searchHint = 'بحث سريع في الجدول...',
    this.searchMatcher,
    this.selectable = false,
    this.stickyLeadingColumns = 0,
    this.bulkActionsBuilder,
    this.rowActionsBuilder,
    this.onRowAction,
    this.onRowTap,
    this.mobileCardBuilder,
    this.loading = false,
    this.pageSizeOptions = const <int>[10, 25, 50],
    this.initialPageSize = 25,
    this.exportAdapter,
    this.onExportExcel,
    this.onExportCsv,
    this.onPrint,
    this.onRefresh,
  })
```

> Declarations are extracted from the current source file. Consult the source for inherited members, enum values, callbacks, typedefs, generic constraints, and implementation-specific behavior.

## Source file

[`lx_enterprise_table.dart`](../../lib/src/widgets/lx_enterprise_table.dart)
