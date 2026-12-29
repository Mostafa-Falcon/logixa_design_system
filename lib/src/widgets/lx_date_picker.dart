import 'package:flutter/material.dart';

import 'package:logixa_design_system/src/tokens/lx_tokens.dart';
import 'package:logixa_design_system/src/widgets/lx_button.dart';
import 'package:logixa_design_system/src/widgets/lx_sheet.dart';

// ---------------------------------------------------------------------------
// Public API — branded pickers built purely on the Logixa design system.
// ---------------------------------------------------------------------------

/// Opens a branded, RTL-aware date picker and returns the chosen day (at
/// midnight) or `null` when dismissed.
///
/// The picker is rendered inside [showLxAdaptiveSheet]: a rounded bottom sheet
/// on phones and a centered 3D dialog on tablet/desktop. It includes:
/// - A live preview of the selected day (weekday, full date, "اليوم" badge).
/// - One-tap shortcuts (اليوم / أمس / قبل يومين) that respect the range.
/// - A month calendar whose faded days jump to the neighbouring month.
/// - A "مسح" action when [allowClear] is true (for optional filters).
Future<DateTime?> showLxDatePicker({
  required BuildContext context,
  DateTime? initialDate,
  DateTime? firstDate,
  DateTime? lastDate,
  String title = 'اختر التاريخ',
  String? subtitle,
  String confirmLabel = 'تأكيد',
  bool allowClear = false,
}) {
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  final first = firstDate == null
      ? DateTime(now.year - 5)
      : DateTime(firstDate.year, firstDate.month, firstDate.day);
  final last = lastDate == null
      ? DateTime(now.year + 5)
      : DateTime(lastDate.year, lastDate.month, lastDate.day);
  final initial = initialDate == null
      ? today
      : DateTime(initialDate.year, initialDate.month, initialDate.day);

  return showLxAdaptiveSheet<DateTime>(
    context: context,
    title: title,
    subtitle: subtitle,
    desktopMaxWidth: 440,
    // The sheet body scrolls on overflow; the calendar fits a phone without
    // scrolling in portrait, so the content is kept compact.
    builder: (BuildContext sheetContext) {
      return _LxDatePickerBody(
        initialDate: initial,
        firstDate: first,
        lastDate: last,
        confirmLabel: confirmLabel,
        allowClear: allowClear,
        onPicked: (DateTime value) => Navigator.of(sheetContext).pop(value),
        onCleared: allowClear ? () => Navigator.of(sheetContext).pop() : null,
      );
    },
  );
}

/// Opens a branded 24-hour time picker with quick hour chips and a large
/// live HH:MM preview. Returns the chosen [TimeOfDay] or `null` on dismiss.
Future<TimeOfDay?> showLxTimePicker({
  required BuildContext context,
  TimeOfDay? initialTime,
  String title = 'اختر الوقت',
  String? subtitle,
  String confirmLabel = 'تأكيد',
}) {
  return showLxAdaptiveSheet<TimeOfDay>(
    context: context,
    title: title,
    subtitle: subtitle,
    desktopMaxWidth: 420,
    builder: (BuildContext sheetContext) {
      return _LxTimePickerBody(
        initialTime: initialTime ?? TimeOfDay.now(),
        confirmLabel: confirmLabel,
        onPicked: (TimeOfDay value) => Navigator.of(sheetContext).pop(value),
      );
    },
  );
}

/// Branded date picker field for ERP forms and filters.
///
/// Renders a labelled, tappable field and opens [showLxDatePicker] on tap.
class LxDatePickerField extends StatelessWidget {
  const LxDatePickerField({
    super.key,
    required this.label,
    required this.onChanged,
    this.value,
    this.firstDate,
    this.lastDate,
    this.hint = 'اختر التاريخ',
    this.icon = Icons.calendar_today_rounded,
    this.formatter,
    this.clearable = true,
    this.emptyLabel,
  });

