# LxCalendar

**Category:** Scheduling  
**Description:** Month calendar grid with event pills and navigation.  
**Source:** `lib/src/widgets/lx_calendar.dart`  

## Usage

```dart
LxCalendar(events: events, initialMonth: DateTime.now())
```

## Public constructor declarations (source extracts)

### `LxCalendar`

```dart
const LxCalendar({
    super.key,
    this.initialMonth,
    this.selected,
    this.events = const <LxCalendarEvent>[],
    this.firstDayOfWeek = DateTime.monday,
    this.onDaySelected,
    this.onMonthChanged,
    this.onEventTap,
    this.showTodayButton = true,
  })
```

> Declarations are extracted from the current source file. Consult the source for inherited members, enum values, callbacks, typedefs, generic constraints, and implementation-specific behavior.

## Source file

[`lx_calendar.dart`](../../lib/src/widgets/lx_calendar.dart)
