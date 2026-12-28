import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'package:logixa_design_system/src/tokens/lx_tokens.dart';

/// Geographic point used by [LxLocationPicker].
@immutable
class LxGeoPoint {
  const LxGeoPoint({
    required this.latitude,
    required this.longitude,
    this.label,
    this.address,
  });

  final double latitude;
  final double longitude;
  final String? label;
  final String? address;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is LxGeoPoint &&
          other.latitude == latitude &&
          other.longitude == longitude &&
          other.label == label &&
          other.address == address;

  @override
  int get hashCode => Object.hash(latitude, longitude, label, address);

  @override
  String toString() =>
      'LxGeoPoint(${latitude.toStringAsFixed(5)}, '
      '${longitude.toStringAsFixed(5)})';
}

/// Geofence definition: a circle around a center point rendered by
/// [LxLocationPicker] and validated by [LxGeofence.contains].
@immutable
class LxGeofence {
  const LxGeofence({
    required this.id,
    required this.center,
    required this.radiusMeters,
    this.label,
  });

  final String id;
  final LxGeoPoint center;
  final double radiusMeters;
  final String? label;

  /// Whether [point] falls inside this geofence using the Haversine distance.
  bool contains(LxGeoPoint point) =>
      lxDistanceMeters(center, point) <= radiusMeters;
}

/// Great-circle distance in metres between two geographic points.
double lxDistanceMeters(LxGeoPoint a, LxGeoPoint b) {
  const earthRadius = 6371000.0;
  final dLat = (b.latitude - a.latitude) * math.pi / 180;
  final dLon = (b.longitude - a.longitude) * math.pi / 180;
  final lat1 = a.latitude * math.pi / 180;
  final lat2 = b.latitude * math.pi / 180;
  final h =
      math.pow(math.sin(dLat / 2), 2) +
      math.cos(lat1) * math.cos(lat2) * math.pow(math.sin(dLon / 2), 2);
  return 2 * earthRadius * math.asin(math.sqrt(h));
}

/// Location picker with coordinate inputs, quick place suggestions and an
/// optional geofence preview / validation.
///
/// The map canvas is delegated to [mapPreviewBuilder] so apps can plug in any
/// tiles provider while keeping the Logixa search, recent places and action
/// layout.
class LxLocationPicker extends StatefulWidget {
  const LxLocationPicker({
    super.key,
    required this.onSelected,
    this.initialPoint,
    this.suggestions = const <LxGeoPoint>[],
    this.geofences = const <LxGeofence>[],
    this.mapPreviewBuilder,
    this.title = 'Choose location',
    this.searchHint = 'Search for an address...',
    this.confirmLabel = 'Confirm location',
    this.showCoordinates = true,
  });

  final ValueChanged<LxGeoPoint> onSelected;
  final LxGeoPoint? initialPoint;
  final List<LxGeoPoint> suggestions;
  final List<LxGeofence> geofences;
  final WidgetBuilder? mapPreviewBuilder;
  final String title;
  final String searchHint;
  final String confirmLabel;
  final bool showCoordinates;

  @override
  State<LxLocationPicker> createState() => _LxLocationPickerState();
}

class _LxLocationPickerState extends State<LxLocationPicker> {
  late LxGeoPoint? _selected;
  String _query = '';

  @override
  void initState() {
    super.initState();
    _selected = widget.initialPoint;
  }

  void _select(LxGeoPoint point) {
    setState(() => _selected = point);
    widget.onSelected(point);
  }

  @override
  Widget build(BuildContext context) {
    final tokens = LxTokens.of(context);
    final palette = tokens.palette;
    final query = _query.trim().toLowerCase();
    final filtered = widget.suggestions
        .where(
          (point) =>
              query.isEmpty ||
              (point.label ?? '').toLowerCase().contains(query) ||
              (point.address ?? '').toLowerCase().contains(query),
        )
        .toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Text(
          widget.title,
          style: tokens.label.copyWith(
            fontWeight: FontWeight.w700,
            color: palette.textPrimary,
          ),
        ),
        const SizedBox(height: 10),
        TextField(
          decoration: InputDecoration(
            hintText: widget.searchHint,
            prefixIcon: const Icon(Icons.search_rounded),
          ),
          onChanged: (value) => setState(() => _query = value),
        ),
        const SizedBox(height: 10),
        // Map preview or coordinate summary.
        Container(
          height: 140,
          decoration: BoxDecoration(
            color: palette.primary.withValues(alpha: 0.05),
            borderRadius: BorderRadius.circular(tokens.radius - 4),
            border: Border.all(color: palette.border),
          ),
          clipBehavior: Clip.antiAlias,
          child: widget.mapPreviewBuilder != null
              ? widget.mapPreviewBuilder!(context)
              : Stack(
                  children: <Widget>[
                    const Positioned.fill(
                      child: IgnorePointer(
                        child: CustomPaint(painter: _LxGridPainter()),
                      ),
                    ),
                    Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          Icon(
                            Icons.location_pin,
                            size: 30,
                            color: palette.primary,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            _selected?.label ?? 'Select a location',
                            style: tokens.caption,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
        ),
        if (widget.showCoordinates && _selected != null) ...<Widget>[
          const SizedBox(height: 8),
          Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  '${_selected!.latitude.toStringAsFixed(5)}, '
                  '${_selected!.longitude.toStringAsFixed(5)}',
                  style: tokens.caption,
                ),
              ),
              for (final fence in widget.geofences)
                Padding(
                  padding: const EdgeInsetsDirectional.only(start: 6),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color:
                          (fence.contains(_selected!)
                                  ? palette.success
                                  : palette.textMuted)
                              .withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      fence.label ?? fence.id,
                      style: tokens.caption.copyWith(
                        color: fence.contains(_selected!)
                            ? palette.success
                            : palette.textMuted,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ],
        const SizedBox(height: 10),
        if (filtered.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Text('No matching places', style: tokens.caption),
          )
        else
          for (final point in filtered)
            Material(
              type: MaterialType.transparency,
              child: InkWell(
                onTap: () => _select(point),
                borderRadius: BorderRadius.circular(tokens.radius - 6),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 8,
                  ),
                  child: Row(
                    children: <Widget>[
                      Icon(
                        _selected == point
                            ? Icons.radio_button_checked_rounded
                            : Icons.radio_button_unchecked_rounded,
                        size: 18,
                        color: _selected == point
                            ? palette.primary
                            : palette.textMuted,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(
                              point.label ?? 'Unnamed place',
                              style: tokens.label.copyWith(
                                color: palette.textPrimary,
                              ),
                            ),
                            if (point.address != null)
                              Text(point.address!, style: tokens.caption),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        const SizedBox(height: 12),
        FilledButton(
          onPressed: _selected == null ? null : () => _select(_selected!),
          child: Text(widget.confirmLabel),
        ),
      ],
    );
  }
}

class _LxGridPainter extends CustomPainter {
  const _LxGridPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0x1A000000)
      ..strokeWidth = 1;
    const step = 28.0;
    for (var x = 0.0; x <= size.width; x += step) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }
    for (var y = 0.0; y <= size.height; y += step) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  @override
  bool shouldRepaint(covariant _LxGridPainter oldDelegate) => false;
}
