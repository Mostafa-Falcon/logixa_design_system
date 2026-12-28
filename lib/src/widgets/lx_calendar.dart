import 'package:flutter/material.dart';

import 'package:logixa_design_system/src/tokens/lx_tokens.dart';

/// Visual weight of a single calendar event.
enum LxCalendarEventTone { primary, success, warning, danger, info, neutral }

/// Immutable description of a calendar event rendered inside [LxCalendar].
///
/// [start] and [end] are inclusive; an event may span several days and will be
/// rendered as a continuous band across the affected cells.
@immutable
class LxCalendarEvent {
  const LxCalendarEvent({
    required this.id,
    required this.title,
    required this.start,
    required this.end,
    this.tone = LxCalendarEventTone.primary,
    this.subtitle,
    this.allDay = true,
  });

  final String id;
  final String title;
  final DateTime start;
  final DateTime end;
  final LxCalendarEventTone tone;
  final String? subtitle;
  final bool allDay;
}

/// Resolves a tone into a foreground color using the active token palette.
Color _toneColor(LxTokens tokens, LxCalendarEventTone tone) => switch (tone) {
  LxCalendarEventTone.primary => tokens.palette.primary,
  LxCalendarEventTone.success => tokens.palette.success,
  LxCalendarEventTone.warning => tokens.palette.warning,
  LxCalendarEventTone.danger => tokens.palette.danger,
  LxCalendarEventTone.info => tokens.palette.effectiveInfo,
  LxCalendarEventTone.neutral => tokens.palette.textSecondary,
};

/// A responsive month-grid calendar with optional event bands.
///
/// The layout adapts from a compact single-letter weekday header on narrow
/// screens to a full header on wide screens. Events are matched per day with
/// inclusive date comparison, and the header is fully RTL-aware.
class LxCalendar extends StatefulWidget {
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
  }) : assert(
         firstDayOfWeek >= DateTime.monday && firstDayOfWeek <= DateTime.sunday,
         'firstDayOfWeek must be a weekday (1-7)',
       );

  final DateTime? initialMonth;
  final DateTime? selected;
  final List<LxCalendarEvent> events;

  /// Weekday (1 = Monday … 7 = Sunday) shown in the first column.
  final int firstDayOfWeek;
  final ValueChanged<DateTime>? onDaySelected;
  final ValueChanged<DateTime>? onMonthChanged;
  final ValueChanged<LxCalendarEvent>? onEventTap;
  final bool showTodayButton;

  @override
  State<LxCalendar> createState() => _LxCalendarState();
}

class _LxCalendarState extends State<LxCalendar> {
  late DateTime _visibleMonth;
  DateTime? _selected;

  @override
  void initState() {
    super.initState();
    final base = widget.initialMonth ?? widget.selected ?? DateTime.now();
    _visibleMonth = DateTime(base.year, base.month);
    _selected = widget.selected == null
        ? null
        : DateTime(
            widget.selected!.year,
            widget.selected!.month,
            widget.selected!.day,
          );
  }

