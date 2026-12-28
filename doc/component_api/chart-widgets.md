# Chart Widgets

**Category:** Data & Analytics  
**Description:** Reusable chart families for dashboards and reports.  
**Source:** `lib/src/widgets/lx_charts.dart`  

## Usage

```dart
Chart widgets from the charts module
```

## Public constructor declarations (source extracts)

### `LxChartPoint`

```dart
const LxChartPoint({required this.label, required this.value})
```

### `LxDonutSegment`

```dart
const LxDonutSegment({
    required this.label,
    required this.value,
    required this.color,
  })
```

### `LxSparkline`

```dart
const LxSparkline({
    super.key,
    required this.values,
    this.width = 96,
    this.height = 32,
    this.color,
  })
```

### `LxDonutChart`

```dart
const LxDonutChart({
    super.key,
    required this.segments,
    this.size = 168,
    this.thickness = 24,
    this.centerTitle,
    this.centerValue,
  })
```

### `LxLineChart`

```dart
const LxLineChart({
    super.key,
    required this.points,
    this.height = 220,
    this.lineColor,
    this.showDots = true,
  })
```

### `LxBarChart`

```dart
const LxBarChart({super.key, required this.points, this.height = 190})
```

> Declarations are extracted from the current source file. Consult the source for inherited members, enum values, callbacks, typedefs, generic constraints, and implementation-specific behavior.

## Source file

[`lx_charts.dart`](../../lib/src/widgets/lx_charts.dart)
