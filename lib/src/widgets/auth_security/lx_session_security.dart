part of '../lx_auth_security.dart';

@immutable
class LxSessionInfo {
  const LxSessionInfo({
    required this.id,
    required this.device,
    required this.location,
    required this.lastActive,
    this.ipAddress,
    this.platform = LxSessionPlatform.desktop,
    this.current = false,
    this.trusted = false,
  });

  final String id;
  final String device;
  final String location;
  final DateTime lastActive;
  final String? ipAddress;
  final LxSessionPlatform platform;

  /// Marks the session that is currently signed in on this device.
  final bool current;

  /// Sessions explicitly marked as trusted are not signed out by bulk
  /// "sign out everywhere" actions at the host level.
  final bool trusted;
}

/// Platform family used to pick the session row icon.
enum LxSessionPlatform { desktop, mobile, tablet, web }

/// Security and sessions panel: lists signed-in devices and exposes sign-out
/// actions for individual sessions ("Sign out this device" / "Sign out").
///
/// The widget never mutates state itself; [onRevoke] and [onRevokeOthers]
/// inform the host which sessions should be invalidated.
class LxSessionManager extends StatelessWidget {
  const LxSessionManager({
    super.key,
    required this.sessions,
    required this.onRevoke,
    this.onRevokeOthers,
    this.title = 'Active sessions',
    this.subtitle,
    this.maxHeight,
  });

  final List<LxSessionInfo> sessions;
  final ValueChanged<LxSessionInfo> onRevoke;

  /// Invoked by the "Sign out all other devices" action when present.
  final VoidCallback? onRevokeOthers;

  final String title;
  final String? subtitle;
  final double? maxHeight;

  /// Human-friendly relative timestamp for the "last active" column.
  ///
  /// Returns `Active now`, `Nm ago`, `Nh ago`, `Nd ago`, and falls back to an
  /// ISO-style `yyyy-MM-dd` date for activity older than 30 days.
  static String formatSessionActivity(DateTime lastActive, {DateTime? now}) {
    final reference = now ?? DateTime.now();
    final diff = reference.difference(lastActive);
    if (diff.inSeconds < 60) return 'Active now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    if (diff.inDays < 30) return '${diff.inDays}d ago';
    final local = lastActive.toLocal();
    final month = local.month.toString().padLeft(2, '0');
    final day = local.day.toString().padLeft(2, '0');
    return '${local.year}-$month-$day';
  }

  @override
  Widget build(BuildContext context) {
    final tokens = LxTokens.of(context);
    final palette = tokens.palette;
    final others = sessions.where((LxSessionInfo s) => !s.current).toList();
    final list = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        for (var index = 0; index < sessions.length; index++) ...<Widget>[
          _SessionRow(
            session: sessions[index],
            onRevoke: () => onRevoke(sessions[index]),
          ),
          if (index != sessions.length - 1)
            Divider(height: 1, color: palette.border.withValues(alpha: 0.6)),
        ],
      ],
    );

    return LxCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Row(
            children: <Widget>[
              Icon(Icons.devices_rounded, size: 20, color: palette.primary),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Text(title, style: tokens.subheading),
                    if (subtitle != null)
                      Text(
                        subtitle!,
                        style: tokens.caption.copyWith(
                          color: palette.textSecondary,
                        ),
                      ),
                  ],
                ),
              ),
              if (onRevokeOthers != null && others.isNotEmpty)
                LxButton(
                  label: 'Sign out others',
                  variant: LxButtonVariant.outline,
                  size: LxButtonSize.small,
                  onPressed: onRevokeOthers,
                ),
            ],
          ),
          const SizedBox(height: 14),
          if (sessions.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 18),
              child: Text(
                'No active sessions.',
                textAlign: TextAlign.center,
                style: tokens.caption.copyWith(color: palette.textMuted),
              ),
            )
          else if (maxHeight != null)
            ConstrainedBox(
              constraints: BoxConstraints(maxHeight: maxHeight!),
              child: SingleChildScrollView(child: list),
            )
          else
            list,
        ],
      ),
    );
  }
}

