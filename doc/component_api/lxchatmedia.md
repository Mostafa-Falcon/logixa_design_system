# LxChatMedia

**Category:** Communication  
**Description:** Media previews for conversation content.  
**Source:** `lib/src/widgets/lx_chat_media.dart`  

## Usage

```dart
LxChatMedia(...)
```

## Public constructor declarations (source extracts)

### `LxVoiceMessageBubble`

```dart
const LxVoiceMessageBubble({
    super.key,
    required this.durationLabel,
    required this.isPlaying,
    required this.onTogglePlay,
    this.progress = 0.0,
    this.isMe = false,
    this.bars = const <double>[
      0.35,
      0.7,
      0.5,
      0.9,
      0.4,
      0.85,
      0.6,
      0.95,
      0.45,
      0.75,
      0.55,
      0.8,
      0.4,
      0.65,
      0.5,
    ],
  })
```

### `LxChatFileAttachment`

```dart
const LxChatFileAttachment({
    super.key,
    required this.fileName,
    required this.fileSize,
    this.isMe = false,
    this.onTap,
  })
```

> Declarations are extracted from the current source file. Consult the source for inherited members, enum values, callbacks, typedefs, generic constraints, and implementation-specific behavior.

## Source file

[`lx_chat_media.dart`](../../lib/src/widgets/lx_chat_media.dart)
