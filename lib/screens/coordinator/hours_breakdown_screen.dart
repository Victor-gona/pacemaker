import 'package:flutter/material.dart';

import '../../data/services.dart';
import '../../models/day_attendance.dart';
import '../../models/volunteer.dart';
import '../../theme/app_theme.dart';
import '../../utils/formatters.dart';

/// A volunteer's Monday to Friday hours for this week, day by day.
/// Tap a day to see the time in and the time out.
/// Hours are simply check out minus check in, with nothing deducted.
class HoursBreakdownScreen extends StatefulWidget {
  const HoursBreakdownScreen({super.key, required this.volunteer});

  final Volunteer volunteer;

  @override
  State<HoursBreakdownScreen> createState() => _HoursBreakdownScreenState();
}

class _HoursBreakdownScreenState extends State<HoursBreakdownScreen> {
  static const _dayNames = [
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
  ];

  final DateTime _weekStart = mondayOf(DateTime.now());
  final Set<int> _open = {};

  List<DayAttendance> _week = [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final week = await volunteerRepository.getWeekHours(
        widget.volunteer.id,
        _weekStart,
      );
      if (!mounted) return;
      setState(() => _week = week);
    } catch (_) {
      if (!mounted) return;
      setState(() => _error = "Couldn't load the hours.");
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final friday = _weekStart.add(const Duration(days: 4));

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              decoration: BoxDecoration(
                color: AppColors.red,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AppColors.yellow, width: 1.5),
              ),
              child: Text(
                '${widget.volunteer.name} - Cohort ${widget.volunteer.cohort}',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            const SizedBox(height: 10),
            Center(
              child: Text(
                'Mon ${formatShortDate(_weekStart)} to '
                    'Fri ${formatShortDate(friday)}',
                style: text.bodySmall?.copyWith(color: AppColors.muted),
              ),
            ),
            const SizedBox(height: 16),
            if (_loading)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 32),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (_error != null) ...[
              Text(_error!, style: text.bodyMedium),
              TextButton(onPressed: _load, child: const Text('Try again')),
            ] else
              ..._table(),
          ],
        ),
      ),
    );
  }

  List<Widget> _table() {
    const headStyle = TextStyle(fontSize: 16, fontWeight: FontWeight.w700);

    return [
      Container(
        padding: const EdgeInsets.only(bottom: 8),
        decoration: const BoxDecoration(
          border: Border(bottom: BorderSide(color: AppColors.ink, width: 1.5)),
        ),
        child: const Row(
          children: [
            Expanded(flex: 4, child: Text('Day', style: headStyle)),
            Expanded(flex: 5, child: Text('Hours Done', style: headStyle)),
          ],
        ),
      ),
      for (var i = 0; i < _week.length; i++) _dayRow(i, _week[i]),
      const SizedBox(height: 8),
      Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: const BoxDecoration(
          border: Border(top: BorderSide(color: AppColors.ink, width: 1.5)),
        ),
        child: Row(
          children: [
            const Expanded(
              flex: 4,
              child: Text('Total hours of the week', style: headStyle),
            ),
            Expanded(
              flex: 5,
              child: Text(
                formatTotalHours(totalWorked(_week)).toUpperCase(),
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: AppColors.red,
                ),
              ),
            ),
          ],
        ),
      ),
    ];
  }

  Widget _dayRow(int index, DayAttendance day) {
    final r = day.record;
    final canOpen = r.checkIn != null;
    final isOpen = _open.contains(index);
    final hoursText = r.isCheckedOut
        ? formatDuration(r.total!)
        : r.isCheckedIn
        ? 'In progress'
        : '-';

    return Column(
      children: [
        InkWell(
          onTap: canOpen
              ? () => setState(() {
            if (isOpen) {
              _open.remove(index);
            } else {
              _open.add(index);
            }
          })
              : null,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 14),
            child: Row(
              children: [
                Expanded(
                  flex: 4,
                  child: Text(
                    _dayNames[index],
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                Expanded(
                  flex: 5,
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          hoursText,
                          style: const TextStyle(fontSize: 15),
                        ),
                      ),
                      if (canOpen)
                        Icon(
                          isOpen
                              ? Icons.keyboard_arrow_up_rounded
                              : Icons.keyboard_arrow_down_rounded,
                          color: AppColors.muted,
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        if (isOpen)
          Container(
            width: double.infinity,
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.red,
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(
              'Time in ${formatTime(r.checkIn!)}\n'
                  'Time out ${r.checkOut == null ? 'not yet' : formatTime(r.checkOut!)}',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 14,
                height: 1.4,
              ),
            ),
          ),
        const Divider(height: 1, color: AppColors.field),
      ],
    );
  }
}