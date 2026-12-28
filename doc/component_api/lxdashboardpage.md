# LxDashboardPage

**Category:** Application Patterns  
**Description:** Composable dashboard page with header, KPI row, revenue chart and activity feed.  
**Source:** `lib/src/views/lx_view_templates.dart`  

## Usage

```dart
LxDashboardPage(kpis: kpis, revenuePoints: points, activity: items)
```

## Public constructor declarations (source extracts)

### `LxDashboardPage`

```dart
const LxDashboardPage({
    super.key,
    this.title = 'Dashboard',
    this.subtitle,
    this.kpis = const <LxDashboardKpi>[],
    this.revenuePoints = const <LxChartPoint>[],
    this.revenueTitle = 'Revenue',
    this.activity = const <LxActivityItem>[],
    this.activityTitle = 'Recent activity',
    this.actions = const <Widget>[],
    this.padding = const EdgeInsets.all(24),
  })
```

> Declarations are extracted from the current source file. Consult the source for inherited members, enum values, callbacks, typedefs, generic constraints, and implementation-specific behavior.

## Source file

[`lx_view_templates.dart`](../../lib/src/views/lx_view_templates.dart)