class _SessionRow extends StatelessWidget {
  const _SessionRow({required this.session, required this.onRevoke});

  final LxSessionInfo session;
  final VoidCallback onRevoke;

  @override
  Widget build(BuildContext context) {
    final tokens = LxTokens.of(context);
    final palette = tokens.palette;
    final icon = switch (session.platform) {
      LxSessionPlatform.desktop => Icons.computer_rounded,
      LxSessionPlatform.mobile => Icons.smartphone_rounded,
      LxSessionPlatform.tablet => Icons.tablet_mac_rounded,
      LxSessionPlatform.web => Icons.language_rounded,
    };

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        children: <Widget>[
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: session.current
                  ? palette.primary.withValues(alpha: 0.12)
                  : palette.effectiveSurfaceSubtle,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              icon,
              size: 20,
              color: session.current ? palette.primary : palette.textSecondary,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: <Widget>[
                    Text(session.device, style: tokens.label),
                    if (session.current)
                      _SessionTag(label: 'This device', color: palette.success),
                    if (session.trusted && !session.current)
                      _SessionTag(label: 'Trusted', color: palette.primary),
                  ],
                ),
                const SizedBox(height: 3),
                Text(
                  '${session.location} · ${LxSessionManager.formatSessionActivity(session.lastActive)}'
                  '${session.ipAddress != null ? ' · ${session.ipAddress}' : ''}',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: tokens.caption.copyWith(color: palette.textSecondary),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          if (session.current)
            TextButton(
              onPressed: onRevoke,
              child: Text(
                'Sign out',
                style: tokens.label.copyWith(color: palette.danger),
              ),
            )
          else
            IconButton(
              tooltip: 'Sign out ${session.device}',
              onPressed: onRevoke,
              icon: Icon(
                Icons.logout_rounded,
                size: 19,
                color: palette.textSecondary,
              ),
            ),
        ],
      ),
    );
  }
}

