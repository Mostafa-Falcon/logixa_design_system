# LxGaugeChart

**Category:** Data & Analytics  
**Description:** Semi-circular gauge for a single metric.  
**Source:** `lib/src/widgets/lx_charts_advanced.dart`  

## Usage

```dart
LxGaugeChart(value: 72, label: "Uptime")
```

## Public constructor declarations (source extracts)

### `LxGaugeChart`

```dart
const LxGaugeChart({
    super.key,
    required this.value,
    this.min = 0,
    this.max = 100,
    this.size = 180,
    this.thickness = 16,
    this.color,
    this.label,
    this.valueFormatter,
  })
```

> Declarations are extracted from the current source file. Consult the source for inherited members, enum values, callbacks, typedefs, generic constraints, and implementation-specific behavior.

## Source file

[`lx_charts_advanced.dart`](../../lib/src/widgets/lx_charts_advanced.dart)
