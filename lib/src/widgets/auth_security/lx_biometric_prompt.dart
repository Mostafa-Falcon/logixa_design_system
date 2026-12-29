part of '../lx_auth_security.dart';

/// Visual state reported by [LxBiometricPrompt].
enum LxBiometricStatus { idle, scanning, success, failed }

/// Biometric authentication prompt (Face ID / fingerprint style).
///
/// Renders an animated scan ring around [icon], a headline and supporting
/// copy, and an optional fallback action (usually "Use password").
/// [status] is fully controlled: the host starts [LxBiometricStatus.scanning]
/// and resolves it to `success` or `failed`.
class LxBiometricPrompt extends StatelessWidget {
  const LxBiometricPrompt({
    super.key,
    required this.status,
    required this.onRetry,
    this.onFallback,
    this.title = 'Biometric sign-in',
    this.message = 'Verify it is you to continue',
    this.fallbackLabel = 'Use another method',
    this.icon = Icons.fingerprint_rounded,
    this.compact = false,
  });

  final LxBiometricStatus status;
  final VoidCallback onRetry;
  final VoidCallback? onFallback;
  final String title;
  final String message;
  final String fallbackLabel;
  final IconData icon;

  /// Compact variant used inside sheets or grouped lists.
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final tokens = LxTokens.of(context);
    final palette = tokens.palette;
    final (Color accent, String activeMessage) = switch (status) {
      LxBiometricStatus.idle => (palette.primary, message),
      LxBiometricStatus.scanning => (palette.primary, 'Scanning...'),
      LxBiometricStatus.success => (palette.success, 'Identity confirmed'),
      LxBiometricStatus.failed => (
        palette.danger,
        'Not recognized. Try again or use another method.',
      ),
    };

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        _BiometricRing(
          icon: icon,
          accent: accent,
          scanning: status == LxBiometricStatus.scanning,
          success: status == LxBiometricStatus.success,
          failed: status == LxBiometricStatus.failed,
          size: compact ? 84 : 128,
        ),
        SizedBox(height: compact ? 14 : 22),
        Text(
          title,
          textAlign: TextAlign.center,
          style: compact ? tokens.subheading : tokens.heading,
        ),
        const SizedBox(height: 6),
        Text(
          activeMessage,
          textAlign: TextAlign.center,
          style: tokens.caption.copyWith(color: palette.textSecondary),
        ),
        if (status == LxBiometricStatus.failed) ...<Widget>[
          const SizedBox(height: 16),
          LxButton(
            label: 'Try again',
            size: LxButtonSize.small,
            icon: Icons.refresh_rounded,
            onPressed: onRetry,
          ),
        ],
        if (onFallback != null) ...<Widget>[
          const SizedBox(height: 10),
          TextButton(
            onPressed: onFallback,
            child: Text(
              fallbackLabel,
              style: tokens.label.copyWith(color: palette.primary),
            ),
          ),
        ],
      ],
    );
  }
}

class _BiometricRing extends StatefulWidget {
  const _BiometricRing({
    required this.icon,
    required this.accent,
    required this.scanning,
    required this.success,
    required this.failed,
    required this.size,
  });

  final IconData icon;
  final Color accent;
  final bool scanning;
  final bool success;
  final bool failed;
  final double size;

  @override
  State<_BiometricRing> createState() => _BiometricRingState();
}