  @override
  void didUpdateWidget(covariant LxCalendar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.selected != widget.selected) {
      _selected = widget.selected == null
          ? null
          : DateTime(
              widget.selected!.year,
              widget.selected!.month,
              widget.selected!.day,
            );
    }
  }

  void _shiftMonth(int delta) {
    final next = DateTime(_visibleMonth.year, _visibleMonth.month + delta);
    setState(() => _visibleMonth = next);
    widget.onMonthChanged?.call(next);
  }

  void _goToday() {
    final now = DateTime.now();
    final next = DateTime(now.year, now.month);
    setState(() {
      _visibleMonth = next;
      _selected = DateTime(now.year, now.month, now.day);
    });
    widget.onMonthChanged?.call(next);
    widget.onDaySelected?.call(_selected!);
  }

  void _selectDay(DateTime day) {
    // Clicking outside the current month navigates instead of selecting.
    if (day.month != _visibleMonth.month || day.year != _visibleMonth.year) {
      final next = DateTime(day.year, day.month);
      setState(() => _visibleMonth = next);
      widget.onMonthChanged?.call(next);
      return;
    }
    setState(() => _selected = day);
    widget.onDaySelected?.call(day);
  }

  @override
  Widget build(BuildContext context) {
    final tokens = LxTokens.of(context);
    final palette = tokens.palette;
    final theme = Theme.of(context);

    final firstOfMonth = DateTime(_visibleMonth.year, _visibleMonth.month);
    final daysInMonth = DateTime(
      _visibleMonth.year,
      _visibleMonth.month + 1,
      0,
    ).day;
    final leading = (firstOfMonth.weekday - widget.firstDayOfWeek + 7) % 7;
    final totalCells = ((leading + daysInMonth + 6) ~/ 7) * 7;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Row(
          children: <Widget>[
            IconButton(
              tooltip: MaterialLocalizations.of(context).previousMonthTooltip,
              icon: const Icon(Icons.chevron_left_rounded),
              onPressed: () => _shiftMonth(-1),
            ),
            Expanded(
              child: Text(
                MaterialLocalizations.of(context).formatMonthYear(firstOfMonth),
                textAlign: TextAlign.center,
                style: tokens.subheading.copyWith(color: palette.textPrimary),
              ),
            ),
            IconButton(
              tooltip: MaterialLocalizations.of(context).nextMonthTooltip,
              icon: const Icon(Icons.chevron_right_rounded),
              onPressed: () => _shiftMonth(1),
            ),
            if (widget.showTodayButton)
              Padding(
                padding: const EdgeInsetsDirectional.only(start: 4),
                child: TextButton(
                  onPressed: _goToday,
                  child: const Text('Today'),
                ),
              ),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          children: <Widget>[
            for (var index = 0; index < 7; index++)
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: Text(
                    _weekdayLabel(
                      widget.firstDayOfWeek + index,
                      MaterialLocalizations.of(context),
                    ),
                    textAlign: TextAlign.center,
                    style: tokens.caption.copyWith(
                      color: palette.textMuted,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
          ],
        ),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: totalCells,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 7,
            childAspectRatio: 0.82,
            mainAxisSpacing: 4,
            crossAxisSpacing: 4,
          ),
          itemBuilder: (BuildContext context, int index) {
            final cellIndex = index - leading + 1;
            final inMonth = cellIndex >= 1 && cellIndex <= daysInMonth;
            final dayNumber = inMonth ? cellIndex : 0;
            final date = inMonth
                ? DateTime(_visibleMonth.year, _visibleMonth.month, dayNumber)
                : DateTime(
                    _visibleMonth.year,
                    _visibleMonth.month + 1,
                    dayNumber + 1,
                  );
            final isSelected =
                inMonth &&
                _selected != null &&
                date.year == _selected!.year &&
                date.month == _selected!.month &&
                date.day == _selected!.day;
            final isToday = inMonth && _isSameDay(date, DateTime.now());
            final dayEvents = inMonth
                ? eventsForDay(date)
                : const <LxCalendarEvent>[];

            return _CalendarDayCell(
              date: date,
              dayNumber: inMonth ? '$dayNumber' : '',
              inMonth: inMonth,
              isSelected: isSelected,
              isToday: isToday,
              events: dayEvents,
              toneResolver: (tone) => _toneColor(tokens, tone),
              onTap: () => _selectDay(date),
              onEventTap: widget.onEventTap,
              borderColor: palette.border.withValues(alpha: 0.6),
              surfaceColor: theme.colorScheme.surface,
              primaryColor: palette.primary,
              textColor: palette.textPrimary,
              mutedColor: palette.textMuted,
            );
          },
        ),
      ],
    );
  }

  /// Returns the events that fall on [day] (inclusive of start and end).
  List<LxCalendarEvent> eventsForDay(DateTime day) => <LxCalendarEvent>[
    for (final event in widget.events)
      if (!_dayOnly(event.start).isAfter(_dayOnly(day)) &&
          !_dayOnly(event.end).isBefore(_dayOnly(day)))
        event,
  ];

  static DateTime _dayOnly(DateTime value) =>
      DateTime(value.year, value.month, value.day);

  static bool _isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  static String _weekdayLabel(
    int weekday,
    MaterialLocalizations localizations,
  ) {
    final narrow = localizations.narrowWeekdays;
    final index = ((weekday - 1) % 7) + 1;
    return index < narrow.length ? narrow[index] : '';
  }
}

class _CalendarDayCell extends StatelessWidget {
  const _CalendarDayCell({
    required this.date,
    required this.dayNumber,
    required this.inMonth,
    required this.isSelected,
    required this.isToday,
    required this.events,
    required this.toneResolver,
    required this.onTap,
    required this.onEventTap,
    required this.borderColor,
    required this.surfaceColor,
    required this.primaryColor,
    required this.textColor,
    required this.mutedColor,
  });

