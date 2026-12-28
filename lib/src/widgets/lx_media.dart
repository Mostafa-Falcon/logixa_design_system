import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'package:logixa_design_system/src/tokens/lx_tokens.dart';

/// Visual state of an [LxAudioWaveform] / media surface.
enum LxMediaState { idle, loading, ready, playing, paused, error }

/// Audio waveform surface with deterministic bar heights derived from a seed
/// or supplied samples, a progress overlay and optional playback controls.
///
/// The widget is renderer-only: wire [onPlayPause], [onSeek] and [progress]
/// to your audio backend. Deterministic [samples] keep tests and screenshots
/// stable.
class LxAudioWaveform extends StatefulWidget {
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
  }) : assert(
         samples == null || samples.length > 0,
         'samples must contain at least one value',
       );

  /// Normalized 0..1 bar amplitudes. When null, [seed] generates a stable
  /// pseudo-random envelope.
  final List<double>? samples;
  final int seed;

  /// Playback progress in the 0..1 range.
  final double progress;

  /// Total media length, used to render the elapsed / remaining labels.
  final Duration? duration;
  final String? title;
  final String? subtitle;
  final LxMediaState state;
  final bool showControls;

  /// Toggles playback. Called with the requested playing state.
  final ValueChanged<bool>? onPlayPause;

  /// Seeks to a normalized 0..1 position.
  final ValueChanged<double>? onSeek;
  final double height;
  final Color? barColor;
  final Color? playedColor;
  final String errorLabel;

  @override
  State<LxAudioWaveform> createState() => _LxAudioWaveformState();
}

class _LxAudioWaveformState extends State<LxAudioWaveform> {
  late List<double> _bars;

  @override
  void initState() {
    super.initState();
    _bars = _resolveBars();
  }

