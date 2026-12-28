part of '../lx_auth_security.dart';

/// and hardware security keys.
///
/// The widget is presentation-only: it collects input and calls [onVerify]
/// for codes; the host decides the next state through [errorMessage],
/// [verifying] and [expiresIn].
class LxTwoFactorPanel extends StatefulWidget {
  const LxTwoFactorPanel({
    super.key,
    required this.onVerify,
    this.onUseRecoveryCode,
    this.onUseAnotherMethod,
    this.onResend,
    this.title = 'Two-factor authentication',
    this.message = 'Enter the 6-digit code from your authenticator app.',
    this.codeLength = 6,
    this.verifying = false,
    this.errorMessage,
    this.expiresIn,
    this.resendSeconds,
    this.onSecurityKey,
  });

  final ValueChanged<String> onVerify;
  final VoidCallback? onUseRecoveryCode;
  final VoidCallback? onUseAnotherMethod;
  final VoidCallback? onResend;
  final String title;
  final String message;
  final int codeLength;
  final bool verifying;
  final String? errorMessage;

  /// Remaining validity of the current code (TOTP window or delivered code).
  final Duration? expiresIn;

  /// Cooldown before "Resend code" becomes available again.
  final int? resendSeconds;

  /// Invoked when the user chooses a hardware security key. When the host
  /// resolves the platform picker it reports back through [onVerify].
  final VoidCallback? onSecurityKey;

  @override
  State<LxTwoFactorPanel> createState() => _LxTwoFactorPanelState();
}

class _LxTwoFactorPanelState extends State<LxTwoFactorPanel> {
  String _code = '';

  void _submit(String value) {
    if (widget.verifying) return;
    if (value.length == widget.codeLength) {
      widget.onVerify(value);
    }
  }

  @override
  void didUpdateWidget(covariant LxTwoFactorPanel oldWidget) {
    super.didUpdateWidget(oldWidget);
    // A fresh challenge invalidates previously typed digits.
    if (oldWidget.errorMessage != null &&
        widget.errorMessage == null &&
        oldWidget.verifying &&
        !widget.verifying) {
      _code = '';
    }
  }

  @override
  Widget build(BuildContext context) {
    final tokens = LxTokens.of(context);
    final palette = tokens.palette;
    final expired =
        widget.expiresIn != null && widget.expiresIn! <= Duration.zero;
    final resendReady =
        widget.resendSeconds == null || widget.resendSeconds! <= 0;

    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 420),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Text(widget.title, style: tokens.heading),
          const SizedBox(height: 6),
          Text(
            widget.message,
            style: tokens.caption.copyWith(color: palette.textSecondary),
          ),
          const SizedBox(height: 20),
          LxOtpInput(
            length: widget.codeLength,
            hasError: widget.errorMessage != null || expired,
            onChanged: (String value) => _code = value,
            onCompleted: _submit,
          ),
          const SizedBox(height: 12),
          if (widget.errorMessage != null)
            _InlineNotice(
              tone: palette.danger,
              icon: Icons.error_outline_rounded,
              text: widget.errorMessage!,
            )
          else if (expired)
            _InlineNotice(
              tone: palette.warning,
              icon: Icons.timer_off_outlined,
              text: 'This code has expired. Request a new one to continue.',
            )
          else if (widget.expiresIn != null)
            _InlineNotice(
              tone: palette.textMuted,
              icon: Icons.timer_outlined,
              text: 'Code expires in ${_formatDuration(widget.expiresIn!)}',
            ),
          const SizedBox(height: 16),
          LxButton(
            label: 'Verify',
            expanded: true,
            loading: widget.verifying,
            icon: Icons.verified_rounded,
            onPressed: expired ? null : () => _submit(_code),
          ),
          if (widget.onSecurityKey != null) ...<Widget>[
            const SizedBox(height: 10),
            Row(
              children: <Widget>[
                Expanded(child: _divider(palette.border)),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  child: Text(
                    'OR',
                    style: tokens.caption.copyWith(color: palette.textMuted),
                  ),
                ),
                Expanded(child: _divider(palette.border)),
              ],
            ),
            const SizedBox(height: 10),
            LxButton(
              label: 'Use security key',
              icon: Icons.usb_rounded,
              variant: LxButtonVariant.outline,
              expanded: true,
              onPressed: widget.verifying ? null : widget.onSecurityKey,
            ),
          ],
          const SizedBox(height: 14),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 8,
            runSpacing: 4,
            children: <Widget>[
              TextButton(
                onPressed: widget.onResend != null && resendReady
                    ? widget.onResend
                    : null,
                child: Text(
                  resendReady
                      ? 'Resend code'
                      : 'Resend in ${_formatDuration(Duration(seconds: widget.resendSeconds!))}',
                ),
              ),
              if (widget.onUseRecoveryCode != null)
                TextButton(
                  onPressed: widget.onUseRecoveryCode,
                  child: const Text('Use recovery code'),
                ),
              if (widget.onUseAnotherMethod != null)
                TextButton(
                  onPressed: widget.onUseAnotherMethod,
                  child: const Text('Try another method'),
                ),
            ],
          ),
        ],
      ),
    );
  }

  static Widget _divider(Color color) =>
      Container(height: 1, color: color.withValues(alpha: 0.6));

  static String _formatDuration(Duration duration) {
    final total = math.max(0, duration.inSeconds);
    final minutes = total ~/ 60;
    final seconds = total % 60;
    return '$minutes:${seconds.toString().padLeft(2, '0')}';
  }
}

class _InlineNotice extends StatelessWidget {
  const _InlineNotice({
    required this.tone,
    required this.icon,
    required this.text,
  });

  final Color tone;
  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final tokens = LxTokens.of(context);
    return Row(
      children: <Widget>[
        Icon(icon, size: 16, color: tone),
        const SizedBox(width: 6),
        Expanded(
          child: Text(text, style: tokens.caption.copyWith(color: tone)),
        ),
      ],
    );
  }
}
