import 'package:flutter/material.dart';

const _bg = Color(0xFF201E3B);
const _panel = Color(0xFF292747);
const _purple = Color(0xFF7A40F2);
const _purpleDark = Color(0xFF5530B8);
const _cyan = Color(0xFF23C7E8);
const _muted = Color(0xFFA5A3B8);

Future<DateTimeRange?> showMgaDateRangePicker({
  required BuildContext context,
  DateTimeRange? initialRange,
  required DateTime firstDate,
  required DateTime lastDate,
}) {
  return showDialog<DateTimeRange>(
    context: context,
    barrierColor: Colors.black.withValues(alpha: 0.76),
    builder: (_) => _MgaDateRangeDialog(
      initialRange: initialRange,
      firstDate: _dateOnly(firstDate),
      lastDate: _dateOnly(lastDate),
    ),
  );
}

class _MgaDateRangeDialog extends StatefulWidget {
  final DateTimeRange? initialRange;
  final DateTime firstDate;
  final DateTime lastDate;

  const _MgaDateRangeDialog({
    required this.initialRange,
    required this.firstDate,
    required this.lastDate,
  });

  @override
  State<_MgaDateRangeDialog> createState() => _MgaDateRangeDialogState();
}

class _MgaDateRangeDialogState extends State<_MgaDateRangeDialog> {
  DateTime? _start;
  DateTime? _end;
  late DateTime _visibleMonth;

  @override
  void initState() {
    super.initState();
    _start = widget.initialRange == null
        ? null
        : _dateOnly(widget.initialRange!.start);
    _end = widget.initialRange == null
        ? null
        : _dateOnly(widget.initialRange!.end);
    final seed = _start ?? DateTime.now();
    _visibleMonth = _clampMonth(DateTime(seed.year, seed.month));
  }

  DateTime _clampMonth(DateTime month) {
    final firstMonth = DateTime(widget.firstDate.year, widget.firstDate.month);
    final lastMonth = DateTime(widget.lastDate.year, widget.lastDate.month);
    if (month.isBefore(firstMonth)) return firstMonth;
    if (month.isAfter(lastMonth)) return lastMonth;
    return month;
  }

  void _moveMonth(int offset, {required bool twoMonths}) {
    final candidate = DateTime(
      _visibleMonth.year,
      _visibleMonth.month + offset,
    );
    final lastVisible = twoMonths
        ? DateTime(candidate.year, candidate.month + 1)
        : candidate;
    final lastAllowed = DateTime(widget.lastDate.year, widget.lastDate.month);
    if (candidate.isBefore(
          DateTime(widget.firstDate.year, widget.firstDate.month),
        ) ||
        lastVisible.isAfter(lastAllowed)) {
      return;
    }
    setState(() => _visibleMonth = candidate);
  }

  void _selectDay(DateTime day) {
    if (day.isBefore(widget.firstDate) || day.isAfter(widget.lastDate)) return;
    setState(() {
      if (_start == null || _end != null) {
        _start = day;
        _end = null;
      } else if (day.isBefore(_start!)) {
        _start = day;
      } else {
        _end = day;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.sizeOf(context);
    final twoMonths = media.width >= 900 && media.height >= 560;
    final maxWidth = twoMonths ? 920.0 : 520.0;

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: EdgeInsets.symmetric(
        horizontal: media.width < 700 ? 12 : 24,
        vertical: 12,
      ),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: maxWidth,
          maxHeight: media.height - 24,
        ),
        child: Container(
          padding: EdgeInsets.all(media.height < 600 ? 16 : 22),
          decoration: BoxDecoration(
            color: _bg,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: const Color(0xFF4B4774)),
            boxShadow: const [
              BoxShadow(
                color: Colors.black54,
                blurRadius: 32,
                offset: Offset(0, 14),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildHeader(compact: media.height < 600),
              const SizedBox(height: 14),
              _buildMonthNavigation(twoMonths: twoMonths),
              const SizedBox(height: 10),
              Flexible(
                child: SingleChildScrollView(
                  child: twoMonths
                      ? Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: _MonthCalendar(
                                month: _visibleMonth,
                                start: _start,
                                end: _end,
                                firstDate: widget.firstDate,
                                lastDate: widget.lastDate,
                                onSelect: _selectDay,
                              ),
                            ),
                            const SizedBox(width: 18),
                            Expanded(
                              child: _MonthCalendar(
                                month: DateTime(
                                  _visibleMonth.year,
                                  _visibleMonth.month + 1,
                                ),
                                start: _start,
                                end: _end,
                                firstDate: widget.firstDate,
                                lastDate: widget.lastDate,
                                onSelect: _selectDay,
                              ),
                            ),
                          ],
                        )
                      : _MonthCalendar(
                          month: _visibleMonth,
                          start: _start,
                          end: _end,
                          firstDate: widget.firstDate,
                          lastDate: widget.lastDate,
                          onSelect: _selectDay,
                          compact: media.height < 600,
                        ),
                ),
              ),
              const SizedBox(height: 14),
              _buildActions(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader({required bool compact}) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(9),
          decoration: BoxDecoration(
            color: _purple.withValues(alpha: 0.22),
            borderRadius: BorderRadius.circular(11),
          ),
          child: const Icon(Icons.date_range, color: Colors.white, size: 22),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Select date range',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: compact ? 17 : 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                _rangeText(),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: _muted, fontSize: 13),
              ),
            ],
          ),
        ),
        IconButton(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(Icons.close, color: Colors.white70),
        ),
      ],
    );
  }

  Widget _buildMonthNavigation({required bool twoMonths}) {
    final second = DateTime(_visibleMonth.year, _visibleMonth.month + 1);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: _panel,
        borderRadius: BorderRadius.circular(13),
        border: Border.all(color: Colors.white10),
      ),
      child: Row(
        children: [
          IconButton(
            tooltip: 'Previous month',
            onPressed: () => _moveMonth(-1, twoMonths: twoMonths),
            icon: const Icon(Icons.chevron_left, color: Colors.white),
          ),
          Expanded(
            child: Text(
              twoMonths
                  ? '${_monthName(_visibleMonth.month)} ${_visibleMonth.year}  —  ${_monthName(second.month)} ${second.year}'
                  : '${_monthName(_visibleMonth.month)} ${_visibleMonth.year}',
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 15,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          IconButton(
            tooltip: 'Next month',
            onPressed: () => _moveMonth(1, twoMonths: twoMonths),
            icon: const Icon(Icons.chevron_right, color: Colors.white),
          ),
        ],
      ),
    );
  }

  Widget _buildActions() {
    final canApply = _start != null;
    return Row(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel', style: TextStyle(color: _muted)),
        ),
        const SizedBox(width: 10),
        FilledButton.icon(
          onPressed: canApply
              ? () {
                  Navigator.pop(
                    context,
                    DateTimeRange(start: _start!, end: _end ?? _start!),
                  );
                }
              : null,
          style: FilledButton.styleFrom(
            backgroundColor: _purple,
            disabledBackgroundColor: const Color(0xFF45415E),
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 13),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          icon: const Icon(Icons.check, size: 18),
          label: const Text('Apply'),
        ),
      ],
    );
  }

  String _rangeText() {
    if (_start == null) return 'Choose a start date and an end date';
    if (_end == null) return '${_shortDate(_start!)}  →  Select end date';
    return '${_shortDate(_start!)}  →  ${_shortDate(_end!)}';
  }
}

