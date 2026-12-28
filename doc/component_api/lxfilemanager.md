# LxFileManager

**Category:** Files & Capture  
**Description:** File browser with breadcrumbs, search, multi-select and row actions.  
**Source:** `lib/src/widgets/lx_file_manager.dart`  

## Usage

```dart
LxFileManager(entries: entries, path: path, onOpenFolder: openFolder)
```

## Public constructor declarations (source extracts)

### `LxFileManager`

```dart
const LxFileManager({
    super.key,
    required this.entries,
    required this.path,
    this.onOpenFolder,
    this.onNavigatePath,
    this.onSelect,
    this.selected = const <String>{},
    this.onSearchChanged,
    this.onDelete,
    this.onDownload,
    this.isLoading = false,
    this.emptyLabel = 'This folder is empty',
    this.searchHint = 'Search files...',
  })
```

> Declarations are extracted from the current source file. Consult the source for inherited members, enum values, callbacks, typedefs, generic constraints, and implementation-specific behavior.

## Source file

[`lx_file_manager.dart`](../../lib/src/widgets/lx_file_manager.dart)
