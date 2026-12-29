import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:logixa_design_system/src/tokens/lx_palette.dart';
import 'package:logixa_design_system/src/tokens/lx_spacing.dart';
import 'package:logixa_design_system/src/tokens/lx_theme_controller.dart';
import 'package:logixa_design_system/src/tokens/lx_tokens.dart';
import 'package:logixa_design_system/src/tokens/lx_typography.dart';
import 'package:logixa_design_system/src/widgets/lx_color_picker.dart';

/// Interactive control panel for configuring an [LxThemeController].
///
/// The studio intentionally delegates state and persistence to the supplied
/// controller. It adds no storage or state-management dependency to the package.
class LxThemeStudio extends StatelessWidget {
  const LxThemeStudio({
    required this.controller,
    this.title = 'Theme Studio',
    this.showPreview = true,
    this.onChanged,
    super.key,
  });

  final LxThemeController controller;
  final String title;
  final bool showPreview;
  final ValueChanged<LxThemeController>? onChanged;

  void _changed() => onChanged?.call(controller);

  void _applyBrand(Color primary, Color accent) {
    if (controller.highContrast) controller.setHighContrast(false);
    final base = controller.activePalette;
    final lightBase = (controller.isDark ? controller.lightPalette : base)
        .copyWith(
          primary: primary,
          primaryDark: Color.lerp(primary, Colors.black, 0.2),
          accent: accent,
        );
    controller.setPalettes(
      light: lightBase,
      dark: LxPalette.darkFrom(lightBase),
    );
    _changed();
  }

  Future<void> _editBrandColor(
    BuildContext context, {
    required bool primary,
  }) async {
    final palette = controller.activePalette;
    final initial = primary ? palette.primary : palette.accent;
    final selected = await showLxColorPickerDialog(
      context,
      initialColor: initial,
    );
    if (selected == null) return;
    if (controller.highContrast) controller.setHighContrast(false);
    final base = controller.isDark
        ? controller.lightPalette
        : controller.activePalette;
    final lightBase = primary
        ? base.copyWith(
            primary: selected,
            primaryDark: Color.lerp(selected, Colors.black, 0.2),
          )
        : base.copyWith(accent: selected);
    controller.setPalettes(
      light: lightBase,
      dark: LxPalette.darkFrom(lightBase),
    );
    _changed();
  }

