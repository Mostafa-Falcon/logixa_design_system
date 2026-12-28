import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'package:logixa_design_system/src/tokens/lx_tokens.dart';

/// Format a [Color] as an uppercase `#AARRGGBB` hex string.
String lxColorToHex(Color color) =>
    '#${color.toARGB32().toRadixString(16).padLeft(8, '0').toUpperCase()}';

/// Parse a hex color string (`#RGB`, `#RRGGBB`, `#AARRGGBB`, with or without
/// the leading `#`). Returns `null` when the input is not a valid hex color.
Color? lxColorFromHex(String input) {
  var value = input.trim();
  if (value.startsWith('#')) value = value.substring(1);
  if (value.length == 3) {
    value =
        'FF${value[0]}${value[0]}${value[1]}${value[1]}${value[2]}${value[2]}';
  } else if (value.length == 6) {
    value = 'FF$value';
  } else if (value.length != 8) {
    return null;
  }
  final parsed = int.tryParse(value, radix: 16);
  return parsed == null ? null : Color(parsed);
}

/// Interactive HSV color picker with hue/saturation/brightness sliders,
/// live preview swatch and an optional hex field.
///
/// [onChanged] fires on every adjustment; [onChangedEnd] fires when a slider
/// interaction completes (including the final value), which is useful for
/// persisting the chosen color without spamming storage on every tick.
class LxColorPicker extends StatefulWidget {
  const LxColorPicker({
    super.key,
    required this.initialColor,
    required this.onChanged,
    this.onChangedEnd,
    this.showHexField = true,
    this.showAlpha = false,
    this.compact = false,
  });

  final Color initialColor;
  final ValueChanged<Color> onChanged;
  final ValueChanged<Color>? onChangedEnd;
  final bool showHexField;
  final bool showAlpha;

  /// Hides the preview header and uses tighter spacing for inline popovers.
  final bool compact;

  @override
  State<LxColorPicker> createState() => _LxColorPickerState();
}

class _LxColorPickerState extends State<LxColorPicker> {
  late HSVColor _hsv;
  late final TextEditingController _hexController;

  @override
  void initState() {
    super.initState();
    _hsv = HSVColor.fromColor(widget.initialColor);
    _hexController = TextEditingController(text: _hex(widget.initialColor));
  }

  @override
  void didUpdateWidget(covariant LxColorPicker oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Sync only when the parent drives an external color change; never fight
    // the user's own slider movement with a stale echo of the callback.
    if (oldWidget.initialColor != widget.initialColor &&
        widget.initialColor != _hsv.toColor()) {
      _hsv = HSVColor.fromColor(widget.initialColor);
      _hexController.text = _hex(widget.initialColor);
    }
  }

  @override
  void dispose() {
    _hexController.dispose();
    super.dispose();
  }

  String _hex(Color color) =>
      widget.showAlpha ? lxColorToHex(color) : lxColorToHex(color).substring(3);

  void _update(HSVColor next, {bool settle = false}) {
    setState(() => _hsv = next);
    final color = next.toColor();
    _hexController.text = _hex(color);
    widget.onChanged(color);
    if (settle) widget.onChangedEnd?.call(color);
  }

  void _applyHex(String text) {
    final parsed = lxColorFromHex(text);
    if (parsed == null) return;
    _update(HSVColor.fromColor(parsed), settle: true);
  }

  @override
  Widget build(BuildContext context) {
    final tokens = LxTokens.of(context);
    final palette = tokens.palette;
    final color = _hsv.toColor();

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        if (!widget.compact) ...<Widget>[
          Container(
            height: 56,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(tokens.radius - 4),
              border: Border.all(color: palette.border),
            ),
            alignment: Alignment.bottomRight,
            padding: const EdgeInsets.all(8),
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: palette.surface,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                child: Text(_hex(color), style: tokens.caption),
              ),
            ),
          ),
          const SizedBox(height: 14),
        ],
        _slider(
          label: 'Hue',
          value: _hsv.hue,
          max: 360,
          onChanged: (value) => _update(_hsv.withHue(value)),
          onChangeEnd: (value) => _update(_hsv.withHue(value), settle: true),
        ),
        _slider(
          label: 'Saturation',
          value: _hsv.saturation,
          max: 1,
          onChanged: (value) => _update(_hsv.withSaturation(value)),
          onChangeEnd: (value) =>
              _update(_hsv.withSaturation(value), settle: true),
        ),
        _slider(
          label: 'Brightness',
          value: _hsv.value,
          max: 1,
          onChanged: (value) => _update(_hsv.withValue(value)),
          onChangeEnd: (value) => _update(_hsv.withValue(value), settle: true),
        ),
        if (widget.showAlpha)
          _slider(
            label: 'Opacity',
            value: _hsv.alpha,
            max: 1,
            onChanged: (value) => _update(_hsv.withAlpha(value)),
            onChangeEnd: (value) =>
                _update(_hsv.withAlpha(value), settle: true),
          ),
        if (widget.showHexField) ...<Widget>[
          const SizedBox(height: 4),
          TextField(
            controller: _hexController,
            decoration: const InputDecoration(labelText: 'Hex', isDense: true),
            onChanged: _applyHex,
            onSubmitted: _applyHex,
            onTapOutside: (_) => _applyHex(_hexController.text),
          ),
        ],
      ],
    );
  }

  Widget _slider({
    required String label,
    required double value,
    required double max,
    required ValueChanged<double> onChanged,
    required ValueChanged<double> onChangeEnd,
  }) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    mainAxisSize: MainAxisSize.min,
    children: <Widget>[
      Text(label, style: LxTokens.of(context).caption),
      Slider(
        value: value.clamp(0, max).toDouble(),
        max: max,
        onChanged: onChanged,
        onChangeEnd: onChangeEnd,
      ),
    ],
  );
}

