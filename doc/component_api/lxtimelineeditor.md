# LxTimelineEditor

**Category:** Project & Workflow  
**Description:** Multi-track timeline editor with draggable clips, ruler and playhead.  
**Source:** `lib/src/widgets/lx_timeline_editor.dart`  

## Usage

```dart
LxTimelineEditor(tracks: tracks, duration: 60, onChanged: onChanged)
```

## Public constructor declarations (source extracts)

### `LxTimelineEditor`

```dart
const LxTimelineEditor({
    super.key,
    required this.tracks,
    required this.duration,
    required this.onChanged,
    this.playhead,
    this.onSeek,
    this.onClipTap,
    this.secondsPerMajorTick = 5,
    this.pixelsPerSecond = 24,
    this.trackHeight = 44,
    this.rulerHeight = 26,
  })
```

> Declarations are extracted from the current source file. Consult the source for inherited members, enum values, callbacks, typedefs, generic constraints, and implementation-specific behavior.

## Source file

[`lx_timeline_editor.dart`](../../lib/src/widgets/lx_timeline_editor.dart)