  Future<void> _editThemeJson(BuildContext context) async {
    final textController = TextEditingController(
      text: controller.exportThemeJson(),
    );
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Theme JSON profile'),
        content: SizedBox(
          width: 560,
          child: TextField(
            controller: textController,
            minLines: 8,
            maxLines: 18,
            keyboardType: TextInputType.multiline,
            decoration: const InputDecoration(
              border: OutlineInputBorder(),
              alignLabelWithHint: true,
              labelText: 'Versioned theme JSON',
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () async {
              await Clipboard.setData(ClipboardData(text: textController.text));
              if (dialogContext.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Theme JSON copied.')),
                );
              }
            },
            child: const Text('Copy'),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Close'),
          ),
          FilledButton(
            onPressed: () {
              try {
                controller.importThemeJson(textController.text);
                _changed();
                Navigator.of(dialogContext).pop();
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Theme imported successfully.')),
                );
              } on FormatException catch (error) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Invalid theme JSON: $error')),
                );
              }
            },
            child: const Text('Import'),
          ),
        ],
      ),
    );
    textController.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        final tokens = controller.tokens;
        final palette = tokens.palette;
        return Card(
          clipBehavior: Clip.antiAlias,
          margin: EdgeInsets.zero,
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        title,
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                    ),
                    IconButton(
                      tooltip: 'Restore defaults',
                      onPressed: () {
                        controller
                          ..setHighContrast(false)
                          ..setPalettes(
                            light: const LxPalette.standard(),
                            dark: const LxPalette.dark(),
                          )
                          ..setDark(false)
                          ..set3D(true)
                          ..setMotion(true)
                          ..setHaptics(true)
                          ..setHighlight(true)
                          ..setUseGoogleFonts(true)
                          ..setDepth3D(1)
                          ..setSurfaceStyle(LxSurfaceStyle.elevated3D)
                          ..setDensity(LxDensity.comfortable)
                          ..setRadius(16)
                          ..setDirection(TextDirection.rtl)
                          ..setFontPreset(LxFontPreset.cairo);
                        _changed();
                      },
                      icon: const Icon(Icons.restart_alt),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                if (showPreview) ...[
                  _ThemePreview(palette: palette, radius: tokens.radius),
                  const SizedBox(height: 20),
                ],
                _StudioSection(
                  title: 'Appearance',
                  child: Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      ChoiceChip(
                        label: const Text('Light'),
                        selected: !controller.isDark,
                        onSelected: (_) {
                          controller.setDark(false);
                          _changed();
                        },
                      ),
                      ChoiceChip(
                        label: const Text('Dark'),
                        selected: controller.isDark,
                        onSelected: (_) {
                          controller.setDark(true);
                          _changed();
                        },
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                _StudioSection(
                  title: 'Brand colors',
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Wrap(
                        spacing: 10,
                        runSpacing: 10,
                        children: [
                          _BrandSwatch(
                            label: 'Ocean',
                            color: const Color(0xFF2563EB),
                            onTap: () => _applyBrand(
                              const Color(0xFF2563EB),
                              const Color(0xFF06B6D4),
                            ),
                          ),
                          _BrandSwatch(
                            label: 'Violet',
                            color: const Color(0xFF7C3AED),
                            onTap: () => _applyBrand(
                              const Color(0xFF7C3AED),
                              const Color(0xFFEC4899),
                            ),
                          ),
                          _BrandSwatch(
                            label: 'Emerald',
                            color: const Color(0xFF059669),
                            onTap: () => _applyBrand(
                              const Color(0xFF059669),
                              const Color(0xFF14B8A6),
                            ),
                          ),
                          _BrandSwatch(
                            label: 'Rose',
                            color: const Color(0xFFE11D48),
                            onTap: () => _applyBrand(
                              const Color(0xFFE11D48),
                              const Color(0xFFF97316),
                            ),
                          ),
                          _BrandSwatch(
                            label: 'Amber',
                            color: const Color(0xFFD97706),
                            onTap: () => _applyBrand(
                              const Color(0xFFD97706),
                              const Color(0xFF0D9488),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          OutlinedButton.icon(
                            icon: const Icon(Icons.color_lens_outlined),
                            label: const Text('Custom primary'),
                            onPressed: () =>
                                _editBrandColor(context, primary: true),
                          ),
                          OutlinedButton.icon(
                            icon: const Icon(Icons.palette_outlined),
                            label: const Text('Custom accent'),
                            onPressed: () =>
                                _editBrandColor(context, primary: false),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                _StudioSection(
                  title: 'Theme profile',
                  child: Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      OutlinedButton.icon(
                        icon: const Icon(Icons.code),
                        label: const Text('Import / Export JSON'),
                        onPressed: () => _editThemeJson(context),
                      ),
                      OutlinedButton.icon(
                        icon: const Icon(Icons.save_outlined),
                        label: const Text('Save profile'),
                        onPressed: () async {
                          final saved = await controller.saveProfile();
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  saved ? 'Theme profile saved.' : 'Configure LxThemeProfileStorageAdapter to save profiles.',
                                ),
                              ),
                            );
                          }
                        },
                      ),
                      OutlinedButton.icon(
                        icon: const Icon(Icons.restore),
                        label: const Text('Load profile'),
                        onPressed: () async {
                          try {
                            final loaded = await controller.loadProfile();
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    loaded ? 'Theme profile restored.' : 'No saved profile adapter or profile found.',
                                  ),
                                ),
                              );
                            }
                          } on FormatException catch (error) {
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    'Could not load profile: $error',
                                  ),
                                ),
                              );
                            }
                          }
                        },
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                _StudioSection(
                  title: 'Visual depth',
                  child: Column(
                    children: [
                      // SwitchListTile paints ink on the nearest Material; the
                      // studio sits inside a decorated Card, so give the tile
                      // its own transparent Material to keep splashes visible.
                      Material(
                        type: MaterialType.transparency,
                        child: SwitchListTile.adaptive(
                          contentPadding: EdgeInsets.zero,
                          title: const Text('Enable 3D effects'),
                          value: controller.enable3D,
                          onChanged: (value) {
                            controller.set3D(value);
                            _changed();
                          },
                        ),
                      ),
                      _ValueSlider(
                        label: 'Depth intensity',
                        value: controller.depth3D,
                        min: LxTokens.minDepth3D,
                        max: LxTokens.maxDepth3D,
                        divisions: 15,
                        onChanged: (value) {
                          controller.setDepth3D(value);
                          _changed();
                        },
                      ),
                      DropdownButtonFormField<LxSurfaceStyle>(
                        value: controller.surfaceStyle,
                        decoration: const InputDecoration(
                          labelText: 'Surface style',
                        ),
                        items: const [
                          DropdownMenuItem(
                            value: LxSurfaceStyle.elevated3D,
                            child: Text('Elevated 3D'),
                          ),
                          DropdownMenuItem(
                            value: LxSurfaceStyle.soft,
                            child: Text('Soft'),
                          ),
                          DropdownMenuItem(
                            value: LxSurfaceStyle.outlined,
                            child: Text('Outlined'),
                          ),
                          DropdownMenuItem(
                            value: LxSurfaceStyle.glass,
                            child: Text('Glass'),
                          ),
                        ],
                        onChanged: (value) {
                          if (value != null) {
                            controller.setSurfaceStyle(value);
                            _changed();
                          }
                        },
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                _StudioSection(
                  title: 'Motion & accessibility',
                  child: Column(
                    children: [
                      Material(
                        type: MaterialType.transparency,
                        child: SwitchListTile.adaptive(
                          contentPadding: EdgeInsets.zero,
                          title: const Text('Enable animations'),
                          value: controller.enableMotion,
                          onChanged: (value) {
                            controller.setMotion(value);
                            _changed();
                          },
                        ),
                      ),
                      Material(
                        type: MaterialType.transparency,
                        child: SwitchListTile.adaptive(
                          contentPadding: EdgeInsets.zero,
                          title: const Text('Enable haptics'),
                          value: controller.enableHaptics,
                          onChanged: (value) {
                            controller.setHaptics(value);
                            _changed();
                          },
                        ),
                      ),
                      Material(
                        type: MaterialType.transparency,
                        child: SwitchListTile.adaptive(
                          contentPadding: EdgeInsets.zero,
                          title: const Text('Enable highlights'),
                          value: controller.enableHighlight,
                          onChanged: (value) {
                            controller.setHighlight(value);
                            _changed();
                          },
                        ),
                      ),
                      Material(
                        type: MaterialType.transparency,
                        child: SwitchListTile.adaptive(
                          contentPadding: EdgeInsets.zero,
                          title: const Text('Allow Google Fonts'),
                          value: controller.useGoogleFonts,
                          onChanged: (value) {
                            controller.setUseGoogleFonts(value);
                            _changed();
                          },
                        ),
                      ),
                      Material(
                        type: MaterialType.transparency,
                        child: SwitchListTile.adaptive(
                          contentPadding: EdgeInsets.zero,
                          title: const Text('High contrast'),
                          value: controller.highContrast,
                          onChanged: (value) {
                            controller.setHighContrast(value);
                            _changed();
                          },
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                _StudioSection(
                  title: 'Layout & typography',
                  child: Column(
                    children: [
                      _ValueSlider(
                        label: 'Corner radius',
                        value: controller.radius,
                        min: 6,
                        max: 28,
                        divisions: 11,
                        onChanged: (value) {
                          controller.setRadius(value);
                          _changed();
                        },
                      ),
                      DropdownButtonFormField<LxDensity>(
                        value: controller.density,
                        decoration: const InputDecoration(
                          labelText: 'Interface density',
                        ),
                        items: const [
                          DropdownMenuItem(
                            value: LxDensity.compact,
                            child: Text('Compact'),
                          ),
                          DropdownMenuItem(
                            value: LxDensity.comfortable,
                            child: Text('Comfortable'),
                          ),
                          DropdownMenuItem(
                            value: LxDensity.spacious,
                            child: Text('Spacious'),
                          ),
                        ],
                        onChanged: (value) {
                          if (value != null) {
                            controller.setDensity(value);
                            _changed();
                          }
                        },
                      ),
                      const SizedBox(height: 12),
                      DropdownButtonFormField<LxFontPreset>(
                        value: LxFontPreset.values.firstWhere(
                          (preset) =>
                              preset.familyName == controller.fontFamily,
                          orElse: () => LxFontPreset.cairo,
                        ),
                        decoration: const InputDecoration(
                          labelText: 'Font family',
                        ),
                        items: LxFontPreset.values
                            .map(
                              (preset) => DropdownMenuItem(
                                value: preset,
                                child: Text(preset.familyName),
                              ),
                            )
                            .toList(),
                        onChanged: (value) {
                          if (value != null) {
                            controller.setFontPreset(value);
                            _changed();
                          }
                        },
                      ),
                      const SizedBox(height: 12),
                      SegmentedButton<TextDirection>(
                        segments: const [
                          ButtonSegment(
                            value: TextDirection.rtl,
                            label: Text('RTL'),
                          ),
                          ButtonSegment(
                            value: TextDirection.ltr,
                            label: Text('LTR'),
                          ),
                        ],
                        selected: {controller.textDirection},
                        onSelectionChanged: (value) {
                          controller.setDirection(value.first);
                          _changed();
                        },
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _ThemePreview extends StatelessWidget {
  const _ThemePreview({required this.palette, required this.radius});
  final LxPalette palette;
  final double radius;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: palette.background,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: palette.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: palette.primary,
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Live brand preview',
                  style: TextStyle(
                    color: palette.textPrimary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Icon(Icons.check_circle, color: palette.success),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            'A consistent interface for every product.',
            style: TextStyle(color: palette.textSecondary),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: Container(
                  height: 38,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: palette.primary,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    'Primary action',
                    style: TextStyle(
                      color: palette.onPrimary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Container(
                  height: 38,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: palette.surface,
                    border: Border.all(color: palette.border),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    'Secondary',
                    style: TextStyle(color: palette.textPrimary),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _StudioSection extends StatelessWidget {
  const _StudioSection({required this.title, required this.child});
  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(title, style: Theme.of(context).textTheme.titleMedium),
      const SizedBox(height: 8),
      child,
    ],
  );
}

class _BrandSwatch extends StatelessWidget {
  const _BrandSwatch({
    required this.label,
    required this.color,
    required this.onTap,
  });
  final String label;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(10),
    child: Padding(
      padding: const EdgeInsets.all(4),
      child: Column(
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
              border: Border.all(
                color: Theme.of(context).colorScheme.outlineVariant,
              ),
            ),
          ),
          const SizedBox(height: 4),
          Text(label, style: Theme.of(context).textTheme.labelSmall),
        ],
      ),
    ),
  );
}

class _ValueSlider extends StatelessWidget {
  const _ValueSlider({
    required this.label,
    required this.value,
    required this.min,
    required this.max,
    required this.divisions,
    required this.onChanged,
  });
  final String label;
  final double value;
  final double min;
  final double max;
  final int divisions;
  final ValueChanged<double> onChanged;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Row(
        children: [
          Expanded(child: Text(label)),
          Text(
            value.toStringAsFixed(1),
            style: Theme.of(context).textTheme.labelMedium,
          ),
        ],
      ),
      Slider(
        value: value.clamp(min, max),
        min: min,
        max: max,
        divisions: divisions,
        onChanged: onChanged,
      ),
    ],
  );
}
