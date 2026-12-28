# LxFileUpload

**Category:** Files & Capture  
**Description:** File selection and upload progress UI.  
**Source:** `lib/src/widgets/lx_file_upload.dart`  

## Usage

```dart
LxFileUpload(...)
```

## Public constructor declarations (source extracts)

### `LxFileUploadZone`

```dart
const LxFileUploadZone({
    super.key,
    required this.onTap,
    this.title = 'اسحب الملفات هنا أو اضغط للاختيار',
    this.subtitle = 'PDF, PNG, JPG حتى 10 ميجابايت',
    this.icon = Icons.cloud_upload_outlined,
    this.loading = false,
  })
```

### `LxAttachmentCard`

```dart
const LxAttachmentCard({
    super.key,
    required this.fileName,
    this.fileSize,
    this.extensionLabel,
    this.progress,
    this.thumbnail,
    this.onPreview,
    this.onRemove,
  })
```

> Declarations are extracted from the current source file. Consult the source for inherited members, enum values, callbacks, typedefs, generic constraints, and implementation-specific behavior.

## Source file

[`lx_file_upload.dart`](../../lib/src/widgets/lx_file_upload.dart)
