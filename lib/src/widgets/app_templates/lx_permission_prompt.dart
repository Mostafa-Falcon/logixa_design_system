part of '../lx_app_templates.dart';

/// State of a single permission request as shown by [LxPermissionPrompt].
enum LxPermissionState { notRequested, granted, denied, permanentlyDenied }

/// Permission request card used for notifications, location, camera, etc.
///
/// The card reflects the current [state] and offers contextual actions:
/// Request / Allow, or a shortcut to system settings when permanently denied.
class LxPermissionPrompt extends StatelessWidget {
  const LxPermissionPrompt({
    super.key,
    required this.title,
    required this.description,
    required this.icon,
    required this.state,
    required this.onRequest,
    this.onOpenSettings,
    this.optionalLabel = 'Optional',
    this.showOptionalLabel = false,
  });

  final String title;
  final String description;
  final IconData icon;
  final LxPermissionState state;
  final VoidCallback onRequest;
  final VoidCallback? onOpenSettings;
  final String optionalLabel;
  final bool showOptionalLabel;

  @override
  Widget build(BuildContext context) {
    final tokens = LxTokens.of(context);
    final palette = tokens.palette;
    final (
      Color tone,
      String statusLabel,
      IconData statusIcon,
    ) = switch (state) {
      LxPermissionState.notRequested => (
        palette.primary,
        'Not requested',
        Icons.circle_outlined,
      ),
      LxPermissionState.granted => (
        palette.success,
        'Allowed',
        Icons.check_circle_rounded,
      ),
      LxPermissionState.denied => (
        palette.warning,
        'Declined',
        Icons.pause_circle_rounded,
      ),
      LxPermissionState.permanentlyDenied => (
        palette.danger,
        'Blocked in settings',
        Icons.block_rounded,
      ),
    };

    return LxCard(
      padding: const EdgeInsets.all(18),
      accentColor: tone,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: tone.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, size: 22, color: tone),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        Expanded(
                          child: Text(
                            title,
                            style: tokens.subheading.copyWith(
                              color: palette.textPrimary,
                            ),
                          ),
                        ),
                        if (showOptionalLabel)
                          Text(
                            optionalLabel,
                            style: tokens.caption.copyWith(
                              color: palette.textMuted,
                              fontSize: 11,
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      description,
                      style: tokens.body.copyWith(
                        color: palette.textSecondary,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: <Widget>[
              Icon(statusIcon, size: 15, color: tone),
              const SizedBox(width: 6),
              Text(
                statusLabel,
                style: tokens.caption.copyWith(
                  color: tone,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const Spacer(),
              switch (state) {
                LxPermissionState.notRequested => LxButton(
                  label: 'Allow',
                  size: LxButtonSize.small,
                  onPressed: onRequest,
                ),
                LxPermissionState.denied => LxButton(
                  label: 'Request again',
                  variant: LxButtonVariant.outline,
                  size: LxButtonSize.small,
                  onPressed: onRequest,
                ),
                LxPermissionState.permanentlyDenied => LxButton(
                  label: 'Open settings',
                  variant: LxButtonVariant.outline,
                  size: LxButtonSize.small,
                  icon: Icons.settings_rounded,
                  onPressed: onOpenSettings,
                ),
                LxPermissionState.granted => LxButton(
                  label: 'Manage',
                  variant: LxButtonVariant.ghost,
                  size: LxButtonSize.small,
                  onPressed: onOpenSettings,
                ),
              },
            ],
          ),
        ],
      ),
    );
  }
}
