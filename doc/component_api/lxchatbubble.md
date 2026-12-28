# LxChatBubble

**Category:** Communication  
**Description:** Message bubble for conversational interfaces.  
**Source:** `lib/src/widgets/lx_chat_bubble.dart`  

## Usage

```dart
LxChatBubble(...)
```

## Public constructor declarations (source extracts)

### `LxChatBubble`

```dart
const LxChatBubble({
    super.key,
    required this.message,
    required this.isMe,
    required this.timestamp,
    this.senderName,
    this.avatarName,
    this.showAvatar = false,
    this.status = LxMessageStatus.read,
    this.replyTo,
    this.attachment,
    this.reactions = const <LxChatReaction>[],
    this.onLongPress,
    this.onReactionTap,
  })
```

> Declarations are extracted from the current source file. Consult the source for inherited members, enum values, callbacks, typedefs, generic constraints, and implementation-specific behavior.

## Source file

[`lx_chat_bubble.dart`](../../lib/src/widgets/lx_chat_bubble.dart)
