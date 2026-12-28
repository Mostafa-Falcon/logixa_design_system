import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:logixa_design_system/logixa_design_system.dart';

/// Example-only explorer that walks the live [LxTokens] theme, exports it to
/// the portable Universal Tokens JSON document and previews the resolved
/// color roles. It is intentionally read-only: every value is derived from
/// the active [LxThemeController] through [LxTokens] provided by the theme.
class TokenExplorerPage extends StatefulWidget {
  const TokenExplorerPage({super.key});

  @override
  State<TokenExplorerPage> createState() => _TokenExplorerPageState();
}

class _TokenExplorerPageState extends State<TokenExplorerPage> {
  /// Anchors for each section so the quick-jump chips can scroll to them.
  final List<GlobalKey> _sectionKeys = List<GlobalKey>.generate(
    4,
    (_) => GlobalKey(),
  );

  Future<void> _copy(String text, String message) async {
    await Clipboard.setData(ClipboardData(text: text));
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _openJsonDialog(String json) async {
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Universal Tokens JSON (schema 1.0.0)'),
        content: SizedBox(
          width: 620,
          child: SelectableText(
            json,
            style: const TextStyle(fontFamily: 'monospace', fontSize: 11.5),
          ),
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => _copy(json, 'Token JSON copied to clipboard.'),
            child: const Text('Copy'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  void _scrollTo(int index) {
    final sectionContext = _sectionKeys[index].currentContext;
    if (sectionContext == null) return;
    Scrollable.ensureVisible(
      sectionContext,
      duration: const Duration(milliseconds: 350),
      curve: Curves.easeOutCubic,
      alignment: 0.02,
    );
  }

  @override
  Widget build(BuildContext context) {
    final tokens = LxTokens.of(context);
    final palette = tokens.palette;
    final document = tokens.toUniversalTokenDocument(name: 'Logixa Live Theme');
    final json = document.encode();
    final adaptive = context.lxAdaptive;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        LxPageHeader(
          title: 'LX Token Explorer',
          subtitle: 'قيم الثيم الحية وتصديرها بصيغة Universal Tokens JSON',
          badge: 'v1.0.0',
          actions: <Widget>[
            LxButton(
              label: 'عرض JSON',
              variant: LxButtonVariant.secondary,
              icon: Icons.data_object_rounded,
              onPressed: () => _openJsonDialog(json),
            ),
            const SizedBox(width: 8),
            LxButton(
              label: 'نسخ JSON',
              variant: LxButtonVariant.tonal,
              icon: Icons.copy_rounded,
              onPressed: () => _copy(json, 'Token JSON copied to clipboard.'),
            ),
          ],
        ),
        const SizedBox(height: 18),
        // Quick-jump chips keep the long page navigable from any scroll offset.
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: <Widget>[
            _JumpChip(
              label: 'CSS',
              icon: Icons.css_rounded,
              onTap: () => _scrollTo(0),
            ),
            _JumpChip(
              label: 'الألوان',
              icon: Icons.palette_rounded,
              onTap: () => _scrollTo(1),
            ),
            _JumpChip(
              label: 'الأساسيات',
              icon: Icons.straighten_rounded,
              onTap: () => _scrollTo(2),
            ),
            _JumpChip(
              label: 'الإعدادات',
              icon: Icons.tune_rounded,
              onTap: () => _scrollTo(3),
            ),
          ],
        ),
        const SizedBox(height: 18),
        LxCard(
          key: _sectionKeys[0],
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              const LxSectionHeader(
                title: 'CSS custom properties',
                subtitle: 'نفس القيم تُولَّد كمتغيرات CSS عبر حزمة @logixa/design-tokens',
                icon: Icons.css_rounded,
              ),
              const SizedBox(height: 12),
              _CodePanel(
                title: ':root',
                code: _cssPreview(document),
                maxLines: 9,
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        LxCard(
          key: _sectionKeys[1],
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              const LxSectionHeader(
                title: 'Color roles',
                subtitle: 'أدوار الألوان الأساسية والممتدة من LxPalette',
                icon: Icons.palette_rounded,
              ),
              const SizedBox(height: 14),
              _TokenGrid(entries: _paletteEntries(tokens)),
            ],
          ),
        ),
        const SizedBox(height: 18),
        LxCard(
          key: _sectionKeys[2],
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              const LxSectionHeader(
                title: 'Foundation scales',
                subtitle: 'الحواف والحدود والظلال وأحجام عناصر التحكم والحركة',
                icon: Icons.straighten_rounded,
              ),
              const SizedBox(height: 14),
              _TokenGrid(entries: _foundationEntries(tokens)),
            ],
          ),
        ),
        const SizedBox(height: 18),
        LxCard(
          key: _sectionKeys[3],
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              const LxSectionHeader(
                title: 'Active theme configuration',
                subtitle:
                    'إعدادات الثيم الحالية المضمّنة في تصدير Universal Tokens',
                icon: Icons.tune_rounded,
              ),
              const SizedBox(height: 14),
              _TokenGrid(entries: _themeEntries(tokens)),
              const SizedBox(height: 22),
              const LxSectionHeader(
                title: 'Resolved adaptation',
                subtitle:
                    'النتيجة الفعلية من LxAdaptiveScope حسب الجهاز والإعدادات',
                icon: Icons.auto_fix_high_rounded,
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: <Widget>[
                  LxStatusChip(
                    label: 'mode: ${adaptive.performanceMode.name}',
                    icon: Icons.speed_rounded,
                  ),
                  LxStatusChip(
                    label: 'density: ${adaptive.density.name}',
                    icon: Icons.density_medium_rounded,
                  ),
                  LxStatusChip(
                    label: 'device: ${adaptive.deviceType.name}',
                    tone: LxStatusTone.neutral,
                    icon: Icons.devices_rounded,
                  ),
                  LxStatusChip(
                    label: 'motion: ${adaptive.effectiveMotion ? 'on' : 'off'}',
                    tone: adaptive.effectiveMotion
                        ? LxStatusTone.success
                        : LxStatusTone.warning,
                    icon: Icons.animation_rounded,
                  ),
                  LxStatusChip(
                    label: '3D: ${adaptive.effective3D ? 'on' : 'off'}',
                    tone: adaptive.effective3D
                        ? LxStatusTone.success
                        : LxStatusTone.neutral,
                    icon: Icons.view_in_ar_rounded,
                  ),
                  LxStatusChip(
                    label: 'blur: ${adaptive.effectiveBlur ? 'on' : 'off'}',
                    tone: adaptive.effectiveBlur
                        ? LxStatusTone.success
                        : LxStatusTone.neutral,
                    icon: Icons.blur_on_rounded,
                  ),
                  LxStatusChip(
                    label:
                        'lighting: ${adaptive.effectiveLighting ? 'on' : 'off'}',
                    tone: adaptive.effectiveLighting
                        ? LxStatusTone.success
                        : LxStatusTone.neutral,
                    icon: Icons.light_mode_rounded,
                  ),
                  LxStatusChip(
                    label: 'shadow ×${adaptive.shadowScale.toStringAsFixed(2)}',
                    tone: LxStatusTone.neutral,
                    icon: Icons.layers_rounded,
                  ),
                ],
              ),
              const SizedBox(height: 12),
              LxText.caption(
                'Brightness: ${palette.isDark ? 'dark' : 'light'} · '
                'Direction: ${tokens.textDirection.name.toUpperCase()} · '
                'Preset: ${tokens.designPreset.name}',
              ),
              const SizedBox(height: 22),
              const LxSectionHeader(
                title: 'Universal Tokens JSON',
                subtitle: 'نفس العقد المشترك مع Dart وJavaScript وReact — schema 1.0.0',
                icon: Icons.data_object_rounded,
              ),
              const SizedBox(height: 12),
              _CodePanel(
                title: 'logixa-live-theme.tokens.json',
                code: const JsonEncoder.withIndent('  ')
                    .convert(document.toJson()),
                maxLines: 22,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Generates a short, honest CSS preview using the portable Dart document.
String _cssPreview(LxTokenDocument document) {
  final colors = document.tokens['color']! as Map<String, Object?>;
  final entries = <String>[
    for (final key in <String>[
      'primary',
      'background',
      'surface',
      'textPrimary',
      'danger',
    ])
      if (colors[key] case final String hex)
        '--lx-color-${_kebab(key)}: ${_argbToCss(hex)};',
  ];
  return ':root {\n  ${entries.join('\n  ')}\n}';
}

String _kebab(String input) => input.replaceAllMapped(
  RegExp('[A-Z]'),
  (match) => '-${match[0]!.toLowerCase()}',
);

/// Converts the lossless `#AARRGGBB` export into a web CSS color.
String _argbToCss(String hex) {
  if (RegExp(r'^#[0-9A-Fa-f]{8}$').hasMatch(hex)) {
    return '#${hex.substring(3)}';
  }
  return hex;
}

List<_TokenEntry> _paletteEntries(LxTokens tokens) {
  final p = tokens.palette;
  return <_TokenEntry>[
    for (final role in <String, Color>{
      'primary': p.primary,
      'primaryDark': p.primaryDark,
      'accent': p.accent,
      'background': p.background,
      'surface': p.surface,
      'border': p.border,
      'textPrimary': p.textPrimary,
      'textSecondary': p.textSecondary,
      'textMuted': p.textMuted,
      'success': p.success,
      'warning': p.warning,
      'danger': p.danger,
      'onPrimary': p.onPrimary,
      'onDanger': p.onDanger,
      if (p.info != null) 'info': p.info!,
      if (p.sidebarStart != null) 'sidebarStart': p.sidebarStart!,
      if (p.sidebarEnd != null) 'sidebarEnd': p.sidebarEnd!,
    }.entries)
      _TokenEntry(
        name: 'color.${role.key}',
        value: _hex(role.value),
        swatch: role.value,
      ),
  ];
}

List<_TokenEntry> _foundationEntries(LxTokens tokens) {
  final f = tokens.foundation;
  return <_TokenEntry>[
    _TokenEntry(name: 'radius.md', value: f.radius.md.toString()),
    _TokenEntry(
      name: 'radius.card (tokens.radius)',
      value: tokens.radius.toString(),
    ),
    _TokenEntry(name: 'border.thin', value: f.border.thin.toString()),
    _TokenEntry(
      name: 'elevation.floating',
      value: f.elevation.floating.toString(),
    ),
    _TokenEntry(name: 'focus.width', value: f.focus.width.toString()),
    _TokenEntry(
      name: 'focus.minimumTargetSize',
      value: f.focus.minimumTargetSize.toString(),
    ),
    _TokenEntry(
      name: 'motion.fast',
      value: '${f.motion.fast.inMilliseconds} ms',
    ),
    _TokenEntry(
      name: 'motion.slow',
      value: '${f.motion.slow.inMilliseconds} ms',
    ),
    _TokenEntry(
      name: 'motion.emphasis',
      value: '${f.motion.emphasis.inMilliseconds} ms',
    ),
    _TokenEntry(name: 'layers.modal', value: f.layers.modal.toString()),
    _TokenEntry(name: 'controls.small', value: f.controls.small.toString()),
    _TokenEntry(name: 'controls.touch', value: f.controls.touch.toString()),
  ];
}

List<_TokenEntry> _themeEntries(LxTokens tokens) => <_TokenEntry>[
  _TokenEntry(name: 'theme.fontFamily', value: tokens.fontFamily),
  _TokenEntry(name: 'theme.radius', value: tokens.radius.toString()),
  _TokenEntry(name: 'theme.cardPadding', value: tokens.cardPadding.toString()),
  _TokenEntry(name: 'theme.density', value: tokens.density.name),
  _TokenEntry(name: 'theme.designPreset', value: tokens.designPreset.name),
  _TokenEntry(name: 'theme.surfaceStyle', value: tokens.surfaceStyle.name),
  _TokenEntry(name: 'theme.depth3D', value: tokens.depth3D.toString()),
  _TokenEntry(
    name: 'theme.motionDurationMs',
    value: tokens.motionDuration.inMilliseconds.toString(),
  ),
  _TokenEntry(name: 'theme.enable3D', value: tokens.enable3D.toString()),
  _TokenEntry(
    name: 'theme.enableMotion',
    value: tokens.enableMotion.toString(),
  ),
  _TokenEntry(
    name: 'theme.highContrast',
    value: tokens.highContrast.toString(),
  ),
  _TokenEntry(name: 'theme.textDirection', value: tokens.textDirection.name),
];

String _hex(Color color) =>
    '#${color.toARGB32().toRadixString(16).padLeft(8, '0').toUpperCase()}';

/// Single token row rendered by the explorer.
@immutable
class _TokenEntry {
  const _TokenEntry({required this.name, required this.value, this.swatch});

  final String name;
  final String value;
  final Color? swatch;
}

/// Responsive grid of token entries with an optional color swatch.
class _TokenGrid extends StatelessWidget {
  const _TokenGrid({required this.entries});

  final List<_TokenEntry> entries;

  @override
  Widget build(BuildContext context) {
    final palette = LxTokens.of(context).palette;
    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = constraints.maxWidth >= 1160
            ? 3
            : constraints.maxWidth >= 680
            ? 2
            : 1;
        const spacing = 10.0;
        final width =
            (constraints.maxWidth - spacing * (columns - 1)) / columns;
        return Wrap(
          spacing: spacing,
          runSpacing: spacing,
          children: <Widget>[
            for (final entry in entries)
              SizedBox(
                width: width,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: palette.effectiveSurfaceSubtle,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: palette.border),
                  ),
                  child: Row(
                    children: <Widget>[
                      if (entry.swatch != null) ...<Widget>[
                        Container(
                          width: 26,
                          height: 26,
                          decoration: BoxDecoration(
                            color: entry.swatch,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: palette.border.withValues(alpha: 0.9),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                      ],
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            LxText.caption(
                              entry.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            LxText.label(
                              entry.value,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

/// Scrollable monospace code surface with a title bar and copy action.
class _CodePanel extends StatelessWidget {
  const _CodePanel({
    required this.title,
    required this.code,
    required this.maxLines,
  });

  final String title;
  final String code;
  final int maxLines;

  Future<void> _copy(BuildContext context) async {
    await Clipboard.setData(ClipboardData(text: code));
    if (!context.mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('Copied to clipboard.')));
  }

  @override
  Widget build(BuildContext context) {
    final palette = LxTokens.of(context).palette;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(14, 10, 8, 14),
      decoration: BoxDecoration(
        color: palette.effectiveSurfaceSubtle,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: palette.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: LxText.caption(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              IconButton(
                tooltip: 'Copy',
                visualDensity: VisualDensity.compact,
                iconSize: 16,
                color: palette.textSecondary,
                icon: const Icon(Icons.copy_rounded),
                onPressed: () => _copy(context),
              ),
            ],
          ),
          SelectableText(
            code,
            maxLines: maxLines,
            style: TextStyle(
              fontFamily: 'monospace',
              fontSize: 11.5,
              height: 1.45,
              color: palette.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

/// Small outlined action used for section quick-jump.
class _JumpChip extends StatelessWidget {
  const _JumpChip({
    required this.label,
    required this.icon,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = LxTokens.of(context);
    return LxButton(
      label: label,
      variant: LxButtonVariant.outline,
      size: LxButtonSize.small,
      icon: icon,
      onPressed: () {
        if (tokens.enableHaptics) HapticFeedback.selectionClick();
        onTap();
      },
    );
  }
}
