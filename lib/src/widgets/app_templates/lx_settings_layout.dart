part of '../lx_app_templates.dart';

/// One group of rows inside [LxSettingsSection].
@immutable
class LxSettingsItem {
  const LxSettingsItem({
    required this.title,
    this.subtitle,
    this.icon,
    this.trailing,
    this.onTap,
    this.tone = LxSettingsTone.normal,
    this.showChevron = false,
  });

  final String title;
  final String? subtitle;
  final IconData? icon;

  /// Custom trailing widget (e.g. [LxSwitch] or a value label). When null and
  /// [onTap] is set with [showChevron], a chevron is rendered.
  final Widget? trailing;
  final VoidCallback? onTap;
  final LxSettingsTone tone;
  final bool showChevron;
}

/// Visual role of a settings row.
enum LxSettingsTone { normal, destructive }

/// Grouped settings section with an optional icon, title, subtitle, and a
/// list of [LxSettingsItem] rows separated by hairlines.
class LxSettingsSection extends StatelessWidget {
  const LxSettingsSection({
    super.key,
    required this.title,
    required this.items,
    this.subtitle,
    this.icon,
    this.footer,
    this.padding = const EdgeInsets.all(20),
  });

  final String title;
  final String? subtitle;
  final IconData? icon;
  final List<LxSettingsItem> items;
  final Widget? footer;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final tokens = LxTokens.of(context);
    final palette = tokens.palette;
    return LxCard(
      padding: padding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Row(
            children: <Widget>[
              if (icon != null) ...<Widget>[
                Icon(icon, size: 18, color: palette.primary),
                const SizedBox(width: 8),
              ],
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
            ],
          ),
          const SizedBox(height: 8),
          for (var index = 0; index < items.length; index++) ...<Widget>[
            _SettingsRow(item: items[index]),
            if (index != items.length - 1)
              Divider(height: 1, color: palette.border.withValues(alpha: 0.6)),
          ],
          if (footer != null)
            Padding(padding: const EdgeInsets.only(top: 12), child: footer),
        ],
      ),
    );
  }
}

class _SettingsRow extends StatelessWidget {
  const _SettingsRow({required this.item});

  final LxSettingsItem item;

  @override
  Widget build(BuildContext context) {
    final tokens = LxTokens.of(context);
    final palette = tokens.palette;
    final destructive = item.tone == LxSettingsTone.destructive;
    final titleColor = destructive ? palette.danger : palette.textPrimary;
    final chevronColor = destructive ? palette.danger : palette.textMuted;

    final row = Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: <Widget>[
          if (item.icon != null) ...<Widget>[
            Icon(
              item.icon,
              size: 19,
              color: destructive ? palette.danger : palette.textSecondary,
            ),
            const SizedBox(width: 12),
          ],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Text(
                  item.title,
                  style: tokens.label.copyWith(
                    color: titleColor,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                if (item.subtitle != null) ...<Widget>[
                  const SizedBox(height: 2),
                  Text(
                    item.subtitle!,
                    style: tokens.caption.copyWith(
                      color: palette.textSecondary,
                    ),
                  ),
                ],
              ],
            ),
          ),
          if (item.trailing != null)
            Padding(
              padding: const EdgeInsetsDirectional.only(start: 8),
              child: item.trailing,
            )
          else if (item.showChevron && item.onTap != null)
            Icon(Icons.chevron_right_rounded, size: 20, color: chevronColor),
        ],
      ),
    );

    if (item.onTap == null) return row;
    return InkWell(
      onTap: item.onTap,
      borderRadius: BorderRadius.circular(8),
      child: row,
    );
  }
}

/// Convenience toggle row for settings screens.
///
/// Uses the design system's [LxSwitch] and renders within the standard
/// settings row rhythm so sections stay visually consistent.
class LxSettingsToggle extends StatelessWidget {
  const LxSettingsToggle({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
    this.subtitle,
    this.icon,
    this.enabled = true,
  });