/// Opens a modal [LxColorPicker] dialog and returns the chosen color, or
/// `null` when dismissed. The picker is shared by `LxThemeStudio` and app
/// screens that need a brand-consistent color chooser.
Future<Color?> showLxColorPickerDialog(
  BuildContext context, {
  required Color initialColor,
  String title = 'Choose color',
}) {
  // Kept in a holder so the Apply button can return the latest value even
  // though LxColorPicker is stateful and reports changes via callback.
  var current = initialColor;
  return showDialog<Color>(
    context: context,
    builder: (dialogContext) {
      final tokens = LxTokens.of(dialogContext);
      return AlertDialog(
        title: Text(title),
        content: SizedBox(
          width: 340,
          child: SingleChildScrollView(
            child: LxColorPicker(
              initialColor: initialColor,
              onChanged: (color) => current = color,
              showAlpha: true,
            ),
          ),
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(current),
            child: const Text('Apply'),
          ),
        ],
        backgroundColor: tokens.palette.surface,
      );
    },
  );
}

/// A gradient stop used by [LxGradientEditor].
@immutable
class LxGradientStop {
  const LxGradientStop({required this.color, required this.position});

  final Color color;

  /// Normalized position in the 0..1 range.
  final double position;
}

/// Two-color gradient editor with angle control, live preview bar and
/// start/end color pickers. Designed for surfaces that need a brand gradient
/// without adding a dependency.
class LxGradientEditor extends StatefulWidget {
  const LxGradientEditor({
    super.key,
    required this.startColor,
    required this.endColor,
    required this.angle,
    required this.onChanged,
    this.onApply,
  });

  final Color startColor;
  final Color endColor;

  /// Angle in degrees; 0 is left-to-right, 90 is top-to-bottom.
  final double angle;
  final void Function(Color start, Color end, double angle) onChanged;
  final VoidCallback? onApply;

  @override
  State<LxGradientEditor> createState() => _LxGradientEditorState();
}

class _LxGradientEditorState extends State<LxGradientEditor> {
  late Color _start;
  late Color _end;
  late double _angle;

  @override
  void initState() {
    super.initState();
    _start = widget.startColor;
    _end = widget.endColor;
    _angle = widget.angle;
  }

  void _emit() => widget.onChanged(_start, _end, _angle);

  @override
  Widget build(BuildContext context) {
    final tokens = LxTokens.of(context);
    final palette = tokens.palette;
    final radians = _angle * 3.141592653589793 / 180;
    final begin = Alignment(-math.cos(radians), -math.sin(radians));
    final end = Alignment(math.cos(radians), math.sin(radians));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Container(
          height: 48,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: <Color>[_start, _end],
              begin: begin,
              end: end,
            ),
            borderRadius: BorderRadius.circular(tokens.radius - 4),
            border: Border.all(color: palette.border),
          ),
        ),
        const SizedBox(height: 12),
        Text('Angle: ${_angle.round()}°', style: tokens.caption),
        Slider(
          value: _angle,
          min: 0,
          max: 360,
          divisions: 72,
          onChanged: (value) {
            setState(() => _angle = value);
            _emit();
          },
        ),
        Row(
          children: <Widget>[
            _ColorChip(
              label: 'Start',
              color: _start,
              onTap: () async {
                final picked = await showLxColorPickerDialog(
                  context,
                  initialColor: _start,
                );
                if (picked != null) {
                  setState(() => _start = picked);
                  _emit();
                }
              },
            ),
            const SizedBox(width: 10),
            _ColorChip(
              label: 'End',
              color: _end,
              onTap: () async {
                final picked = await showLxColorPickerDialog(
                  context,
                  initialColor: _end,
                );
                if (picked != null) {
                  setState(() => _end = picked);
                  _emit();
                }
              },
            ),
            const Spacer(),
            if (widget.onApply != null)
              TextButton(onPressed: widget.onApply, child: const Text('Apply')),
          ],
        ),
      ],
    );
  }
}

class _ColorChip extends StatelessWidget {
  const _ColorChip({
    required this.label,
    required this.color,
    required this.onTap,
  });

  final String label;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = LxTokens.of(context);
    return OutlinedButton(
      onPressed: onTap,
      style: OutlinedButton.styleFrom(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Container(
            width: 18,
            height: 18,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
              border: Border.all(color: tokens.palette.border),
            ),
          ),
          const SizedBox(width: 8),
          Text(label, style: tokens.caption),
        ],
      ),
    );
  }
}