class _MonthCalendar extends StatelessWidget {
  final DateTime month;
  final DateTime? start;
  final DateTime? end;
  final DateTime firstDate;
  final DateTime lastDate;
  final ValueChanged<DateTime> onSelect;
  final bool compact;

  const _MonthCalendar({
    required this.month,
    required this.start,
    required this.end,
    required this.firstDate,
    required this.lastDate,
    required this.onSelect,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    final firstOfMonth = DateTime(month.year, month.month);
    final daysInMonth = DateTime(month.year, month.month + 1, 0).day;
    final leading = firstOfMonth.weekday % 7;
    final totalCells = ((leading + daysInMonth + 6) ~/ 7) * 7;

    return Container(
      padding: EdgeInsets.all(compact ? 10 : 14),
      decoration: BoxDecoration(
        color: const Color(0xFF17162D),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFF3E3A63)),
      ),
      child: Column(
        children: [
          Text(
            '${_monthName(month.month)} ${month.year}',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
          SizedBox(height: compact ? 7 : 11),
          Row(
            children: [
              for (final day in ['S', 'M', 'T', 'W', 'T', 'F', 'S'])
                Expanded(
                  child: Text(
                    day,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: _muted,
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
            ],
          ),
          SizedBox(height: compact ? 4 : 7),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 7,
              childAspectRatio: compact ? 1.65 : 1.3,
            ),
            itemCount: totalCells,
            itemBuilder: (context, index) {
              final dayNumber = index - leading + 1;
              if (dayNumber < 1 || dayNumber > daysInMonth) {
                return const SizedBox.shrink();
              }
              final day = DateTime(month.year, month.month, dayNumber);
              return _DayCell(
                day: day,
                start: start,
                end: end,
                enabled: !day.isBefore(firstDate) && !day.isAfter(lastDate),
                onTap: () => onSelect(day),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _DayCell extends StatelessWidget {
  final DateTime day;
  final DateTime? start;
  final DateTime? end;
  final bool enabled;
  final VoidCallback onTap;

  const _DayCell({
    required this.day,
    required this.start,
    required this.end,
    required this.enabled,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isStart = start != null && _sameDay(day, start!);
    final isEnd = end != null && _sameDay(day, end!);
    final inRange =
        start != null &&
        end != null &&
        day.isAfter(start!) &&
        day.isBefore(end!);
    final isToday = _sameDay(day, DateTime.now());

    return InkWell(
      onTap: enabled ? onTap : null,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 2),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: isStart || isEnd
              ? _purple
              : inRange
              ? _purpleDark.withValues(alpha: 0.52)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(isStart || isEnd ? 99 : 8),
          border: isToday && !isStart && !isEnd
              ? Border.all(color: _cyan, width: 1.4)
              : null,
        ),
        child: Text(
          '${day.day}',
          style: TextStyle(
            color: !enabled
                ? const Color(0xFF57546B)
                : isStart || isEnd
                ? Colors.white
                : const Color(0xFFE8E6F2),
            fontSize: 12,
            fontWeight: isStart || isEnd ? FontWeight.bold : FontWeight.w500,
          ),
        ),
      ),
    );
  }
}

DateTime _dateOnly(DateTime value) =>
    DateTime(value.year, value.month, value.day);

bool _sameDay(DateTime a, DateTime b) =>
    a.year == b.year && a.month == b.month && a.day == b.day;

String _shortDate(DateTime value) =>
    '${_monthName(value.month)} ${value.day}, ${value.year}';

String _monthName(int month) => const [
  'January',
  'February',
  'March',
  'April',
  'May',
  'June',
  'July',
  'August',
  'September',
  'October',
  'November',
  'December',
][month - 1];