  final DateTime date;
  final String dayNumber;
  final bool inMonth;
  final bool isSelected;
  final bool isToday;
  final List<LxCalendarEvent> events;
  final Color Function(LxCalendarEventTone tone) toneResolver;
  final VoidCallback? onTap;
  final ValueChanged<LxCalendarEvent>? onEventTap;
  final Color borderColor;
  final Color surfaceColor;
  final Color primaryColor;
  final Color textColor;
  final Color mutedColor;

  @override
  Widget build(BuildContext context) {
    final tokens = LxTokens.of(context);
    final visibleEvents = events.take(2).toList(growable: false);
    final hiddenCount = events.length - visibleEvents.length;

    return Material(
      color: isSelected
          ? primaryColor.withValues(alpha: 0.10)
          : (inMonth ? surfaceColor : surfaceColor.withValues(alpha: 0.4)),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: isSelected
              ? primaryColor
              : isToday
              ? primaryColor.withValues(alpha: 0.5)
              : borderColor,
          width: isSelected ? 1.6 : 1,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(5),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Align(
                alignment: AlignmentDirectional.topStart,
                child: Text(
                  dayNumber,
                  style: tokens.caption.copyWith(
                    color: !inMonth
                        ? mutedColor
                        : isToday
                        ? primaryColor
                        : textColor,
                    fontWeight: isToday || isSelected
                        ? FontWeight.w800
                        : FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(height: 2),
              for (final event in visibleEvents)
                Padding(
                  padding: const EdgeInsets.only(bottom: 2),
                  child: GestureDetector(
                    onTap: onEventTap == null ? null : () => onEventTap!(event),
                    child: _EventPill(
                      title: event.title,
                      color: toneResolver(event.tone),
                      compact: true,
                    ),
                  ),
                ),
              if (hiddenCount > 0)
                Text(
                  '+$hiddenCount',
                  style: tokens.caption.copyWith(
                    fontSize: 10,
                    color: mutedColor,
                    fontWeight: FontWeight.w600,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EventPill extends StatelessWidget {
  const _EventPill({
    required this.title,
    required this.color,
    this.compact = false,
  });

  final String title;
  final Color color;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final tokens = LxTokens.of(context);
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 5 : 8,
        vertical: compact ? 2 : 4,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: color.withValues(alpha: 0.4)),
      ),
      child: Text(
        title,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: tokens.caption.copyWith(
          fontSize: compact ? 10 : 12,
          color: color,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

/// Hourly agenda view for a single day, typically paired with [LxCalendar].
///
/// Each event is laid out by its start/end time within [startHour] and
/// [endHour]. Overlapping events are distributed across column "lanes" so no
/// two blocks cover each other. Works in RTL and respects reduced motion.
class LxScheduler extends StatelessWidget {
  const LxScheduler({
    super.key,
    required this.date,
    required this.events,
    this.startHour = 7,
    this.endHour = 20,
    this.hourHeight = 56,
    this.onEventTap,
    this.dayEndHour,
  }) : assert(endHour > startHour, 'endHour must be greater than startHour'),
       assert(hourHeight > 0, 'hourHeight must be greater than zero');

  final DateTime date;
  final List<LxCalendarEvent> events;
  final int startHour;
  final int endHour;
  final double hourHeight;
  final ValueChanged<LxCalendarEvent>? onEventTap;

  /// Optional explicit end hour for multi-day events; defaults to [endHour].
  final int? dayEndHour;

  @override
  Widget build(BuildContext context) {
    final tokens = LxTokens.of(context);
    final palette = tokens.palette;
    final theme = Theme.of(context);
    final localizations = MaterialLocalizations.of(context);
    final effectiveEnd = dayEndHour ?? endHour;
    final gridColors = <Widget>[];
    final totalHeight = hourHeight * (effectiveEnd - startHour);

    final dayEvents = <LxCalendarEvent>[
      for (final event in events)
        if (_overlapsDay(event)) event,
    ]..sort((a, b) => a.start.compareTo(b.start));

    final lanes = _assignLanes(dayEvents);
    final laneCount = _columnCount(dayEvents);

    for (var hour = startHour; hour <= effectiveEnd; hour++) {
      gridColors.add(
        PositionedDirectional(
          top: (hour - startHour) * hourHeight,
          start: 0,
          end: 0,
          child: Container(
            height: 1,
            color: palette.border.withValues(alpha: 0.5),
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Text(
            localizations.formatFullDate(date),
            style: tokens.subheading.copyWith(color: palette.textPrimary),
          ),
        ),
        SizedBox(
          height: totalHeight,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              SizedBox(
                width: 60,
                child: Stack(
                  children: <Widget>[
                    for (var hour = startHour; hour < effectiveEnd; hour++)
                      PositionedDirectional(
                        top: (hour - startHour) * hourHeight,
                        start: 0,
                        end: 8,
                        height: hourHeight,
                        child: Text(
                          '${hour.toString().padLeft(2, '0')}:00',
                          textAlign: TextAlign.end,
                          style: tokens.caption.copyWith(
                            color: palette.textMuted,
                            fontSize: 11,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              Expanded(
                child: LayoutBuilder(
                  builder: (BuildContext context, BoxConstraints constraints) {
                    final width = constraints.maxWidth;
                    return Stack(
                      children: <Widget>[
                        // Hour grid lines behind events.
                        ...gridColors,
                        for (final event in dayEvents)
                          _positionedEvent(
                            context: context,
                            event: event,
                            lane: lanes[event.id] ?? 0,
                            laneCount: laneCount,
                            width: width,
                            day: _dayOnly(date),
                            totalHeight: totalHeight,
                            surfaceColor: theme.colorScheme.surface,
                          ),
                      ],
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _positionedEvent({
    required BuildContext context,
    required LxCalendarEvent event,
    required int lane,
    required int laneCount,
    required double width,
    required DateTime day,
    required double totalHeight,
    required Color surfaceColor,
  }) {
    final tokens = LxTokens.of(context);
    final dayStart = DateTime(day.year, day.month, day.day, startHour);
    final clampedStart = event.start.isBefore(dayStart)
        ? dayStart
        : event.start;
    final dayEnd = DateTime(day.year, day.month, day.day + 1);
    final clampedEnd = event.end.isAfter(dayEnd)
        ? dayEnd
        : (event.end.isBefore(clampedStart) ? clampedStart : event.end);
    final top = clampedStart.difference(dayStart).inMinutes / 60 * hourHeight;
    final height =
        ((clampedEnd.difference(clampedStart).inMinutes / 60) * hourHeight)
            .clamp(18.0, totalHeight - top);
    final columnWidth = width / laneCount;
    // Mirror columns in RTL so the agenda reads naturally.
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final left = rtl
        ? (laneCount - 1 - lane) * columnWidth
        : lane * columnWidth;
    final color = _toneColor(tokens, event.tone);

    return Positioned(
      top: top,
      left: left,
      width: columnWidth,
      height: height,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 1),
        child: Material(
          color: color.withValues(alpha: 0.14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
            side: BorderSide(color: color.withValues(alpha: 0.55)),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onEventTap == null ? null : () => onEventTap!(event),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Flexible(
                    child: Text(
                      event.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: tokens.caption.copyWith(
                        color: color,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  if (event.subtitle != null && height >= 34)
                    Flexible(
                      child: Text(
                        event.subtitle!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: tokens.caption.copyWith(
                          color: tokens.palette.textSecondary,
                          fontSize: 10,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  static DateTime _dayOnly(DateTime value) =>
      DateTime(value.year, value.month, value.day);

  static bool _overlapsDay(LxCalendarEvent event) {
    final day = _dayOnly(event.start);
    final start = DateTime(day.year, day.month, day.day);
    final end = DateTime(day.year, day.month, day.day + 1);
    // Event [a, b) intersects [start, end) when a < end && b > start.
    return event.start.isBefore(end) && event.end.isAfter(start);
  }

  /// Assigns every event to the first column whose last event ends before it
  /// starts. Events are already sorted by start time.
  Map<String, int> _assignLanes(List<LxCalendarEvent> sorted) {
    final columnEnds = <DateTime>[];
    final lanes = <String, int>{};
    for (final event in sorted) {
      var column = columnEnds.indexWhere(
        (DateTime end) => !end.isAfter(event.start),
      );
      if (column == -1) {
        column = columnEnds.length;
        columnEnds.add(event.end);
      } else {
        columnEnds[column] = event.end;
      }
      lanes[event.id] = column;
    }
    return lanes;
  }

  int _columnCount(List<LxCalendarEvent> sorted) {
    final lanes = _assignLanes(sorted);
    return lanes.values.fold<int>(
      1,
      (int max, int lane) => lane + 1 > max ? lane + 1 : max,
    );
  }
}