class _SessionTag extends StatelessWidget {
  const _SessionTag({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final tokens = LxTokens.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: tokens.caption.copyWith(
          color: color,
          fontSize: 10,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

/// Read-only summary of the user's security posture for settings screens.
///
/// Renders one row per factor with its enabled state and an optional
/// "Set up" call to action when the factor is not active.
class LxSecuritySummary extends StatelessWidget {
  const LxSecuritySummary({
    super.key,
    required this.twoFactorEnabled,
    required this.biometricEnabled,
    required this.passkeyCount,
    required this.sessionCount,
    this.onManageTwoFactor,
    this.onManagePasskeys,
    this.onManageSessions,
    this.title = 'Security',
  });

  final bool twoFactorEnabled;
  final bool biometricEnabled;
  final int passkeyCount;
  final int sessionCount;
  final VoidCallback? onManageTwoFactor;
  final VoidCallback? onManagePasskeys;
  final VoidCallback? onManageSessions;
  final String title;

  @override
  Widget build(BuildContext context) {
    final tokens = LxTokens.of(context);
    final palette = tokens.palette;
    return LxCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Text(title, style: tokens.subheading),
          const SizedBox(height: 12),
          _SummaryRow(
            icon: Icons.shield_outlined,
            label: 'Two-factor authentication',
            detail: twoFactorEnabled
                ? 'Enabled with an authenticator app'
                : 'Add a second step at sign-in',
            enabled: twoFactorEnabled,
            actionLabel: twoFactorEnabled ? 'Manage' : 'Set up',
            onAction: onManageTwoFactor,
          ),
          _SummaryRow(
            icon: Icons.fingerprint_rounded,
            label: 'Biometric unlock',
            detail: biometricEnabled
                ? 'Face or fingerprint unlock is on'
                : 'Use biometrics to unlock this account',
            enabled: biometricEnabled,
            actionLabel: biometricEnabled ? 'Manage' : 'Set up',
            onAction: onManageTwoFactor == null ? null : onManagePasskeys,
          ),
          _SummaryRow(
            icon: Icons.key_rounded,
            label: 'Passkeys',
            detail: passkeyCount == 0
                ? 'No passkeys registered yet'
                : '$passkeyCount passkey${passkeyCount == 1 ? '' : 's'} registered',
            enabled: passkeyCount > 0,
            actionLabel: passkeyCount > 0 ? 'Manage' : 'Add passkey',
            onAction: onManagePasskeys,
          ),
          _SummaryRow(
            icon: Icons.devices_rounded,
            label: 'Active sessions',
            detail: sessionCount == 1
                ? '1 device signed in'
                : '$sessionCount devices signed in',
            enabled: sessionCount > 0,
            actionLabel: 'Manage',
            onAction: onManageSessions,
            showDivider: false,
          ),
          if (twoFactorEnabled && biometricEnabled && passkeyCount > 0)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Row(
                children: <Widget>[
                  Icon(
                    Icons.verified_user_rounded,
                    size: 16,
                    color: palette.success,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      'Your account is protected by all recommended factors.',
                      style: tokens.caption.copyWith(color: palette.success),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({
    required this.icon,
    required this.label,
    required this.detail,
    required this.enabled,
    required this.actionLabel,
    required this.onAction,
    this.showDivider = true,
  });

  final IconData icon;
  final String label;
  final String detail;
  final bool enabled;
  final String actionLabel;
  final VoidCallback? onAction;
  final bool showDivider;

  @override
  Widget build(BuildContext context) {
    final tokens = LxTokens.of(context);
    final palette = tokens.palette;
    return Column(
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 9),
          child: Row(
            children: <Widget>[
              Icon(icon, size: 20, color: palette.textSecondary),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Text(label, style: tokens.label),
                    const SizedBox(height: 2),
                    Text(
                      detail,
                      style: tokens.caption.copyWith(
                        color: palette.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Icon(
                enabled
                    ? Icons.check_circle_rounded
                    : Icons.radio_button_unchecked_rounded,
                size: 16,
                color: enabled ? palette.success : palette.textMuted,
              ),
              if (onAction != null)
                Padding(
                  padding: const EdgeInsetsDirectional.only(start: 6),
                  child: TextButton(
                    onPressed: onAction,
                    child: Text(
                      actionLabel,
                      style: tokens.label.copyWith(color: palette.primary),
                    ),
                  ),
                ),
            ],
          ),
        ),
        if (showDivider)
          Divider(height: 1, color: palette.border.withValues(alpha: 0.6)),
      ],
    );
  }
}

/// Centered PIN entry screen using [LxPinPad], wired with biometric fallback.
///
/// Useful for POS cashier switching, kiosk lock screens and mobile app locks.
class LxPinPadScreen extends StatelessWidget {
  const LxPinPadScreen({
    super.key,
    required this.title,
    required this.onCompleted,
    this.subtitle,
    this.pinLength = 4,
    this.hasError = false,
    this.onBiometricTap,
    this.errorText,
  });

  final String title;
  final String? subtitle;
  final int pinLength;
  final bool hasError;
  final String? errorText;
  final ValueChanged<String> onCompleted;
  final VoidCallback? onBiometricTap;

  @override
  Widget build(BuildContext context) {
    final tokens = LxTokens.of(context);
    final palette = tokens.palette;
    return LxCard(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          LxPinPad(
            title: title,
            subtitle: subtitle,
            pinLength: pinLength,
            hasError: hasError,
            onCompleted: onCompleted,
            onBiometricTap: onBiometricTap,
          ),
          if (hasError && errorText != null)
            Padding(
              padding: const EdgeInsets.only(top: 14),
              child: Text(
                errorText!,
                textAlign: TextAlign.center,
                style: tokens.caption.copyWith(color: palette.danger),
              ),
            ),
        ],
      ),
    );
  }
}
