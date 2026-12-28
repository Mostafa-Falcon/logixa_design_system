# LxVideoSurface

**Category:** Communication  
**Description:** Video player surface with poster, controls, progress and fullscreen hook.  
**Source:** `lib/src/widgets/lx_media.dart`  

## Usage

```dart
LxVideoSurface(poster: poster, progress: 0.3, duration: duration, onPlayPause: toggle)
```

## Public constructor declarations (source extracts)

### `LxVideoSurface`

```dart
const LxVideoSurface({
    super.key,
    this.videoBuilder,
    this.poster,
    this.aspectRatio = 16 / 9,
    this.progress = 0,
    this.duration,
    this.state = LxMediaState.ready,
    this.title,
    this.onPlayPause,
    this.onSeek,
    this.onFullscreen,
    this.errorLabel = 'Video unavailable',
  })
```

> Declarations are extracted from the current source file. Consult the source for inherited members, enum values, callbacks, typedefs, generic constraints, and implementation-specific behavior.

## Source file

[`lx_media.dart`](../../lib/src/widgets/lx_media.dart)
