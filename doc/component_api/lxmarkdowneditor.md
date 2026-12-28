# LxMarkdownEditor

**Category:** Identity & Content  
**Description:** Markdown editor with formatting toolbar and live preview.  
**Source:** `lib/src/widgets/lx_markdown.dart`  

## Usage

```dart
LxMarkdownEditor(controller: controller)
```

## Public constructor declarations (source extracts)

### `LxMarkdownEditor`

```dart
const LxMarkdownEditor({
    super.key,
    required this.controller,
    this.hintText = 'Write markdown...',
    this.minLines = 6,
    this.maxLines = 16,
    this.onChanged,
    this.showPreview = true,
    this.previewStyle = LxMarkdownStyle.document,
    this.onLinkTap,
  })
```

> Declarations are extracted from the current source file. Consult the source for inherited members, enum values, callbacks, typedefs, generic constraints, and implementation-specific behavior.

## Source file

[`lx_markdown.dart`](../../lib/src/widgets/lx_markdown.dart)
