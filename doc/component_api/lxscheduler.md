# LxScheduler

**Category:** Scheduling  
**Description:** Day timeline scheduler with overlapping event lanes.  
**Source:** `lib/src/widgets/lx_calendar.dart`  

## Usage

```dart
LxScheduler(date: date, events: events)
```

## Public constructor declarations (source extracts)

### `LxScheduler`

```dart
const LxScheduler({
    super.key,
    required this.date,
    required this.events,
    this.startHour = 7,
    this.endHour = 20,
    this.hourHeight = 56,
    this.onEventTap,
    this.dayEndHour,
  })
```

> Declarations are extracted from the current source file. Consult the source for inherited members, enum values, callbacks, typedefs, generic constraints, and implementation-specific behavior.

## Source file

[`lx_calendar.dart`](../../lib/src/widgets/lx_calendar.dart)
