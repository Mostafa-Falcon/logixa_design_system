part of '../lx_auth_security.dart';

///
/// Shows a platform-appropriate key icon, an explanation of how passkeys work,
/// and a single primary action. [verified] swaps the call to action for a
/// success confirmation so the same card can be reused in onboarding flows.
class LxPasskeyPrompt extends StatelessWidget {
  const LxPasskeyPrompt({
    super.key,
    required this.onContinue,
    this.onCancel,
    this.title = 'Sign in with a passkey',
    this.description = 'Use your fingerprint, face, or screen lock to sign in without a password.',
    this.buttonLabel = 'Continue with passkey',
    this.verified = false,
    this.loading = false,
    this.compact = false,
  });

  final VoidCallback onContinue;
  final VoidCallback? onCancel;
  final String title;
  final String description;
  final String buttonLabel;
  final bool verified;
  final bool loading;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final tokens = LxTokens.of(context);
    final palette = tokens.palette;

    return LxCard(
      padding: EdgeInsets.all(compact ? 16 : 22),
      accentColor: verified ? palette.success : palette.primary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Row(
            children: <Widget>[
              Container(
                width: compact ? 40 : 52,
                height: compact ? 40 : 52,
                decoration: BoxDecoration(
                  gradient: verified
                      ? _successGradient(palette.success)
                      : palette.primaryGradient,
                  borderRadius: BorderRadius.circular(compact ? 12 : 15),
                  boxShadow: tokens.enable3D ? tokens.elevatedShadows : null,
                ),
                child: Icon(
                  verified ? Icons.verified_user_rounded : Icons.key_rounded,
                  color: verified ? Colors.white : palette.onPrimary,
                  size: compact ? 22 : 26,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Text(
                      verified ? 'Passkey verified' : title,
                      style: compact ? tokens.subheading : tokens.heading,
                    ),
                    const SizedBox(height: 3),
                    Text(
                      verified
                          ? 'You are signed in on this device. No password needed.'
                          : description,
                      style: tokens.caption.copyWith(
                        color: palette.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (!verified)
            Row(
              children: <Widget>[
                Expanded(
                  child: LxButton(
                    label: buttonLabel,
                    icon: Icons.key_rounded,
                    loading: loading,
                    expanded: true,
                    onPressed: onContinue,
                  ),
                ),
                if (onCancel != null) ...<Widget>[
                  const SizedBox(width: 10),
                  LxButton(
                    label: 'Cancel',
                    variant: LxButtonVariant.ghost,
                    onPressed: onCancel,
                  ),
                ],
              ],
            ),
          if (!verified)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Row(
                children: <Widget>[
                  Icon(
                    Icons.lock_outline_rounded,
                    size: 14,
                    color: palette.textMuted,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      'Passkeys are stored securely on this device and never shared.',
                      style: tokens.caption.copyWith(
                        color: palette.textMuted,
                        fontSize: 11,
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  static Gradient _successGradient(Color color) => LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: <Color>[color, color.withValues(alpha: 0.72)],
  );
}