  final String label;
  final String? subtitle;
  final IconData? icon;
  final bool value;
  final ValueChanged<bool> onChanged;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final tokens = LxTokens.of(context);
    final palette = tokens.palette;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: <Widget>[
          if (icon != null) ...<Widget>[
            Icon(icon, size: 19, color: palette.textSecondary),
            const SizedBox(width: 12),
          ],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Text(
                  label,
                  style: tokens.label.copyWith(
                    fontWeight: FontWeight.w600,
                    color: enabled ? palette.textPrimary : palette.textMuted,
                  ),
                ),
                if (subtitle != null) ...<Widget>[
                  const SizedBox(height: 2),
                  Text(
                    subtitle!,
                    style: tokens.caption.copyWith(
                      color: palette.textSecondary,
                    ),
                  ),
                ],
              ],
            ),
          ),
          LxSwitch(value: value, onChanged: enabled ? onChanged : null),
        ],
      ),
    );
  }
}

/// Settings page scaffold: a grouped, scrollable column of
/// [LxSettingsSection]s with a sticky save bar that appears when [dirty].
class LxSettingsLayout extends StatelessWidget {
  const LxSettingsLayout({
    super.key,
    required this.children,
    this.title,
    this.subtitle,
    this.dirty = false,
    this.saving = false,
    this.onSave,
    this.onReset,
    this.saveLabel = 'Save changes',
    this.resetLabel = 'Reset',
    this.maxContentWidth = 720,
  });

  final List<Widget> children;
  final String? title;
  final String? subtitle;

  /// Shows the save bar when true.
  final bool dirty;
  final bool saving;
  final VoidCallback? onSave;
  final VoidCallback? onReset;
  final String saveLabel;
  final String resetLabel;
  final double maxContentWidth;

  @override
  Widget build(BuildContext context) {
    final tokens = LxTokens.of(context);
    final palette = tokens.palette;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 24, 24, 32),
            child: Center(
              child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: maxContentWidth),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    if (title != null) ...<Widget>[
                      Text(title!, style: tokens.heading),
                      if (subtitle != null) ...<Widget>[
                        const SizedBox(height: 4),
                        Text(
                          subtitle!,
                          style: tokens.body.copyWith(
                            color: palette.textSecondary,
                          ),
                        ),
                      ],
                      const SizedBox(height: 20),
                    ],
                    for (var i = 0; i < children.length; i++) ...<Widget>[
                      children[i],
                      if (i != children.length - 1) const SizedBox(height: 16),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
        AnimatedSwitcher(
          duration: context.lxMotionDuration(tokens.motionDuration),
          child: !dirty
              ? const SizedBox.shrink()
              : Container(
                  key: const ValueKey<String>('lx-settings-save-bar'),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 14,
                  ),
                  decoration: BoxDecoration(
                    color: palette.effectiveSurfaceElevated,
                    border: Border(top: BorderSide(color: palette.border)),
                    boxShadow: tokens.enable3D ? tokens.windowShadows : null,
                  ),
                  child: Row(
                    children: <Widget>[
                      Icon(Icons.circle, size: 8, color: palette.warning),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'You have unsaved changes',
                          style: tokens.caption.copyWith(
                            color: palette.textSecondary,
                          ),
                        ),
                      ),
                      if (onReset != null)
                        Padding(
                          padding: const EdgeInsetsDirectional.only(end: 8),
                          child: LxButton(
                            label: resetLabel,
                            variant: LxButtonVariant.ghost,
                            size: LxButtonSize.small,
                            onPressed: saving ? null : onReset,
                          ),
                        ),
                      LxButton(
                        label: saveLabel,
                        size: LxButtonSize.small,
                        loading: saving,
                        onPressed: onSave,
                      ),
                    ],
                  ),
                ),
        ),
      ],
    );
  }
}
