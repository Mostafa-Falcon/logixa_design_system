# LxAudioWaveform

**Category:** Communication  
**Description:** Seekable audio waveform player surface with loading and error states.  
**Source:** `lib/src/widgets/lx_media.dart`  

## Usage

```dart
LxAudioWaveform(progress: 0.4, duration: Duration(seconds: 90), onSeek: seek)
```

## Public constructor declarations (source extracts)

### `LxAudioWaveform`

```dart
const LxAudioWaveform({
    super.key,
    this.samples,
    this.seed = 7,
    this.progress = 0,
    this.duration,
    this.title,
    this.subtitle,
    this.state = LxMediaState.ready,
    this.showControls = true,
    this.onPlayPause,
    this.onSeek,
    this.height = 72,
    this.barColor,
    this.playedColor,
    this.errorLabel = 'Could not load audio',
  })
```

> Declarations are extracted from the current source file. Consult the source for inherited members, enum values, callbacks, typedefs, generic constraints, and implementation-specific behavior.

## Source file

[`lx_media.dart`](../../lib/src/widgets/lx_media.dart)
