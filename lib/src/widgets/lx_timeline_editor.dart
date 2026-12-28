import 'package:flutter/material.dart';

import 'package:logixa_design_system/src/tokens/lx_tokens.dart';

/// A clip placed on an [LxTimelineEditor] track.
@immutable
class LxTimelineClip {
  const LxTimelineClip({
    required this.id,
    required this.start,
    required this.duration,
    required this.label,
    this.color,
    this.locked = false,
  });

  final String id;

  /// Start time in seconds.
  final double start;

  /// Clip length in seconds.
  final double duration;
  final String label;
  final Color? color;
  final bool locked;

  double get end => start + duration;

  LxTimelineClip copyWith({double? start, double? duration}) => LxTimelineClip(
    id: id,
    start: start ?? this.start,
    duration: duration ?? this.duration,
    label: label,
    color: color,
    locked: locked,
  );
}

/// One lane in the [LxTimelineEditor].
@immutable
class LxTimelineTrack {
  const LxTimelineTrack({
    required this.id,
    required this.label,
    required this.clips,
    this.icon,
  });

  final String id;
  final String label;
  final IconData? icon;
  final List<LxTimelineClip> clips;

  LxTimelineTrack copyWith({List<LxTimelineClip>? clips}) => LxTimelineTrack(
    id: id,
    label: label,
    icon: icon,
    clips: clips ?? this.clips,
  );
}

/// Multi-track timeline editor with a time ruler, draggable / resizable clips
/// and a playhead.
///
/// Editing is data-driven: drag operations report updated [tracks] through
/// [onChanged] and the host owns persistence. [onSeek] reports the playhead
/// position in seconds.
class LxTimelineEditor extends StatefulWidget {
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
  }) : assert(duration > 0, 'duration must be greater than zero');

  final List<LxTimelineTrack> tracks;

  /// Total timeline length in seconds.
  final double duration;
  final ValueChanged<List<LxTimelineTrack>> onChanged;

  /// Current playhead position in seconds.
  final double? playhead;
  final ValueChanged<double>? onSeek;
  final ValueChanged<LxTimelineClip>? onClipTap;
  final int secondsPerMajorTick;
  final double pixelsPerSecond;
  final double trackHeight;
  final double rulerHeight;

  @override
  State<LxTimelineEditor> createState() => _LxTimelineEditorState();
}

class _LxTimelineEditorState extends State<LxTimelineEditor> {
  static const _labelWidth = 96.0;

  String? _dragClipId;
  double _dragOriginX = 0;
  double _dragOriginalValue = 0;
  bool _resizing = false;

  double get _canvasWidth => widget.duration * widget.pixelsPerSecond;

  double get _totalWidth => _labelWidth + _canvasWidth;

  LxTimelineClip? _findClip(String? id) {
    if (id == null) return null;
    for (final track in widget.tracks) {
      for (final clip in track.clips) {
        if (clip.id == id) return clip;
      }
    }
    return null;
  }

  /// Applies an update to one clip and emits the full track list.
  void _updateClip(
    String clipId,
    LxTimelineClip Function(LxTimelineClip clip) transform,
  ) {
    final updated = <LxTimelineTrack>[
      for (final track in widget.tracks)
        track.copyWith(
          clips: <LxTimelineClip>[
            for (final clip in track.clips)
              if (clip.id == clipId) transform(clip) else clip,
          ],
        ),
    ];
    widget.onChanged(updated);
  }

  void _startDrag(
    LxTimelineClip clip,
    DragStartDetails details, {
    required bool resizing,
  }) {
    if (clip.locked) return;
    _dragClipId = clip.id;
    _dragOriginX = details.globalPosition.dx;
    _dragOriginalValue = resizing ? clip.duration : clip.start;
    _resizing = resizing;
  }

  void _onDragUpdate(DragUpdateDetails details) {
    final clip = _findClip(_dragClipId);
    if (clip == null) return;
    final deltaSeconds =
        (details.globalPosition.dx - _dragOriginX) / widget.pixelsPerSecond;
    if (_resizing) {
      final rawDuration = _dragOriginalValue + deltaSeconds;
      final maxDuration = widget.duration - clip.start;
      final nextDuration = rawDuration < 0.5
          ? 0.5
          : rawDuration > maxDuration
          ? maxDuration
          : rawDuration;
      _updateClip(
        clip.id,
        (current) => current.copyWith(duration: nextDuration),
      );
    } else {
      final rawStart = _dragOriginalValue + deltaSeconds;
      final maxStart = widget.duration - clip.duration;
      final nextStart = rawStart < 0
          ? 0.0
          : rawStart > maxStart
          ? maxStart
          : rawStart;
      _updateClip(clip.id, (current) => current.copyWith(start: nextStart));
    }
  }

  void _endDrag() {
    _dragClipId = null;
    _resizing = false;
  }

