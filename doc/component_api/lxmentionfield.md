# LxMentionField

**Category:** Inputs  
**Description:** Text field with @mention autocomplete overlay and keyboard navigation.  
**Source:** `lib/src/widgets/lx_mention_field.dart`  

## Usage

```dart
LxMentionField(controller: c, mentions: users, onMentionSelected: pick)
```

## Public constructor declarations (source extracts)

### `LxMentionField`

```dart
const LxMentionField({
    super.key,
    required this.controller,
    required this.mentions,
    this.onMentionSelected,
    this.hintText,
    this.labelText,
    this.maxLines = 4,
    this.minLines = 1,
    this.maxSuggestions = 6,
    this.triggerCharacters = const <String>['@'],
    this.enabled = true,
    this.onChanged,
    this.onSubmitted,
    this.textInputAction = TextInputAction.newline,
    this.focusNode,
  })
```

> Declarations are extracted from the current source file. Consult the source for inherited members, enum values, callbacks, typedefs, generic constraints, and implementation-specific behavior.

## Source file

[`lx_mention_field.dart`](../../lib/src/widgets/lx_mention_field.dart)
