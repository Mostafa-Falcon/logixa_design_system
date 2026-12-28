# LxConversationTile

**Category:** Communication  
**Description:** Conversation preview row with metadata.  
**Source:** `lib/src/widgets/lx_conversation_tile.dart`  

## Usage

```dart
LxConversationTile(...)
```

## Public constructor declarations (source extracts)

### `LxConversationTile`

```dart
const LxConversationTile({
    super.key,
    required this.name,
    required this.lastMessage,
    required this.time,
    this.unreadCount = 0,
    this.isOnline = false,
    this.isTyping = false,
    this.isPinned = false,
    this.isMuted = false,
    this.selected = false,
    this.typingLabel = 'يكتب الآن...',
    this.onTap,
  })
```

> Declarations are extracted from the current source file. Consult the source for inherited members, enum values, callbacks, typedefs, generic constraints, and implementation-specific behavior.

## Source file

[`lx_conversation_tile.dart`](../../lib/src/widgets/lx_conversation_tile.dart)