  @override
  void didUpdateWidget(covariant LxAudioWaveform oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.samples != widget.samples || oldWidget.seed != widget.seed) {
      _bars = _resolveBars();
    }
  }

  List<double> _resolveBars() {
    final samples = widget.samples;
    if (samples != null) {
      return List<double>.of(samples);
    }
    // Deterministic pseudo-random envelope so the waveform never flickers
    // between rebuilds or test runs.
    final random = math.Random(widget.seed);
    return List<double>.generate(48, (index) {
      final base = 0.25 + random.nextDouble() * 0.7;
      final envelope = 0.65 + 0.35 * math.sin(index / 5);
      return (base * envelope).clamp(0.12, 1.0);
    });
  }

  String _formatDuration(Duration? value) {
    if (value == null) return '--:--';
    final minutes = value.inMinutes;
    final seconds = value.inSeconds % 60;
    return '$minutes:${seconds.toString().padLeft(2, '0')}';
  }

  void _seekAt(Offset local, double width) {
    if (width <= 0) return;
    widget.onSeek?.call((local.dx / width).clamp(0.0, 1.0));
  }

  @override
  Widget build(BuildContext context) {
    final tokens = LxTokens.of(context);
    final palette = tokens.palette;
    final isPlaying = widget.state == LxMediaState.playing;
    final isError = widget.state == LxMediaState.error;
    final isLoading = widget.state == LxMediaState.loading;
    final progress = widget.progress.clamp(0.0, 1.0);
    final baseColor =
        widget.barColor ?? palette.textMuted.withValues(alpha: 0.5);
    final activeColor = widget.playedColor ?? palette.primary;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        if (widget.title != null || widget.subtitle != null) ...<Widget>[
          Text(
            widget.title ?? '',
            style: tokens.label.copyWith(color: palette.textPrimary),
          ),
          if (widget.subtitle != null)
            Text(widget.subtitle!, style: tokens.caption),
          const SizedBox(height: 8),
        ],
        if (isError)
          Container(
            height: widget.height,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: palette.danger.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(tokens.radius - 6),
              border: Border.all(color: palette.danger.withValues(alpha: 0.35)),
            ),
            child: Text(
              widget.errorLabel,
              style: tokens.caption.copyWith(color: palette.danger),
            ),
          )
        else
          LayoutBuilder(
            builder: (context, constraints) {
              final width = constraints.maxWidth;
              return GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTapDown: (details) => _seekAt(details.localPosition, width),
                onHorizontalDragUpdate: (details) =>
                    _seekAt(details.localPosition, width),
                child: SizedBox(
                  height: widget.height,
                  child: Row(
                    children: <Widget>[
                      for (var i = 0; i < _bars.length; i++)
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 1),
                            child: Align(
                              child: FractionallySizedBox(
                                heightFactor: _bars[i],
                                widthFactor: 1,
                                child: DecoratedBox(
                                  decoration: BoxDecoration(
                                    color: (i / _bars.length) <= progress
                                        ? activeColor
                                        : baseColor,
                                    borderRadius: BorderRadius.circular(2),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              );
            },
          ),
        if (widget.showControls && !isError) ...<Widget>[
          const SizedBox(height: 8),
          Row(
            children: <Widget>[
              IconButton(
                tooltip: isPlaying ? 'Pause' : 'Play',
                onPressed:
                    widget.state == LxMediaState.ready ||
                        widget.state == LxMediaState.playing ||
                        widget.state == LxMediaState.paused
                    ? () => widget.onPlayPause?.call(!isPlaying)
                    : null,
                icon: isLoading
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Icon(
                        isPlaying
                            ? Icons.pause_rounded
                            : Icons.play_arrow_rounded,
                      ),
              ),
              Expanded(
                child: LinearProgressIndicator(
                  value: isLoading ? null : progress,
                  minHeight: 3,
                  backgroundColor: palette.border.withValues(alpha: 0.5),
                  color: activeColor,
                ),
              ),
              const SizedBox(width: 10),
              Text(_formatDuration(widget.duration), style: tokens.caption),
            ],
          ),
        ],
      ],
    );
  }
}

/// Video player surface placeholder with poster, play overlay, controls and
/// loading / error states.
///
/// The actual frame rendering is delegated to [videoBuilder] (for example a
/// `VideoPlayer` from `video_player`); when null the surface renders a poster
/// preview so apps can adopt the UI before wiring a backend.
class LxVideoSurface extends StatelessWidget {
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
  });

  final WidgetBuilder? videoBuilder;
  final Widget? poster;
  final double aspectRatio;
  final double progress;
  final Duration? duration;
  final LxMediaState state;
  final String? title;
  final ValueChanged<bool>? onPlayPause;
  final ValueChanged<double>? onSeek;
  final VoidCallback? onFullscreen;
  final String errorLabel;

  String _formatDuration(Duration? value) {
    if (value == null) return '--:--';
    final minutes = value.inMinutes;
    final seconds = value.inSeconds % 60;
    return '$minutes:${seconds.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final tokens = LxTokens.of(context);
    final palette = tokens.palette;
    final isPlaying = state == LxMediaState.playing;
    final isLoading = state == LxMediaState.loading;
    final isError = state == LxMediaState.error;

    return ClipRRect(
      borderRadius: BorderRadius.circular(tokens.radius),
      child: AspectRatio(
        aspectRatio: aspectRatio,
        child: Stack(
          fit: StackFit.expand,
          children: <Widget>[
            ColoredBox(
              color: palette.textPrimary.withValues(alpha: 0.9),
              child: videoBuilder != null && !isError
                  ? videoBuilder!(context)
                  : (poster ??
                        Center(
                          child: Icon(
                            Icons.movie_outlined,
                            size: 44,
                            color: palette.onPrimary.withValues(alpha: 0.55),
                          ),
                        )),
            ),
            if (isLoading)
              const Center(
                child: SizedBox(
                  width: 34,
                  height: 34,
                  child: CircularProgressIndicator(strokeWidth: 3),
                ),
              )
            else if (isError)
              Container(
                color: palette.textPrimary.withValues(alpha: 0.72),
                alignment: Alignment.center,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Icon(Icons.error_outline_rounded, color: palette.danger),
                    const SizedBox(height: 8),
                    Text(
                      errorLabel,
                      style: tokens.body.copyWith(color: palette.onPrimary),
                    ),
                  ],
                ),
              )
            else if (!isPlaying)
              Center(
                child: IconButton.filled(
                  tooltip: 'Play video',
                  iconSize: 34,
                  onPressed: onPlayPause == null
                      ? null
                      : () => onPlayPause!(true),
                  icon: const Icon(Icons.play_arrow_rounded),
                ),
              ),
            // Bottom gradient + control bar.
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: <Color>[
                      Colors.transparent,
                      Colors.black.withValues(alpha: 0.65),
                    ],
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  child: Row(
                    children: <Widget>[
                      IconButton(
                        tooltip: isPlaying ? 'Pause' : 'Play',
                        onPressed: onPlayPause == null
                            ? null
                            : () => onPlayPause!(!isPlaying),
                        color: palette.onPrimary,
                        icon: Icon(
                          isPlaying
                              ? Icons.pause_rounded
                              : Icons.play_arrow_rounded,
                        ),
                      ),
                      Expanded(
                        child: LinearProgressIndicator(
                          value: progress.clamp(0.0, 1.0),
                          minHeight: 3,
                          backgroundColor: Colors.white24,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        _formatDuration(duration),
                        style: tokens.caption.copyWith(
                          color: palette.onPrimary,
                        ),
                      ),
                      if (title != null)
                        Padding(
                          padding: const EdgeInsetsDirectional.only(start: 8),
                          child: Text(
                            title!,
                            style: tokens.caption.copyWith(
                              color: palette.onPrimary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      if (onFullscreen != null)
                        IconButton(
                          tooltip: 'Fullscreen',
                          onPressed: onFullscreen,
                          color: palette.onPrimary,
                          icon: const Icon(Icons.fullscreen_rounded),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