class _BiometricRingState extends State<_BiometricRing>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _controller.duration = context.lxMotionDuration(
      const Duration(milliseconds: 1400),
    );
    if (widget.scanning && context.lxMotionEnabled) {
      if (!_controller.isAnimating) _controller.repeat();
    } else {
      _controller
        ..stop()
        ..value = 0;
    }
  }

  @override
  void didUpdateWidget(covariant _BiometricRing oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.scanning && context.lxMotionEnabled) {
      if (!_controller.isAnimating) _controller.repeat();
    } else if (_controller.isAnimating) {
      _controller
        ..stop()
        ..value = 0;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tokens = LxTokens.of(context);
    final palette = tokens.palette;
    final reduceMotion = !context.lxMotionEnabled;

    return SizedBox(
      width: widget.size,
      height: widget.size,
      child: Stack(
        alignment: Alignment.center,
        children: <Widget>[
          AnimatedBuilder(
            animation: _controller,
            builder: (BuildContext context, Widget? _) {
              return CustomPaint(
                size: Size.square(widget.size),
                painter: _BiometricRingPainter(
                  color: widget.accent,
                  progress: widget.scanning && !reduceMotion
                      ? _controller.value
                      : 0,
                  scanning: widget.scanning,
                  complete: widget.success,
                  failed: widget.failed,
                  trackColor: palette.border.withValues(alpha: 0.55),
                ),
              );
            },
          ),
          AnimatedContainer(
            duration: context.lxMotionDuration(tokens.motionDuration),
            width: widget.size * 0.62,
            height: widget.size * 0.62,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: palette.cardGradient,
              border: Border.all(
                color: widget.accent.withValues(alpha: 0.45),
                width: 1.4,
              ),
              boxShadow: tokens.enable3D
                  ? <BoxShadow>[
                      BoxShadow(
                        color: widget.accent.withValues(alpha: 0.32),
                        blurRadius: 26,
                        spreadRadius: -4,
                      ),
                    ]
                  : const <BoxShadow>[],
            ),
            child: Icon(
              widget.success
                  ? Icons.check_rounded
                  : widget.failed
                  ? Icons.priority_high_rounded
                  : widget.icon,
              size: widget.size * 0.30,
              color: widget.accent,
            ),
          ),
        ],
      ),
    );
  }
}

class _BiometricRingPainter extends CustomPainter {
  const _BiometricRingPainter({
    required this.color,
    required this.progress,
    required this.scanning,
    required this.complete,
    required this.failed,
    required this.trackColor,
  });

  final Color color;
  final double progress;
  final bool scanning;
  final bool complete;
  final bool failed;
  final Color trackColor;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 6;
    final rect = Rect.fromCircle(center: center, radius: radius);
    final track = Paint()
      ..color = trackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4;
    canvas.drawArc(rect, 0, math.pi * 2, false, track);

    final active = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round;

    if (complete) {
      canvas.drawArc(rect, -math.pi / 2, math.pi * 2, false, active);
      return;
    }
    if (failed) {
      // Two opposing arcs form the "not recognized" broken ring.
      canvas
        ..drawArc(rect, -math.pi / 2, math.pi * 0.55, false, active)
        ..drawArc(rect, math.pi / 2, math.pi * 0.55, false, active);
      return;
    }
    if (scanning) {
      const sweep = math.pi * 1.15;
      final start = -math.pi / 2 + progress * math.pi * 2;
      // Secondary faint sweep opposite the primary arc adds a scanner feel.
      canvas
        ..drawArc(rect, start, sweep, false, active)
        ..drawArc(
          rect,
          start + math.pi,
          sweep * 0.45,
          false,
          Paint()
            ..color = color.withValues(alpha: 0.35)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 4
            ..strokeCap = StrokeCap.round,
        );
    }
  }

  @override
  bool shouldRepaint(covariant _BiometricRingPainter oldDelegate) =>
      oldDelegate.progress != progress ||
      oldDelegate.scanning != scanning ||
      oldDelegate.complete != complete ||
      oldDelegate.failed != failed ||
      oldDelegate.color != color;
}

/// Tappable biometric tile for unlock screens and settings lists.
///
/// A lighter companion to [LxBiometricPrompt] that fits inside an auth card
/// header or a settings row.
class LxBiometricButton extends StatelessWidget {
  const LxBiometricButton({
    super.key,
    required this.onPressed,
    this.label = 'Unlock with biometrics',
    this.icon = Icons.fingerprint_rounded,
    this.loading = false,
  });

  final VoidCallback onPressed;
  final String label;
  final IconData icon;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    final tokens = LxTokens.of(context);
    final palette = tokens.palette;
    return GestureDetector(
      onTap: loading ? null : onPressed,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: palette.primary.withValues(alpha: 0.10),
          borderRadius: BorderRadius.circular(tokens.radius + 2),
          border: Border.all(color: palette.primary.withValues(alpha: 0.35)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            if (loading)
              const SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            else
              Icon(icon, size: 22, color: palette.primary),
            const SizedBox(width: 10),
            Text(
              label,
              style: tokens.label.copyWith(
                color: palette.primary,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