  final String label;
  final DateTime? value;
  final ValueChanged<DateTime?> onChanged;
  final DateTime? firstDate;
  final DateTime? lastDate;
  final String hint;
  final IconData icon;
  final String Function(DateTime date)? formatter;
  final bool clearable;
  final String? emptyLabel;

  String _format(DateTime d) {
    if (formatter != null) return formatter!(d);
    final m = d.month.toString().padLeft(2, '0');
    final day = d.day.toString().padLeft(2, '0');
    return '${d.year}-$m-$day';
  }

  @override
  Widget build(BuildContext context) {
    final tokens = LxTokens.of(context);
    final palette = tokens.palette;
    final radius = (tokens.radius - 4).clamp(8, 16).toDouble();
    final hasValue = value != null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Text(label, style: tokens.label),
        const SizedBox(height: 7),
        Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(radius),
            onTap: () async {
              final picked = await showLxDatePicker(
                context: context,
                initialDate: value,
                firstDate: firstDate,
                lastDate: lastDate,
                title: label,
                allowClear: clearable && hasValue,
              );
              if (picked != null) onChanged(picked);
            },
            child: Container(
              height: 48,
              padding: const EdgeInsets.symmetric(horizontal: 14),
              decoration: BoxDecoration(
                color: palette.surface,
                borderRadius: BorderRadius.circular(radius),
                border: Border.all(color: palette.border),
              ),
              child: Row(
                children: <Widget>[
                  Icon(
                    icon,
                    size: 19,
                    color: hasValue ? palette.primary : palette.textMuted,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      hasValue ? _format(value!) : hint,
                      style: hasValue
                          ? tokens.body.copyWith(color: palette.textPrimary)
                          : tokens.caption,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  if (clearable && hasValue)
                    Semantics(
                      button: true,
                      label: 'Clear $label',
                      child: InkWell(
                        onTap: () => onChanged(null),
                        child: Icon(
                          Icons.close_rounded,
                          size: 17,
                          color: palette.textMuted,
                        ),
                      ),
                    )
                  else if (emptyLabel != null && !hasValue)
                    Text(emptyLabel!, style: tokens.caption),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Compact date-range picker button for reports and journals.
///
/// Two branded [showLxDatePicker] steps are used so the range picker shares the
/// exact same look and feel as the single-date picker.
class LxDateRangeField extends StatelessWidget {
  const LxDateRangeField({
    super.key,
    required this.onChanged,
    this.value,
    this.label,
    this.hint = 'اختر الفترة الزمنية',
  });

  final String? label;
  final DateTimeRange? value;
  final ValueChanged<DateTimeRange?> onChanged;
  final String hint;

  String _fmt(DateTime d) {
    final m = d.month.toString().padLeft(2, '0');
    final day = d.day.toString().padLeft(2, '0');
    return '${d.year}-$m-$day';
  }

  Future<void> _pickRange(BuildContext context) async {
    final now = DateTime.now();
    final first = DateTime(now.year - 5);
    final last = DateTime(now.year + 2);
    final start = await showLxDatePicker(
      context: context,
      initialDate: value?.start ?? now,
      firstDate: first,
      lastDate: last,
      title: 'بداية الفترة',
      subtitle: 'اختر أول يوم في الفترة المطلوبة',
    );
    if (start == null || !context.mounted) return;
    final end = await showLxDatePicker(
      context: context,
      initialDate: value?.end != null && value!.end.isBefore(start)
          ? start
          : (value?.end ?? start),
      firstDate: start,
      lastDate: last,
      title: 'نهاية الفترة',
      subtitle: 'اختر آخر يوم في الفترة المطلوبة',
    );
    if (end == null) return;
    onChanged(DateTimeRange(start: start, end: end));
  }

  @override
  Widget build(BuildContext context) {
    final tokens = LxTokens.of(context);
    final palette = tokens.palette;
    final radius = (tokens.radius - 4).clamp(8, 16).toDouble();

    final field = Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(radius),
        onTap: () => _pickRange(context),
        child: Container(
          height: 44,
          padding: const EdgeInsets.symmetric(horizontal: 14),
          decoration: BoxDecoration(
            color: palette.surface,
            borderRadius: BorderRadius.circular(radius),
            border: Border.all(color: palette.border),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Icon(Icons.date_range_rounded, size: 18, color: palette.primary),
              const SizedBox(width: 8),
              Text(
                value != null
                    ? '${_fmt(value!.start)}  ←  ${_fmt(value!.end)}'
                    : hint,
                style: value != null
                    ? tokens.body.copyWith(color: palette.textPrimary)
                    : tokens.caption,
              ),
              if (value != null) ...<Widget>[
                const SizedBox(width: 8),
                Semantics(
                  button: true,
                  label: 'Clear date range',
                  child: InkWell(
                    onTap: () => onChanged(null),
                    child: Icon(
                      Icons.close_rounded,
                      size: 16,
                      color: palette.textMuted,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );

    if (label == null) return field;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Text(label!, style: tokens.label),
        const SizedBox(height: 7),
        field,
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Date picker internals
// ---------------------------------------------------------------------------

const List<String> _weekdayNamesAr = <String>[
  'الاثنين',
  'الثلاثاء',
  'الأربعاء',
  'الخميس',
  'الجمعة',
  'السبت',
  'الأحد',
];

const List<String> _monthNamesAr = <String>[
  'يناير',
  'فبراير',
  'مارس',
  'أبريل',
  'مايو',
  'يونيو',
  'يوليو',
  'أغسطس',
  'سبتمبر',
  'أكتوبر',
  'نوفمبر',
  'ديسمبر',
];

/// Column order matches Saturday-first calendars used in Egypt.
const List<int> _calendarWeekOrder = <int>[
  DateTime.saturday,
  DateTime.sunday,
  DateTime.monday,
  DateTime.tuesday,
  DateTime.wednesday,
  DateTime.thursday,
  DateTime.friday,
];

DateTime _dayOnly(DateTime value) =>
    DateTime(value.year, value.month, value.day);

class _LxDatePickerBody extends StatefulWidget {
  const _LxDatePickerBody({
    required this.initialDate,
    required this.firstDate,
    required this.lastDate,
    required this.confirmLabel,
    required this.allowClear,
    required this.onPicked,
    required this.onCleared,
  });

  final DateTime initialDate;
  final DateTime firstDate;
  final DateTime lastDate;
  final String confirmLabel;
  final bool allowClear;
  final ValueChanged<DateTime> onPicked;
  final VoidCallback? onCleared;

  @override
  State<_LxDatePickerBody> createState() => _LxDatePickerBodyState();
}

class _LxDatePickerBodyState extends State<_LxDatePickerBody> {
  late DateTime _selected;
  late DateTime _visibleMonth;

  @override
  void initState() {
    super.initState();
    _selected = _clamp(widget.initialDate);
    _visibleMonth = DateTime(_selected.year, _selected.month);
  }

  DateTime _clamp(DateTime value) {
    final day = _dayOnly(value);
    if (day.isBefore(widget.firstDate)) return widget.firstDate;
    if (day.isAfter(widget.lastDate)) return widget.lastDate;
    return day;
  }

  bool _isWithinRange(DateTime day) =>
      !_dayOnly(day).isBefore(widget.firstDate) &&
      !_dayOnly(day).isAfter(widget.lastDate);

  void _select(DateTime day) {
    final clamped = _clamp(day);
    setState(() {
      _selected = clamped;
      _visibleMonth = DateTime(clamped.year, clamped.month);
    });
  }

  void _shiftMonth(int delta) {
    final next = DateTime(_visibleMonth.year, _visibleMonth.month + delta);
    // Guard so users cannot scroll to months with no selectable day.
    final monthStart = next;
    final monthEnd = DateTime(next.year, next.month + 1, 0);
    if (monthEnd.isBefore(widget.firstDate) ||
        monthStart.isAfter(widget.lastDate)) {
      return;
    }
    setState(() => _visibleMonth = next);
  }

  @override
  Widget build(BuildContext context) {
    final tokens = LxTokens.of(context);
    final palette = tokens.palette;
    final today = _dayOnly(DateTime.now());

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        _SelectedDatePreview(
          selected: _selected,
          today: today,
          isToday: _selected == today,
        ),
        const SizedBox(height: 12),
        _QuickDayChips(
          today: today,
          selected: _selected,
          firstDate: widget.firstDate,
          lastDate: widget.lastDate,
          onSelected: _select,
        ),
        const SizedBox(height: 14),
        Container(
          padding: const EdgeInsets.fromLTRB(10, 8, 10, 12),
          decoration: BoxDecoration(
            color: palette.effectiveSurfaceSubtle,
            borderRadius: BorderRadius.circular(tokens.radius),
            border: Border.all(color: palette.border),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              _MonthHeader(
                visibleMonth: _visibleMonth,
                onPrevious: () => _shiftMonth(-1),
                onNext: () => _shiftMonth(1),
              ),
              const SizedBox(height: 4),
              _WeekdayHeader(tokens: tokens),
              const SizedBox(height: 2),
              _MonthGrid(
                visibleMonth: _visibleMonth,
                selected: _selected,
                today: today,
                isEnabled: _isWithinRange,
                onDayTap: _select,
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Row(
          children: <Widget>[
            if (widget.allowClear && widget.onCleared != null) ...<Widget>[
              Expanded(
                child: LxButton(
                  label: 'مسح',
                  icon: Icons.close_rounded,
                  variant: LxButtonVariant.ghost,
                  height: 46,
                  expanded: true,
                  onPressed: widget.onCleared,
                ),
              ),
              const SizedBox(width: 10),
            ],
            Expanded(
              flex: 2,
              child: LxButton(
                label: widget.confirmLabel,
                icon: Icons.check_circle_rounded,
                height: 46,
                expanded: true,
                onPressed: () => widget.onPicked(_selected),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

/// Shows the currently highlighted day with its weekday name.
class _SelectedDatePreview extends StatelessWidget {
  const _SelectedDatePreview({
    required this.selected,
    required this.today,
    required this.isToday,
  });

  final DateTime selected;
  final DateTime today;
  final bool isToday;

  @override
  Widget build(BuildContext context) {
    final tokens = LxTokens.of(context);
    final palette = tokens.palette;
    final weekday = _weekdayNamesAr[selected.weekday - 1];
    final month = _monthNamesAr[selected.month - 1];

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        gradient: palette.sidebarGradient,
        borderRadius: BorderRadius.circular(tokens.radius),
        boxShadow: tokens.elevatedShadows,
      ),
      child: Row(
        children: <Widget>[
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.white.withValues(alpha: 0.2)),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                Text(
                  '${selected.day}',
                  style: tokens.number.copyWith(
                    color: Colors.white,
                    fontSize: 20,
                    height: 1.05,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                Text(
                  weekday.substring(0, weekday.length.clamp(0, 4)),
                  style: tokens.caption.copyWith(
                    color: Colors.white.withValues(alpha: 0.78),
                    fontSize: 9.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Flexible(
                      child: Text(
                        '$weekday، ${selected.day} $month ${selected.year}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: tokens.subheading.copyWith(
                          color: Colors.white,
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    if (isToday) ...<Widget>[
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: palette.accent.withValues(alpha: 0.9),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          'اليوم',
                          style: tokens.caption.copyWith(
                            color: Colors.white,
                            fontSize: 10.5,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 3),
                Text(
                  'اختر يومًا من التقويم ثم اضغط تأكيد',
                  style: tokens.caption.copyWith(
                    color: Colors.white.withValues(alpha: 0.74),
                    fontSize: 11.5,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Quick shortcuts for the most common day choices.
class _QuickDayChips extends StatelessWidget {
  const _QuickDayChips({
    required this.today,
    required this.selected,
    required this.firstDate,
    required this.lastDate,
    required this.onSelected,
  });

  final DateTime today;
  final DateTime selected;
  final DateTime firstDate;
  final DateTime lastDate;
  final ValueChanged<DateTime> onSelected;

  @override
  Widget build(BuildContext context) {
    final entries = <({String label, DateTime day, IconData icon})>[
      (label: 'اليوم', day: today, icon: Icons.today_rounded),
      (
        label: 'أمس',
        day: today.subtract(const Duration(days: 1)),
        icon: Icons.history_rounded,
      ),
      (
        label: 'قبل يومين',
        day: today.subtract(const Duration(days: 2)),
        icon: Icons.restore_rounded,
      ),
    ];

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: <Widget>[
        for (final entry in entries)
          if (!entry.day.isBefore(firstDate) && !entry.day.isAfter(lastDate))
            _QuickChip(
              label: entry.label,
              icon: entry.icon,
              selected: _dayOnly(entry.day) == _dayOnly(selected),
              onTap: () => onSelected(entry.day),
            ),
      ],
    );
  }
}

class _QuickChip extends StatelessWidget {
  const _QuickChip({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = LxTokens.of(context);
    final palette = tokens.palette;

    return AnimatedContainer(
      duration: context.lxMotionDuration(tokens.motionDuration),
      decoration: BoxDecoration(
        color: selected
            ? palette.primary.withValues(alpha: 0.12)
            : palette.surface,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(
          color: selected ? palette.primary : palette.border,
          width: selected ? 1.4 : 1,
        ),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(999),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Icon(
                  icon,
                  size: 15,
                  color: selected ? palette.primary : palette.textSecondary,
                ),
                const SizedBox(width: 6),
                Text(
                  label,
                  style: tokens.label.copyWith(
                    color: selected ? palette.primary : palette.textSecondary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _MonthHeader extends StatelessWidget {
  const _MonthHeader({
    required this.visibleMonth,
    required this.onPrevious,
    required this.onNext,
  });

  final DateTime visibleMonth;
  final VoidCallback onPrevious;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    final tokens = LxTokens.of(context);
    final palette = tokens.palette;

    return Row(
      children: <Widget>[
        LxIconButton(
          icon: Icons.chevron_right_rounded,
          tooltip: 'الشهر السابق',
          size: 34,
          onPressed: onPrevious,
        ),
        Expanded(
          child: Text(
            '${_monthNamesAr[visibleMonth.month - 1]} ${visibleMonth.year}',
            textAlign: TextAlign.center,
            style: tokens.subheading.copyWith(
              color: palette.textPrimary,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        LxIconButton(
          icon: Icons.chevron_left_rounded,
          tooltip: 'الشهر التالي',
          size: 34,
          onPressed: onNext,
        ),
      ],
    );
  }
}

class _WeekdayHeader extends StatelessWidget {
  const _WeekdayHeader({required this.tokens});

  final LxTokens tokens;

  static const List<String> _shortNames = <String>[
    'سبت',
    'أحد',
    'إثنين',
    'ثلاثاء',
    'أربعاء',
    'خميس',
    'جمعة',
  ];

  @override
  Widget build(BuildContext context) {
    final palette = tokens.palette;
    return Row(
      children: <Widget>[
        for (final name in _shortNames)
          Expanded(
            child: Center(
              child: Text(
                name,
                style: tokens.caption.copyWith(
                  color: name == 'جمعة'
                      ? palette.danger.withValues(alpha: 0.85)
                      : palette.textMuted,
                  fontWeight: FontWeight.w700,
                  fontSize: 11,
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _MonthGrid extends StatelessWidget {
  const _MonthGrid({
    required this.visibleMonth,
    required this.selected,
    required this.today,
    required this.isEnabled,
    required this.onDayTap,
  });

  final DateTime visibleMonth;
  final DateTime selected;
  final DateTime today;
  final bool Function(DateTime day) isEnabled;
  final ValueChanged<DateTime> onDayTap;

  @override
  Widget build(BuildContext context) {
    final firstOfMonth = DateTime(visibleMonth.year, visibleMonth.month);
    final daysInMonth = DateTime(
      visibleMonth.year,
      visibleMonth.month + 1,
      0,
    ).day;
    // Weekday of the first cell: map DateTime.weekday to Saturday-first index.
    final leading = (_calendarWeekOrder.indexOf(firstOfMonth.weekday) + 7) % 7;
    final totalCells = ((leading + daysInMonth + 6) ~/ 7) * 7;

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: totalCells,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 7,
        childAspectRatio: 1.08,
        crossAxisSpacing: 4,
        mainAxisSpacing: 4,
      ),
      itemBuilder: (BuildContext context, int index) {
        final cellNumber = index - leading + 1;
        final inMonth = cellNumber >= 1 && cellNumber <= daysInMonth;
        // Out-of-month cells are blank to keep the grid calm; users navigate
        // months with the header arrows.
        final date = inMonth
            ? DateTime(visibleMonth.year, visibleMonth.month, cellNumber)
            : null;
        if (date == null) return const SizedBox.shrink();

        final enabled = isEnabled(date);
        final isSelected = date == selected;
        final isToday = date == today;
        final isFriday = date.weekday == DateTime.friday;

        return _DayCell(
          date: date,
          enabled: enabled,
          selected: isSelected,
          today: isToday,
          isWeekend: isFriday,
          onTap: enabled ? () => onDayTap(date) : null,
        );
      },
    );
  }
}

class _DayCell extends StatelessWidget {
  const _DayCell({
    required this.date,
    required this.enabled,
    required this.selected,
    required this.today,
    required this.isWeekend,
    required this.onTap,
  });

  final DateTime date;
  final bool enabled;
  final bool selected;
  final bool today;
  final bool isWeekend;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = LxTokens.of(context);
    final palette = tokens.palette;

    final Color foreground;
    if (!enabled) {
      foreground = palette.textMuted.withValues(alpha: 0.45);
    } else if (selected) {
      foreground = palette.onPrimary;
    } else if (today) {
      foreground = palette.primary;
    } else if (isWeekend) {
      foreground = palette.danger;
    } else {
      foreground = palette.textPrimary;
    }

    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: AnimatedContainer(
          duration: context.lxMotionDuration(tokens.motionDuration),
          decoration: BoxDecoration(
            color: selected
                ? palette.primary
                : today && enabled
                ? palette.primary.withValues(alpha: 0.10)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: selected
                  ? palette.primary
                  : today && enabled
                  ? palette.primary.withValues(alpha: 0.55)
                  : enabled
                  ? palette.border.withValues(alpha: 0.7)
                  : Colors.transparent,
              width: today && !selected ? 1.3 : 1,
            ),
          ),
          child: Center(
            child: Text(
              '${date.day}',
              style: tokens.label.copyWith(
                color: foreground,
                fontWeight: selected || today
                    ? FontWeight.w800
                    : FontWeight.w600,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Time picker internals
// ---------------------------------------------------------------------------

class _LxTimePickerBody extends StatefulWidget {
  const _LxTimePickerBody({
    required this.initialTime,
    required this.confirmLabel,
    required this.onPicked,
  });

  final TimeOfDay initialTime;
  final String confirmLabel;
  final ValueChanged<TimeOfDay> onPicked;

  @override
  State<_LxTimePickerBody> createState() => _LxTimePickerBodyState();
}

class _LxTimePickerBodyState extends State<_LxTimePickerBody> {
  late int _hour;
  late int _minute;

  static const List<int> _quickHours = <int>[
    7,
    8,
    9,
    10,
    12,
    14,
    16,
    18,
    20,
    22,
  ];

  @override
  void initState() {
    super.initState();
    _hour = widget.initialTime.hour;
    _minute = widget.initialTime.minute;
  }

  void _bumpHour(int delta) =>
      setState(() => _hour = (_hour + delta + 24) % 24);

  void _bumpMinute(int delta) =>
      setState(() => _minute = (_minute + delta + 60) % 60);

  String get _label {
    final h = _hour.toString().padLeft(2, '0');
    final m = _minute.toString().padLeft(2, '0');
    return '$h:$m';
  }

  @override
  Widget build(BuildContext context) {
    final tokens = LxTokens.of(context);
    final palette = tokens.palette;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Container(
          padding: const EdgeInsets.symmetric(vertical: 18),
          decoration: BoxDecoration(
            gradient: palette.sidebarGradient,
            borderRadius: BorderRadius.circular(tokens.radius),
            boxShadow: tokens.elevatedShadows,
          ),
          child: Column(
            children: <Widget>[
              Text(
                _label,
                textDirection: TextDirection.ltr,
                style: tokens.number.copyWith(
                  color: Colors.white,
                  fontSize: 44,
                  height: 1,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.5,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                _hour < 12 ? 'صباحًا' : 'مساءً',
                style: tokens.caption.copyWith(
                  color: Colors.white.withValues(alpha: 0.78),
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: <Widget>[
            for (final h in _quickHours)
              _QuickChip(
                label: '${h.toString().padLeft(2, '0')}:00',
                icon: Icons.schedule_rounded,
                selected: _hour == h && _minute == 0,
                onTap: () => setState(() {
                  _hour = h;
                  _minute = 0;
                }),
              ),
          ],
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            color: palette.effectiveSurfaceSubtle,
            borderRadius: BorderRadius.circular(tokens.radius),
            border: Border.all(color: palette.border),
          ),
          child: Column(
            children: <Widget>[
              _TimeStepper(
                label: 'الساعات',
                value: _hour.toString().padLeft(2, '0'),
                onDecrement: () => _bumpHour(-1),
                onIncrement: () => _bumpHour(1),
              ),
              Divider(color: palette.border, height: 18),
              _TimeStepper(
                label: 'الدقائق',
                value: _minute.toString().padLeft(2, '0'),
                onDecrement: () => _bumpMinute(-1),
                onIncrement: () => _bumpMinute(1),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        LxButton(
          label: widget.confirmLabel,
          icon: Icons.check_circle_rounded,
          height: 46,
          expanded: true,
          onPressed: () =>
              widget.onPicked(TimeOfDay(hour: _hour, minute: _minute)),
        ),
      ],
    );
  }
}

class _TimeStepper extends StatelessWidget {
  const _TimeStepper({
    required this.label,
    required this.value,
    required this.onDecrement,
    required this.onIncrement,
  });

  final String label;
  final String value;
  final VoidCallback onDecrement;
  final VoidCallback onIncrement;

  @override
  Widget build(BuildContext context) {
    final tokens = LxTokens.of(context);
    final palette = tokens.palette;

    return Row(
      children: <Widget>[
        Expanded(
          child: Text(
            label,
            style: tokens.label.copyWith(color: palette.textSecondary),
          ),
        ),
        LxIconButton(
          icon: Icons.remove_rounded,
          size: 38,
          filled: true,
          onPressed: onDecrement,
        ),
        SizedBox(
          width: 58,
          child: Text(
            value,
            textAlign: TextAlign.center,
            textDirection: TextDirection.ltr,
            style: tokens.heading.copyWith(
              color: palette.textPrimary,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        LxIconButton(
          icon: Icons.add_rounded,
          size: 38,
          filled: true,
          onPressed: onIncrement,
        ),
      ],
    );
  }
}