  void _seekFromLocal(double dx) {
    final raw = (dx - _labelWidth) / widget.pixelsPerSecond;
    final seconds = raw < 0
        ? 0.0
        : (raw > widget.duration ? widget.duration : raw);
    widget.onSeek?.call(seconds);
  }

  String _formatTime(double seconds) {
    final total = seconds.round();
    final minutes = total ~/ 60;
    final secs = total % 60;
    return '$minutes:${secs.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final tokens = LxTokens.of(context);
    final palette = tokens.palette;
    final majorTicks = (widget.duration / widget.secondsPerMajorTick).ceil();

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: SizedBox(
        width: _totalWidth,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            // Time ruler
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTapDown: (details) => _seekFromLocal(details.localPosition.dx),
              onHorizontalDragUpdate: (details) =>
                  _seekFromLocal(details.localPosition.dx),
              child: SizedBox(
                height: widget.rulerHeight,
                child: Row(
                  children: <Widget>[
                    const SizedBox(width: _labelWidth),
                    Expanded(
                      child: Stack(
                        children: <Widget>[
                          for (var tick = 0; tick <= majorTicks; tick++)
                            Positioned(
                              left:
                                  tick *
                                      widget.secondsPerMajorTick *
                                      widget.pixelsPerSecond -
                                  12,
                              top: 4,
                              child: Text(
                                _formatTime(
                                  tick * widget.secondsPerMajorTick.toDouble(),
                                ),
                                style: tokens.caption.copyWith(fontSize: 10),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            // Tracks
            for (final track in widget.tracks)
              SizedBox(
                height: widget.trackHeight,
                child: Row(
                  children: <Widget>[
                    Container(
                      width: _labelWidth,
                      padding: const EdgeInsetsDirectional.only(end: 8),
                      alignment: AlignmentDirectional.centerStart,
                      child: Row(
                        children: <Widget>[
                          if (track.icon != null) ...<Widget>[
                            Icon(
                              track.icon,
                              size: 16,
                              color: palette.textMuted,
                            ),
                            const SizedBox(width: 6),
                          ],
                          Flexible(
                            child: Text(
                              track.label,
                              overflow: TextOverflow.ellipsis,
                              style: tokens.caption.copyWith(
                                fontWeight: FontWeight.w700,
                                color: palette.textPrimary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: Container(
                        decoration: BoxDecoration(
                          color: palette.surfaceSubtle ?? palette.surface,
                          border: Border(
                            bottom: BorderSide(
                              color: palette.border.withValues(alpha: 0.6),
                            ),
                          ),
                        ),
                        child: Stack(
                          clipBehavior: Clip.none,
                          children: <Widget>[
                            for (final clip in track.clips)
                              _buildClip(context, clip),
                            if (widget.playhead != null)
                              Positioned(
                                left: widget.playhead! * widget.pixelsPerSecond,
                                top: -4,
                                bottom: -4,
                                child: Container(
                                  width: 2,
                                  color: palette.danger,
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildClip(BuildContext context, LxTimelineClip clip) {
    final tokens = LxTokens.of(context);
    final palette = tokens.palette;
    final color = clip.color ?? palette.primary;
    return Positioned(
      left: clip.start * widget.pixelsPerSecond,
      top: 6,
      bottom: 6,
      width: (clip.duration * widget.pixelsPerSecond).clamp(12.0, _canvasWidth),
      child: GestureDetector(
        onTap: () => widget.onClipTap?.call(clip),
        onPanStart: (details) => _startDrag(
          clip,
          DragStartDetails(globalPosition: details.globalPosition),
          resizing: false,
        ),
        onPanUpdate: _onDragUpdate,
        onPanEnd: (_) => _endDrag(),
        child: Container(
          decoration: BoxDecoration(
            color: color.withValues(alpha: clip.locked ? 0.35 : 0.85),
            borderRadius: BorderRadius.circular(6),
            border: Border.all(
              color: color,
              width: _dragClipId == clip.id ? 2 : 1,
            ),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 6),
          alignment: AlignmentDirectional.centerStart,
          child: Row(
            children: <Widget>[
              if (clip.locked)
                Icon(Icons.lock_rounded, size: 12, color: palette.onPrimary),
              Expanded(
                child: Text(
                  clip.label,
                  overflow: TextOverflow.ellipsis,
                  style: tokens.caption.copyWith(
                    color: palette.onPrimary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              if (!clip.locked)
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onPanStart: (details) => _startDrag(
                    clip,
                    DragStartDetails(globalPosition: details.globalPosition),
                    resizing: true,
                  ),
                  onPanUpdate: _onDragUpdate,
                  onPanEnd: (_) => _endDrag(),
                  child: MouseRegion(
                    cursor: SystemMouseCursors.resizeLeftRight,
                    child: Icon(
                      Icons.drag_handle_rounded,
                      size: 14,
                      color: palette.onPrimary.withValues(alpha: 0.8),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
